import crypto from 'node:crypto';
import { Currency, PaymentProviderId, timingSafeEqualStr } from './core';

export interface PaymentGatewayMeta {
  id: PaymentProviderId;
  label: string;
  shortLabel: string;
  provider: string;
  currencies: Currency[];
  feeLabel: string;
  payoutNote: string;
  note: string;
  envVars: string[];
  configured: boolean;
}

export interface CreateInvoiceInput {
  orderId: string;
  amount: number;
  currency: Currency;
  description: string;
  contact: string;
  returnUrl: string;
  webhookUrl: string;
}

export interface CreateInvoiceResult {
  ok: true;
  externalInvoiceId: string;
  paymentUrl: string;
}

export interface CreateInvoiceError {
  ok: false;
  statusCode: number;
  error: string;
}

export interface WebhookVerifyResult {
  verified: boolean;
  paid: boolean;
  orderId: string | null;
  externalInvoiceId: string | null;
  error?: string;
}

type EnvSource = Record<string, string | undefined>;

export function isProviderConfigured(providerId: PaymentProviderId, env: EnvSource = process.env): boolean {
  switch (providerId) {
    case 'cryptobot':
      return Boolean(env.CRYPTOBOT_API_TOKEN?.trim());
    case 'cryptomus':
      return Boolean(env.CRYPTOMUS_MERCHANT_ID?.trim() && env.CRYPTOMUS_API_KEY?.trim());
    case 'aaio':
      return Boolean(
        env.AAIO_MERCHANT_ID?.trim() && env.AAIO_SECRET_1?.trim() && env.AAIO_SECRET_2?.trim()
      );
    case 'platega':
      return Boolean(env.PLATEGA_MERCHANT_ID?.trim() && env.PLATEGA_SECRET?.trim());
    default:
      return false;
  }
}

export function getPaymentGatewaysStatus(env: EnvSource = process.env): PaymentGatewayMeta[] {
  return [
    {
      id: 'aaio',
      label: 'СБП (Система быстрых платежей)',
      shortLabel: 'СБП QR',
      provider: 'Банки РФ (Сбер, Т-Банк, ВТБ, Альфа)',
      currencies: ['RUB'],
      feeLabel: '0%',
      payoutNote: 'Моментальная оплата по QR-коду',
      note: 'Быстрая оплата по СБП из приложения любого российского банка.',
      envVars: ['AAIO_MERCHANT_ID', 'AAIO_SECRET_1', 'AAIO_SECRET_2'],
      configured: isProviderConfigured('aaio', env),
    },
    {
      id: 'platega',
      label: 'Банковские карты РФ (МИР, Visa, MC)',
      shortLabel: 'Карты РФ',
      provider: 'Карты российских банков',
      currencies: ['RUB'],
      feeLabel: '0%',
      payoutNote: 'Безопасная оплата картой онлайн',
      note: 'Поддерживаются карты МИР, Visa и Mastercard любых банков РФ.',
      envVars: ['PLATEGA_MERCHANT_ID', 'PLATEGA_SECRET'],
      configured: isProviderConfigured('platega', env),
    },
    {
      id: 'cryptobot',
      label: 'Telegram @CryptoBot (USDT / TON / BTC)',
      shortLabel: 'CryptoBot',
      provider: 'Telegram @CryptoBot',
      currencies: ['USD', 'RUB'],
      feeLabel: '0%',
      payoutNote: 'Оплата в 1 клик через Telegram',
      note: 'Оплата в 1 клик внутри Telegram без передачи данных карт.',
      envVars: ['CRYPTOBOT_API_TOKEN'],
      configured: isProviderConfigured('cryptobot', env),
    },
    {
      id: 'cryptomus',
      label: 'Криптовалюта (USDT TRC-20 / TON / LTC)',
      shortLabel: 'Крипта',
      provider: 'Web3 & криптокошельки',
      currencies: ['USD', 'RUB'],
      feeLabel: '0%',
      payoutNote: 'Web3 оплата с низкими комиссиями',
      note: 'Оплата криптовалютой со всего мира (USDT TRC-20 / TON / BEP-20, LTC, BTC).',
      envVars: ['CRYPTOMUS_MERCHANT_ID', 'CRYPTOMUS_API_KEY'],
      configured: isProviderConfigured('cryptomus', env),
    },
  ];
}

