import type { AdminKeyRecord, GatewayMeta, PaymentProviderId, Product } from './store';

export type Lang = 'en' | 'ru';

export function getLocale(lang: Lang): string {
  return lang === 'ru' ? 'ru-RU' : 'en-US';
}

export function getLocalizedProduct(product: Product, lang: Lang): Product {
  if (lang === 'en') return product;

  switch (product.id) {
    case 'premium-7d':
      return {
        ...product,
        tierLabel: 'Лицензия Premium',
        name: 'Premium · 7 дней',
        durationTitle: '7 дней',
        billingNote: 'на 7 дней',
        ctaLabel: 'Купить на 7 дней',
        features: [
          'Без чекпоинтов и ежедневных ключей',
          'Все функции Premium открыты',
          'Приоритетная поддержка и сброс HWID',
          'Все обновления на срок лицензии',
        ],
      };
    case 'premium-30d':
      return {
        ...product,
        tierLabel: 'Лицензия Premium',
        name: 'Premium · 30 дней',
        durationTitle: '30 дней',
        billingNote: 'на 30 дней',
        badge: 'ПОПУЛЯРНЫЙ',
        ctaLabel: 'Купить на 30 дней',
        features: [
          'Без чекпоинтов и ежедневных ключей',
          'Все функции Premium открыты',
          'Приоритетная поддержка и сброс HWID',
          'Все обновления на срок лицензии',
        ],
      };
    case 'premium-lifetime':
      return {
        ...product,
        tierLabel: 'Лицензия Premium',
        name: 'Premium · Навсегда',
        durationTitle: 'Навсегда',
        billingNote: 'единоразовый платёж',
        badge: 'ВЫГОДНО',
        ctaLabel: 'Купить навсегда',
        features: [
          'Вечный доступ без продлений',
          'Все функции Premium открыты',
          'Приоритетная поддержка и сброс HWID',
          'Все будущие обновления включены',
        ],
      };
    default:
      return product;
  }
}

export function getLocalizedGateway(
  gateway: Pick<GatewayMeta, 'id' | 'label' | 'shortLabel' | 'provider' | 'payoutNote' | 'note'>,
  lang: Lang
): { label: string; shortLabel: string; provider: string; payoutNote: string; note: string } {
  const map: Record<PaymentProviderId, Record<Lang, { label: string; shortLabel: string; provider: string; payoutNote: string; note: string }>> = {
    aaio: {
      en: {
        label: 'SBP (Fast Payment System QR)',
        shortLabel: 'SBP QR',
        provider: 'Russian Banks (Sber, T-Bank, VTB, Alfa)',
        payoutNote: 'Instant QR code payment',
        note: 'Fast SBP transfer from any Russian banking app.',
      },
      ru: {
        label: 'СБП (Система быстрых платежей)',
        shortLabel: 'СБП QR',
        provider: 'Банки РФ (Сбер, Т-Банк, ВТБ, Альфа)',
        payoutNote: 'Моментальная оплата по QR-коду',
        note: 'Быстрая оплата по СБП из приложения любого российского банка.',
      },
    },
    platega: {
      en: {
        label: 'RF Bank Cards (MIR, Visa, MC)',
        shortLabel: 'RF Cards',
        provider: 'Russian Bank Cards',
        payoutNote: 'Secure online card checkout',
        note: 'Supports MIR, Visa, and Mastercard issued by Russian banks.',
      },
      ru: {
        label: 'Банковские карты РФ (МИР, Visa, MC)',
        shortLabel: 'Карты РФ',
        provider: 'Карты российских банков',
        payoutNote: 'Безопасная оплата картой онлайн',
        note: 'Поддерживаются карты МИР, Visa и Mastercard любых банков РФ.',
      },
    },
    cryptobot: {
      en: {
        label: 'Telegram @CryptoBot (USDT / TON / BTC)',
        shortLabel: 'CryptoBot',
        provider: 'Telegram Wallet & CryptoBot',
        payoutNote: '1-click payment inside Telegram',
        note: 'Fast payment inside Telegram without entering card details.',
      },
      ru: {
        label: 'Telegram @CryptoBot (USDT / TON / BTC)',
        shortLabel: 'CryptoBot',
        provider: 'Telegram @CryptoBot',
        payoutNote: 'Оплата в 1 клик через Telegram',
        note: 'Оплата в 1 клик внутри Telegram без передачи данных карт.',
      },
    },
    cryptomus: {
      en: {
        label: 'Cryptocurrency (USDT TRC-20 / TON / LTC)',
        shortLabel: 'Crypto',
        provider: 'Web3 & Crypto Wallets',
        payoutNote: 'USDT TRC-20 / TON / BEP-20, LTC, BTC',
        note: 'Global crypto transfer with low network fees.',
      },
      ru: {
        label: 'Криптовалюта (USDT TRC-20 / TON / LTC)',
        shortLabel: 'Крипта',
        provider: 'Web3 & криптокошельки',
        payoutNote: 'USDT TRC-20 / TON / BEP-20, LTC, BTC',
        note: 'Быстрый международный перевод с любого криптокошелька или биржи.',
      },
    },
  };

  return map[gateway.id]?.[lang] ?? {
    label: gateway.label,
    shortLabel: gateway.shortLabel,
    provider: gateway.provider,
    payoutNote: gateway.payoutNote,
    note: gateway.note,
  };
}

