import { Check, Code2, Globe, MessageSquare, Shield, ShoppingCart, User } from 'lucide-react';
import { DISCORD_INVITE_URL } from '../utils/store';

interface HeaderProps {
  cartCount: number;
  orderCount: number;
  onOpenCart: () => void;
  onOpenOrders: () => void;
  onOpenProfile: () => void;
  lang: 'en' | 'ru';
  onToggleLang: () => void;
}

export function Header({
  cartCount,
  orderCount,
  onOpenCart,
  onOpenOrders,
  onOpenProfile,
  lang,
  onToggleLang,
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
          aria-label={lang === 'ru' ? 'Основная навигация' : 'Main Navigation'}
          className="hidden md:flex items-center gap-6 text-sm font-medium text-slate-400"
        >
          <a
            href="#pricing"
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            {lang === 'ru' ? 'Тарифы' : 'Pricing'}
          </a>
          <a
            href="#check-key"
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            {lang === 'ru' ? 'Проверить ключ' : 'Key Status'}
          </a>
          <a
            href="#faq"
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            {lang === 'ru' ? 'Вопросы' : 'FAQ'}
          </a>
          <button
            type="button"
            onClick={onOpenOrders}
            className="whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm tabular-nums"
          >
            {orderCount > 0 ? (lang === 'ru' ? `Заказы (${orderCount})` : `Orders (${orderCount})`) : (lang === 'ru' ? 'Заказы' : 'Orders')}
          </button>
          <a
            href={DISCORD_INVITE_URL}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-1.5 whitespace-nowrap shrink-0 hover:text-violet-300 transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-violet-400 rounded-sm"
          >
            <MessageSquare className="h-3.5 w-3.5 text-indigo-400" aria-hidden="true" />
            Discord
          </a>
        </nav>

        {/* Right to left order: Profile, Cart, Language Toggle */}
        <div className="flex items-center gap-2.5 shrink-0">
          {/* Language toggle */}
          <button
            type="button"
            onClick={onToggleLang}
            aria-label={lang === 'ru' ? 'Переключить язык' : 'Switch Language'}
            className="inline-flex h-9 items-center justify-center gap-1.5 rounded-lg border border-white/10 bg-[#141022] hover:border-violet-400/45 px-3 text-xs font-bold text-slate-300 hover:text-white cursor-pointer transition-colors shrink-0"
          >
            <Globe className="h-3.5 w-3.5 text-violet-400" />
            <span>{lang === 'ru' ? 'RU' : 'EN'}</span>
          </button>

          {/* Cart button */}
          <button
            type="button"
            onClick={onOpenCart}
            aria-label={
              lang === 'ru'
                ? cartCount > 0
                  ? `Корзина (${cartCount})`
                  : 'Корзина'
                : cartCount > 0
                ? `Cart (${cartCount})`
                : 'Cart'
            }
            className="relative inline-flex h-9 items-center justify-center gap-1.5 rounded-lg border border-white/10 bg-[#141022] hover:border-violet-400/45 px-3 text-sm font-medium text-slate-200 transition-colors duration-150 whitespace-nowrap shrink-0 cursor-pointer tabular-nums"
          >
            <ShoppingCart className="h-4 w-4 text-violet-400" aria-hidden="true" />
            <span className="hidden sm:inline">{cartCount > 0 ? (lang === 'ru' ? `Корзина (${cartCount})` : `Cart (${cartCount})`) : (lang === 'ru' ? 'Корзина' : 'Cart')}</span>
            {cartCount > 0 && (
              <span className="sm:hidden text-xs font-semibold text-violet-400">{cartCount}</span>
            )}
          </button>

          {/* Profile button */}
          <button
            type="button"
            onClick={onOpenProfile}
            aria-label={lang === 'ru' ? 'Профиль' : 'User Profile'}
            className="inline-flex h-9 items-center justify-center gap-1.5 rounded-lg border border-violet-400/35 bg-violet-500/10 hover:bg-violet-500/20 px-3 text-sm font-semibold text-violet-200 cursor-pointer transition-colors shrink-0"
          >
            <User className="h-4 w-4 text-violet-400" aria-hidden="true" />
            <span className="hidden sm:inline">{lang === 'ru' ? 'Профиль' : 'Profile'}</span>
          </button>
        </div>
      </div>
    </header>
  );
}
