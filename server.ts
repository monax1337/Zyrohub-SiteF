import 'dotenv/config';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import express, { type NextFunction, type Request, type Response } from 'express';
import {
  NonceCache,
  SERVER_PRODUCTS,
  SERVER_PROMOS,
  calculateOrderTotals,
  evaluateKeyAccess,
  formatExpiryLabel,
  generateOrderAccessToken,
  generateOrderId,
  hashPassword,
  isValidContact,
  maskKeyPreview,
  normalizeHwid,
  normalizeKey,
  resolveProtectedFile,
  sha256Hex,
  signSessionToken,
  timingSafeEqualStr,
  verifyPassword,
  verifySessionToken,
  type Currency,
  type KeyTier,
  type PaymentProviderId,
  type PlanDuration,
} from './server/core';
import { isBrowserUserAgent, renderExecHtml, renderLuaLoader } from './server/loaderTemplate';
import {
  createProviderInvoice,
  getPaymentGatewaysStatus,
  verifyAaioWebhook,
  verifyCryptoBotWebhook,
  verifyCryptomusWebhook,
  verifyPlategaWebhook,
} from './server/payments';
import { JsonStore } from './server/store';

const PORT = Number(process.env.PORT || 3000);
const IS_PROD = process.env.NODE_ENV === 'production';

// Ephemeral fallback avoids committing a hardcoded secret; set SESSION_SECRET in prod
const SESSION_SECRET = process.env.SESSION_SECRET?.trim() || crypto.randomBytes(32).toString('hex');
const PRIVATE_DIR = path.resolve(process.cwd(), 'private');
const SCRIPT_FILENAME = 'ZyroHub.lua';

const store = new JsonStore();
const nonceCache = new NonceCache(120_000, 10_000);

// Lightweight per-IP sliding window rate limiter
const rateBuckets = new Map<string, { count: number; resetAt: number }>();
function rateLimit(keyPrefix: string, maxRequests: number, windowMs: number) {
  return (req: Request, res: Response, next: NextFunction) => {
    const ip = req.ip || req.socket.remoteAddress || 'unknown';
    const key = `${keyPrefix}:${ip}`;
    const now = Date.now();
    const bucket = rateBuckets.get(key);
    if (!bucket || bucket.resetAt <= now) {
      rateBuckets.set(key, { count: 1, resetAt: now + windowMs });
      if (rateBuckets.size > 5_000) {
        for (const [k, v] of rateBuckets) {
          if (v.resetAt <= now) rateBuckets.delete(k);
        }
      }
      return next();
    }
    bucket.count += 1;
    if (bucket.count > maxRequests) {
      return res.status(429).json({ ok: false, error: 'Too many requests. Please slow down.' });
    }
    return next();
  };
}

function getRequestOrigin(req: Request): string {
  const configured = process.env.APP_URL?.trim();
  if (configured && configured.startsWith('http') && !configured.includes('MY_APP_URL')) {
    return configured.replace(/\/+$/, '');
  }
  const proto = (req.headers['x-forwarded-proto'] as string)?.split(',')[0]?.trim() || req.protocol || 'http';
  const host = (req.headers['x-forwarded-host'] as string)?.split(',')[0]?.trim() || req.get('host') || `localhost:${PORT}`;
  return `${proto}://${host}`.replace(/\/+$/, '');
}

function hasAdminEnvPasscode(): boolean {
  return Boolean(process.env.ADMIN_PASSCODE?.trim());
}

function adminNeedsSetup(): boolean {
  return !hasAdminEnvPasscode() && !store.getAdminCredential();
}

function extractBearerToken(req: Request): string {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) return '';
  return auth.slice(7).trim();
}

function requireAdmin(req: Request, res: Response, next: NextFunction) {
  const token = extractBearerToken(req);
  const check = verifySessionToken(token, SESSION_SECRET, 'admin');
  if (!check.valid) {
    return res.status(401).json({ ok: false, error: 'Admin authentication required.' });
  }
  return next();
}

