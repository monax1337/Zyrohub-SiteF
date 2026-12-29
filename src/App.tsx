import { useEffect, useState } from 'react';
import {
  Check,
  Code2,
  Copy,
  Globe,
  Headphones,
  MessageSquare,
  ShieldCheck,
  Zap,
} from 'lucide-react';
import { AdminModal } from './components/AdminModal';
import { CartDrawer } from './components/CartDrawer';
import { FaqSection } from './components/FaqSection';
import { Header } from './components/Header';
import { KeyCheckSection } from './components/KeyCheckSection';
import { LegalDocKey, LegalModal } from './components/LegalModal';
import { OrdersModal } from './components/OrdersModal';
import { ProductGrid } from './components/ProductGrid';
import { UserProfileModal, UserSession } from './components/UserProfileModal';
import {
  CART_STORAGE_KEY,
  CURRENCY_STORAGE_KEY,
  CartItem,
  Currency,
  DEFAULT_GATEWAYS,
  DISCORD_INVITE_URL,
  GatewayMeta,
  ORDERS_STORAGE_KEY,
  PRODUCTS,
  PublicConfig,
  SavedOrderRef,
  buildLoadstring,
  calculateCartTotals,
  getDefaultExecUrl,
} from './utils/store';

function loadJson<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    if (!raw) return fallback;
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

const HIGHLIGHTS_EN = [
  { icon: Globe, title: '₽ RUB & $ USD', label: 'SBP, RF Cards & Crypto' },
  { icon: Zap, title: 'Booth 0.1s', label: '0.1s poll & mutations' },
  { icon: ShieldCheck, title: 'HWID Protection', label: '1 key per device' },
  { icon: Check, title: 'Auto-Delivery', label: 'Instant key after payment' },
];

const HIGHLIGHTS_RU = [
  { icon: Globe, title: '₽ RUB & $ USD', label: 'СБП, карты РФ и крипта' },
  { icon: Zap, title: 'Booth 0.1s', label: 'Опрос 0.1s и мутации' },
  { icon: ShieldCheck, title: 'Защита HWID', label: '1 ключ на 1 устройство' },
  { icon: Check, title: 'Автовыдача', label: 'Ключ сразу после оплаты' },
];

const REASONS_EN = [
  {
    icon: Zap,
    title: 'Booth Sniper 0.1s',
    body: 'Instant marketplace scanning and auto-buy with a 0.1s loop. Separate price limits for regular pets and mutated pets.',
  },
  {
    icon: MessageSquare,
    title: 'Discord Webhooks 2.0',
    body: 'Separate toggles for hatches and trades, pet/aura serial number logging, and detailed Booth buy/sell logs.',
  },
  {
    icon: ShieldCheck,
    title: 'Instant Delivery',
    body: 'License key appears on screen immediately after payment confirmation and is saved in your browser orders tab.',
  },
  {
    icon: Headphones,
    title: 'All Executors & Support',
    body: 'Full compatibility with Solara, Wave, Delta, Fluxus, Macsploit. Regular free updates and 24/7 Discord support.',
  },
];

const REASONS_RU = [
  {
    icon: Zap,
    title: 'Booth Sniper 0.1s',
    body: 'Моментальный поиск и автовыкуп на рынке с циклом 0.1 сек. Раздельные лимиты цен для обычных питомцев и питомцев с мутациями.',
  },
  {
    icon: MessageSquare,
    title: 'Discord Вебхуки 2.0',
    body: 'Раздельные тумблеры на выбивание и трейды, фиксация порядкового номера питомца/ауры, а также подробный лог покупок и продаж на Booth.',
  },
  {
    icon: ShieldCheck,
    title: 'Моментальная выдача',
    body: 'Лицензионный ключ появляется на экране сразу после подтверждения платежа и автоматически сохраняется во вкладке «Мои заказы».',
  },
  {
    icon: Headphones,
    title: 'Все экзекуторы и поддержка',
    body: 'Полная совместимость с Solara, Wave, Delta, Fluxus, Macsploit. Регулярные бесплатные обновления и круглосуточная помощь в Discord.',
  },
];