// ---------------------------------------------------------------------------
// 1. CryptoBot (@CryptoBot Crypto Pay API)
//    Signature: HMAC-SHA256(key = SHA256(apiToken), message = rawBody)
// ---------------------------------------------------------------------------
export function computeCryptoBotSignature(rawBody: string, apiToken: string): string {
  const secretKey = crypto.createHash('sha256').update(apiToken, 'utf8').digest();
  return crypto.createHmac('sha256', secretKey).update(rawBody, 'utf8').digest('hex');
}

export function verifyCryptoBotWebhook(
  rawBody: string,
  signatureHeader: string | undefined,
  apiToken: string | undefined
): WebhookVerifyResult {
  if (!apiToken?.trim()) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'CRYPTOBOT_API_TOKEN is not configured.' };
  }
  if (!signatureHeader?.trim()) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Missing crypto-pay-api-signature header.' };
  }
  const expected = computeCryptoBotSignature(rawBody, apiToken.trim());
  if (!timingSafeEqualStr(expected.toLowerCase(), signatureHeader.trim().toLowerCase())) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Invalid CryptoBot signature.' };
  }
  try {
    const parsed = JSON.parse(rawBody) as {
      update_type?: string;
      payload?: { invoice_id?: number | string; status?: string; payload?: string };
    };
    const paid = parsed.update_type === 'invoice_paid' || parsed.payload?.status === 'paid';
    return {
      verified: true,
      paid,
      orderId: parsed.payload?.payload ? String(parsed.payload.payload) : null,
      externalInvoiceId: parsed.payload?.invoice_id != null ? String(parsed.payload.invoice_id) : null,
    };
  } catch {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Malformed CryptoBot JSON.' };
  }
}

// ---------------------------------------------------------------------------
// 2. Cryptomus
//    Signature: MD5(base64(jsonWithoutSign) + apiKey)
// ---------------------------------------------------------------------------
export function computeCryptomusSignature(payloadObj: Record<string, unknown>, apiKey: string): string {
  const encoded = Buffer.from(JSON.stringify(payloadObj), 'utf8').toString('base64');
  return crypto.createHash('md5').update(encoded + apiKey, 'utf8').digest('hex');
}

export function verifyCryptomusWebhook(
  body: Record<string, unknown>,
  apiKey: string | undefined
): WebhookVerifyResult {
  if (!apiKey?.trim()) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'CRYPTOMUS_API_KEY is not configured.' };
  }
  const receivedSign = typeof body.sign === 'string' ? body.sign.trim().toLowerCase() : '';
  if (!receivedSign) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Missing Cryptomus sign field.' };
  }
  const unsigned: Record<string, unknown> = { ...body };
  delete unsigned.sign;
  // Cryptomus sends PHP-escaped slashes occasionally; also match straight JSON.stringify
  const expectedStandard = computeCryptomusSignature(unsigned, apiKey.trim()).toLowerCase();
  const escapedJson = JSON.stringify(unsigned).replace(/\//g, '\\/');
  const expectedEscaped = crypto
    .createHash('md5')
    .update(Buffer.from(escapedJson, 'utf8').toString('base64') + apiKey.trim(), 'utf8')
    .digest('hex')
    .toLowerCase();

  if (!timingSafeEqualStr(expectedStandard, receivedSign) && !timingSafeEqualStr(expectedEscaped, receivedSign)) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Invalid Cryptomus signature.' };
  }

  const status = String(body.status ?? '').toLowerCase();
  const paid = status === 'paid' || status === 'paid_over';
  return {
    verified: true,
    paid,
    orderId: body.order_id ? String(body.order_id) : null,
    externalInvoiceId: body.uuid ? String(body.uuid) : null,
  };
}

// ---------------------------------------------------------------------------
// 3. AAIO (СБП / карты РФ / крипта → USDT)
//    Checkout sign: SHA256(merchant_id:amount:currency:secret_1:order_id)
//    Webhook sign:  SHA256(merchant_id:amount:currency:secret_2:order_id)
// ---------------------------------------------------------------------------
export function computeAaioSignature(
  merchantId: string,
  amount: string,
  currency: string,
  secret: string,
  orderId: string
): string {
  return crypto
    .createHash('sha256')
    .update([merchantId, amount, currency, secret, orderId].join(':'), 'utf8')
    .digest('hex');
}