const app = express();
app.set('trust proxy', 1);
app.disable('x-powered-by');

app.use((_req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
  next();
});

// Capture raw body bytes specifically for CryptoBot HMAC-SHA256 verification
app.use(
  '/api/payments/webhook/cryptobot',
  express.raw({ type: '*/*', limit: '512kb' })
);

app.use(express.json({ limit: '512kb' }));
app.use(express.urlencoded({ extended: true, limit: '512kb' }));

// Explicitly block any accidental static access to protected script files
app.use((req, res, next) => {
  const low = req.path.toLowerCase();
  if (
    low === '/zyrohub.lua' ||
    low === '/zyrohubkey.lua' ||
    low.startsWith('/private/') ||
    low.startsWith('/.data/')
  ) {
    return res.status(404).type('text/plain').send('Not found');
  }
  return next();
});

// ---------------------------------------------------------------------------
// Public /Exec Loader Endpoint (browser info page vs Roblox Lua loader)
// ---------------------------------------------------------------------------
app.get(['/Exec', '/exec'], (req, res) => {
  const origin = getRequestOrigin(req);
  const forceLua = req.query.raw === '1';
  if (!forceLua && isBrowserUserAgent(req.headers['user-agent'])) {
    return res.status(200).type('html').send(renderExecHtml(origin));
  }
  return res.status(200).type('text/plain; charset=utf-8').send(renderLuaLoader(origin));
});

// ---------------------------------------------------------------------------
// Public Storefront Config (no secrets ever returned!)
// ---------------------------------------------------------------------------
app.get('/api/config', (req, res) => {
  const origin = getRequestOrigin(req);
  res.json({
    ok: true,
    origin,
    execUrl: `${origin}/Exec`,
    products: SERVER_PRODUCTS,
    promos: Object.values(SERVER_PROMOS),
    gateways: getPaymentGatewaysStatus(),
    adminNeedsSetup: adminNeedsSetup(),
  });
});

// ---------------------------------------------------------------------------
// Key Verification & Protected Script Delivery
// ---------------------------------------------------------------------------
app.post('/api/verify', rateLimit('verify', 30, 60_000), async (req, res) => {
  const keyRaw = req.body?.key;
  const hwidRaw = req.body?.hwid;
  const nonceRaw = req.body?.nonce;

  const keyStr = normalizeKey(keyRaw);
  const hwidStr = normalizeHwid(hwidRaw);
  if (!keyStr || keyStr.length < 6 || keyStr.length > 64) {
    return res.status(400).json({ ok: false, code: 'INVALID_FORMAT', message: 'Invalid key format.' });
  }
  if (typeof nonceRaw === 'string' && nonceRaw.trim() !== '') {
    if (!nonceCache.consume(nonceRaw)) {
      return res.status(409).json({ ok: false, code: 'REPLAY_DETECTED', message: 'Request nonce already used.' });
    }
  }

  const record = store.findKeyByValue(keyStr);
  const result = evaluateKeyAccess(record, hwidStr);
  if (!result.allowed || !record) {
    const status = result.code === 'KEY_NOT_FOUND' ? 404 : result.code === 'HWID_REQUIRED' ? 400 : 403;
    return res.status(status).json({
      ok: false,
      code: result.code,
      message: result.message,
    });
  }

  await store.recordKeyActivation(record.id, result.bindHwid);
  const token = signSessionToken(
    { typ: 'script', sub: record.id, hwid: record.hwid ?? hwidStr, tier: record.tier },
    SESSION_SECRET,
    180 // short-lived 3-minute token strictly for fetching the protected script
  );

  return res.json({
    ok: true,
    token,
    tier: record.tier,
    isPremium: record.tier === 'Premium' || record.tier === 'Owner',
    isOwner: record.tier === 'Owner',
    expires: record.expiresAt ?? 'Lifetime',
    expiresLabel: formatExpiryLabel(record.expiresAt),
  });
});

