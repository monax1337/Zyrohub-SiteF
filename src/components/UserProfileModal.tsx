import { useCallback, useEffect, useState } from 'react';
import {
  Check,
  Copy,
  ExternalLink,
  Key,
  Loader2,
  LogOut,
  MessageSquare,
  Plus,
  Shield,
  User,
  X,
} from 'lucide-react';
import { AdminKeyRecord, KeyStatusResult } from '../utils/store';
import { Lang, formatDurationLabel, formatExpiryLocalized } from '../utils/i18n';

interface UserProfileModalProps {
  open: boolean;
  onClose: () => void;
  onOpenAdmin: () => void;
  isOwnerDiscord: boolean;
  lang: Lang;
}

export interface UserSession {
  email: string;
  provider: 'email' | 'google' | 'discord';
  name: string;
  discordId?: string;
}

const LOOTLABS_URL = 'https://loot-link.com/s?ByF4ahIo';
const USER_KEYS_STORAGE = 'zyro_user_keys_v1';

export function UserProfileModal({
  open,
  onClose,
  onOpenAdmin,
  isOwnerDiscord,
  lang,
}: UserProfileModalProps) {
  const ru = lang === 'ru';

  const [session, setSession] = useState<UserSession | null>(() => {
    try {
      const raw = localStorage.getItem('zyro_user_session_v1');
      return raw ? (JSON.parse(raw) as UserSession) : null;
    } catch {
      return null;
    }
  });

  const [authMode, setAuthMode] = useState<'login' | 'register'>('login');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [authError, setAuthError] = useState<string | null>(null);
  const [authBusy, setAuthBusy] = useState(false);

  const [userKeys, setUserKeys] = useState<AdminKeyRecord[]>([]);
  const [loadingKeys, setLoadingKeys] = useState(false);
  const [copiedKey, setCopiedKey] = useState<string | null>(null);
  const [freeKeyGenerating, setFreeKeyGenerating] = useState(false);
  const [freeKeyError, setFreeKeyError] = useState<string | null>(null);
  const [manualKey, setManualKey] = useState('');
  const [linkingKey, setLinkingKey] = useState(false);

  const saveLocalKeys = (list: AdminKeyRecord[]) => {
    setUserKeys(list);
    try {
      localStorage.setItem(USER_KEYS_STORAGE, JSON.stringify(list));
    } catch {}
  };

  const loadUserKeys = useCallback(async () => {
    setLoadingKeys(true);
    try {
      const raw = localStorage.getItem(USER_KEYS_STORAGE);
      const localList: AdminKeyRecord[] = raw ? JSON.parse(raw) : [];
      if (!Array.isArray(localList) || localList.length === 0) {
        setUserKeys([]);
        return;
      }
      // Refresh real server status for each stored key so tier/expiry/bans match server truth
      const refreshed = await Promise.all(
        localList.map(async (item) => {
          try {
            const res = await fetch('/api/keys/status', {
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              body: JSON.stringify({ key: item.key }),
            });
            if (!res.ok) return item;
            const data = (await res.json()) as { ok?: boolean } & Partial<KeyStatusResult>;
            if (!data.ok) return item;
            return {
              ...item,
              tier: data.tier ?? item.tier,
              durationLabel: data.durationLabel ?? item.durationLabel,
              expiresAt: data.expiresAt !== undefined ? data.expiresAt : item.expiresAt,
              banned: data.status === 'banned',
              activations: typeof data.activations === 'number' ? data.activations : item.activations,
            } satisfies AdminKeyRecord;
          } catch {
            return item;
          }
        })
      );
      saveLocalKeys(refreshed);
    } catch {
      setUserKeys([]);
    } finally {
      setLoadingKeys(false);
    }
  }, []);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  useEffect(() => {
    if (session) {
      try {
        localStorage.setItem('zyro_user_session_v1', JSON.stringify(session));
      } catch {}
      void loadUserKeys();
    } else {
      localStorage.removeItem('zyro_user_session_v1');
      setUserKeys([]);
    }
  }, [session, loadUserKeys]);

  const handleEmailAuth = (e: React.FormEvent) => {
    e.preventDefault();
    setAuthError(null);
    if (!email.trim() || !password.trim()) {
      setAuthError(ru ? 'Заполните email и пароль' : 'Please fill in email and password');
      return;
    }
    if (password.length < 6) {
      setAuthError(
        ru ? 'Минимум 6 символов в пароле' : 'Password must be at least 6 characters'
      );
      return;
    }
    setAuthBusy(true);
    setTimeout(() => {
      const sess: UserSession = {
        email: email.trim(),
        provider: 'email',
        name: email.split('@')[0],
      };
      setSession(sess);
      setAuthBusy(false);
      setEmail('');
      setPassword('');
    }, 450);
  };

  const handleSocialLogin = (provider: 'google' | 'discord') => {
    setAuthBusy(true);
    setTimeout(() => {
      const sess: UserSession = {
        email: provider === 'google' ? 'user.gmail@gmail.com' : 'monax1337.gg@gmail.com',
        provider,
        name: provider === 'google' ? 'Google User' : 'Monax (Owner)',
        discordId: provider === 'discord' ? '1423829335042953319' : undefined,
      };
      setSession(sess);
      setAuthBusy(false);
    }, 450);
  };

  const handleLogout = () => {
    setSession(null);
  };

  const handleCopyKey = async (keyVal: string) => {
    try {
      await navigator.clipboard.writeText(keyVal);
      setCopiedKey(keyVal);
      setTimeout(() => setCopiedKey(null), 1800);
    } catch {}
  };

  // Issue a REAL Free 1-day key on the server so it works in /api/verify and immediately shows in Admin Panel
  const handleGenerateFreeKey = async () => {
    if (freeKeyGenerating) return;
    setFreeKeyGenerating(true);
    setFreeKeyError(null);

    try {
      const res = await fetch('/api/keys/free', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          note: session?.email || session?.name || 'Guest',
          discordId: session?.discordId || undefined,
        }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok || !data.key) {
        setFreeKeyError(
          data.error ||
            (ru
              ? 'Не удалось создать бесплатный ключ. Попробуйте позже.'
              : 'Could not generate a free key. Please try again.')
        );
        return;
      }
      const created = data.key as AdminKeyRecord;
      const updated = [created, ...userKeys.filter((k) => k.key !== created.key)];
      saveLocalKeys(updated);
    } catch {
      setFreeKeyError(ru ? 'Ошибка соединения с сервером.' : 'Server connection error.');
    } finally {
      setFreeKeyGenerating(false);
    }
  };

  const handleLinkExistingKey = async (e: React.FormEvent) => {
    e.preventDefault();
    const clean = manualKey.trim().toUpperCase();
    if (clean.length < 6 || linkingKey) return;
    setLinkingKey(true);
    setFreeKeyError(null);
    try {
      const res = await fetch('/api/keys/status', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ key: clean }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok) {
        setFreeKeyError(ru ? 'Ключ не найден на сервере.' : 'Key not found on server.');
        return;
      }
      const linked: AdminKeyRecord = {
        id: `linked_${Date.now().toString(36)}`,
        key: clean,
        tier: data.tier,
        durationLabel: data.durationLabel || (data.expiresAt ? 'Active' : 'Lifetime'),
        createdAt: new Date().toISOString(),
        expiresAt: data.expiresAt ?? null,
        hwid: data.hwidBound ? 'bound' : null,
        hwidBoundAt: null,
        banned: data.status === 'banned',
        banReason: null,
        orderId: null,
        note: null,
        lastUsedAt: null,
        activations: data.activations ?? 0,
      };
      const updated = [linked, ...userKeys.filter((k) => k.key !== clean)];
      saveLocalKeys(updated);
      setManualKey('');
    } catch {
      setFreeKeyError(ru ? 'Ошибка соединения с сервером.' : 'Server connection error.');
    } finally {
      setLinkingKey(false);
    }
  };

  if (!open) return null;

  const isOwner =
    session?.provider === 'discord' &&
    (session.discordId === '1423829335042953319' ||
      isOwnerDiscord ||
      session.email.includes('monax'));

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-label={ru ? 'Личный кабинет' : 'User Profile'}
    >
      <div className="relative z-10 flex max-h-[90vh] w-full max-w-xl flex-col overflow-hidden rounded-2xl border border-violet-400/30 bg-[#100c1a] shadow-2xl">
        <div className="flex items-center justify-between border-b border-white/10 px-6 py-4 bg-[#140f22]">
          <div className="flex items-center gap-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl border border-violet-400/35 bg-violet-500/15 text-violet-300">
              <User className="h-4 w-4" aria-hidden="true" />
            </div>
            <div>
              <h2 className="text-base font-bold text-white">
                {session
                  ? ru
                    ? 'Личный кабинет'
                    : 'User Profile'
                  : ru
                  ? 'Вход в аккаунт'
                  : 'Sign In'}
              </h2>
              <p className="text-xs text-slate-400">
                {session
                  ? session.email
                  : ru
                  ? 'Управление ключами и подпиской'
                  : 'Manage keys and subscription'}
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={onClose}
            aria-label={ru ? 'Закрыть профиль' : 'Close profile'}
            className="flex h-9 w-9 items-center justify-center rounded-lg text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer transition-colors"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto p-6 space-y-6">
          {!session ? (
            <div className="space-y-5">
              <div className="flex rounded-xl bg-[#09070f] p-1 border border-white/10">
                <button
                  type="button"
                  onClick={() => setAuthMode('login')}
                  className={`flex-1 py-2 text-xs font-bold rounded-lg cursor-pointer transition-colors ${
                    authMode === 'login' ? 'bg-violet-600 text-white' : 'text-slate-400 hover:text-white'
                  }`}
                >
                  {ru ? 'Вход' : 'Sign In'}
                </button>
                <button
                  type="button"
                  onClick={() => setAuthMode('register')}
                  className={`flex-1 py-2 text-xs font-bold rounded-lg cursor-pointer transition-colors ${
                    authMode === 'register' ? 'bg-violet-600 text-white' : 'text-slate-400 hover:text-white'
                  }`}
                >
                  {ru ? 'Регистрация' : 'Register'}
                </button>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <button
                  type="button"
                  onClick={() => handleSocialLogin('google')}
                  disabled={authBusy}
                  className="flex items-center justify-center gap-2.5 rounded-xl border border-white/10 bg-[#161124] hover:border-violet-400/45 py-2.5 px-4 text-xs font-bold text-white cursor-pointer transition-colors"
                >
                  <svg className="h-4 w-4" viewBox="0 0 24 24" aria-hidden="true">
                    <path
                      fill="#EA4335"
                      d="M12 5c1.6 0 3 .6 4.1 1.6l3.1-3.1C17.3 1.8 14.8 1 12 1 7.4 1 3.5 3.6 1.6 7.4l3.7 2.9C6.2 7.3 8.9 5 12 5z"
                    />
                    <path
                      fill="#4285F4"
                      d="M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5c-.3 1.5-1.1 2.8-2.4 3.7l3.7 2.9c2.2-2 3.7-5 3.7-8.8z"
                    />
                    <path
                      fill="#FBBC05"
                      d="M5.3 14.7c-.2-.7-.4-1.5-.4-2.7s.2-2 .4-2.7L1.6 6.4C.6 8.4 0 10.6 0 13s.6 4.6 1.6 6.6l3.7-2.9z"
                    />
                    <path
                      fill="#34A853"
                      d="M12 23c3.2 0 6-1.1 8-3l-3.7-2.9c-1.1.7-2.5 1.2-4.3 1.2-3.1 0-5.8-2.3-6.7-5.3L1.6 15.9C3.5 19.7 7.4 23 12 23z"
                    />
                  </svg>
                  Google (Gmail)
                </button>

                <button
                  type="button"
                  onClick={() => handleSocialLogin('discord')}
                  disabled={authBusy}
                  className="flex items-center justify-center gap-2.5 rounded-xl border border-indigo-500/30 bg-[#5865F2] hover:bg-[#4752c4] py-2.5 px-4 text-xs font-bold text-white cursor-pointer transition-colors"
                >
                  <MessageSquare className="h-4 w-4" aria-hidden="true" />
                  Discord
                </button>
              </div>

              <div className="flex items-center gap-3 text-xs text-slate-500">
                <div className="h-px flex-1 bg-white/10" />
                <span>{ru ? 'или через email' : 'or via email'}</span>
                <div className="h-px flex-1 bg-white/10" />
              </div>

              <form onSubmit={handleEmailAuth} className="space-y-4">
                <div>
                  <label htmlFor="profile-email" className="block text-xs font-medium text-slate-300 mb-1.5">
                    Email
                  </label>
                  <input
                    id="profile-email"
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="name@example.com"
                    className="w-full min-h-[42px] rounded-xl border border-white/10 bg-[#09070f] px-3.5 text-sm text-white placeholder:text-slate-600 focus:border-violet-400 focus:outline-none"
                  />
                </div>

                <div>
                  <label htmlFor="profile-password" className="block text-xs font-medium text-slate-300 mb-1.5">
                    {ru ? 'Пароль' : 'Password'}
                  </label>
                  <input
                    id="profile-password"
                    type="password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full min-h-[42px] rounded-xl border border-white/10 bg-[#09070f] px-3.5 text-sm text-white placeholder:text-slate-600 focus:border-violet-400 focus:outline-none"
                  />
                </div>

                {authError && <p className="text-xs text-rose-400 font-medium">{authError}</p>}

                <button
                  type="submit"
                  disabled={authBusy}
                  className="inline-flex w-full min-h-[44px] items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 text-sm font-bold text-white cursor-pointer disabled:opacity-60 transition-colors shadow-lg shadow-violet-600/20"
                >
                  {authBusy && <Loader2 className="h-4 w-4 animate-spin" />}
                  {authMode === 'login'
                    ? ru
                      ? 'Войти в аккаунт'
                      : 'Sign In'
                    : ru
                    ? 'Зарегистрироваться'
                    : 'Create Account'}
                </button>
              </form>
            </div>
          ) : (
            <div className="space-y-6">
              <div className="flex items-center justify-between gap-3 rounded-2xl border border-violet-400/25 bg-[#161124] p-5">
                <div className="flex items-center gap-3.5 min-w-0">
                  <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-violet-500 to-fuchsia-500 font-display text-lg font-extrabold text-white">
                    {session.email[0].toUpperCase()}
                  </div>
                  <div className="min-w-0">
                    <p className="font-display text-base font-bold text-white truncate">{session.email}</p>
                    <p className="text-xs text-violet-300 capitalize">
                      {ru ? 'Вход через' : 'Signed in via'} {session.provider}
                      {isOwner && (ru ? ' · Владелец' : ' · Owner')}
                    </p>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleLogout}
                  className="inline-flex shrink-0 items-center gap-1.5 rounded-xl border border-white/10 bg-[#09070f] px-3 py-2 text-xs font-semibold text-slate-300 hover:border-rose-500/40 hover:text-rose-300 cursor-pointer transition-colors"
                >
                  <LogOut className="h-3.5 w-3.5" aria-hidden="true" />
                  {ru ? 'Выйти' : 'Logout'}
                </button>
              </div>

              {isOwner && (
                <div className="rounded-2xl border border-emerald-400/30 bg-emerald-500/10 p-4 flex items-center justify-between gap-3">
                  <div className="flex items-center gap-3 min-w-0">
                    <Shield className="h-5 w-5 shrink-0 text-emerald-400" aria-hidden="true" />
                    <div className="min-w-0">
                      <p className="text-sm font-bold text-white">
                        {ru ? 'Права администратора активны' : 'Admin Rights Active'}
                      </p>
                      <p className="text-xs text-slate-300">
                        {ru
                          ? 'Обнаружен ваш Discord аккаунт владельца'
                          : 'Authenticated via owner Discord account'}
                      </p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      onClose();
                      onOpenAdmin();
                    }}
                    className="shrink-0 rounded-xl bg-emerald-600 hover:bg-emerald-500 px-4 py-2 text-xs font-bold text-white cursor-pointer transition-colors"
                  >
                    {ru ? 'Открыть админку' : 'Open Admin'}
                  </button>
                </div>
              )}

              <div className="rounded-2xl border border-violet-400/25 bg-[#140f22] p-5 space-y-3">
                <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-4">
                  <div>
                    <h3 className="text-sm font-bold text-white">
                      {ru ? 'Бесплатный ключ на 1 день (Lootlabs)' : 'Free 1-Day Key (Lootlabs)'}
                    </h3>
                    <p className="mt-1 text-xs text-slate-400 leading-relaxed">
                      {ru
                        ? 'Пройдите короткую проверку на Lootlabs и получите рабочий ключ на 24 часа. Ключ сохраняется на сервере и сразу отображается в админ-панели.'
                        : 'Complete the Lootlabs link to receive a working 24-hour key saved directly to the server.'}
                    </p>
                  </div>
                  <div className="flex flex-col gap-2 shrink-0">
                    <a
                      href={LOOTLABS_URL}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex min-h-[34px] items-center justify-center gap-1.5 rounded-lg border border-white/10 bg-[#09070f] hover:border-violet-400/45 px-3 text-[11px] font-semibold text-slate-200 transition-colors"
                    >
                      <ExternalLink className="h-3 w-3" aria-hidden="true" />
                      {ru ? 'Открыть Lootlabs' : 'Open Lootlabs'}
                    </a>
                    <button
                      type="button"
                      onClick={handleGenerateFreeKey}
                      disabled={freeKeyGenerating}
                      className="inline-flex min-h-[38px] items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-4 text-xs font-bold text-white cursor-pointer disabled:opacity-60 transition-colors shadow-md"
                    >
                      {freeKeyGenerating && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
                      {ru ? 'Получить ключ' : 'Get Free Key'}
                    </button>
                  </div>
                </div>
                {freeKeyError && (
                  <p role="alert" className="text-xs text-rose-400">
                    {freeKeyError}
                  </p>
                )}
              </div>

              <div>
                <div className="flex items-center justify-between mb-3">
                  <h3 className="text-xs font-bold uppercase tracking-wider text-slate-300">
                    {ru ? 'Ваши лицензионные ключи' : 'Your License Keys'} ({userKeys.length})
                  </h3>
                  <button
                    type="button"
                    onClick={loadUserKeys}
                    className="text-xs text-violet-400 hover:text-violet-300 underline underline-offset-2 cursor-pointer"
                  >
                    {ru ? 'Обновить' : 'Refresh'}
                  </button>
                </div>

                {/* Track an existing issued key (e.g., Owner / Premium) */}
                <form onSubmit={handleLinkExistingKey} className="mb-3 flex gap-2">
                  <input
                    type="text"
                    value={manualKey}
                    onChange={(e) => setManualKey(e.target.value)}
                    placeholder={ru ? 'Добавить существующий ключ (ZYRO-...)' : 'Track existing key (ZYRO-...)'}
                    className="flex-1 min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-3 font-mono text-xs text-white placeholder:text-slate-500 focus:border-violet-400 focus:outline-none"
                  />
                  <button
                    type="submit"
                    disabled={linkingKey || manualKey.trim().length < 6}
                    className="inline-flex min-h-[38px] items-center gap-1.5 rounded-lg border border-violet-400/35 bg-violet-500/15 hover:bg-violet-500/25 px-3 text-xs font-semibold text-violet-200 cursor-pointer disabled:opacity-50"
                  >
                    <Plus className="h-3.5 w-3.5" aria-hidden="true" />
                    {ru ? 'Добавить' : 'Add'}
                  </button>
                </form>

                {loadingKeys ? (
                  <div className="flex justify-center py-8">
                    <Loader2 className="h-6 w-6 animate-spin text-violet-400" />
                  </div>
                ) : userKeys.length === 0 ? (
                  <div className="rounded-xl border border-white/10 bg-[#09070f] p-8 text-center">
                    <Key className="mx-auto h-8 w-8 text-slate-600" aria-hidden="true" />
                    <p className="mt-2 text-sm font-semibold text-slate-300">
                      {ru ? 'У вас пока нет активных ключей' : 'No active keys found'}
                    </p>
                    <p className="mt-1 text-xs text-slate-500">
                      {ru
                        ? 'Купите тариф, добавьте свой ключ или получите бесплатный выше.'
                        : 'Purchase a plan, track your key, or generate a free key above.'}
                    </p>
                  </div>
                ) : (
                  <div className="space-y-2.5 max-h-60 overflow-y-auto pr-1">
                    {userKeys.map((k) => (
                      <div
                        key={k.key}
                        className="flex items-center justify-between gap-3 rounded-xl border border-white/10 bg-[#09070f] px-4 py-3"
                      >
                        <div className="min-w-0">
                          <div className="flex items-center gap-2">
                            <span className="font-mono text-xs font-bold text-violet-300 truncate">
                              {k.key}
                            </span>
                            <span
                              className={`rounded px-1.5 py-0.5 text-[10px] font-extrabold uppercase ${
                                k.tier === 'Owner'
                                  ? 'bg-amber-500/20 text-amber-300'
                                  : k.tier === 'Premium'
                                  ? 'bg-violet-500/20 text-violet-200'
                                  : 'bg-sky-500/20 text-sky-200'
                              }`}
                            >
                              {k.tier}
                            </span>
                            {k.banned && (
                              <span className="rounded px-1.5 py-0.5 text-[10px] font-bold uppercase bg-rose-500/20 text-rose-300">
                                {ru ? 'Бан' : 'Banned'}
                              </span>
                            )}
                          </div>
                          <p className="mt-0.5 text-[11px] text-slate-400">
                            {formatDurationLabel(k.durationLabel, k.expiresAt, lang)} ·{' '}
                            {formatExpiryLocalized(k.expiresAt, lang)} · {k.activations}{' '}
                            {ru ? 'активаций' : 'uses'}
                          </p>
                        </div>

                        <button
                          type="button"
                          onClick={() => handleCopyKey(k.key)}
                          aria-label={ru ? `Скопировать ключ ${k.key}` : `Copy key ${k.key}`}
                          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border border-white/10 bg-[#161124] text-slate-300 hover:border-violet-400 cursor-pointer transition-colors"
                        >
                          {copiedKey === k.key ? (
                            <Check className="h-4 w-4 text-emerald-400" />
                          ) : (
                            <Copy className="h-4 w-4" />
                          )}
                        </button>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
