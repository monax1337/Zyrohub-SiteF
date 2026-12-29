import { useEffect, useState } from 'react';
import { Check, Copy, ExternalLink, RefreshCw, Trash2, X } from 'lucide-react';
import { SavedOrderRef, formatPrice } from '../utils/store';
import { Lang, getLocale, localizeProductNameByIdOrName } from '../utils/i18n';

interface OrdersModalProps {
  open: boolean;
  orders: SavedOrderRef[];
  lang: Lang;
  onClose: () => void;
  onOrderUpdated: (order: SavedOrderRef) => void;
  onClearOrders: () => void;
}

export function OrdersModal({
  open,
  orders,
  lang,
  onClose,
  onOrderUpdated,
  onClearOrders,
}: OrdersModalProps) {
  const ru = lang === 'ru';
  const locale = getLocale(lang);
  const [copied, setCopied] = useState<string | null>(null);
  const [refreshingId, setRefreshingId] = useState<string | null>(null);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  const handleCopy = async (val: string) => {
    try {
      await navigator.clipboard.writeText(val);
    } catch {
      // Clipboard unavailable
    }
    setCopied(val);
    setTimeout(() => setCopied(null), 1500);
  };

  const handleRefresh = async (order: SavedOrderRef) => {
    setRefreshingId(order.id);
    try {
      const res = await fetch(
        `/api/orders/${encodeURIComponent(order.id)}?token=${encodeURIComponent(order.accessToken)}`
      );
      const data = await res.json();
      if (res.ok && data.ok && data.order) {
        onOrderUpdated({
          ...order,
          status: data.order.status,
          paymentUrl: data.order.paymentUrl ?? order.paymentUrl,
          issuedKeys: data.order.issuedKeys ?? [],
        });
      }
    } finally {
      setRefreshingId(null);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4"
      role="dialog"
      aria-modal="true"
      aria-label={ru ? 'Мои заказы и ключи' : 'My Orders & Keys'}
    >
      <div
        className="fixed inset-0 bg-black/75 backdrop-blur-[2px]"
        onClick={onClose}
        aria-hidden="true"
      />

      <div className="relative z-10 flex max-h-[85vh] w-full max-w-2xl flex-col rounded-2xl border border-violet-400/25 bg-[#100c1a] shadow-2xl">
        <div className="flex items-center justify-between border-b border-white/10 px-6 py-4">
          <div>
            <h2 className="text-lg font-bold text-white">
              {ru ? 'Мои заказы и ключи' : 'My Orders & Keys'}
            </h2>
            <p className="text-xs text-slate-400">
              {ru
                ? 'Счета привязаны к вашему браузеру по защищённому токену заказа'
                : 'Invoices are linked to this browser via a secure order token'}
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label={ru ? 'Закрыть заказы' : 'Close orders'}
            className="flex h-10 w-10 items-center justify-center rounded-lg text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto px-6 py-5">
          {orders.length === 0 ? (
            <div className="py-12 text-center">
              <p className="text-base font-bold text-slate-200">
                {ru ? 'Заказов пока нет' : 'No orders yet'}
              </p>
              <p className="mt-1.5 text-sm text-slate-400">
                {ru
                  ? 'После создания счёта он появится здесь вместе с выдачей ключей после оплаты.'
                  : 'Once you create an invoice, it will appear here along with your issued keys after payment.'}
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {orders.map((order) => (
                <article
                  key={order.id}
                  className="rounded-xl border border-violet-400/18 bg-[#171226] p-5"
                >
                  <div className="flex flex-wrap items-baseline justify-between gap-2 border-b border-white/10 pb-3">
                    <p className="font-mono text-sm font-semibold text-white">
                      {order.id}
                      <span className="mx-2 text-slate-600">·</span>
                      <span className="font-sans text-xs font-normal text-slate-400">
                        {new Date(order.createdAt).toLocaleString(locale)}
                      </span>
                    </p>
                    <p className="font-mono text-sm font-semibold text-violet-300 tabular-nums">
                      {formatPrice(order.total, order.currency)}
                    </p>
                  </div>

                  <div className="mt-3 flex flex-wrap items-center justify-between gap-2 text-xs">
                    <span className="text-slate-400">
                      {order.providerLabel} ·{' '}
                      <span
                        className={
                          order.status === 'paid'
                            ? 'font-semibold text-emerald-400'
                            : 'font-semibold text-amber-300'
                        }
                      >
                        {order.status === 'paid'
                          ? ru
                            ? 'Оплачено'
                            : 'Paid'
                          : ru
                          ? 'Ожидает оплаты'
                          : 'Awaiting payment'}
                      </span>
                    </span>

                    <div className="flex items-center gap-2">
                      {order.status !== 'paid' && order.paymentUrl && (
                        <a
                          href={order.paymentUrl}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="inline-flex items-center gap-1 rounded-md border border-violet-400/40 bg-violet-500/12 px-2.5 py-1 font-semibold text-violet-200 hover:bg-violet-500/20"
                        >
                          {ru ? 'Оплатить' : 'Pay now'}
                          <ExternalLink className="h-3 w-3" aria-hidden="true" />
                        </a>
                      )}
                      <button
                        type="button"
                        onClick={() => handleRefresh(order)}
                        disabled={refreshingId === order.id}
                        className="inline-flex items-center gap-1 rounded-md border border-white/10 bg-[#0b0813] px-2.5 py-1 font-medium text-slate-300 hover:border-violet-400/40 cursor-pointer disabled:opacity-60"
                      >
                        <RefreshCw
                          className={`h-3 w-3 ${refreshingId === order.id ? 'animate-spin' : ''}`}
                          aria-hidden="true"
                        />
                        {ru ? 'Обновить' : 'Refresh'}
                      </button>
                    </div>
                  </div>

                  <div className="mt-3 space-y-1 text-sm text-slate-300">
                    {order.items.map((it) => (
                      <div key={it.productId} className="flex justify-between gap-4">
                        <span>
                          {localizeProductNameByIdOrName(it.productId, it.name, lang)} × {it.quantity}
                        </span>
                        <span className="font-mono text-xs text-slate-400 tabular-nums">
                          {formatPrice(it.unitPrice * it.quantity, order.currency)}
                        </span>
                      </div>
                    ))}
                  </div>

                  {order.issuedKeys.length > 0 && (
                    <div className="mt-4 space-y-1.5 border-t border-white/10 pt-3">
                      {order.issuedKeys.map((k) => (
                        <div
                          key={k}
                          className="flex items-center justify-between gap-2 rounded-md border border-violet-400/20 bg-[#0b0813] px-3 py-2"
                        >
                          <span className="font-mono text-xs text-violet-200 truncate">{k}</span>
                          <button
                            type="button"
                            onClick={() => handleCopy(k)}
                            aria-label={ru ? `Скопировать ключ ${k}` : `Copy key ${k}`}
                            className="flex h-7 w-7 shrink-0 items-center justify-center rounded text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer"
                          >
                            {copied === k ? (
                              <Check className="h-3.5 w-3.5 text-emerald-400" />
                            ) : (
                              <Copy className="h-3.5 w-3.5" />
                            )}
                          </button>
                        </div>
                      ))}
                    </div>
                  )}
                </article>
              ))}
            </div>
          )}
        </div>

        {orders.length > 0 && (
          <div className="flex items-center justify-between border-t border-white/10 px-6 py-3.5">
            <button
              type="button"
              onClick={onClearOrders}
              className="inline-flex min-h-[38px] items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-medium text-rose-400 hover:bg-rose-500/10 cursor-pointer transition-colors"
            >
              <Trash2 className="h-3.5 w-3.5" />
              {ru ? 'Очистить список' : 'Clear list'}
            </button>
            <button
              type="button"
              onClick={onClose}
              className="min-h-[38px] rounded-lg bg-violet-600 hover:bg-violet-500 px-4 py-1.5 text-sm font-bold text-white cursor-pointer transition-colors"
            >
              {ru ? 'Готово' : 'Done'}
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