app.post('/api/script', rateLimit('script', 20, 60_000), (req, res) => {
  const token = typeof req.body?.token === 'string' ? req.body.token.trim() : extractBearerToken(req);
  const check = verifySessionToken(token, SESSION_SECRET, 'script');
  if (!check.valid) {
    return res.status(401).type('text/plain').send(`-- Unauthorized: ${check.error}`);
  }

  const keyRec = store.findKeyById(check.payload.sub);
  if (!keyRec || keyRec.banned) {
    return res.status(403).type('text/plain').send('-- Access revoked.');
  }
  if (keyRec.expiresAt && Date.parse(keyRec.expiresAt) <= Date.now()) {
    return res.status(403).type('text/plain').send('-- Key expired.');
  }
  if (keyRec.hwid && check.payload.hwid && !timingSafeEqualStr(keyRec.hwid, check.payload.hwid)) {
    return res.status(403).type('text/plain').send('-- HWID mismatch.');
  }

  const safePath = resolveProtectedFile(PRIVATE_DIR, SCRIPT_FILENAME);
  if (!safePath || !fs.existsSync(safePath)) {
    return res.status(404).type('text/plain').send('-- Script file unavailable on server.');
  }

  const scriptText = fs.readFileSync(safePath, 'utf8');
  return res.status(200).type('text/plain; charset=utf-8').send(scriptText);
});

// Public safe key status checker (never lists other keys or exposes full HWID)
app.post('/api/keys/status', rateLimit('key-status', 20, 60_000), (req, res) => {
  const keyStr = normalizeKey(req.body?.key);
  if (!keyStr || keyStr.length < 6) {
    return res.status(400).json({ ok: false, error: 'Введите корректный ключ.' });
  }
  const rec = store.findKeyByValue(keyStr);
  if (!rec) {
    return res.status(404).json({ ok: false, error: 'Ключ не найден в базе.' });
  }
  const expired = Boolean(rec.expiresAt && Date.parse(rec.expiresAt) <= Date.now());
  return res.json({
    ok: true,
    keyPreview: maskKeyPreview(rec.key),
    tier: rec.tier,
    status: rec.banned ? 'banned' : expired ? 'expired' : 'active',
    expiresAt: rec.expiresAt,
    expiresLabel: formatExpiryLabel(rec.expiresAt),
    hwidBound: Boolean(rec.hwid),
    activations: rec.activations,
  });
});

// ---------------------------------------------------------------------------
// Checkout & Order Tracking
// ---------------------------------------------------------------------------
app.post('/api/orders', rateLimit('orders', 15, 60_000), async (req, res) => {
  const currency: Currency = req.body?.currency === 'RUB' ? 'RUB' : 'USD';
  const contact = String(req.body?.contact ?? '').trim();
  const providerId = String(req.body?.providerId ?? '') as PaymentProviderId;
  const promoCode = req.body?.promoCode ? String(req.body.promoCode) : null;
  const rawItems = Array.isArray(req.body?.items) ? req.body.items : [];

  if (!isValidContact(contact)) {
    return res.status(400).json({ ok: false, error: 'Укажите email, @telegram или Discord для выдачи ключа.' });
  }

  const gatewayMeta = getPaymentGatewaysStatus().find((g) => g.id === providerId);
  if (!gatewayMeta) {
    return res.status(400).json({ ok: false, error: 'Выберите корректный способ оплаты.' });
  }
  if (!gatewayMeta.currencies.includes(currency)) {
    return res.status(400).json({ ok: false, error: `${gatewayMeta.shortLabel} не поддерживает валюту ${currency}.` });
  }

  const calc = calculateOrderTotals(rawItems, currency, promoCode);
  if (!calc.ok) {
    return res.status(400).json({ ok: false, error: calc.error });
  }

  const orderId = generateOrderId();
  const origin = getRequestOrigin(req);
  const description = `ZyroHub: ${calc.items.map((i) => `${i.name} x${i.quantity}`).join(', ')}`;

  const invoice = await createProviderInvoice(providerId, {
    orderId,
    amount: calc.total,
    currency,
    description,
    contact,
    returnUrl: `${origin}/?order=${encodeURIComponent(orderId)}`,
    webhookUrl: `${origin}/api/payments/webhook/${providerId}`,
  });

  if (!invoice.ok) {
    return res.status(invoice.statusCode).json({
      ok: false,
      code: invoice.statusCode === 503 ? 'GATEWAY_NOT_CONFIGURED' : 'GATEWAY_ERROR',
      error: invoice.error,
    });
  }

  const accessToken = generateOrderAccessToken();
  const nowIso = new Date().toISOString();
  await store.saveOrder({
    id: orderId,
    accessTokenHash: sha256Hex(accessToken),
    createdAt: nowIso,
    updatedAt: nowIso,
    paidAt: null,
    currency,
    contact,
    providerId,
    providerLabel: gatewayMeta.label,
    externalInvoiceId: invoice.externalInvoiceId,
    paymentUrl: invoice.paymentUrl,
    promoCode: calc.promoCode,
    subtotal: calc.subtotal,
    discount: calc.discount,
    total: calc.total,
    status: 'awaiting_payment',
    items: calc.items,
    issuedKeys: [],
  });

  return res.status(201).json({
    ok: true,
    order: {
      id: orderId,
      accessToken,
      status: 'awaiting_payment',
      currency,
      total: calc.total,
      paymentUrl: invoice.paymentUrl,
      providerLabel: gatewayMeta.label,
      items: calc.items,
      issuedKeys: [],
      createdAt: nowIso,
    },
  });
});