export default function App() {
  const [lang, setLang] = useState<'en' | 'ru'>(() => {
    try {
      return (localStorage.getItem('zyro_lang_v1') as 'en' | 'ru') || 'en';
    } catch {
      return 'en';
    }
  });

  const [currency, setCurrency] = useState<Currency>(() => {
    const saved = loadJson<string>(CURRENCY_STORAGE_KEY, 'RUB');
    return saved === 'USD' ? 'USD' : 'RUB';
  });
  const [cart, setCart] = useState<CartItem[]>(() => loadJson<CartItem[]>(CART_STORAGE_KEY, []));
  const [orders, setOrders] = useState<SavedOrderRef[]>(() =>
    loadJson<SavedOrderRef[]>(ORDERS_STORAGE_KEY, [])
  );
  const [execUrl, setExecUrl] = useState<string>(getDefaultExecUrl);
  const [gateways, setGateways] = useState<GatewayMeta[]>(DEFAULT_GATEWAYS);
  const [adminNeedsSetup, setAdminNeedsSetup] = useState(false);

  const [cartOpen, setCartOpen] = useState(false);
  const [ordersOpen, setOrdersOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [adminOpen, setAdminOpen] = useState(false);
  const [legalDoc, setLegalDoc] = useState<LegalDocKey | null>(null);
  const [scriptCopied, setScriptCopied] = useState(false);

  useEffect(() => {
    try {
      localStorage.setItem('zyro_lang_v1', lang);
    } catch {}
    document.documentElement.lang = lang;
    document.title =
      lang === 'ru'
        ? 'ZyroHub — Премиум скрипт и моментальная выдача ключей'
        : 'ZyroHub — Premium Script & Instant Key Delivery';
  }, [lang]);

  useEffect(() => {
    let active = true;
    fetch('/api/config')
      .then((r) => r.json())
      .then((data: { ok?: boolean } & Partial<PublicConfig>) => {
        if (!active || !data.ok) return;
        if (data.execUrl) setExecUrl(data.execUrl);
        if (Array.isArray(data.gateways) && data.gateways.length > 0) setGateways(data.gateways);
        if (typeof data.adminNeedsSetup === 'boolean') setAdminNeedsSetup(data.adminNeedsSetup);
      })
      .catch(() => {});
    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    try {
      localStorage.setItem(CURRENCY_STORAGE_KEY, JSON.stringify(currency));
    } catch {}
  }, [currency]);

  useEffect(() => {
    try {
      localStorage.setItem(CART_STORAGE_KEY, JSON.stringify(cart));
    } catch {}
  }, [cart]);

  useEffect(() => {
    try {
      localStorage.setItem(ORDERS_STORAGE_KEY, JSON.stringify(orders));
    } catch {}
  }, [orders]);

  const loaderCommand = buildLoadstring(execUrl);
  const { itemCount } = calculateCartTotals(cart, currency, null);

  const handleCopyScript = async () => {
    try {
      await navigator.clipboard.writeText(loaderCommand);
    } catch {}
    setScriptCopied(true);
    setTimeout(() => setScriptCopied(false), 1800);
  };

  const handleSelectPlan = (productId: string) => {
    setCart((prev) => {
      const existing = prev.find((i) => i.productId === productId);
      if (existing) {
        return prev.map((i) =>
          i.productId === productId ? { ...i, quantity: i.quantity + 1 } : i
        );
      }
      return [...prev, { productId, quantity: 1 }];
    });
    setCartOpen(true);
  };

  const handleUpdateQty = (productId: string, delta: number) => {
    setCart((prev) =>
      prev
        .map((i) =>
          i.productId === productId ? { ...i, quantity: i.quantity + delta } : i
        )
        .filter((i) => i.quantity > 0)
    );
  };

  const handleRemoveItem = (productId: string) => {
    setCart((prev) => prev.filter((i) => i.productId !== productId));
  };

  const handleOrderCreated = (order: SavedOrderRef) => {
    setOrders((prev) => [order, ...prev]);
    setCart([]);
  };

  const handleOrderUpdated = (updated: SavedOrderRef) => {
    setOrders((prev) => prev.map((o) => (o.id === updated.id ? updated : o)));
  };

  const handleClearOrders = () => {
    setOrders([]);
  };

  // Check if current user session is owner Discord account (monax1337.gg@gmail.com or discord owner)
  const isOwnerDiscord = (() => {
    try {
      const raw = localStorage.getItem('zyro_user_session_v1');
      if (!raw) return false;
      const s = JSON.parse(raw) as UserSession;
      return s.provider === 'discord' && (s.email.includes('monax') || s.name.toLowerCase().includes('monax'));
    } catch {
      return false;
    }
  })();

  const highlights = lang === 'ru' ? HIGHLIGHTS_RU : HIGHLIGHTS_EN;
  const reasons = lang === 'ru' ? REASONS_RU : REASONS_EN;

  return (
    <div id="top" className="min-h-screen bg-[#09070f] text-[#f6f3ff] flex flex-col">
      <Header
        cartCount={itemCount}
        orderCount={orders.length}
        onOpenCart={() => setCartOpen(true)}
        onOpenOrders={() => setOrdersOpen(true)}
        onOpenProfile={() => setProfileOpen(true)}
        lang={lang}
        onToggleLang={() => setLang((l) => (l === 'en' ? 'ru' : 'en'))}
      />

      <main className="flex-1">
        {/* Hero */}
        <section className="hero-violet-glow relative border-b border-white/5">
          <div className="mx-auto max-w-5xl px-5 pt-20 pb-20 sm:px-8 sm:pt-28 sm:pb-24 text-center">
            <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-violet-300">
              {lang === 'ru' ? 'Премиум скрипт · Моментальная выдача · Без очередей' : 'Premium Script · Instant Delivery · Zero Wait'}
            </p>

            <h1 className="mt-5 text-[clamp(2.35rem,5.8vw,4.35rem)] font-extrabold leading-[1.04] tracking-tight text-white">
              {lang === 'ru' ? 'Автоматизация игры.' : 'Game Automation.'}
              <span className="block bg-gradient-to-r from-violet-400 via-purple-400 to-fuchsia-400 bg-clip-text text-transparent">
                {lang === 'ru' ? 'Максимальная скорость.' : 'Maximum Performance.'}
              </span>
            </h1>

            <p className="mx-auto mt-6 max-w-2xl text-base sm:text-lg leading-relaxed text-slate-400">
              {lang === 'ru'
                ? 'ZyroHub для Pet Catchers с умным снайпером рынка 0.1с, раздельными ценами на мутации и детальными Discord-вебхуками. Оплата по СБП, картам РФ или крипте с моментальной выдачей ключа.'
                : 'ZyroHub for Pet Catchers featuring a 0.1s market sniper, mutation price filtering, and detailed Discord webhooks. Pay via SBP, RF cards, or crypto with instant key delivery.'}
            </p>

            <div className="mt-9 flex flex-wrap items-center justify-center gap-3.5">
              <a
                href="#pricing"
                className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-6 py-2.5 text-sm font-bold text-white transition-colors duration-150 whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400"
              >
                {lang === 'ru' ? 'Выбрать тариф' : 'Choose Plan'}
              </a>

              <button
                type="button"
                onClick={() => setProfileOpen(true)}
                className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-lg border border-violet-400/50 bg-violet-500/15 hover:bg-violet-500/25 px-6 py-2.5 text-sm font-bold text-violet-200 transition-colors duration-150 whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400"
              >
                <Zap className="h-4 w-4 text-violet-400" aria-hidden="true" />
                {lang === 'ru' ? 'Получить бесплатный ключ' : 'Get Free Key'}
              </button>

              <a
                href={DISCORD_INVITE_URL}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-lg border border-indigo-400/35 bg-[#5865F2] hover:bg-[#4752c4] px-5 py-2.5 text-sm font-bold text-white transition-colors duration-150 whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-400"
              >
                <MessageSquare className="h-4 w-4" aria-hidden="true" />
                Discord
              </a>
            </div>

            {/* Loader terminal card */}
            <div className="mx-auto mt-10 max-w-3xl overflow-hidden rounded-xl border border-violet-400/22 bg-[#110d1b] text-left shadow-2xl shadow-black/50">
              <div className="flex items-center justify-between border-b border-white/10 bg-[#171226] px-4 py-2.5">
                <div className="flex items-center gap-3">
                  <div className="flex items-center gap-1.5" aria-hidden="true">
                    <span className="h-2.5 w-2.5 rounded-full bg-rose-400/80" />
                    <span className="h-2.5 w-2.5 rounded-full bg-violet-400/80" />
                    <span className="h-2.5 w-2.5 rounded-full bg-sky-400/80" />
                  </div>
                  <span className="font-mono text-xs text-slate-400">/Exec</span>
                </div>

                <button
                  type="button"
                  onClick={handleCopyScript}
                  className="inline-flex items-center gap-1.5 rounded-md px-2 py-1 text-xs font-medium text-slate-300 hover:bg-white/5 hover:text-violet-300 cursor-pointer transition-colors"
                >
                  {scriptCopied ? (
                    <>
                      <Check className="h-3.5 w-3.5 text-emerald-400" aria-hidden="true" />
                      {lang === 'ru' ? 'Скопировано' : 'Copied'}
                    </>
                  ) : (
                    <>
                      <Copy className="h-3.5 w-3.5" aria-hidden="true" />
                      {lang === 'ru' ? 'Копировать' : 'Copy'}
                    </>
                  )}
                </button>
              </div>

              <div className="px-5 py-5 text-center">
                <code className="font-mono text-xs sm:text-[13px] leading-relaxed text-slate-200 break-all whitespace-normal">
                  <span className="text-slate-400">loadstring</span>(
                  <span className="text-sky-300">game</span>:
                  <span className="text-violet-300">HttpGet</span>(
                  <span className="text-fuchsia-300">&quot;{execUrl}&quot;</span>
                  ))()
                </code>
              </div>
            </div>

            <p className="mx-auto mt-4 max-w-md text-xs leading-relaxed text-slate-500">
              {lang === 'ru' ? 'Откройте ' : 'Open '}
              <a href="/Exec" className="text-violet-400 hover:text-violet-300 underline underline-offset-2">/Exec</a>
              {lang === 'ru' ? ' в браузере, чтобы увидеть страницу лоадера.' : ' in browser to see the loader page.'}
            </p>

            {/* Highlights */}
            <div className="mx-auto mt-14 grid max-w-4xl grid-cols-2 gap-3.5 md:grid-cols-4">
              {highlights.map((item) => {
                const Icon = item.icon;
                return (
                  <div
                    key={item.title}
                    className="flex flex-col items-center rounded-xl border border-violet-400/18 bg-[#120e1d]/90 px-4 py-5 text-center"
                  >
                    <Icon className="h-5 w-5 text-violet-400" aria-hidden="true" />
                    <p className="mt-3 font-display text-base sm:text-lg font-extrabold text-white">
                      {item.title}
                    </p>
                    <p className="mt-1 text-xs text-slate-400">{item.label}</p>
                  </div>
                );
              })}
            </div>
          </div>
        </section>

        {/* Why ZyroHub */}
        <section className="mx-auto max-w-6xl px-5 py-20 sm:px-8 sm:py-24">
          <div className="text-center">
            <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight text-white">
              {lang === 'ru' ? 'Преимущества ' : 'Advantages of '}
              <span className="text-violet-400">ZyroHub</span>
            </h2>
          </div>

          <div className="mt-12 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {reasons.map((item) => {
              const Icon = item.icon;
              return (
                <article
                  key={item.title}
                  className="rounded-2xl border border-violet-400/15 bg-[#120e1d] p-6 transition-colors duration-150 hover:border-violet-400/35"
                >
                  <div className="flex h-10 w-10 items-center justify-center rounded-xl border border-violet-400/30 bg-violet-500/12 text-violet-300">
                    <Icon className="h-5 w-5" aria-hidden="true" />
                  </div>
                  <h3 className="mt-5 font-display text-base font-bold text-white">
                    {item.title}
                  </h3>
                  <p className="mt-2 text-sm leading-relaxed text-slate-400">
                    {item.body}
                  </p>
                </article>
              );
            })}
          </div>
        </section>

        {/* Payment methods strip */}
        <section className="mx-auto max-w-6xl px-5 pb-6 sm:px-8">
          <div className="rounded-2xl border border-violet-400/15 bg-[#120e1d] p-6 sm:p-8">
            <div className="text-center sm:text-left">
              <h2 className="text-xl sm:text-2xl font-extrabold text-white">
                {lang === 'ru' ? 'Удобные способы оплаты' : 'Convenient Payment Methods'}
              </h2>
              <p className="mt-1 text-sm text-slate-400">
                {lang === 'ru'
                  ? 'Моментальное зачисление и мгновенная автоматическая выдача лицензии сразу после оплаты.'
                  : 'Instant crediting and automatic license delivery right after payment confirmation.'}
              </p>
            </div>

            <div className="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
              <div className="flex flex-col rounded-xl border border-white/10 bg-[#0d0a16] p-4">
                <div className="flex items-baseline justify-between gap-2">
                  <p className="text-sm font-bold text-white">{lang === 'ru' ? 'СБП QR' : 'SBP QR'}</p>
                  <span className="text-[11px] font-semibold text-emerald-400">
                    {lang === 'ru' ? '0% комиссия' : '0% fee'}
                  </span>
                </div>
                <p className="mt-1 text-xs text-slate-400">
                  {lang === 'ru'
                    ? 'Оплата по QR-коду через любой банк РФ'
                    : 'Instant SBP QR payment for Russian banks'}
                </p>
                <p className="mt-3 text-[11px] text-slate-500">
                  {lang === 'ru' ? 'Моментально' : 'Instant'}
                </p>
              </div>

              <div className="flex flex-col rounded-xl border border-white/10 bg-[#0d0a16] p-4">
                <div className="flex items-baseline justify-between gap-2">
                  <p className="text-sm font-bold text-white">
                    {lang === 'ru' ? 'Карты банков РФ' : 'RF Bank Cards'}
                  </p>
                  <span className="text-[11px] font-semibold text-emerald-400">
                    {lang === 'ru' ? '0% комиссия' : '0% fee'}
                  </span>
                </div>
                <p className="mt-1 text-xs text-slate-400">
                  {lang === 'ru'
                    ? 'МИР, Visa, MasterCard российских банков онлайн'
                    : 'MIR, Visa, and MasterCard online'}
                </p>
                <p className="mt-3 text-[11px] text-slate-500">
                  {lang === 'ru' ? 'Безопасная оплата картой' : 'Secure card payment'}
                </p>
              </div>

              <div className="flex flex-col rounded-xl border border-white/10 bg-[#0d0a16] p-4">
                <div className="flex items-baseline justify-between gap-2">
                  <p className="text-sm font-bold text-white">Telegram @CryptoBot</p>
                  <span className="text-[11px] font-semibold text-violet-300">
                    {lang === 'ru' ? '1 клик' : '1-Click'}
                  </span>
                </div>
                <p className="mt-1 text-xs text-slate-400">
                  {lang === 'ru'
                    ? 'USDT, TON, Notcoin, BTC прямо внутри Telegram'
                    : 'USDT, TON, Notcoin, BTC inside Telegram app'}
                </p>
                <p className="mt-3 text-[11px] text-slate-500">
                  {lang === 'ru' ? 'Без верификации' : 'No verification needed'}
                </p>
              </div>

              <div className="flex flex-col rounded-xl border border-white/10 bg-[#0d0a16] p-4">
                <div className="flex items-baseline justify-between gap-2">
                  <p className="text-sm font-bold text-white">
                    {lang === 'ru' ? 'Криптовалюта' : 'Cryptocurrency'}
                  </p>
                  <span className="text-[11px] font-semibold text-violet-300">Web3</span>
                </div>
                <p className="mt-1 text-xs text-slate-400">
                  USDT (TRC-20, BEP-20, TON), Bitcoin, Litecoin
                </p>
                <p className="mt-3 text-[11px] text-slate-500">
                  {lang === 'ru' ? 'Низкие комиссии сети' : 'Low network fees'}
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Pricing */}
        <ProductGrid
          products={PRODUCTS}
          currency={currency}
          lang={lang}
          onCurrencyChange={setCurrency}
          onSelectPlan={handleSelectPlan}
          onOpenOrders={() => setOrdersOpen(true)}
        />

        {/* Key Status Checker */}
        <KeyCheckSection lang={lang} />

        {/* FAQ */}
        <FaqSection lang={lang} />

        {/* Bottom CTA */}
        <section className="mx-auto max-w-5xl px-5 pb-24 sm:px-8">
          <div className="card-violet-glow-strong rounded-2xl border border-violet-400/30 px-6 py-14 sm:px-12 text-center">
            <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight text-white">
              {lang === 'ru' ? 'Готовы начать с ' : 'Ready to start with '}
              <span className="bg-gradient-to-r from-violet-400 to-fuchsia-400 bg-clip-text text-transparent">ZyroHub</span>?
            </h2>
            <p className="mx-auto mt-3 max-w-md text-sm sm:text-base text-slate-400">
              {lang === 'ru'
                ? 'Выберите подходящий тариф и автоматизируйте геймплей уже через пару минут. Моментальная выдача ключа и поддержка в Discord.'
                : 'Choose your plan and automate your gameplay within minutes. Instant key delivery and Discord support.'}
            </p>
            <div className="mt-7 flex flex-wrap items-center justify-center gap-3.5">
              <a
                href="#pricing"
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-6 py-2.5 text-sm font-bold text-white transition-colors"
              >
                {lang === 'ru' ? 'Выбрать тариф' : 'Choose Plan'}
              </a>
              <button
                type="button"
                onClick={handleCopyScript}
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-lg border border-violet-400/30 bg-[#171226] hover:border-violet-400/60 px-6 py-2.5 text-sm font-semibold text-white cursor-pointer transition-colors"
              >
                <Code2 className="h-4 w-4" aria-hidden="true" />
                {scriptCopied ? (lang === 'ru' ? 'Скопировано!' : 'Copied!') : (lang === 'ru' ? 'Копировать /Exec' : 'Copy /Exec')}
              </button>
              <a
                href={DISCORD_INVITE_URL}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-lg border border-indigo-400/30 bg-[#5865F2] hover:bg-[#4752c4] px-5 py-2.5 text-sm font-semibold text-white transition-colors"
              >
                <MessageSquare className="h-4 w-4" aria-hidden="true" />
                Discord
              </a>
            </div>
          </div>
        </section>
      </main>

      {/* Footer */}
      <footer className="border-t border-white/10 bg-[#06040a]">
        <div className="mx-auto max-w-6xl px-5 py-14 sm:px-8">
          <div className="grid grid-cols-1 gap-10 sm:grid-cols-2 lg:grid-cols-3">
            <div>
              <div className="inline-flex items-center gap-2.5">
                <span className="flex h-7 w-7 items-center justify-center rounded-full bg-gradient-to-br from-white to-violet-100 text-[11px] font-extrabold tracking-tighter text-[#120e1d]">
                  ZH
                </span>
                <span className="font-display text-lg font-extrabold tracking-tight text-white">
                  Zyro<span className="text-violet-400">Hub</span>
                </span>
              </div>
              <p className="mt-3 max-w-xs text-sm leading-relaxed text-slate-400">
                {lang === 'ru'
                  ? 'Собственный портал лицензий и защищённый лоадер /Exec с оплатой в RUB (₽) и USD ($).'
                  : 'License portal and secure /Exec loader with RUB & USD payments.'}
              </p>
              <a
                href={DISCORD_INVITE_URL}
                target="_blank"
                rel="noopener noreferrer"
                aria-label="Discord"
                className="mt-4 inline-flex h-9 w-9 items-center justify-center rounded-lg border border-white/10 bg-[#120e1d] text-slate-300 hover:border-violet-400/45 hover:text-violet-300 transition-colors"
              >
                <MessageSquare className="h-4 w-4" aria-hidden="true" />
              </a>
            </div>

            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-slate-200">
                {lang === 'ru' ? 'Навигация' : 'Navigation'}
              </p>
              <ul className="mt-4 space-y-2.5 text-sm text-slate-400">
                <li>
                  <a href="#pricing" className="hover:text-violet-300 transition-colors">
                    {lang === 'ru' ? 'Тарифы' : 'Pricing'}
                  </a>
                </li>
                <li>
                  <a href="#check-key" className="hover:text-violet-300 transition-colors">
                    {lang === 'ru' ? 'Проверить ключ' : 'Key Status'}
                  </a>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setOrdersOpen(true)}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    {lang === 'ru' ? 'Мои заказы' : 'My Orders'}
                  </button>
                </li>
                <li>
                  <a href="#faq" className="hover:text-violet-300 transition-colors">
                    {lang === 'ru' ? 'Частые вопросы' : 'FAQ'}
                  </a>
                </li>
              </ul>
            </div>

            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-slate-200">
                {lang === 'ru' ? 'Документы' : 'Legal'}
              </p>
              <ul className="mt-4 space-y-2.5 text-sm text-slate-400">
                <li>
                  <button
                    type="button"
                    onClick={() => setLegalDoc('terms')}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    {lang === 'ru' ? 'Условия использования' : 'Terms of Service'}
                  </button>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setLegalDoc('privacy')}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    {lang === 'ru' ? 'Конфиденциальность' : 'Privacy Policy'}
                  </button>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setLegalDoc('refund')}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    {lang === 'ru' ? 'Возвраты' : 'Refund Policy'}
                  </button>
                </li>
              </ul>
            </div>
          </div>

          <div className="mt-12 flex flex-col gap-2 border-t border-white/10 pt-6 text-xs text-slate-500 sm:flex-row sm:items-center sm:justify-between">
            <p>© {new Date().getFullYear()} ZyroHub. {lang === 'ru' ? 'Все права защищены.' : 'All rights reserved.'}</p>
            <span>{lang === 'ru' ? 'Автовыдача ключей и защита /Exec' : 'Auto key issuance & secure /Exec'}</span>
          </div>
        </div>
      </footer>

      <CartDrawer
        open={cartOpen}
        items={cart}
        currency={currency}
        gateways={gateways}
        lang={lang}
        onClose={() => setCartOpen(false)}
        onCurrencyChange={setCurrency}
        onUpdateQty={handleUpdateQty}
        onRemoveItem={handleRemoveItem}
        onOrderCreated={handleOrderCreated}
        onOrderUpdated={handleOrderUpdated}
      />

      <OrdersModal
        open={ordersOpen}
        orders={orders}
        lang={lang}
        onClose={() => setOrdersOpen(false)}
        onOrderUpdated={handleOrderUpdated}
        onClearOrders={handleClearOrders}
      />

      <UserProfileModal
        open={profileOpen}
        onClose={() => setProfileOpen(false)}
        onOpenAdmin={() => setAdminOpen(true)}
        isOwnerDiscord={isOwnerDiscord}
        lang={lang}
      />

      <AdminModal
        open={adminOpen}
        adminNeedsSetup={adminNeedsSetup}
        execUrl={execUrl}
        lang={lang}
        onClose={() => setAdminOpen(false)}
        onSetupCompleted={() => setAdminNeedsSetup(false)}
      />

      <LegalModal docKey={legalDoc} lang={lang} onClose={() => setLegalDoc(null)} />
    </div>
  );
}