export function formatExpiryLocalized(expiresAt: string | null, lang: Lang): string {
  if (!expiresAt) return lang === 'ru' ? 'Навсегда' : 'Lifetime';
  const ms = Date.parse(expiresAt);
  if (!Number.isFinite(ms)) return lang === 'ru' ? 'Активен' : 'Active';
  const diff = ms - Date.now();
  if (diff <= 0) return lang === 'ru' ? 'Истёк' : 'Expired';
  const hours = Math.floor(diff / 3_600_000);
  if (hours < 24) {
    const h = Math.max(1, hours);
    return lang === 'ru' ? `Осталось ${h} ч` : `${h}h left`;
  }
  const days = Math.ceil(diff / 86_400_000);
  return lang === 'ru' ? `Осталось ${days} дн` : `${days}d left`;
}

export function formatDurationLabel(raw: string | undefined, expiresAt: string | null | undefined, lang: Lang): string {
  if (!expiresAt || raw === 'Lifetime' || raw === 'lifetime') {
    return lang === 'ru' ? 'Навсегда' : 'Lifetime';
  }
  if (!raw) return formatExpiryLocalized(expiresAt, lang);
  const low = raw.toLowerCase();
  if (low.includes('1 day')) return lang === 'ru' ? '1 день' : '1 Day';
  if (low.includes('7 day')) return lang === 'ru' ? '7 дней' : '7 Days';
  if (low.includes('30 day')) return lang === 'ru' ? '30 дней' : '30 Days';
  if (low.includes('90 day')) return lang === 'ru' ? '90 дней' : '90 Days';
  return raw;
}

export function getKeyOrigin(rec: Pick<AdminKeyRecord, 'source' | 'orderId' | 'note' | 'tier'>): 'admin' | 'order' | 'free' {
  if (rec.source) return rec.source;
  if (rec.orderId) return 'order';
  const note = (rec.note || '').toLowerCase();
  if (note.includes('lootlabs') || rec.tier === 'Free') return 'free';
  return 'admin';
}

export function formatKeyOrigin(origin: 'admin' | 'order' | 'free', lang: Lang): string {
  if (origin === 'order') return lang === 'ru' ? 'Заказ' : 'Order';
  if (origin === 'free') return lang === 'ru' ? 'Бесплатный' : 'Free';
  return lang === 'ru' ? 'Админ' : 'Admin';
}

export function localizeProductNameByIdOrName(productId: string, fallbackName: string, lang: Lang): string {
  if (lang === 'en') return fallbackName;
  if (productId === 'premium-7d') return 'Premium · 7 дней';
  if (productId === 'premium-30d') return 'Premium · 30 дней';
  if (productId === 'premium-lifetime') return 'Premium · Навсегда';
  return fallbackName;
}

export function localizePromoError(raw: string, lang: Lang): string {
  const normalized = raw.trim().toUpperCase();
  if (!normalized) {
    return lang === 'ru' ? 'Введите промокод' : 'Enter a promo code';
  }
  return lang === 'ru'
    ? 'Код не найден (попробуйте ZYRO10 или START15)'
    : 'Promo code not found (try ZYRO10 or START15)';
}

export function localizeContactError(raw: string, lang: Lang): string {
  if (!raw.trim()) {
    return lang === 'ru'
      ? 'Укажите email, @telegram или Discord для доставки ключа'
      : 'Enter an email, @telegram, or Discord handle for key delivery';
  }
  return lang === 'ru'
    ? 'Введите корректный email, @telegram или ник Discord'
    : 'Enter a valid email, @telegram, or Discord username';
}