app.get('/api/orders/:id', rateLimit('order-poll', 40, 60_000), (req, res) => {
  const order = store.findOrderById(String(req.params.id ?? ''));
  const token = String(req.query.token ?? '').trim();
  if (!order) {
    return res.status(404).json({ ok: false, error: 'Заказ не найден.' });
  }
  if (!token || !timingSafeEqualStr(sha256Hex(token), order.accessTokenHash)) {
    return res.status(403).json({ ok: false, error: 'Нет доступа к этому заказу.' });
  }
  return res.json({
    ok: true,
    order: {
      id: order.id,
      status: order.status,
      currency: order.currency,
      total: order.total,
      paymentUrl: order.paymentUrl,
      providerLabel: order.providerLabel,
      items: order.items,
      issuedKeys: order.status === 'paid' ? order.issuedKeys : [],
      createdAt: order.createdAt,
      paidAt: order.paidAt,
    },
  });
});

// ---------------------------------------------------------------------------
// Real Signed Payment Webhooks (fail-closed if secrets are missing or bad)
// ---------------------------------------------------------------------------
app.post('/api/payments/webhook/cryptobot', async (req, res) => {
  const rawBody = Buffer.isBuffer(req.body) ? req.body.toString('utf8') : JSON.stringify(req.body ?? {});
  const sigHeader = req.headers['crypto-pay-api-signature'] as string | undefined;
  const check = verifyCryptoBotWebhook(rawBody, sigHeader, process.env.CRYPTOBOT_API_TOKEN);
  if (!check.verified) {
    const code = !process.env.CRYPTOBOT_API_TOKEN?.trim() ? 503 : 401;
    return res.status(code).json({ ok: false, error: check.error });
  }
  if (check.paid && check.orderId) {
    await store.markOrderPaidAndIssueKeys(check.orderId, check.externalInvoiceId);
  }
  return res.json({ ok: true });
});

app.post('/api/payments/webhook/cryptomus', async (req, res) => {
  const body = (req.body && typeof req.body === 'object' ? req.body : {}) as Record<string, unknown>;
  const check = verifyCryptomusWebhook(body, process.env.CRYPTOMUS_API_KEY);
  if (!check.verified) {
    const code = !process.env.CRYPTOMUS_API_KEY?.trim() ? 503 : 401;
    return res.status(code).json({ ok: false, error: check.error });
  }
  if (check.paid && check.orderId) {
    await store.markOrderPaidAndIssueKeys(check.orderId, check.externalInvoiceId);
  }
  return res.json({ ok: true });
});

