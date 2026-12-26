export type Currency = 'USD' | 'RUB';
export type PaymentProviderId = 'cryptobot' | 'cryptomus' | 'aaio' | 'platega';
export type KeyTier = 'Free' | 'Premium' | 'Owner';
export type PlanDuration = '1d' | '7d' | '30d' | '90d' | 'lifetime';

export interface Product {
  id: string;
  tierLabel: string;
  name: string;
  durationTitle: string;
  billingNote: string;
  priceUsd: number;
  priceRub: number;
  badge?: string;
  featured?: boolean;
  ctaLabel: string;
  features: string[];
  pandaDurationDays: number | 'lifetime';
}

export interface CartItem {
  productId: string;
  quantity: number;
}

export interface GatewayMeta {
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

export interface PromoCode {
  code: string;
  discountPercent: number;
  description: string;
}

export interface SavedOrderRef {
  id: string;
  accessToken: string;
  createdAt: string;
  currency: Currency;
  total: number;
  providerLabel: string;
  paymentUrl: string | null;
  status: 'awaiting_payment' | 'paid' | 'expired' | 'failed';
  items: { productId: string; name: string; quantity: number; unitPrice: number }[];
  issuedKeys: string[];
}

export interface PublicConfig {
  origin: string;
  execUrl: string;
  gateways: GatewayMeta[];
  adminNeedsSetup: boolean;
}

export interface KeyStatusResult {
  keyPreview: string;
  tier: KeyTier;
  status: 'active' | 'expired' | 'banned';
  expiresAt: string | null;
  expiresLabel: string;
  hwidBound: boolean;
  activations: number;
}

export interface AdminKeyRecord {
  id: string;
  key: string;
  tier: KeyTier;
  durationLabel: string;
  createdAt: string;
  expiresAt: string | null;
  hwid: string | null;
  hwidBoundAt: string | null;
  banned: boolean;
  banReason: string | null;
  orderId: string | null;
  note: string | null;
  lastUsedAt: string | null;
  activations: number;
}

export interface AdminOrderRecord {
  id: string;
  createdAt: string;
  paidAt: string | null;
  currency: Currency;
  contact: string;
  providerId: PaymentProviderId;
  providerLabel: string;
  total: number;
  status: 'awaiting_payment' | 'paid' | 'expired' | 'failed';
  items: { productId: string; name: string; quantity: number; unitPrice: number }[];
  issuedKeys: string[];
}

export interface AdminOverviewStats {
  totalKeys: number;
  activeKeys: number;
  bannedKeys: number;
  boundKeys: number;
  totalOrders: number;
  paidOrders: number;
  revenueUsd: number;
  revenueRub: number;
}

export const DISCORD_INVITE_URL = 'https://discord.gg/KGQ8evkEeX';

export function buildLoadstring(execUrl: string): string {
  return `loadstring(game:HttpGet("${execUrl}"))()`;
}

export function getDefaultExecUrl(): string {
  if (typeof window !== 'undefined' && window.location?.origin) {
    return `${window.location.origin}/Exec`;
  }
  return 'https://your-domain.com/Exec';
}

export const PRODUCTS: Product[] = [
  {
    id: 'premium-7d',
    tierLabel: 'Лицензия Premium',
    name: 'Premium · 7 дней',
    durationTitle: '7 дней',
    billingNote: 'на 7 дней',
    priceUsd: 4.99,
    priceRub: 459,
    ctaLabel: 'Купить на 7 дней',
    features: [
      'Без чекпоинтов и дневных ключей',
      'Все Premium-функции разблокированы',
      'Приоритетная поддержка и сброс HWID',
      'Все обновления на время действия ключа',
    ],
    pandaDurationDays: 7,
  },
  {
    id: 'premium-30d',
    tierLabel: 'Лицензия Premium',
    name: 'Premium · 30 дней',
    durationTitle: '30 дней',
    billingNote: 'на 30 дней',
    priceUsd: 9.99,
    priceRub: 919,
    badge: 'ПОПУЛЯРНЫЙ',
    featured: true,
    ctaLabel: 'Купить на 30 дней',
    features: [
      'Без чекпоинтов и дневных ключей',
      'Все Premium-функции разблокированы',
      'Приоритетная поддержка и сброс HWID',
      'Все обновления на время действия ключа',
    ],
    pandaDurationDays: 30,
  },
  {
    id: 'premium-lifetime',
    tierLabel: 'Лицензия Premium',
    name: 'Premium · Lifetime',
    durationTitle: 'Lifetime',
    billingNote: 'один платёж',
    priceUsd: 19.99,
    priceRub: 1839,
    badge: 'ВЫГОДНО',
    featured: true,
    ctaLabel: 'Купить Lifetime',
    features: [
      'Доступ навсегда без продлений',
      'Все Premium-функции разблокированы',
      'Приоритетная поддержка и сброс HWID',
      'Все будущие обновления включены',
    ],
    pandaDurationDays: 'lifetime',
  },
];

export const DEFAULT_GATEWAYS: GatewayMeta[] = [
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
    configured: false,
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
    configured: false,
  },
  {
    id: 'cryptobot',
    label: 'Telegram @CryptoBot (USDT / TON / BTC)',
    shortLabel: 'CryptoBot',
    provider: 'Telegram Wallet & CryptoBot',
    currencies: ['USD', 'RUB'],
    feeLabel: '0%',
    payoutNote: 'Оплата прямо внутри Telegram',
    note: 'Быстрая оплата в Telegram без ввода данных карт.',
    envVars: ['CRYPTOBOT_API_TOKEN'],
    configured: false,
  },
  {
    id: 'cryptomus',
    label: 'Криптовалюта (USDT TRC-20 / TON / LTC)',
    shortLabel: 'Крипта',
    provider: 'Web3 & криптокошельки',
    currencies: ['USD', 'RUB'],
    feeLabel: '0%',
    payoutNote: 'USDT TRC-20 / TON / BEP-20, LTC, BTC',
    note: 'Быстрый международный перевод с любого криптокошелька или биржи.',
    envVars: ['CRYPTOMUS_MERCHANT_ID', 'CRYPTOMUS_API_KEY'],
    configured: false,
  },
];

