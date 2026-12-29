import { Check, ShoppingCart } from 'lucide-react';
import {
  Currency,
  Product,
  formatPrice,
  getProductPrice,
} from '../utils/store';
import { Lang, getLocalizedProduct } from '../utils/i18n';

interface ProductGridProps {
  products: Product[];
  currency: Currency;
  lang: Lang;
  onCurrencyChange: (cur: Currency) => void;
  onSelectPlan: (productId: string) => void;
  onOpenOrders: () => void;
}

export function ProductGrid({
  products,
  currency,
  lang,
  onCurrencyChange,
  onSelectPlan,
  onOpenOrders,
}: ProductGridProps) {
  const ru = lang === 'ru';

  return (
    <section id="pricing" className="mx-auto max-w-6xl px-5 py-20 sm:px-8 sm:py-24">
      <div className="mx-auto max-w-2xl text-center">
        <p className="text-xs font-semibold uppercase tracking-[0.14em] text-violet-400">
          {ru ? 'Лицензии ZyroHub' : 'ZyroHub Licenses'}
        </p>
        <h2 className="mt-3 text-3xl sm:text-5xl font-extrabold tracking-tight text-white leading-[1.08]">
          {ru ? 'Без чекпоинтов. ' : 'No Checkpoints. '}
          <span className="bg-gradient-to-r from-violet-400 via-purple-400 to-fuchsia-400 bg-clip-text text-transparent">
            {ru ? 'Полный доступ.' : 'Full Access.'}
          </span>
        </h2>
        <p className="mt-4 text-sm sm:text-base text-slate-400 leading-relaxed">
          {ru
            ? 'Выберите срок доступа. Ключ выпускается автоматически после подтверждения оплаты и привязывается к вашему HWID.'
            : 'Choose your license duration. Your key is issued automatically after payment confirmation and bound to your HWID.'}
        </p>

        <div
          role="group"
          aria-label={ru ? 'Выбор валюты' : 'Select currency'}
          className="mt-7 inline-flex items-center gap-1 rounded-lg border border-violet-400/20 bg-[#120e1d] p-1"
        >
          {(['RUB', 'USD'] as Currency[]).map((cur) => {
            const active = currency === cur;
            return (
              <button
                key={cur}
                type="button"
                onClick={() => onCurrencyChange(cur)}
                aria-pressed={active}
                className={`min-h-[34px] px-4 py-1 text-xs font-semibold rounded-md whitespace-nowrap shrink-0 cursor-pointer transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400 ${
                  active
                    ? 'bg-violet-600 text-white'
                    : 'text-slate-400 hover:text-slate-100'
                }`}
              >
                {cur === 'RUB'
                  ? ru
                    ? '₽ RUB · СБП / РФ'
                    : '₽ RUB · SBP / RF'
                  : ru
                  ? '$ USD · Крипта'
                  : '$ USD · Crypto'}
              </button>
            );
          })}
        </div>
      </div>

      <div className="mt-12 grid grid-cols-1 gap-6 md:grid-cols-3 md:items-stretch">
        {products.map((rawProduct) => {
          const product = getLocalizedProduct(rawProduct, lang);
          const price = getProductPrice(product, currency);
          const isLifetime = product.id === 'premium-lifetime';
          const isMid = product.id === 'premium-30d';

          const cardBgClass = isLifetime
            ? 'card-violet-glow-strong border-violet-400/50'
            : isMid
            ? 'card-violet-glow border-violet-400/32'
            : 'bg-[#120e1d] border-violet-400/16';

          return (
            <article
              key={product.id}
              className={`relative flex flex-col rounded-2xl border p-7 transition-transform duration-200 hover:-translate-y-0.5 ${cardBgClass}`}
            >
              <div className="flex items-start justify-between gap-3">
                <div>
                  <p className="text-xs font-semibold text-slate-300">
                    {product.tierLabel}
                  </p>
                  <h3 className="mt-1 font-display text-3xl font-extrabold tracking-tight text-violet-300">
                    {product.durationTitle}
                  </h3>
                </div>

                {product.badge && (
                  <span
                    className={`shrink-0 rounded-md px-2.5 py-1 text-[10px] font-bold uppercase tracking-wider ${
                      isLifetime
                        ? 'bg-gradient-to-r from-violet-500 to-fuchsia-500 text-white'
                        : 'border border-violet-400/45 bg-violet-500/15 text-violet-200'
                    }`}
                  >
                    {product.badge}
                  </span>
                )}
              </div>

              <div className="mt-5 flex items-baseline gap-2.5 border-b border-white/10 pb-5">
                <span className="font-display text-3xl font-extrabold text-white tabular-nums">
                  {formatPrice(price, currency)}
                </span>
                <span className="text-xs text-slate-400">{product.billingNote}</span>
              </div>

              <ul className="mt-6 mb-8 space-y-3 text-sm text-slate-300">
                {product.features.map((feat) => (
                  <li key={feat} className="flex items-start gap-2.5">
                    <Check
                      className="mt-0.5 h-4 w-4 shrink-0 text-violet-400"
                      aria-hidden="true"
                    />
                    <span>{feat}</span>
                  </li>
                ))}
              </ul>

              <div className="mt-auto">
                <button
                  type="button"
                  onClick={() => onSelectPlan(product.id)}
                  className={`inline-flex w-full min-h-[44px] items-center justify-center gap-2 rounded-lg px-4 py-2.5 text-sm font-bold cursor-pointer transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400 ${
                    isLifetime
                      ? 'bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 text-white'
                      : 'border border-violet-400/65 bg-violet-500/5 hover:bg-violet-500/18 text-violet-300'
                  }`}
                >
                  <ShoppingCart className="h-4 w-4" aria-hidden="true" />
                  {product.ctaLabel}
                </button>
                <p className="mt-3 text-center text-[11px] text-slate-500">
                  {currency === 'RUB'
                    ? ru
                      ? 'СБП по QR-коду любого банка РФ, карты МИР и @CryptoBot'
                      : 'SBP QR for Russian banks, MIR cards, and @CryptoBot'
                    : ru
                    ? 'Telegram @CryptoBot (USDT / TON / BTC) и Cryptomus'
                    : 'Telegram @CryptoBot (USDT / TON / BTC) & Cryptomus'}
                </p>
              </div>
            </article>
          );
        })}
      </div>

      <p className="mt-8 text-center text-xs text-slate-400 leading-relaxed">
        {ru ? 'Уже оплатили заказ? ' : 'Already paid for an order? '}
        <button
          type="button"
          onClick={onOpenOrders}
          className="font-semibold text-violet-400 hover:text-violet-300 underline underline-offset-4 cursor-pointer"
        >
          {ru ? 'Открыть мои заказы и ключи' : 'Open my orders & keys'}
        </button>
        .
      </p>
    </section>
  );
}