app.post('/api/payments/webhook/aaio', async (req, res) => {
  const body = (req.body && typeof req.body === 'object' ? req.body : {}) as Record<string, unknown>;
  const check = verifyAaioWebhook(body, process.env.AAIO_MERCHANT_ID, process.env.AAIO_SECRET_2);
  if (!check.verified) {
    const code = !process.env.AAIO_MERCHANT_ID?.trim() || !process.env.AAIO_SECRET_2?.trim() ? 503 : 401;
    return res.status(code).type('text/plain').send(check.error || 'Unauthorized');
  }
  if (check.paid && check.orderId) {
    await store.markOrderPaidAndIssueKeys(check.orderId, check.externalInvoiceId);
  }
  return res.status(200).type('text/plain').send('YES');
});

app.post('/api/payments/webhook/platega', async (req, res) => {
  const body = (req.body && typeof req.body === 'object' ? req.body : {}) as Record<string, unknown>;
  const merchantHeader = req.headers['x-merchantid'] as string | undefined;
  const secretHeader = req.headers['x-secret'] as string | undefined;
  const check = verifyPlategaWebhook(
    body,
    merchantHeader,
    secretHeader,
    process.env.PLATEGA_MERCHANT_ID,
    process.env.PLATEGA_SECRET
  );
  if (!check.verified) {
    const code = !process.env.PLATEGA_MERCHANT_ID?.trim() || !process.env.PLATEGA_SECRET?.trim() ? 503 : 401;
    return res.status(code).json({ ok: false, error: check.error });
  }
  if (check.paid && check.orderId) {
    await store.markOrderPaidAndIssueKeys(check.orderId, check.externalInvoiceId);
  }
  return res.json({ ok: true });
});

// ---------------------------------------------------------------------------
// Admin Authentication (env ADMIN_PASSCODE override + one-time first-run claim)
// ---------------------------------------------------------------------------
app.post('/api/admin/setup', rateLimit('admin-setup', 10, 60_000), async (req, res) => {
  if (!adminNeedsSetup()) {
    return res.status(409).json({ ok: false, error: 'Admin password is already configured.' });
  }
  const password = String(req.body?.password ?? '');
  if (password.length < 8 || password.length > 128) {
    return res.status(400).json({ ok: false, error: 'Password must be at least 8 characters.' });
  }
  const { salt, hash } = hashPassword(password);
  await store.setAdminCredential({ salt, hash, createdAt: new Date().toISOString() });
  const token = signSessionToken({ typ: 'admin', sub: 'admin' }, SESSION_SECRET, 8 * 3600);
  return res.status(201).json({ ok: true, token });
});

app.post('/api/admin/login', rateLimit('admin-login', 12, 60_000), (req, res) => {
  const password = String(req.body?.password ?? '');
  if (!password) {
    return res.status(400).json({ ok: false, error: 'Enter the admin password.' });
  }

  let valid = false;
  const envPass = process.env.ADMIN_PASSCODE?.trim();
  if (envPass) {
    valid = timingSafeEqualStr(password, envPass);
  } else {
    const cred = store.getAdminCredential();
    if (!cred) {
      return res.status(409).json({ ok: false, error: 'Admin password has not been set up yet.' });
    }
    valid = verifyPassword(password, cred);
  }

  if (!valid) {
    return res.status(401).json({ ok: false, error: 'Incorrect admin password.' });
  }

  const token = signSessionToken({ typ: 'admin', sub: 'admin' }, SESSION_SECRET, 8 * 3600);
  return res.json({ ok: true, token });
});

