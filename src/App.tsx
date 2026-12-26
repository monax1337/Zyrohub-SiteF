import { useEffect, useState } from 'react';
import {
  Check,
  Code2,
  Copy,
  CreditCard,
  Globe,
  Headphones,
  Lock,
  MessageSquare,
  Shield,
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

const HIGHLIGHTS = [
  { icon: Globe, title: '₽ RUB & $ USD', label: 'СБП, карты РФ и крипта' },
  { icon: Lock, title: 'Свой /Exec', label: 'Без Panda Auth' },
  { icon: ShieldCheck, title: 'Защита HWID', label: '1 ключ на 1 устройство' },
  { icon: Zap, title: 'Автовыдача', label: 'Ключ сразу после оплаты' },
];

const REASONS = [
  {
    icon: Lock,
    title: 'Скрипт скрыт на сервере',
    body: 'Исходный код убран из открытых папок сайта. Лоадер /Exec отдаёт скрипт только по одноразовому токену после проверки ключа и HWID.',
  },
  {
    icon: CreditCard,
    title: '4 удобных способа оплаты',
    body: 'CryptoBot и Cryptomus для глобальной крипты, AAIO и Platega для оплаты по СБП и картам РФ с выводом в USDT без ИП.',
  },
  {
    icon: Shield,
    title: 'Своя админ-панель',
    body: 'Генерируйте ключи Premium, Owner и Free, сбрасывайте HWID, баньте нарушителей и отслеживайте заказы прямо с сайта.',
  },
  {
    icon: Headphones,
    title: 'Бесплатный запуск',
    body: 'Готовый Node.js сервер можно развернуть бесплатно на Render или Koyeb без платных баз данных.',
  },
];

export default function App() {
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
  const [adminOpen, setAdminOpen] = useState(false);
  const [legalDoc, setLegalDoc] = useState<LegalDocKey | null>(null);
  const [scriptCopied, setScriptCopied] = useState(false);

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
      .catch(() => {
        // Keep safe defaults if config call fails briefly
      });
    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    try {
      localStorage.setItem(CURRENCY_STORAGE_KEY, JSON.stringify(currency));
    } catch {
      // Ignore storage quota errors
    }
  }, [currency]);

  useEffect(() => {
    try {
      localStorage.setItem(CART_STORAGE_KEY, JSON.stringify(cart));
    } catch {
      // Ignore storage quota errors
    }
  }, [cart]);

  useEffect(() => {
    try {
      localStorage.setItem(ORDERS_STORAGE_KEY, JSON.stringify(orders));
    } catch {
      // Ignore storage quota errors
    }
  }, [orders]);

  const loaderCommand = buildLoadstring(execUrl);
  const { itemCount } = calculateCartTotals(cart, currency, null);

  const handleCopyScript = async () => {
    try {
      await navigator.clipboard.writeText(loaderCommand);
    } catch {
      // Clipboard may be restricted in headless contexts
    }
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

  return (
    <div id="top" className="min-h-screen bg-[#09070f] text-[#f6f3ff] flex flex-col">
      <Header
        cartCount={itemCount}
        orderCount={orders.length}
        scriptCopied={scriptCopied}
        onCopyScript={handleCopyScript}
        onOpenCart={() => setCartOpen(true)}
        onOpenOrders={() => setOrdersOpen(true)}
        onOpenAdmin={() => setAdminOpen(true)}
      />

      <main className="flex-1">
        {/* Hero */}
        <section className="hero-violet-glow relative border-b border-white/5">
          <div className="mx-auto max-w-5xl px-5 pt-20 pb-20 sm:px-8 sm:pt-28 sm:pb-24 text-center">
            <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-violet-300">
              Свой лоадер /Exec · Ключи в ₽ и $
            </p>

            <h1 className="mt-5 text-[clamp(2.35rem,5.8vw,4.35rem)] font-extrabold leading-[1.04] tracking-tight text-white">
              Защищённый скрипт.
              <span className="block bg-gradient-to-r from-violet-400 via-purple-400 to-fuchsia-400 bg-clip-text text-transparent">
                Удобная оплата.
              </span>
            </h1>

            <p className="mx-auto mt-6 max-w-2xl text-base sm:text-lg leading-relaxed text-slate-400">
              ZyroHub работает через собственный защищённый сервер без Panda Auth. Покупатели из РФ и других стран платят через СБП, карты РФ или крипту, а вы управляете ключами и HWID в админ-панели.
            </p>

            <div className="mt-9 flex flex-wrap items-center justify-center gap-3.5">
              <a
                href="#pricing"
                className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-6 py-2.5 text-sm font-bold text-white transition-colors duration-150 whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400"
              >
                Выбрать тариф
              </a>

              <button
                type="button"
                onClick={handleCopyScript}
                className="inline-flex min-h-[46px] items-center justify-center gap-2 rounded-lg border border-violet-400/35 bg-[#171226] hover:border-violet-400/60 px-6 py-2.5 text-sm font-bold text-white transition-colors duration-150 whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400"
              >
                {scriptCopied ? (
                  <>
                    <Check className="h-4 w-4 text-emerald-400" aria-hidden="true" />
                    Скопировано
                  </>
                ) : (
                  <>
                    <Code2 className="h-4 w-4 text-violet-400" aria-hidden="true" />
                    Скопировать /Exec
                  </>
                )}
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
                      Скопировано
                    </>
                  ) : (
                    <>
                      <Copy className="h-3.5 w-3.5" aria-hidden="true" />
                      Копировать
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
              Откройте <a href="/Exec" className="text-violet-400 hover:text-violet-300 underline underline-offset-2">/Exec</a> в браузере, чтобы увидеть страницу лоадера, или вставьте строку выше прямо в экзекутор.
            </p>

            {/* 4-card factual highlights strip */}
            <div className="mx-auto mt-14 grid max-w-4xl grid-cols-2 gap-3.5 md:grid-cols-4">
              {HIGHLIGHTS.map((item) => {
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
              Всё для запуска <span className="text-violet-400">под своим контролем</span>
            </h2>
          </div>

          <div className="mt-12 grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {REASONS.map((item) => {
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
            <div className="flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
              <div>
                <h2 className="text-xl sm:text-2xl font-extrabold text-white">
                  Поддерживаемые платёжные системы
                </h2>
                <p className="mt-1 text-sm text-slate-400">
                  Подключаются через переменные окружения (.env) — без маркетплейсов и без открытия ИП.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setAdminOpen(true)}
                className="text-xs font-semibold text-violet-400 hover:text-violet-300 underline underline-offset-4 self-start sm:self-auto cursor-pointer"
              >
                Посмотреть статус в админке
              </button>
            </div>

            <div className="mt-6 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {gateways.map((g) => (
                <div
                  key={g.id}
                  className="flex flex-col rounded-xl border border-white/10 bg-[#0d0a16] p-4"
                >
                  <div className="flex items-baseline justify-between gap-2">
                    <p className="text-sm font-bold text-white">{g.shortLabel}</p>
                    <span
                      className={`text-[11px] font-semibold ${
                        g.configured ? 'text-emerald-400' : 'text-amber-400'
                      }`}
                    >
                      {g.configured ? 'Активен' : 'Ожидает ключи'}
                    </span>
                  </div>
                  <p className="mt-1 text-xs text-slate-400">{g.payoutNote}</p>
                  <p className="mt-3 text-[11px] text-slate-500">
                    Комиссия: {g.feeLabel} · {g.currencies.join(' / ')}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Pricing */}
        <ProductGrid
          products={PRODUCTS}
          currency={currency}
          onCurrencyChange={setCurrency}
          onSelectPlan={handleSelectPlan}
          onOpenOrders={() => setOrdersOpen(true)}
        />

        {/* Key Status Checker */}
        <KeyCheckSection />

        {/* FAQ */}
        <FaqSection />

        {/* Bottom CTA */}
        <section className="mx-auto max-w-5xl px-5 pb-24 sm:px-8">
          <div className="card-violet-glow-strong rounded-2xl border border-violet-400/30 px-6 py-14 sm:px-12 text-center">
            <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight text-white">
              Готовы запустить <span className="bg-gradient-to-r from-violet-400 to-fuchsia-400 bg-clip-text text-transparent">ZyroHub</span>?
            </h2>
            <p className="mx-auto mt-3 max-w-md text-sm sm:text-base text-slate-400">
              Создайте свой первый ключ в админ-панели или подключите любой из 4 платёжных шлюзов для автопродаж.
            </p>
            <div className="mt-7 flex flex-wrap items-center justify-center gap-3.5">
              <button
                type="button"
                onClick={handleCopyScript}
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-6 py-2.5 text-sm font-bold text-white cursor-pointer transition-colors"
              >
                <Code2 className="h-4 w-4" aria-hidden="true" />
                {scriptCopied ? 'Скопировано!' : 'Копировать /Exec'}
              </button>
              <button
                type="button"
                onClick={() => setAdminOpen(true)}
                className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-lg border border-violet-400/30 bg-[#171226] hover:border-violet-400/60 px-6 py-2.5 text-sm font-semibold text-white cursor-pointer transition-colors"
              >
                <Shield className="h-4 w-4 text-violet-400" aria-hidden="true" />
                Открыть админку
              </button>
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
                Собственный портал лицензий и защищённый лоадер /Exec с оплатой в RUB (₽) и USD ($).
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
                Навигация
              </p>
              <ul className="mt-4 space-y-2.5 text-sm text-slate-400">
                <li>
                  <a href="#pricing" className="hover:text-violet-300 transition-colors">
                    Тарифы
                  </a>
                </li>
                <li>
                  <a href="#check-key" className="hover:text-violet-300 transition-colors">
                    Проверить ключ
                  </a>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setOrdersOpen(true)}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    Мои заказы
                  </button>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setAdminOpen(true)}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    Админ-панель
                  </button>
                </li>
              </ul>
            </div>

            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-slate-200">
                Документы
              </p>
              <ul className="mt-4 space-y-2.5 text-sm text-slate-400">
                <li>
                  <button
                    type="button"
                    onClick={() => setLegalDoc('terms')}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    Условия использования
                  </button>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setLegalDoc('privacy')}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    Конфиденциальность
                  </button>
                </li>
                <li>
                  <button
                    type="button"
                    onClick={() => setLegalDoc('refund')}
                    className="hover:text-violet-300 transition-colors cursor-pointer"
                  >
                    Возвраты
                  </button>
                </li>
              </ul>
            </div>
          </div>

          <div className="mt-12 flex flex-col gap-2 border-t border-white/10 pt-6 text-xs text-slate-500 sm:flex-row sm:items-center sm:justify-between">
            <p>© {new Date().getFullYear()} ZyroHub. Все права защищены.</p>
            <p>Защищённая серверная доставка через /Exec и API проверки ключей.</p>
          </div>
        </div>
      </footer>

      <CartDrawer
        open={cartOpen}
        items={cart}
        currency={currency}
        gateways={gateways}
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
        onClose={() => setOrdersOpen(false)}
        onOrderUpdated={handleOrderUpdated}
        onClearOrders={handleClearOrders}
      />

      <AdminModal
        open={adminOpen}
        adminNeedsSetup={adminNeedsSetup}
        execUrl={execUrl}
        onClose={() => setAdminOpen(false)}
        onSetupCompleted={() => setAdminNeedsSetup(false)}
      />

      <LegalModal docKey={legalDoc} onClose={() => setLegalDoc(null)} />
    </div>
  );
}