export function buildAaioCheckoutUrl(
  input: CreateInvoiceInput,
  merchantId: string,
  secret1: string
): string {
  const amountStr = input.currency === 'RUB' ? String(Math.round(input.amount)) : input.amount.toFixed(2);
  const sign = computeAaioSignature(merchantId, amountStr, input.currency, secret1, input.orderId);
  const params = new URLSearchParams({
    merchant_id: merchantId,
    amount: amountStr,
    currency: input.currency,
    order_id: input.orderId,
    sign,
    desc: input.description.slice(0, 120),
    lang: input.currency === 'RUB' ? 'ru' : 'en',
  });
  return `https://aaio.so/merchant/pay?${params.toString()}`;
}

export function verifyAaioWebhook(
  body: Record<string, unknown>,
  merchantId: string | undefined,
  secret2: string | undefined
): WebhookVerifyResult {
  if (!merchantId?.trim() || !secret2?.trim()) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'AAIO credentials are not configured.' };
  }
  const receivedMerchant = String(body.merchant_id ?? '').trim();
  const amount = String(body.amount ?? '').trim();
  const currency = String(body.currency ?? '').trim().toUpperCase();
  const orderId = String(body.order_id ?? '').trim();
  const receivedSign = String(body.sign ?? '').trim().toLowerCase();

  if (!receivedMerchant || !amount || !currency || !orderId || !receivedSign) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Missing required AAIO callback fields.' };
  }
  if (!timingSafeEqualStr(receivedMerchant, merchantId.trim())) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'AAIO merchant_id mismatch.' };
  }
  const expected = computeAaioSignature(merchantId.trim(), amount, currency, secret2.trim(), orderId).toLowerCase();
  if (!timingSafeEqualStr(expected, receivedSign)) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Invalid AAIO signature.' };
  }
  const status = String(body.status ?? 'success').toLowerCase();
  const paid = status === 'success' || status === 'paid' || status === 'completed';
  return {
    verified: true,
    paid,
    orderId,
    externalInvoiceId: body.invoice_id ? String(body.invoice_id) : orderId,
  };
}

// ---------------------------------------------------------------------------
// 4. Platega (СБП / карты РФ → USDT)
//    Auth headers: X-MerchantId + X-Secret
// ---------------------------------------------------------------------------
export function verifyPlategaWebhook(
  body: Record<string, unknown>,
  merchantHeader: string | undefined,
  secretHeader: string | undefined,
  merchantId: string | undefined,
  secret: string | undefined
): WebhookVerifyResult {
  if (!merchantId?.trim() || !secret?.trim()) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'PLATEGA credentials are not configured.' };
  }
  if (!merchantHeader?.trim() || !secretHeader?.trim()) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Missing Platega auth headers.' };
  }
  if (
    !timingSafeEqualStr(merchantHeader.trim(), merchantId.trim()) ||
    !timingSafeEqualStr(secretHeader.trim(), secret.trim())
  ) {
    return { verified: false, paid: false, orderId: null, externalInvoiceId: null, error: 'Invalid Platega webhook credentials.' };
  }
  const status = String(body.status ?? '').toUpperCase();
  const paid = status === 'CONFIRMED' || status === 'PAID' || status === 'SUCCESS';
  const orderId = body.payload ? String(body.payload) : body.orderId ? String(body.orderId) : null;
  const externalInvoiceId = body.id ? String(body.id) : null;
  return { verified: true, paid, orderId, externalInvoiceId };
}

