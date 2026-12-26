import crypto from 'node:crypto';
import path from 'node:path';

export type Currency = 'USD' | 'RUB';
export type KeyTier = 'Free' | 'Premium' | 'Owner';
export type PlanDuration = '1d' | '7d' | '30d' | '90d' | 'lifetime';
export type OrderStatus = 'awaiting_payment' | 'paid' | 'expired' | 'failed';
export type PaymentProviderId = 'cryptobot' | 'cryptomus' | 'aaio' | 'platega';

export interface ProductSpec {
  id: string;
  tier: KeyTier;
  duration: PlanDuration;
  durationDays: number | 'lifetime';
  name: string;
  durationTitle: string;
  priceUsd: number;
  priceRub: number;
}

export interface PromoSpec {
  code: string;
  discountPercent: number;
  description: string;
}

export interface LicenseKeyRecord {
  id: string;
  key: string;
  tier: KeyTier;
  durationLabel: string;
  createdAt: string;
  expiresAt: string | null; // null = lifetime
  hwid: string | null;
  hwidBoundAt: string | null;
  banned: boolean;
  banReason: string | null;
  orderId: string | null;
  note: string | null;
  lastUsedAt: string | null;
  activations: number;
}

export interface OrderItemSpec {
  productId: string;
  name: string;
  tier: KeyTier;
  duration: PlanDuration;
  quantity: number;
  unitPrice: number;
}

export interface OrderRecordServer {
  id: string;
  accessTokenHash: string;
  createdAt: string;
  updatedAt: string;
  paidAt: string | null;
  currency: Currency;
  contact: string;
  providerId: PaymentProviderId;
  providerLabel: string;
  externalInvoiceId: string | null;
  paymentUrl: string | null;
  promoCode: string | null;
  subtotal: number;
  discount: number;
  total: number;
  status: OrderStatus;
  items: OrderItemSpec[];
  issuedKeys: string[];
}

export interface AdminCredential {
  salt: string;
  hash: string;
  createdAt: string;
}

export const SERVER_PRODUCTS: ProductSpec[] = [
  {
    id: 'premium-7d',
    tier: 'Premium',
    duration: '7d',
    durationDays: 7,
    name: 'Premium · 7 Days',
    durationTitle: '7 Days',
    priceUsd: 4.99,
    priceRub: 459,
  },
  {
    id: 'premium-30d',
    tier: 'Premium',
    duration: '30d',
    durationDays: 30,
    name: 'Premium · 30 Days',
    durationTitle: '30 Days',
    priceUsd: 9.99,
    priceRub: 919,
  },
  {
    id: 'premium-lifetime',
    tier: 'Premium',
    duration: 'lifetime',
    durationDays: 'lifetime',
    name: 'Premium · Lifetime',
    durationTitle: 'Lifetime',
    priceUsd: 19.99,
    priceRub: 1839,
  },
];

export const SERVER_PROMOS: Record<string, PromoSpec> = {
  ZYRO10: {
    code: 'ZYRO10',
    discountPercent: 10,
    description: '10% off any license',
  },
  START15: {
    code: 'START15',
    discountPercent: 15,
    description: '15% off first order',
  },
};

const KEY_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

function randomFromAlphabet(len: number): string {
  const bytes = crypto.randomBytes(len);
  let out = '';
  for (let i = 0; i < len; i += 1) {
    out += KEY_ALPHABET[bytes[i] % KEY_ALPHABET.length];
  }
  return out;
}

export function generateLicenseKey(prefix = 'ZYRO'): string {
  const cleanPrefix = prefix.replace(/[^A-Z0-9]/gi, '').toUpperCase().slice(0, 6) || 'ZYRO';
  return `${cleanPrefix}-${randomFromAlphabet(4)}-${randomFromAlphabet(4)}-${randomFromAlphabet(4)}`;
}

export function generateOrderId(): string {
  return `ZYR-${randomFromAlphabet(6)}`;
}

export function generateOrderAccessToken(): string {
  return crypto.randomBytes(24).toString('base64url');
}

export function sha256Hex(input: string): string {
  return crypto.createHash('sha256').update(input, 'utf8').digest('hex');
}

export function timingSafeEqualStr(a: string, b: string): boolean {
  const bufA = Buffer.from(a, 'utf8');
  const bufB = Buffer.from(b, 'utf8');
  if (bufA.length !== bufB.length) {
    // Still run a dummy compare against itself to reduce timing leak variance.
    crypto.timingSafeEqual(bufA, bufA);
    return false;
  }
  return crypto.timingSafeEqual(bufA, bufB);
}

export function hashPassword(password: string, existingSalt?: string): { salt: string; hash: string } {
  const salt = existingSalt ?? crypto.randomBytes(16).toString('hex');
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return { salt, hash };
}

export function verifyPassword(password: string, credential: AdminCredential): boolean {
  if (!password || !credential.salt || !credential.hash) return false;
  const derived = crypto.scryptSync(password, credential.salt, 64).toString('hex');
  return timingSafeEqualStr(derived, credential.hash);
}