export const PROMO_CODES: Record<string, PromoCode> = {
  ZYRO10: {
    code: 'ZYRO10',
    discountPercent: 10,
    description: 'Скидка 10% на любой ключ',
  },
  START15: {
    code: 'START15',
    discountPercent: 15,
    description: 'Скидка 15% на первый заказ',
  },
};

export function getProductPrice(product: Product, currency: Currency): number {
  return currency === 'USD' ? product.priceUsd : product.priceRub;
}

export function formatPrice(amount: number, currency: Currency): string {
  const safe = Number.isFinite(amount) ? Math.max(0, amount) : 0;
  if (currency === 'RUB') {
    const rounded = Math.round(safe);
    return `${rounded.toLocaleString('ru-RU')} ₽`;
  }
  return `$${safe.toFixed(2)}`;
}

export function validatePromoCode(raw: string): { valid: boolean; promo: PromoCode | null; error?: string } {
  const normalized = raw.trim().toUpperCase();
  if (!normalized) {
    return { valid: false, promo: null, error: 'Введите промокод' };
  }
  const match = PROMO_CODES[normalized];
  if (!match) {
    return { valid: false, promo: null, error: 'Код не найден (попробуйте ZYRO10 или START15)' };
  }
  return { valid: true, promo: match };
}

export function calculateCartTotals(
  items: CartItem[],
  currency: Currency,
  promo: PromoCode | null,
  products: Product[] = PRODUCTS
): { subtotal: number; discount: number; total: number; itemCount: number } {
  let subtotal = 0;
  let itemCount = 0;

  for (const item of items) {
    if (item.quantity <= 0) continue;
    const product = products.find((p) => p.id === item.productId);
    if (!product) continue;
    subtotal += getProductPrice(product, currency) * item.quantity;
    itemCount += item.quantity;
  }

  const pct = promo ? promo.discountPercent : 0;
  const rawDiscount = (subtotal * pct) / 100;
  const discount = currency === 'RUB' ? Math.round(rawDiscount) : Number(rawDiscount.toFixed(2));
  const rawTotal = Math.max(0, subtotal - discount);
  const total = currency === 'RUB' ? Math.round(rawTotal) : Number(rawTotal.toFixed(2));

  return {
    subtotal: currency === 'RUB' ? Math.round(subtotal) : Number(subtotal.toFixed(2)),
    discount,
    total,
    itemCount,
  };
}

export function getGatewaysForCurrency(currency: Currency, gateways: GatewayMeta[] = DEFAULT_GATEWAYS): GatewayMeta[] {
  return gateways.filter((g) => g.currencies.includes(currency));
}

export function validateContact(raw: string): { valid: boolean; error?: string } {
  const value = raw.trim();
  if (!value) {
    return { valid: false, error: 'Укажите email, @telegram или Discord для доставки ключа' };
  }
  const isEmail = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
  const isTelegram = /^@[a-zA-Z0-9_]{4,32}$/.test(value);
  const isDiscord = /^[a-zA-Z0-9_.]{3,32}$/.test(value);
  if (!isEmail && !isTelegram && !isDiscord) {
    return { valid: false, error: 'Введите корректный email, @telegram или ник Discord' };
  }
  return { valid: true };
}

export const ORDERS_STORAGE_KEY = 'zyrohub_server_orders_v1';
export const CART_STORAGE_KEY = 'zyrohub_cart_v2';
export const CURRENCY_STORAGE_KEY = 'zyrohub_currency_v2';
