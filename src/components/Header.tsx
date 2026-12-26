import { Check, Code2, Shield, ShoppingCart } from 'lucide-react';

interface HeaderProps {
  cartCount: number;
  orderCount: number;
  scriptCopied: boolean;
  onCopyScript: () => void;
  onOpenCart: () => void;
  onOpenOrders: () => void;
  onOpenAdmin: () => void;
}

export function Header({
  cartCount,
  orderCount,
  scriptCopied,
  onCopyScript,
  onOpenCart,
  onOpenOrders,
  onOpenAdmin,
}: HeaderProps) {
  return (
    <header className="sticky top-0 z-40 border-b border-violet-400/12 bg-[#09070f]/90 backdrop-blur-md">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-5 sm:px-8">
        <a
          href="#top"
          className="inline-flex items-center gap-2.5 whitespace-nowrap shrink-0 rounded-md focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400"
        >
          <span className="flex h-7 w-7 items-center justify-center rounded-full bg-gradient-to-br from-white to-violet-100 text-[11px] font-extrabold tracking-tighter text-[#120e1d]">
            ZH
          </span>
          <span className="font-display text-lg font-extrabold tracking-tight text-white">
            Zyro<span className="text-violet-400">Hub</span>
          </span>
        </a>

        <nav
          aria-label="Основная навигация"
          className="hidden md:flex items-center gap-6 text-sm font-medium text-slate-400"
        >
          <a
            href="#pricing"
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            Тарифы
          </a>
          <a
            href="#check-key"
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            Проверить ключ
          </a>
          <button
            type="button"
            onClick={onOpenOrders}
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm tabular-nums"
          >
            {orderCount > 0 ? `Заказы (${orderCount})` : 'Заказы'}
          </button>
          <button
            type="button"
            onClick={onOpenAdmin}
            className="inline-flex items-center gap-1.5 whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            <Shield className="h-3.5 w-3.5 text-violet-400" aria-hidden="true" />
            Админка
          </button>
        </nav>

        <div className="flex items-center gap-2 shrink-0">
          <button
            type="button"
            onClick={onOpenAdmin}
            aria-label="Открыть админ-панель"
            className="md:hidden inline-flex h-9 w-9 items-center justify-center rounded-lg border border-white/10 bg-[#141022] hover:border-violet-400/45 text-slate-200 cursor-pointer transition-colors shrink-0"
          >
            <Shield className="h-4 w-4 text-violet-400" aria-hidden="true" />
          </button>

          <button
            type="button"
            onClick={onOpenCart}
            aria-label={cartCount > 0 ? `Открыть корзину (${cartCount})` : 'Открыть корзину'}
            className="relative inline-flex h-9 items-center justify-center gap-1.5 rounded-lg border border-white/10 bg-[#141022] hover:border-violet-400/45 px-3 text-sm font-medium text-slate-200 transition-colors duration-150 whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400 tabular-nums"
          >
            <ShoppingCart className="h-4 w-4 text-violet-400" aria-hidden="true" />
            <span className="hidden sm:inline">{cartCount > 0 ? `Корзина (${cartCount})` : 'Корзина'}</span>
            {cartCount > 0 && (
              <span className="sm:hidden text-xs font-semibold text-violet-400">{cartCount}</span>
            )}
          </button>

          <button
            type="button"
            onClick={onCopyScript}
            className={`inline-flex h-9 items-center justify-center gap-1.5 rounded-lg border px-3 sm:px-3.5 text-sm font-semibold transition-colors duration-150 whitespace-nowrap shrink-0 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-violet-400 ${
              scriptCopied
                ? 'border-emerald-500/60 bg-emerald-500/15 text-emerald-300'
                : 'border-violet-400/70 bg-violet-500/12 hover:bg-violet-500/22 text-violet-300'
            }`}
          >
            {scriptCopied ? (
              <>
                <Check className="h-4 w-4" aria-hidden="true" />
                <span>Скопировано</span>
              </>
            ) : (
              <>
                <Code2 className="h-4 w-4" aria-hidden="true" />
                <span className="hidden sm:inline">Копировать /Exec</span>
                <span className="sm:hidden">/Exec</span>
              </>
            )}
          </button>
        </div>
      </div>
    </header>
  );
}