export function computeExpiryIso(duration: PlanDuration, fromMs: number = Date.now()): {
  expiresAt: string | null;
  durationLabel: string;
} {
  switch (duration) {
    case '1d':
      return { expiresAt: new Date(fromMs + 86_400_000).toISOString(), durationLabel: '1 Day' };
    case '7d':
      return { expiresAt: new Date(fromMs + 7 * 86_400_000).toISOString(), durationLabel: '7 Days' };
    case '30d':
      return { expiresAt: new Date(fromMs + 30 * 86_400_000).toISOString(), durationLabel: '30 Days' };
    case '90d':
      return { expiresAt: new Date(fromMs + 90 * 86_400_000).toISOString(), durationLabel: '90 Days' };
    case 'lifetime':
    default:
      return { expiresAt: null, durationLabel: 'Lifetime' };
  }
}

export function normalizeKey(raw: unknown): string {
  return String(raw ?? '').trim().toUpperCase().replace(/\s+/g, '');
}

export function normalizeHwid(raw: unknown): string {
  return String(raw ?? '').trim().slice(0, 128);
}

export function isValidContact(raw: unknown): boolean {
  const value = String(raw ?? '').trim();
  if (!value || value.length > 100) return false;
  const isEmail = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
  const isTelegram = /^@[a-zA-Z0-9_]{4,32}$/.test(value);
  const isDiscord = /^[a-zA-Z0-9_.]{3,32}$/.test(value);
  return isEmail || isTelegram || isDiscord;
}

export function calculateOrderTotals(
  rawItems: { productId: string; quantity: number }[],
  currency: Currency,
  rawPromoCode?: string | null
): {
  ok: true;
  items: OrderItemSpec[];
  promoCode: string | null;
  subtotal: number;
  discount: number;
  total: number;
} | {
  ok: false;
  error: string;
} {
  if (!Array.isArray(rawItems) || rawItems.length === 0) {
    return { ok: false, error: 'Cart is empty.' };
  }
  if (rawItems.length > 10) {
    return { ok: false, error: 'Too many line items in a single order.' };
  }

  const items: OrderItemSpec[] = [];
  let subtotal = 0;

  for (const row of rawItems) {
    const product = SERVER_PRODUCTS.find((p) => p.id === row?.productId);
    const qty = Number(row?.quantity);
    if (!product) {
      return { ok: false, error: `Unknown product: ${String(row?.productId ?? '')}` };
    }
    if (!Number.isInteger(qty) || qty < 1 || qty > 10) {
      return { ok: false, error: 'Quantity must be an integer between 1 and 10.' };
    }
    const unitPrice = currency === 'RUB' ? product.priceRub : product.priceUsd;
    subtotal += unitPrice * qty;
    items.push({
      productId: product.id,
      name: product.name,
      tier: product.tier,
      duration: product.duration,
      quantity: qty,
      unitPrice,
    });
  }

  let promoCode: string | null = null;
  let pct = 0;
  if (rawPromoCode && String(rawPromoCode).trim() !== '') {
    const code = String(rawPromoCode).trim().toUpperCase();
    const promo = SERVER_PROMOS[code];
    if (!promo) {
      return { ok: false, error: 'Invalid promo code.' };
    }
    promoCode = promo.code;
    pct = promo.discountPercent;
  }

  const rawDiscount = (subtotal * pct) / 100;
  const discount = currency === 'RUB' ? Math.round(rawDiscount) : Number(rawDiscount.toFixed(2));
  const rawTotal = Math.max(0, subtotal - discount);
  const total = currency === 'RUB' ? Math.round(rawTotal) : Number(rawTotal.toFixed(2));

  return {
    ok: true,
    items,
    promoCode,
    subtotal: currency === 'RUB' ? Math.round(subtotal) : Number(subtotal.toFixed(2)),
    discount,
    total,
  };
}

export interface KeyVerifyResult {
  allowed: boolean;
  code: 'OK' | 'KEY_NOT_FOUND' | 'KEY_BANNED' | 'KEY_EXPIRED' | 'HWID_MISMATCH' | 'HWID_REQUIRED';
  message: string;
  bindHwid?: string;
}

export function evaluateKeyAccess(
  record: LicenseKeyRecord | undefined,
  hwidRaw: string,
  nowMs: number = Date.now()
): KeyVerifyResult {
  if (!record) {
    return { allowed: false, code: 'KEY_NOT_FOUND', message: 'License key not found.' };
  }
  if (record.banned) {
    return {
      allowed: false,
      code: 'KEY_BANNED',
      message: record.banReason ? `Key banned: ${record.banReason}` : 'License key has been banned.',
    };
  }
  if (record.expiresAt) {
    const expMs = Date.parse(record.expiresAt);
    if (!Number.isFinite(expMs) || expMs <= nowMs) {
      return { allowed: false, code: 'KEY_EXPIRED', message: 'License key has expired.' };
    }
  }
  const hwid = normalizeHwid(hwidRaw);
  if (hwid.length < 4) {
    return { allowed: false, code: 'HWID_REQUIRED', message: 'A valid hardware identifier is required.' };
  }
  if (!record.hwid) {
    return { allowed: true, code: 'OK', message: 'Key activated and bound to device.', bindHwid: hwid };
  }
  if (!timingSafeEqualStr(record.hwid, hwid)) {
    return {
      allowed: false,
      code: 'HWID_MISMATCH',
      message: 'This key is bound to another device. Request an HWID reset in support.',
    };
  }
  return { allowed: true, code: 'OK', message: 'Key verified.' };
}

