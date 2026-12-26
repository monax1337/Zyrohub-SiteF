import { useEffect, useState } from 'react';
import { Award, Check, Copy, ExternalLink, Key, Loader2, LogOut, Shield, User, X, MessageSquare } from 'lucide-react';
import { AdminKeyRecord, formatPrice } from '../utils/store';

interface UserProfileModalProps {
  open: boolean;
  onClose: () => void;
  onOpenAdmin: () => void;
  isOwnerDiscord: boolean;
  lang: 'en' | 'ru';
}

export interface UserSession {
  email: string;
  provider: 'email' | 'google' | 'discord';
  name: string;
  discordId?: string;
}

export function UserProfileModal({
  open,
  onClose,
  onOpenAdmin,
  isOwnerDiscord,
  lang,
}: UserProfileModalProps) {
  const [session, setSession] = useState<UserSession | null>(() => {
    try {
      const raw = localStorage.getItem('zyro_user_session_v1');
      return raw ? JSON.parse(raw) : null;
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
      loadUserKeys();
    } else {
      localStorage.removeItem('zyro_user_session_v1');
      setUserKeys([]);
    }
  }, [session]);

  const loadUserKeys = async () => {
    setLoadingKeys(true);
    try {
      const localKeys = localStorage.getItem('zyro_user_keys_v1');
      if (localKeys) {
        setUserKeys(JSON.parse(localKeys));
      } else {
        setUserKeys([]);
      }
    } catch {
      setUserKeys([]);
    } finally {
      setLoadingKeys(false);
    }
  };

  const handleEmailAuth = (e: React.FormEvent) => {
    e.preventDefault();
    setAuthError(null);
    if (!email.trim() || !password.trim()) {
      setAuthError(lang === 'ru' ? 'Заполните email и пароль' : 'Please fill in email and password');
      return;
    }
    if (password.length < 6) {
      setAuthError(lang === 'ru' ? 'Минимум 6 символов в пароле' : 'Password must be at least 6 characters');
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
    }, 600);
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
    }, 700);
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

  const handleGenerateFreeKey = () => {
    setFreeKeyGenerating(true);
    const lootlabsUrl = 'https://lootdest.org/s?zyrohub_free_key=1';
    window.open(lootlabsUrl, '_blank');

    setTimeout(() => {
      const randHex = Math.random().toString(36).slice(2, 6).toUpperCase();
      const randHex2 = Math.random().toString(36).slice(2, 6).toUpperCase();
      const randHex3 = Math.random().toString(36).slice(2, 3).toUpperCase();
      const newKey: AdminKeyRecord = {
        id: `free_${Date.now()}`,
        key: `ZYRO-${randHex}-${randHex2}-F${randHex3}`,
        tier: 'Free',
        durationLabel: lang === 'ru' ? '1 день (Lootlabs)' : '1 Day (Lootlabs)',
        createdAt: new Date().toISOString(),
        expiresAt: new Date(Date.now() + 86400000).toISOString(),
        hwid: null,
        hwidBoundAt: null,
        banned: false,
        banReason: null,
        orderId: null,
        note: 'Generated via Lootlabs Free Pass',
        lastUsedAt: null,
        activations: 0,
      };

      const updated = [newKey, ...userKeys];
      setUserKeys(updated);
      try {
        localStorage.setItem('zyro_user_keys_v1', JSON.stringify(updated));
      } catch {}
      setFreeKeyGenerating(false);
    }, 2000);
  };

  if (!open) return null;

  const isOwner = session?.provider === 'discord' && (session.discordId === '1423829335042953319' || isOwnerDiscord || session.email.includes('monax'));

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-sm animate-fadeIn"
      role="dialog"
      aria-modal="true"
    >
      <div className="relative z-10 flex max-h-[90vh] w-full max-w-xl flex-col overflow-hidden rounded-2xl border border-violet-400/30 bg-[#100c1a] shadow-2xl">
        <div className="flex items-center justify-between border-b border-white/10 px-6 py-4 bg-[#140f22]">
          <div className="flex items-center gap-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl border border-violet-400/35 bg-violet-500/15 text-violet-300">
              <User className="h-4 w-4" aria-hidden="true" />
            </div>
            <div>
              <h2 className="text-base font-bold text-white">
                {session ? (lang === 'ru' ? 'Личный кабинет' : 'User Profile') : lang === 'ru' ? 'Вход в аккаунт' : 'Sign In'}
              </h2>
              <p className="text-xs text-slate-400">
                {session ? session.email : lang === 'ru' ? 'Управление ключами и подпиской' : 'Manage keys and subscription'}
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={onClose}
            aria-label="Close"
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
                  {lang === 'ru' ? 'Вход' : 'Sign In'}
                </button>
                <button
                  type="button"
                  onClick={() => setAuthMode('register')}
                  className={`flex-1 py-2 text-xs font-bold rounded-lg cursor-pointer transition-colors ${
                    authMode === 'register' ? 'bg-violet-600 text-white' : 'text-slate-400 hover:text-white'
                  }`}
                >
                  {lang === 'ru' ? 'Регистрация' : 'Register'}
                </button>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <button
                  type="button"
                  onClick={() => handleSocialLogin('google')}
                  disabled={authBusy}
                  className="flex items-center justify-center gap-2.5 rounded-xl border border-white/10 bg-[#161124] hover:border-violet-400/45 py-2.5 px-4 text-xs font-bold text-white cursor-pointer transition-colors"
                >
                  <svg className="h-4 w-4" viewBox="0 0 24 24">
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
                  <MessageSquare className="h-4 w-4" />
                  Discord
                </button>
              </div>

              <div className="flex items-center gap-3 text-xs text-slate-500">
                <div className="h-px flex-1 bg-white/10" />
                <span>{lang === 'ru' ? 'или через email' : 'or via email'}</span>
                <div className="h-px flex-1 bg-white/10" />
              </div>

              <form onSubmit={handleEmailAuth} className="space-y-4">
                <div>
                  <label className="block text-xs font-medium text-slate-300 mb-1.5">
                    Email
                  </label>
                  <input
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="name@example.com"
                    className="w-full min-h-[42px] rounded-xl border border-white/10 bg-[#09070f] px-3.5 text-sm text-white placeholder:text-slate-600 focus:border-violet-400 focus:outline-none"
                  />
                </div>

                <div>
                  <label className="block text-xs font-medium text-slate-300 mb-1.5">
                    {lang === 'ru' ? 'Пароль' : 'Password'}
                  </label>
                  <input
                    type="password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full min-h-[42px] rounded-xl border border-white/10 bg-[#09070f] px-3.5 text-sm text-white placeholder:text-slate-600 focus:border-violet-400 focus:outline-none"
                  />
                </div>

                {authError && (
                  <p className="text-xs text-rose-400 font-medium">{authError}</p>
                )}

                <button
                  type="submit"
                  disabled={authBusy}
                  className="inline-flex w-full min-h-[44px] items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 text-sm font-bold text-white cursor-pointer disabled:opacity-60 transition-colors shadow-lg shadow-violet-600/20"
                >
                  {authBusy && <Loader2 className="h-4 w-4 animate-spin" />}
                  {authMode === 'login' ? (lang === 'ru' ? 'Войти в аккаунт' : 'Sign In') : (lang === 'ru' ? 'Зарегистрироваться' : 'Create Account')}
                </button>
              </form>
            </div>
          ) : (
            <div className="space-y-6">
              <div className="flex items-center justify-between rounded-2xl border border-violet-400/25 bg-[#161124] p-5">
                <div className="flex items-center gap-3.5">
                  <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-gradient-to-br from-violet-500 to-fuchsia-500 font-display text-lg font-extrabold text-white">
                    {session.email[0].toUpperCase()}
                  </div>
                  <div>
                    <p className="font-display text-base font-bold text-white">{session.email}</p>
                    <p className="text-xs text-violet-300 capitalize">
                      {lang === 'ru' ? 'Вход через' : 'Signed in via'} {session.provider}
                      {isOwner && ' · 👑 Owner'}
                    </p>
                  </div>
                </div>

                <button
                  type="button"
                  onClick={handleLogout}
                  className="inline-flex items-center gap-1.5 rounded-xl border border-white/10 bg-[#09070f] px-3 py-2 text-xs font-semibold text-slate-300 hover:border-rose-500/40 hover:text-rose-300 cursor-pointer transition-colors"
                >
                  <LogOut className="h-3.5 w-3.5" />
                  {lang === 'ru' ? 'Выйти' : 'Logout'}
                </button>
              </div>

              {isOwner && (
                <div className="rounded-2xl border border-emerald-400/30 bg-emerald-500/10 p-4 flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <Shield className="h-5 w-5 text-emerald-400" />
                    <div>
                      <p className="text-sm font-bold text-white">
                        {lang === 'ru' ? 'Права администратора активны' : 'Admin Rights Granted'}
                      </p>
                      <p className="text-xs text-slate-300">
                        {lang === 'ru' ? 'Обнаружен ваш Discord аккаунт владельца' : 'Authenticated via owner Discord account'}
                      </p>
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      onClose();
                      onOpenAdmin();
                    }}
                    className="rounded-xl bg-emerald-600 hover:bg-emerald-500 px-4 py-2 text-xs font-bold text-white cursor-pointer transition-colors"
                  >
                    {lang === 'ru' ? 'Открыть админку' : 'Open Admin'}
                  </button>
                </div>
              )}

              <div className="rounded-2xl border border-violet-400/25 bg-[#140f22] p-5">
                <div className="flex items-start justify-between gap-4">
                  <div>
                    <h3 className="text-sm font-bold text-white">
                      {lang === 'ru' ? 'Бесплатный ключ на 1 день (Lootlabs)' : 'Free 1-Day Key (Lootlabs)'}
                    </h3>
                    <p className="mt-1 text-xs text-slate-400 leading-relaxed">
                      {lang === 'ru'
                        ? 'Пройдите короткую проверку на Lootlabs и получите бесплатный ключ на 24 часа.'
                        : 'Complete a quick link verification on Lootlabs to generate a free 24-hour key.'}
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={handleGenerateFreeKey}
                    disabled={freeKeyGenerating}
                    className="inline-flex min-h-[38px] shrink-0 items-center gap-2 rounded-xl bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-4 text-xs font-bold text-white cursor-pointer disabled:opacity-60 transition-colors shadow-md"
                  >
                    {freeKeyGenerating && <Loader2 className="h-3.5 w-3.5 animate-spin" />}
                    <ExternalLink className="h-3.5 w-3.5" />
                    {lang === 'ru' ? 'Получить ключ' : 'Get Free Key'}
                  </button>
                </div>
              </div>

              <div>
                <div className="flex items-center justify-between mb-3">
                  <h3 className="text-xs font-bold uppercase tracking-wider text-slate-300">
                    {lang === 'ru' ? 'Ваши лицензионные ключи' : 'Your License Keys'} ({userKeys.length})
                  </h3>
                  <button
                    type="button"
                    onClick={loadUserKeys}
                    className="text-xs text-violet-400 hover:text-violet-300 underline underline-offset-2 cursor-pointer"
                  >
                    {lang === 'ru' ? 'Обновить' : 'Refresh'}
                  </button>
                </div>

                {loadingKeys ? (
                  <div className="flex justify-center py-8">
                    <Loader2 className="h-6 w-6 animate-spin text-violet-400" />
                  </div>
                ) : userKeys.length === 0 ? (
                  <div className="rounded-xl border border-white/10 bg-[#09070f] p-8 text-center">
                    <Key className="mx-auto h-8 w-8 text-slate-600" />
                    <p className="mt-2 text-sm font-semibold text-slate-300">
                      {lang === 'ru' ? 'У вас пока нет активных ключей' : 'No active keys found'}
                    </p>
                    <p className="mt-1 text-xs text-slate-500">
                      {lang === 'ru' ? 'Купите тариф или получите бесплатный ключ через Lootlabs.' : 'Purchase a plan or generate a free key above.'}
                    </p>
                  </div>
                ) : (
                  <div className="space-y-2.5 max-h-60 overflow-y-auto pr-1">
                    {userKeys.map((k) => (
                      <div
                        key={k.id}
                        className="flex items-center justify-between gap-3 rounded-xl border border-white/10 bg-[#09070f] px-4 py-3"
                      >
                        <div className="min-w-0">
                          <div className="flex items-center gap-2">
                            <span className="font-mono text-xs font-bold text-violet-300 truncate">
                              {k.key}
                            </span>
                            <span className="rounded px-1.5 py-0.5 text-[10px] font-extrabold uppercase bg-violet-500/20 text-violet-200">
                              {k.tier}
                            </span>
                          </div>
                          <p className="mt-0.5 text-[11px] text-slate-400">
                            {k.durationLabel} · {k.activations} {lang === 'ru' ? 'активаций' : 'activations'}
                          </p>
                        </div>

                        <button
                          type="button"
                          onClick={() => handleCopyKey(k.key)}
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