// ---------------------------------------------------------------------------
// Live Invoice Creation Dispatcher
// ---------------------------------------------------------------------------
export async function createProviderInvoice(
  providerId: PaymentProviderId,
  input: CreateInvoiceInput,
  env: EnvSource = process.env
): Promise<CreateInvoiceResult | CreateInvoiceError> {
  if (!isProviderConfigured(providerId, env)) {
    const meta = getPaymentGatewaysStatus(env).find((g) => g.id === providerId);
    const needed = meta?.envVars.join(', ') ?? 'API keys';
    return {
      ok: false,
      statusCode: 503,
      error: `Способ оплаты «${meta?.shortLabel ?? providerId}» временно на техническом обслуживании. Пожалуйста, выберите другой способ оплаты или обратитесь в поддержку.`,
    };
  }

  try {
    if (providerId === 'cryptobot') {
      const token = env.CRYPTOBOT_API_TOKEN!.trim();
      const base = (env.CRYPTOBOT_API_URL?.trim() || 'https://pay.crypt.bot/api').replace(/\/+$/, '');
      const res = await fetch(`${base}/createInvoice`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Crypto-Pay-API-Token': token,
        },
        body: JSON.stringify({
          currency_type: 'fiat',
          fiat: input.currency,
          amount: input.currency === 'RUB' ? String(Math.round(input.amount)) : input.amount.toFixed(2),
          description: input.description.slice(0, 120),
          payload: input.orderId,
          paid_btn_name: 'callback',
          paid_btn_url: input.returnUrl,
          allow_anonymous: true,
        }),
      });
      const json = (await res.json()) as {
        ok?: boolean;
        result?: { invoice_id?: number | string; bot_invoice_url?: string; pay_url?: string; mini_app_invoice_url?: string };
        error?: { name?: string };
      };
      const payUrl = json.result?.pay_url || json.result?.bot_invoice_url || json.result?.mini_app_invoice_url;
      if (!res.ok || !json.ok || !payUrl) {
        return { ok: false, statusCode: 502, error: `CryptoBot error: ${json.error?.name ?? res.status}` };
      }
      return {
        ok: true,
        externalInvoiceId: String(json.result?.invoice_id ?? input.orderId),
        paymentUrl: payUrl,
      };
    }

    if (providerId === 'cryptomus') {
      const merchantId = env.CRYPTOMUS_MERCHANT_ID!.trim();
      const apiKey = env.CRYPTOMUS_API_KEY!.trim();
      const payload = {
        amount: input.currency === 'RUB' ? String(Math.round(input.amount)) : input.amount.toFixed(2),
        currency: input.currency,
        order_id: input.orderId,
        url_return: input.returnUrl,
        url_success: input.returnUrl,
        url_callback: input.webhookUrl,
        lifetime: 3600,
      };
      const sign = computeCryptomusSignature(payload, apiKey);
      const res = await fetch('https://api.cryptomus.com/v1/payment', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          merchant: merchantId,
          sign,
        },
        body: JSON.stringify(payload),
      });
      const json = (await res.json()) as {
        result?: { uuid?: string; url?: string };
        message?: string;
      };
      if (!res.ok || !json.result?.url) {
        return { ok: false, statusCode: 502, error: `Cryptomus error: ${json.message ?? res.status}` };
      }
      return {
        ok: true,
        externalInvoiceId: String(json.result.uuid ?? input.orderId),
        paymentUrl: json.result.url,
      };
    }

    if (providerId === 'aaio') {
      const merchantId = env.AAIO_MERCHANT_ID!.trim();
      const secret1 = env.AAIO_SECRET_1!.trim();
      const paymentUrl = buildAaioCheckoutUrl(input, merchantId, secret1);
      return {
        ok: true,
        externalInvoiceId: input.orderId,
        paymentUrl,
      };
    }

    if (providerId === 'platega') {
      const merchantId = env.PLATEGA_MERCHANT_ID!.trim();
      const secret = env.PLATEGA_SECRET!.trim();
      const res = await fetch('https://app.platega.io/transaction/process', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-MerchantId': merchantId,
          'X-Secret': secret,
        },
        body: JSON.stringify({
          paymentMethod: 2, // SBP QR
          paymentDetails: {
            amount: Math.round(input.amount),
            currency: input.currency,
          },
          description: input.description.slice(0, 120),
          return: input.returnUrl,
          failedUrl: input.returnUrl,
          payload: input.orderId,
        }),
      });
      const json = (await res.json()) as {
        transactionId?: string;
        redirect?: string;
        paymentUrl?: string;
        message?: string;
      };
      const redirectUrl = json.redirect || json.paymentUrl;
      if (!res.ok || !redirectUrl) {
        return { ok: false, statusCode: 502, error: `Platega error: ${json.message ?? res.status}` };
      }
      return {
        ok: true,
        externalInvoiceId: String(json.transactionId ?? input.orderId),
        paymentUrl: redirectUrl,
      };
    }

    return { ok: false, statusCode: 400, error: 'Unsupported payment provider.' };
  } catch (err) {
    const msg = err instanceof Error ? err.message : 'Network error';
    return { ok: false, statusCode: 502, error: `Failed to contact payment gateway: ${msg}` };
  }
}