// ---------------------------------------------------------------------------
// Protected Admin Management Routes
// ---------------------------------------------------------------------------
app.get('/api/admin/overview', requireAdmin, (_req, res) => {
  const keys = store.listKeys();
  const orders = store.listOrders();
  const now = Date.now();
  const activeKeys = keys.filter((k) => !k.banned && (!k.expiresAt || Date.parse(k.expiresAt) > now)).length;
  const bannedKeys = keys.filter((k) => k.banned).length;
  const boundKeys = keys.filter((k) => Boolean(k.hwid)).length;
  const paidOrders = orders.filter((o) => o.status === 'paid');
  const revenueUsd = paidOrders
    .filter((o) => o.currency === 'USD')
    .reduce((sum, o) => sum + o.total, 0);
  const revenueRub = paidOrders
    .filter((o) => o.currency === 'RUB')
    .reduce((sum, o) => sum + o.total, 0);

  res.json({
    ok: true,
    stats: {
      totalKeys: keys.length,
      activeKeys,
      bannedKeys,
      boundKeys,
      totalOrders: orders.length,
      paidOrders: paidOrders.length,
      revenueUsd: Number(revenueUsd.toFixed(2)),
      revenueRub: Math.round(revenueRub),
    },
    gateways: getPaymentGatewaysStatus(),
  });
});

app.get('/api/admin/keys', requireAdmin, (_req, res) => {
  res.json({ ok: true, keys: store.listKeys() });
});

app.post('/api/admin/keys', requireAdmin, async (req, res) => {
  const allowedTiers: KeyTier[] = ['Free', 'Premium', 'Owner'];
  const allowedDurations: PlanDuration[] = ['1d', '7d', '30d', '90d', 'lifetime'];
  const tier = allowedTiers.includes(req.body?.tier) ? (req.body.tier as KeyTier) : 'Premium';
  const duration = allowedDurations.includes(req.body?.duration)
    ? (req.body.duration as PlanDuration)
    : '30d';
  const count = Math.min(50, Math.max(1, Number.parseInt(String(req.body?.count ?? '1'), 10) || 1));
  const note = req.body?.note ? String(req.body.note).slice(0, 120) : null;

  const created = await store.createKeys({ tier, duration, count, note });
  return res.status(201).json({ ok: true, keys: created });
});

app.post('/api/admin/keys/:id/reset-hwid', requireAdmin, async (req, res) => {
  const updated = await store.resetKeyHwid(String(req.params.id ?? ''));
  if (!updated) return res.status(404).json({ ok: false, error: 'Key not found.' });
  return res.json({ ok: true, key: updated });
});

app.post('/api/admin/keys/:id/ban', requireAdmin, async (req, res) => {
  const banned = Boolean(req.body?.banned);
  const reason = req.body?.reason ? String(req.body.reason).slice(0, 120) : null;
  const updated = await store.setKeyBanned(String(req.params.id ?? ''), banned, reason);
  if (!updated) return res.status(404).json({ ok: false, error: 'Key not found.' });
  return res.json({ ok: true, key: updated });
});

app.delete('/api/admin/keys/:id', requireAdmin, async (req, res) => {
  const removed = await store.deleteKey(String(req.params.id ?? ''));
  if (!removed) return res.status(404).json({ ok: false, error: 'Key not found.' });
  return res.json({ ok: true });
});

app.get('/api/admin/orders', requireAdmin, (_req, res) => {
  const orders = store.listOrders().map(({ accessTokenHash: _drop, ...safe }) => safe);
  res.json({ ok: true, orders });
});

// Unknown API routes return JSON 404 (never fall through to HTML)
app.use('/api', (_req, res) => {
  res.status(404).json({ ok: false, error: 'API route not found.' });
});

// ---------------------------------------------------------------------------
// Frontend Hosting (Vite middleware in dev, dist/ static files in prod)
// ---------------------------------------------------------------------------
async function start() {
  if (!IS_PROD) {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: {
        middlewareMode: true,
        hmr: process.env.DISABLE_HMR !== 'true',
        watch: process.env.DISABLE_HMR === 'true' ? null : {},
      },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(process.cwd(), 'dist');
    app.use(express.static(distDir));
    app.use((_req, res) => {
      res.sendFile(path.join(distDir, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`[zyrohub] server running on http://localhost:${PORT} (mode=${IS_PROD ? 'prod' : 'dev'})`);
  });
}

start().catch((err) => {
  console.error('[zyrohub] fatal startup error:', err);
  process.exit(1);
});
