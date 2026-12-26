import { useEffect, useState } from 'react';
import {
  AlertCircle,
  Check,
  Copy,
  ExternalLink,
  Loader2,
  Minus,
  Plus,
  RefreshCw,
  Trash2,
  X,
} from 'lucide-react';
import {
  CartItem,
  Currency,
  GatewayMeta,
  PRODUCTS,
  PaymentProviderId,
  PromoCode,
  SavedOrderRef,
  calculateCartTotals,
  formatPrice,
  getGatewaysForCurrency,
  getProductPrice,
  validateContact,
  validatePromoCode,
} from '../utils/store';

interface CartDrawerProps {
  open: boolean;
  items: CartItem[];
  currency: Currency;
  gateways: GatewayMeta[];
  onClose: () => void;
  onCurrencyChange: (cur: Currency) => void;
  onUpdateQty: (productId: string, delta: number) => void;
  onRemoveItem: (productId: string) => void;
  onOrderCreated: (order: SavedOrderRef) => void;
  onOrderUpdated: (order: SavedOrderRef) => void;
}

export function CartDrawer({
  open,
  items,
  currency,
  gateways,
  onClose,
  onCurrencyChange,
  onUpdateQty,
  onRemoveItem,
  onOrderCreated,
  onOrderUpdated,
}: CartDrawerProps) {
  const [promoInput, setPromoInput] = useState('');
  const [appliedPromo, setAppliedPromo] = useState<PromoCode | null>(null);
  const [promoError, setPromoError] = useState<string | null>(null);
  const [contact, setContact] = useState('');
  const [contactError, setContactError] = useState<string | null>(null);
  const methods = getGatewaysForCurrency(currency, gateways);
  const [providerId, setProviderId] = useState<PaymentProviderId>(methods[0]?.id ?? 'cryptobot');
  const [submitting, setSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [activeOrder, setActiveOrder] = useState<SavedOrderRef | null>(null);
  const [polling, setPolling] = useState(false);
  const [copiedKey, setCopiedKey] = useState<string | null>(null);

  useEffect(() => {
    if (!methods.some((m) => m.id === providerId) && methods[0]) {
      setProviderId(methods[0].id);
    }
  }, [currency, methods, providerId]);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  const totals = calculateCartTotals(items, currency, appliedPromo);

  const handleApplyPromo = () => {
    const res = validatePromoCode(promoInput);
    if (!res.valid || !res.promo) {
      setAppliedPromo(null);
      setPromoError(res.error ?? 'Промокод не найден');
      return;
    }
    setAppliedPromo(res.promo);
    setPromoError(null);
  };

  const handleSubmitOrder = async (e: React.FormEvent) => {
    e.preventDefault();
    if (items.length === 0 || submitting) return;

    const check = validateContact(contact);
    if (!check.valid) {
      setContactError(check.error ?? 'Проверьте контакт');
      return;
    }

    setContactError(null);
    setSubmitError(null);
    setSubmitting(true);

    try {
      const res = await fetch('/api/orders', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          items,
          currency,
          contact: contact.trim(),
          providerId,
          promoCode: appliedPromo?.code ?? null,
        }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok || !data.order) {
        setSubmitError(data.error || 'Не удалось создать счёт на оплату.');
        return;
      }

      const savedRef: SavedOrderRef = {
        id: data.order.id,
        accessToken: data.order.accessToken,
        createdAt: data.order.createdAt,
        currency: data.order.currency,
        total: data.order.total,
        providerLabel: data.order.providerLabel,
        paymentUrl: data.order.paymentUrl ?? null,
        status: data.order.status,
        items: data.order.items,
        issuedKeys: data.order.issuedKeys ?? [],
      };
      setActiveOrder(savedRef);
      onOrderCreated(savedRef);
    } catch {
      setSubmitError('Ошибка соединения с сервером.');
    } finally {
      setSubmitting(false);
    }
  };

  const handlePollOrder = async () => {
    if (!activeOrder || polling) return;
    setPolling(true);
    try {
      const res = await fetch(
        `/api/orders/${encodeURIComponent(activeOrder.id)}?token=${encodeURIComponent(activeOrder.accessToken)}`
      );
      const data = await res.json();
      if (res.ok && data.ok && data.order) {
        const next: SavedOrderRef = {
          ...activeOrder,
          status: data.order.status,
          paymentUrl: data.order.paymentUrl ?? activeOrder.paymentUrl,
          issuedKeys: data.order.issuedKeys ?? [],
        };
        setActiveOrder(next);
        onOrderUpdated(next);
      }
    } finally {
      setPolling(false);
    }
  };

  const handleCopy = async (text: string) => {
    try {
      await navigator.clipboard.writeText(text);
    } catch {
      // Clipboard may be blocked in restricted iframe contexts
    }
    setCopiedKey(text);
    setTimeout(() => setCopiedKey(null), 1600);
  };

  const handleClose = () => {
    setActiveOrder(null);
    setSubmitError(null);
    onClose();
  };

  return (
    <div
      className="fixed inset-0 z-50 flex justify-end"
      role="dialog"
      aria-modal="true"
      aria-label="Корзина и оформление заказа"
    >
      <div
        className="fixed inset-0 bg-black/75 backdrop-blur-[2px]"
        onClick={handleClose}
        aria-hidden="true"
      />

      <aside className="relative z-10 flex h-full w-full max-w-md flex-col border-l border-violet-400/20 bg-[#100c1a] shadow-2xl">
        <div className="flex items-center justify-between border-b border-white/10 px-6 py-4">
          <div>
            <h2 className="text-lg font-bold text-white">
              {activeOrder ? `Заказ ${activeOrder.id}` : 'Оформление заказа'}
            </h2>
            {!activeOrder && (
              <p className="text-xs text-slate-400 tabular-nums">
                Позиций: {totals.itemCount}
              </p>
            )}
          </div>

          <button
            type="button"
            onClick={handleClose}
            aria-label="Закрыть корзину"
            className="flex h-10 w-10 items-center justify-center rounded-lg text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer transition-colors"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto px-6 py-5">
          {activeOrder ? (
            <div className="space-y-5">
              <div
                className={`rounded-xl border p-4 ${
                  activeOrder.status === 'paid'
                    ? 'border-emerald-400/40 bg-emerald-500/12'
                    : 'border-violet-400/40 bg-violet-500/12'
                }`}
              >
                <p className="text-sm font-bold text-white">
                  {activeOrder.status === 'paid'
                    ? 'Оплата подтверждена — ключи готовы'
                    : 'Счёт создан — ожидает оплаты'}
                </p>
                <p className="mt-1 text-xs leading-relaxed text-slate-300">
                  {activeOrder.status === 'paid'
                    ? 'Скопируйте ваш ключ ниже и вставьте его в лоадер ZyroHub.'
                    : 'Перейдите по ссылке на оплату, затем вернитесь сюда и нажмите «Проверить оплату».'}
                </p>
              </div>

              <div className="space-y-2 border-b border-white/10 pb-4 text-sm">
                <div className="flex justify-between text-slate-400">
                  <span>Способ</span>
                  <span className="text-slate-100 text-right">{activeOrder.providerLabel}</span>
                </div>
                <div className="flex justify-between text-slate-400">
                  <span>Сумма</span>
                  <span className="font-mono font-semibold text-violet-300 tabular-nums">
                    {formatPrice(activeOrder.total, activeOrder.currency)}
                  </span>
                </div>
              </div>

              {activeOrder.status !== 'paid' && activeOrder.paymentUrl && (
                <a
                  href={activeOrder.paymentUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex w-full min-h-[44px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-4 text-sm font-bold text-white transition-colors"
                >
                  Перейти к оплате
                  <ExternalLink className="h-4 w-4" aria-hidden="true" />
                </a>
              )}

              {activeOrder.status !== 'paid' && (
                <button
                  type="button"
                  onClick={handlePollOrder}
                  disabled={polling}
                  className="inline-flex w-full min-h-[42px] items-center justify-center gap-2 rounded-lg border border-violet-400/40 bg-violet-500/12 hover:bg-violet-500/22 text-sm font-semibold text-violet-200 cursor-pointer disabled:opacity-60 transition-colors"
                >
                  <RefreshCw className={`h-4 w-4 ${polling ? 'animate-spin' : ''}`} aria-hidden="true" />
                  Проверить оплату
                </button>
              )}

              {activeOrder.issuedKeys.length > 0 && (
                <div>
                  <p className="mb-2.5 text-xs font-semibold text-slate-300">
                    Выданные ключи
                  </p>
                  <div className="space-y-2">
                    {activeOrder.issuedKeys.map((key) => (
                      <div
                        key={key}
                        className="flex items-center justify-between gap-2 rounded-lg border border-violet-400/25 bg-[#181228] px-3 py-2.5"
                      >
                        <span className="font-mono text-xs text-violet-200 truncate">{key}</span>
                        <button
                          type="button"
                          onClick={() => handleCopy(key)}
                          aria-label={`Скопировать ключ ${key}`}
                          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-md text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer"
                        >
                          {copiedKey === key ? (
                            <Check className="h-4 w-4 text-emerald-400" />
                          ) : (
                            <Copy className="h-4 w-4" />
                          )}
                        </button>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              <button
                type="button"
                onClick={handleClose}
                className="w-full min-h-[40px] rounded-lg border border-white/10 bg-[#181228] hover:border-violet-400/40 text-sm font-semibold text-slate-200 cursor-pointer transition-colors"
              >
                Закрыть
              </button>
            </div>
          ) : items.length === 0 ? (
            <div className="flex h-full flex-col items-center justify-center text-center py-12">
              <p className="text-base font-bold text-slate-200">Корзина пуста</p>
              <p className="mt-1.5 max-w-xs text-sm text-slate-400">
                Выберите тариф 7 дней, 30 дней или Lifetime, чтобы перейти к оплате.
              </p>
              <button
                type="button"
                onClick={onClose}
                className="mt-6 min-h-[40px] rounded-lg border border-violet-400/45 bg-violet-500/12 hover:bg-violet-500/22 px-4 py-2 text-sm font-semibold text-violet-300 cursor-pointer transition-colors"
              >
                Выбрать тариф
              </button>
            </div>
          ) : (
            <form id="checkout-form" onSubmit={handleSubmitOrder} className="space-y-4">
              <div className="divide-y divide-white/10">
                {items.map((item) => {
                  const product = PRODUCTS.find((p) => p.id === item.productId);
                  if (!product) return null;
                  const unit = getProductPrice(product, currency);
                  return (
                    <div key={item.productId} className="flex items-start justify-between gap-3 py-3 first:pt-0">
                      <div className="min-w-0">
                        <p className="text-sm font-semibold text-white">{product.name}</p>
                        <p className="mt-0.5 font-mono text-xs text-slate-400 tabular-nums">
                          {formatPrice(unit, currency)} × {item.quantity}
                        </p>
                      </div>

                      <div className="flex items-center gap-1.5 shrink-0">
                        <button
                          type="button"
                          onClick={() => onUpdateQty(item.productId, -1)}
                          aria-label={`Уменьшить количество для ${product.name}`}
                          className="flex h-8 w-8 items-center justify-center rounded-md border border-white/10 bg-[#181228] text-slate-200 hover:border-violet-400/45 cursor-pointer"
                        >
                          <Minus className="h-3.5 w-3.5" />
                        </button>
                        <span className="w-6 text-center font-mono text-sm text-white tabular-nums">
                          {item.quantity}
                        </span>
                        <button
                          type="button"
                          onClick={() => onUpdateQty(item.productId, 1)}
                          aria-label={`Увеличить количество для ${product.name}`}
                          className="flex h-8 w-8 items-center justify-center rounded-md border border-white/10 bg-[#181228] text-slate-200 hover:border-violet-400/45 cursor-pointer"
                        >
                          <Plus className="h-3.5 w-3.5" />
                        </button>
                        <button
                          type="button"
                          onClick={() => onRemoveItem(item.productId)}
                          aria-label={`Удалить ${product.name}`}
                          className="ml-1 flex h-8 w-8 items-center justify-center rounded-md text-slate-500 hover:bg-white/5 hover:text-rose-400 cursor-pointer"
                        >
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </div>
                    </div>
                  );
                })}
              </div>

              <div className="border-t border-white/10 pt-3">
                <label htmlFor="promo-input" className="block text-xs font-medium text-slate-400 mb-1.5">
                  Промокод (ZYRO10 или START15)
                </label>
                <div className="flex gap-2">
                  <input
                    id="promo-input"
                    type="text"
                    value={promoInput}
                    onChange={(e) => {
                      setPromoInput(e.target.value);
                      if (promoError) setPromoError(null);
                    }}
                    placeholder="ZYRO10"
                    className="flex-1 min-h-[38px] rounded-lg border border-white/10 bg-[#181228] px-3 font-mono text-sm text-white placeholder:text-slate-500 focus:border-violet-400 focus:outline-none"
                  />
                  <button
                    type="button"
                    onClick={handleApplyPromo}
                    className="min-h-[38px] rounded-lg border border-violet-400/40 bg-violet-500/12 hover:bg-violet-500/22 px-4 text-sm font-semibold text-violet-300 cursor-pointer transition-colors whitespace-nowrap shrink-0"
                  >
                    Применить
                  </button>
                </div>
                {promoError && (
                  <p role="alert" className="mt-1.5 text-xs text-rose-400">
                    {promoError}
                  </p>
                )}
                {appliedPromo && (
                  <p className="mt-1.5 text-xs text-emerald-400">
                    Применён {appliedPromo.code}: −{appliedPromo.discountPercent}%
                  </p>
                )}
              </div>

              <div className="border-t border-white/10 pt-3 space-y-2.5">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-medium text-slate-400">Валюта</span>
                  <div className="flex items-center gap-1 rounded-lg bg-[#181228] p-1 border border-white/10">
                    {(['RUB', 'USD'] as Currency[]).map((cur) => (
                      <button
                        key={cur}
                        type="button"
                        onClick={() => onCurrencyChange(cur)}
                        aria-pressed={currency === cur}
                        className={`px-3 py-1 text-xs font-semibold rounded-md cursor-pointer transition-colors ${
                          currency === cur
                            ? 'bg-violet-600 text-white'
                            : 'text-slate-400 hover:text-white'
                        }`}
                      >
                        {cur === 'RUB' ? '₽ RUB' : '$ USD'}
                      </button>
                    ))}
                  </div>
                </div>

                <fieldset className="space-y-1.5">
                  <legend className="text-xs font-medium text-slate-400 mb-1">
                    Способ оплаты ({currency === 'RUB' ? 'СБП / РФ / USDT' : 'Крипта / Telegram'})
                  </legend>
                  {methods.map((m) => (
                    <label
                      key={m.id}
                      className={`flex cursor-pointer items-start gap-2.5 rounded-lg border px-3 py-2.5 transition-colors ${
                        providerId === m.id
                          ? 'border-violet-400 bg-violet-500/14'
                          : 'border-white/10 bg-[#181228] hover:border-violet-400/35'
                      }`}
                    >
                      <input
                        type="radio"
                        name="paymentMethod"
                        value={m.id}
                        checked={providerId === m.id}
                        onChange={() => {
                          setProviderId(m.id);
                          setSubmitError(null);
                        }}
                        className="mt-1 accent-violet-500"
                      />
                      <span className="min-w-0 flex-1">
                        <span className="flex items-baseline justify-between gap-2">
                          <span className="text-xs sm:text-sm font-medium text-white truncate">{m.label}</span>
                          <span
                            className={`text-[11px] font-semibold shrink-0 ${
                              m.configured ? 'text-emerald-400' : 'text-amber-400'
                            }`}
                          >
                            {m.configured ? 'Активен' : 'Нужны ключи'}
                          </span>
                        </span>
                        <span className="block text-[11px] text-slate-400 truncate">
                          {m.payoutNote} · {m.feeLabel}
                        </span>
                      </span>
                    </label>
                  ))}
                </fieldset>
              </div>

              <div className="border-t border-white/10 pt-3">
                <label htmlFor="checkout-contact" className="block text-xs font-medium text-slate-400 mb-1.5">
                  Email, @telegram или Discord для ключа
                </label>
                <input
                  id="checkout-contact"
                  type="text"
                  value={contact}
                  onChange={(e) => {
                    setContact(e.target.value);
                    if (contactError) setContactError(null);
                  }}
                  placeholder="buyer@example.com или @username"
                  className="w-full min-h-[40px] rounded-lg border border-white/10 bg-[#181228] px-3 text-sm text-white placeholder:text-slate-500 focus:border-violet-400 focus:outline-none"
                />
                {contactError && (
                  <p role="alert" className="mt-1.5 text-xs text-rose-400">
                    {contactError}
                  </p>
                )}
              </div>

              {submitError && (
                <div
                  role="alert"
                  className="flex items-start gap-2.5 rounded-xl border border-amber-400/35 bg-amber-500/10 p-3.5 text-xs leading-relaxed text-amber-200"
                >
                  <AlertCircle className="mt-0.5 h-4 w-4 shrink-0 text-amber-400" aria-hidden="true" />
                  <span>{submitError}</span>
                </div>
              )}
            </form>
          )}
        </div>

        {!activeOrder && items.length > 0 && (
          <div className="border-t border-white/10 bg-[#0b0813] px-6 py-4 space-y-3">
            <div className="space-y-1 text-sm">
              <div className="flex justify-between text-slate-400">
                <span>Подытог</span>
                <span className="font-mono tabular-nums">{formatPrice(totals.subtotal, currency)}</span>
              </div>
              {totals.discount > 0 && (
                <div className="flex justify-between text-emerald-400">
                  <span>Скидка ({appliedPromo?.code})</span>
                  <span className="font-mono tabular-nums">−{formatPrice(totals.discount, currency)}</span>
                </div>
              )}
              <div className="flex justify-between pt-1 text-base font-bold text-white">
                <span>Итого</span>
                <span className="font-mono text-violet-300 tabular-nums">
                  {formatPrice(totals.total, currency)}
                </span>
              </div>
            </div>

            <button
              type="submit"
              form="checkout-form"
              disabled={submitting}
              className="inline-flex w-full min-h-[44px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 disabled:opacity-60 text-sm font-bold text-white cursor-pointer transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400"
            >
              {submitting && <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />}
              Перейти к оплате · {formatPrice(totals.total, currency)}
            </button>
          </div>
        )}
      </aside>
    </div>
  );
}