export interface SessionTokenPayload {
  typ: 'script' | 'admin';
  sub: string; // key ID for script, "admin" for admin
  hwid?: string;
  tier?: KeyTier;
  iat: number;
  exp: number;
  jti: string;
}

export function signSessionToken(
  payload: Omit<SessionTokenPayload, 'iat' | 'exp' | 'jti'>,
  secret: string,
  ttlSeconds: number,
  nowSec: number = Math.floor(Date.now() / 1000)
): string {
  const full: SessionTokenPayload = {
    ...payload,
    iat: nowSec,
    exp: nowSec + ttlSeconds,
    jti: crypto.randomBytes(12).toString('base64url'),
  };
  const body = Buffer.from(JSON.stringify(full), 'utf8').toString('base64url');
  const sig = crypto.createHmac('sha256', secret).update(body, 'utf8').digest('base64url');
  return `${body}.${sig}`;
}

export function verifySessionToken(
  token: string,
  secret: string,
  expectedType: 'script' | 'admin',
  nowSec: number = Math.floor(Date.now() / 1000)
): { valid: true; payload: SessionTokenPayload } | { valid: false; error: string } {
  if (!token || typeof token !== 'string') {
    return { valid: false, error: 'Missing token.' };
  }
  const parts = token.split('.');
  if (parts.length !== 2 || !parts[0] || !parts[1]) {
    return { valid: false, error: 'Malformed token.' };
  }
  const [body, sig] = parts;
  const expectedSig = crypto.createHmac('sha256', secret).update(body, 'utf8').digest('base64url');
  if (!timingSafeEqualStr(sig, expectedSig)) {
    return { valid: false, error: 'Invalid token signature.' };
  }
  try {
    const parsed = JSON.parse(Buffer.from(body, 'base64url').toString('utf8')) as SessionTokenPayload;
    if (parsed.typ !== expectedType) {
      return { valid: false, error: 'Wrong token type.' };
    }
    if (!Number.isFinite(parsed.exp) || parsed.exp <= nowSec) {
      return { valid: false, error: 'Token expired.' };
    }
    return { valid: true, payload: parsed };
  } catch {
    return { valid: false, error: 'Invalid token payload.' };
  }
}

export class NonceCache {
  private readonly seen = new Map<string, number>();
  private readonly ttlMs: number;
  private readonly maxSize: number;

  constructor(ttlMs: number = 120_000, maxSize: number = 5_000) {
    this.ttlMs = ttlMs;
    this.maxSize = maxSize;
  }

  consume(nonce: string, nowMs: number = Date.now()): boolean {
    const clean = String(nonce ?? '').trim();
    if (clean.length < 6 || clean.length > 128) return false;
    this.prune(nowMs);
    if (this.seen.has(clean)) return false;
    if (this.seen.size >= this.maxSize) {
      const oldestKey = this.seen.keys().next().value;
      if (oldestKey) this.seen.delete(oldestKey);
    }
    this.seen.set(clean, nowMs + this.ttlMs);
    return true;
  }

  private prune(nowMs: number): void {
    for (const [k, exp] of this.seen) {
      if (exp <= nowMs) this.seen.delete(k);
    }
  }
}

export function resolveProtectedFile(baseDir: string, fileName: string): string | null {
  const safeBase = path.resolve(baseDir);
  const candidate = path.resolve(safeBase, fileName);
  const prefix = safeBase.endsWith(path.sep) ? safeBase : safeBase + path.sep;
  if (!candidate.startsWith(prefix)) return null;
  return candidate;
}

export function maskKeyPreview(key: string): string {
  const clean = normalizeKey(key);
  if (clean.length <= 8) return clean;
  return `${clean.slice(0, 5)}••••-${clean.slice(-4)}`;
}

export function formatExpiryLabel(expiresAt: string | null): string {
  if (!expiresAt) return 'Lifetime';
  const ms = Date.parse(expiresAt);
  if (!Number.isFinite(ms)) return 'Active';
  const diff = ms - Date.now();
  if (diff <= 0) return 'Expired';
  const hours = Math.floor(diff / 3_600_000);
  if (hours < 24) return `${Math.max(1, hours)}h left`;
  const days = Math.ceil(diff / 86_400_000);
  return `${days}d left`;
}
