import { useCallback, useEffect, useState } from 'react';
import {
  Ban,
  Check,
  Copy,
  KeyRound,
  Loader2,
  Lock,
  LogOut,
  Plus,
  RefreshCw,
  RotateCcw,
  Server,
  Shield,
  Trash2,
  X,
} from 'lucide-react';
import {
  AdminKeyRecord,
  AdminOrderRecord,
  AdminOverviewStats,
  GatewayMeta,
  KeyTier,
  PlanDuration,
  formatPrice,
} from '../utils/store';

interface AdminModalProps {
  open: boolean;
  adminNeedsSetup: boolean;
  execUrl: string;
  onClose: () => void;
  onSetupCompleted: () => void;
}

type AdminTab = 'overview' | 'keys' | 'orders' | 'hosting';

export function AdminModal({
  open,
  adminNeedsSetup,
  execUrl,
  onClose,
  onSetupCompleted,
}: AdminModalProps) {
  // Keep admin bearer token in React state memory ONLY (never localStorage/sessionStorage)
  const [token, setToken] = useState<string | null>(null);
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [authError, setAuthError] = useState<string | null>(null);
  const [authBusy, setAuthBusy] = useState(false);
  const [showPassHelp, setShowPassHelp] = useState(false);

  const [tab, setTab] = useState<AdminTab>('overview');
  const [stats, setStats] = useState<AdminOverviewStats | null>(null);
  const [gateways, setGateways] = useState<GatewayMeta[]>([]);
  const [keys, setKeys] = useState<AdminKeyRecord[]>([]);
  const [orders, setOrders] = useState<AdminOrderRecord[]>([]);
  const [loadingData, setLoadingData] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);

  const [newTier, setNewTier] = useState<KeyTier>('Premium');
  const [newDuration, setNewDuration] = useState<PlanDuration>('30d');
  const [newCount, setNewCount] = useState(1);
  const [newNote, setNewNote] = useState('');
  const [creatingKeys, setCreatingKeys] = useState(false);
  const [lastCreatedKeys, setLastCreatedKeys] = useState<string[]>([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [copiedKey, setCopiedKey] = useState<string | null>(null);

  const loadAll = useCallback(async (activeToken: string) => {
    setLoadingData(true);
    setActionError(null);
    const headers = { Authorization: `Bearer ${activeToken}` };
    try {
      const [ovRes, kRes, oRes] = await Promise.all([
        fetch('/api/admin/overview', { headers }),
        fetch('/api/admin/keys', { headers }),
        fetch('/api/admin/orders', { headers }),
      ]);
      if (ovRes.status === 401 || kRes.status === 401) {
        setToken(null);
        setAuthError('Сессия истекла, войдите снова.');
        return;
      }
      const [ov, k, o] = await Promise.all([ovRes.json(), kRes.json(), oRes.json()]);
      if (ov.ok) {
        setStats(ov.stats);
        setGateways(ov.gateways);
      }
      if (k.ok) setKeys(k.keys);
      if (o.ok) setOrders(o.orders);
    } catch {
      setActionError('Ошибка загрузки данных с сервера.');
    } finally {
      setLoadingData(false);
    }
  }, []);

  useEffect(() => {
    if (open && token) {
      loadAll(token);
    }
  }, [open, token, loadAll]);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  const handleSetupOrLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setAuthError(null);
    if (adminNeedsSetup) {
      if (password.length < 8) {
        setAuthError('Минимум 8 символов.');
        return;
      }
      if (password !== confirmPassword) {
        setAuthError('Пароли не совпадают.');
        return;
      }
    }
    setAuthBusy(true);
    try {
      const endpoint = adminNeedsSetup ? '/api/admin/setup' : '/api/admin/login';
      const res = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ password }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok || !data.token) {
        if (data.code === 'NEEDS_SETUP') {
          onSetupCompleted();
        }
        setAuthError(data.error || 'Не удалось войти.');
        return;
      }
      setToken(data.token);
      setPassword('');
      setConfirmPassword('');
      if (adminNeedsSetup) onSetupCompleted();
    } catch {
      setAuthError('Ошибка соединения с сервером.');
    } finally {
      setAuthBusy(false);
    }
  };

  const handleCreateKeys = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!token || creatingKeys) return;
    setCreatingKeys(true);
    setActionError(null);
    try {
      const res = await fetch('/api/admin/keys', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          tier: newTier,
          duration: newDuration,
          count: newCount,
          note: newNote.trim() || null,
        }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok) {
        setActionError(data.error || 'Не удалось создать ключи.');
        return;
      }
      setLastCreatedKeys((data.keys as AdminKeyRecord[]).map((k) => k.key));
      setNewNote('');
      await loadAll(token);
    } finally {
      setCreatingKeys(false);
    }
  };

  const handleResetHwid = async (id: string) => {
    if (!token) return;
    const res = await fetch(`/api/admin/keys/${encodeURIComponent(id)}/reset-hwid`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}` },
    });
    if (res.ok) await loadAll(token);
  };

  const handleToggleBan = async (rec: AdminKeyRecord) => {
    if (!token) return;
    const res = await fetch(`/api/admin/keys/${encodeURIComponent(rec.id)}/ban`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${token}`,
      },
      body: JSON.stringify({ banned: !rec.banned }),
    });
    if (res.ok) await loadAll(token);
  };

  const handleDeleteKey = async (id: string) => {
    if (!token) return;
    const res = await fetch(`/api/admin/keys/${encodeURIComponent(id)}`, {
      method: 'DELETE',
      headers: { Authorization: `Bearer ${token}` },
    });
    if (res.ok) await loadAll(token);
  };

  const handleCopy = async (txt: string) => {
    try {
      await navigator.clipboard.writeText(txt);
    } catch {
      // Clipboard may be restricted
    }
    setCopiedKey(txt);
    setTimeout(() => setCopiedKey(null), 1500);
  };

  const filteredKeys = keys.filter((k) => {
    const q = searchQuery.trim().toLowerCase();
    if (!q) return true;
    return (
      k.key.toLowerCase().includes(q) ||
      (k.note || '').toLowerCase().includes(q) ||
      (k.orderId || '').toLowerCase().includes(q) ||
      k.tier.toLowerCase().includes(q)
    );
  });

  const origin = execUrl.replace(/\/Exec$/i, '');

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-3 sm:p-5"
      role="dialog"
      aria-modal="true"
      aria-label="Панель управления ZyroHub"
    >
      <div
        className="fixed inset-0 bg-black/80 backdrop-blur-[2px]"
        onClick={onClose}
        aria-hidden="true"
      />

      <div className="relative z-10 flex max-h-[90vh] w-full max-w-5xl flex-col overflow-hidden rounded-2xl border border-violet-400/25 bg-[#100c1a] shadow-2xl">
        {/* Top bar */}
        <div className="flex items-center justify-between gap-4 border-b border-white/10 px-6 py-4">
          <div className="flex items-center gap-3 min-w-0">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border border-violet-400/35 bg-violet-500/15 text-violet-300">
              <Shield className="h-4 w-4" aria-hidden="true" />
            </div>
            <div className="min-w-0">
              <h2 className="text-base sm:text-lg font-bold text-white truncate">
                Админ-панель ZyroHub
              </h2>
              <p className="text-xs text-slate-400 truncate">
                Своя система ключей, HWID, заказы и вебхуки
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {token && (
              <>
                <button
                  type="button"
                  onClick={() => loadAll(token)}
                  aria-label="Обновить данные"
                  className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-white/10 bg-[#181228] px-3 text-xs font-medium text-slate-200 hover:border-violet-400/45 cursor-pointer"
                >
                  <RefreshCw className={`h-3.5 w-3.5 ${loadingData ? 'animate-spin' : ''}`} aria-hidden="true" />
                  <span className="hidden sm:inline">Обновить</span>
                </button>
                <button
                  type="button"
                  onClick={() => setToken(null)}
                  className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-white/10 bg-[#181228] px-3 text-xs font-medium text-slate-300 hover:border-rose-400/45 hover:text-rose-300 cursor-pointer"
                >
                  <LogOut className="h-3.5 w-3.5" aria-hidden="true" />
                  <span className="hidden sm:inline">Выйти</span>
                </button>
              </>
            )}
            <button
              type="button"
              onClick={onClose}
              aria-label="Закрыть админ-панель"
              className="flex h-9 w-9 items-center justify-center rounded-lg text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer"
            >
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        {!token ? (
          <div className="flex flex-1 items-center justify-center p-6 sm:p-10">
            <form onSubmit={handleSetupOrLogin} className="w-full max-w-sm space-y-4">
              <div className="flex items-center gap-2.5 text-violet-300">
                <Lock className="h-5 w-5" aria-hidden="true" />
                <h3 className="text-lg font-bold text-white">
                  {adminNeedsSetup ? 'Задайте пароль администратора' : 'Вход для владельца'}
                </h3>
              </div>
              <p className="text-xs leading-relaxed text-slate-400">
                {adminNeedsSetup
                  ? 'Первый запуск: придумайте пароль (минимум 8 символов). Он сохранится на сервере в зашифрованном виде (scrypt). Также можно задать ADMIN_PASSCODE в переменных окружения.'
                  : 'Введите пароль администратора. Токен сессии хранится только в оперативной памяти браузера.'}
              </p>

              <div>
                <label htmlFor="admin-pass" className="block text-xs font-medium text-slate-300 mb-1.5">
                  Пароль
                </label>
                <input
                  id="admin-pass"
                  type="password"
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    if (authError) setAuthError(null);
                  }}
                  placeholder="Минимум 8 символов"
                  className="w-full min-h-[42px] rounded-lg border border-white/10 bg-[#09070f] px-3 text-sm text-white focus:border-violet-400 focus:outline-none"
                />
              </div>

              {adminNeedsSetup && (
                <div>
                  <label htmlFor="admin-pass-confirm" className="block text-xs font-medium text-slate-300 mb-1.5">
                    Повторите пароль
                  </label>
                  <input
                    id="admin-pass-confirm"
                    type="password"
                    value={confirmPassword}
                    onChange={(e) => {
                      setConfirmPassword(e.target.value);
                      if (authError) setAuthError(null);
                    }}
                    placeholder="Повторите пароль"
                    className="w-full min-h-[42px] rounded-lg border border-white/10 bg-[#09070f] px-3 text-sm text-white focus:border-violet-400 focus:outline-none"
                  />
                </div>
              )}

              {authError && (
                <p role="alert" className="text-xs text-rose-400">
                  {authError}
                </p>
              )}

              <button
                type="submit"
                disabled={authBusy}
                className="inline-flex w-full min-h-[42px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 disabled:opacity-60 text-sm font-bold text-white cursor-pointer"
              >
                {authBusy && <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />}
                {adminNeedsSetup ? 'Сохранить пароль и войти' : 'Войти'}
              </button>

              <div className="pt-2 text-center">
                <button
                  type="button"
                  onClick={() => setShowPassHelp((v) => !v)}
                  className="text-[11px] text-violet-400 hover:text-violet-300 underline underline-offset-2 cursor-pointer"
                >
                  {showPassHelp ? 'Скрыть подсказку по паролю' : 'Не подходит или забыли пароль?'}
                </button>

                {showPassHelp && (
                  <div className="mt-3 rounded-lg border border-violet-400/25 bg-[#09070f] p-3 text-left text-xs leading-relaxed text-slate-300 space-y-1.5">
                    <p className="font-semibold text-violet-300">Как сбросить пароль в любой момент:</p>
                    <p>
                      1. На бесплатном тарифе <strong>Render</strong> при каждом перезапуске локальные файлы сбрасываются.
                    </p>
                    <p>
                      2. Чтобы пароль никогда не сбрасывался, откройте <strong>Render.com</strong> → ваш сервис → вкладка <strong>Environment</strong>.
                    </p>
                    <p>
                      3. Добавьте переменную <code>ADMIN_PASSCODE=ваш_новый_пароль</code> (без кавычек) и нажмите <strong>Save Changes</strong>.
                    </p>
                    <p className="text-emerald-400">
                      После перезапуска сервера вы сможете войти с этим паролем в любой момент!
                    </p>
                  </div>
                )}
              </div>
            </form>
          </div>
        ) : (
          <>
            {/* Navigation tabs */}
            <div className="flex items-center gap-1 overflow-x-auto border-b border-white/10 bg-[#0b0813] px-6 py-2">
              {(
                [
                  { id: 'overview', label: 'Обзор и шлюзы' },
                  { id: 'keys', label: `Ключи (${keys.length})` },
                  { id: 'orders', label: `Заказы (${orders.length})` },
                  { id: 'hosting', label: 'Бесплатный хостинг' },
                ] as { id: AdminTab; label: string }[]
              ).map((item) => (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setTab(item.id)}
                  className={`min-h-[36px] rounded-lg px-3.5 text-xs sm:text-sm font-semibold whitespace-nowrap shrink-0 cursor-pointer transition-colors ${
                    tab === item.id
                      ? 'bg-violet-600 text-white'
                      : 'text-slate-400 hover:bg-white/5 hover:text-white'
                  }`}
                >
                  {item.label}
                </button>
              ))}
            </div>

            <div className="flex-1 overflow-y-auto p-6">
              {actionError && (
                <p role="alert" className="mb-4 rounded-lg border border-rose-400/35 bg-rose-500/10 px-3.5 py-2 text-xs text-rose-300">
                  {actionError}
                </p>
              )}

              {tab === 'overview' && (
                <div className="space-y-6">
                  <div className="grid grid-cols-2 gap-3.5 sm:grid-cols-4">
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">Активные ключи</p>
                      <p className="mt-1.5 font-mono text-2xl font-bold text-white tabular-nums">
                        {stats?.activeKeys ?? 0}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">Привязано HWID</p>
                      <p className="mt-1.5 font-mono text-2xl font-bold text-violet-300 tabular-nums">
                        {stats?.boundKeys ?? 0}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">Оплачено заказов</p>
                      <p className="mt-1.5 font-mono text-2xl font-bold text-emerald-400 tabular-nums">
                        {stats?.paidOrders ?? 0}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">Выручка</p>
                      <p className="mt-1.5 font-mono text-sm sm:text-base font-bold text-white tabular-nums">
                        {formatPrice(stats?.revenueRub ?? 0, 'RUB')} / {formatPrice(stats?.revenueUsd ?? 0, 'USD')}
                      </p>
                    </div>
                  </div>

                  <div>
                    <h3 className="text-sm font-bold text-white">Статус платёжных шлюзов</h3>
                    <p className="mt-1 text-xs text-slate-400">
                      Секретные ключи задаются только через переменные окружения (.env или Secrets на хостинге) и никогда не вводятся в браузере.
                    </p>
                    <div className="mt-3 overflow-x-auto rounded-xl border border-white/10">
                      <table className="w-full min-w-[640px] text-left text-xs">
                        <thead className="border-b border-white/10 bg-[#171226] text-slate-400">
                          <tr>
                            <th className="px-4 py-2.5 font-semibold">Шлюз</th>
                            <th className="px-4 py-2.5 font-semibold">Статус</th>
                            <th className="px-4 py-2.5 font-semibold">Переменные окружения</th>
                            <th className="px-4 py-2.5 font-semibold">Webhook URL</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-white/8 bg-[#120e1d]">
                          {gateways.map((g) => (
                            <tr key={g.id}>
                              <td className="px-4 py-3 font-medium text-white">
                                {g.shortLabel}
                                <span className="block text-[11px] font-normal text-slate-400">
                                  {g.payoutNote}
                                </span>
                              </td>
                              <td className="px-4 py-3">
                                <span
                                  className={`font-semibold ${
                                    g.configured ? 'text-emerald-400' : 'text-amber-400'
                                  }`}
                                >
                                  {g.configured ? 'Подключён' : 'Нужны ключи'}
                                </span>
                              </td>
                              <td className="px-4 py-3 font-mono text-[11px] text-violet-200">
                                {g.envVars.join(', ')}
                              </td>
                              <td className="px-4 py-3 font-mono text-[11px] text-slate-300">
                                <button
                                  type="button"
                                  onClick={() => handleCopy(`${origin}/api/payments/webhook/${g.id}`)}
                                  className="inline-flex items-center gap-1.5 hover:text-violet-300 cursor-pointer"
                                >
                                  <span>/api/payments/webhook/{g.id}</span>
                                  {copiedKey === `${origin}/api/payments/webhook/${g.id}` ? (
                                    <Check className="h-3.5 w-3.5 text-emerald-400" />
                                  ) : (
                                    <Copy className="h-3.5 w-3.5" />
                                  )}
                                </button>
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                </div>
              )}

              {tab === 'keys' && (
                <div className="space-y-6">
                  <form
                    onSubmit={handleCreateKeys}
                    className="grid grid-cols-1 gap-3 rounded-xl border border-violet-400/20 bg-[#171226] p-4 sm:grid-cols-12 sm:items-end"
                  >
                    <div className="sm:col-span-2">
                      <label htmlFor="gen-tier" className="block text-[11px] text-slate-400 mb-1">
                        Тариф
                      </label>
                      <select
                        id="gen-tier"
                        value={newTier}
                        onChange={(e) => setNewTier(e.target.value as KeyTier)}
                        className="w-full min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-2.5 text-xs text-white focus:border-violet-400 focus:outline-none"
                      >
                        <option value="Premium">Premium</option>
                        <option value="Owner">Owner</option>
                        <option value="Free">Free</option>
                      </select>
                    </div>
                    <div className="sm:col-span-2">
                      <label htmlFor="gen-duration" className="block text-[11px] text-slate-400 mb-1">
                        Срок
                      </label>
                      <select
                        id="gen-duration"
                        value={newDuration}
                        onChange={(e) => setNewDuration(e.target.value as PlanDuration)}
                        className="w-full min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-2.5 text-xs text-white focus:border-violet-400 focus:outline-none"
                      >
                        <option value="1d">1 день</option>
                        <option value="7d">7 дней</option>
                        <option value="30d">30 дней</option>
                        <option value="90d">90 дней</option>
                        <option value="lifetime">Lifetime</option>
                      </select>
                    </div>
                    <div className="sm:col-span-2">
                      <label htmlFor="gen-count" className="block text-[11px] text-slate-400 mb-1">
                        Кол-во
                      </label>
                      <input
                        id="gen-count"
                        type="number"
                        min={1}
                        max={50}
                        value={newCount}
                        onChange={(e) => setNewCount(Math.min(50, Math.max(1, Number(e.target.value) || 1)))}
                        className="w-full min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-2.5 font-mono text-xs text-white focus:border-violet-400 focus:outline-none"
                      />
                    </div>
                    <div className="sm:col-span-3">
                      <label htmlFor="gen-note" className="block text-[11px] text-slate-400 mb-1">
                        Заметка
                      </label>
                      <input
                        id="gen-note"
                        type="text"
                        value={newNote}
                        onChange={(e) => setNewNote(e.target.value)}
                        placeholder="@buyer или тест"
                        className="w-full min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-2.5 text-xs text-white focus:border-violet-400 focus:outline-none"
                      />
                    </div>
                    <div className="sm:col-span-3">
                      <button
                        type="submit"
                        disabled={creatingKeys}
                        className="inline-flex w-full min-h-[38px] items-center justify-center gap-1.5 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 px-3 text-xs font-bold text-white cursor-pointer disabled:opacity-60"
                      >
                        <Plus className="h-3.5 w-3.5" aria-hidden="true" />
                        Сгенерировать
                      </button>
                    </div>
                  </form>

                  {lastCreatedKeys.length > 0 && (
                    <div className="rounded-xl border border-emerald-400/35 bg-emerald-500/10 p-4">
                      <div className="flex items-center justify-between gap-2 mb-2">
                        <p className="text-xs font-bold text-emerald-300">
                          Создано ключей: {lastCreatedKeys.length}
                        </p>
                        <button
                          type="button"
                          onClick={() => handleCopy(lastCreatedKeys.join('\n'))}
                          className="inline-flex items-center gap-1 text-xs font-semibold text-emerald-200 hover:text-white cursor-pointer"
                        >
                          <Copy className="h-3.5 w-3.5" />
                          Скопировать все
                        </button>
                      </div>
                      <pre className="font-mono text-xs text-emerald-100 whitespace-pre-wrap break-all">
                        {lastCreatedKeys.join('\n')}
                      </pre>
                    </div>
                  )}

                  <div>
                    <input
                      type="text"
                      value={searchQuery}
                      onChange={(e) => setSearchQuery(e.target.value)}
                      placeholder="Поиск по ключу, тарифу или заметке..."
                      className="w-full sm:max-w-xs min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-3 text-xs text-white placeholder:text-slate-500 focus:border-violet-400 focus:outline-none"
                    />
                  </div>

                  {filteredKeys.length === 0 ? (
                    <div className="rounded-xl border border-white/10 bg-[#120e1d] p-8 text-center">
                      <KeyRound className="mx-auto h-6 w-6 text-slate-500" aria-hidden="true" />
                      <p className="mt-2 text-sm font-semibold text-slate-300">Ключей пока нет</p>
                      <p className="mt-1 text-xs text-slate-500">
                        Сгенерируйте первый ключ формой выше или примите оплату на сайте.
                      </p>
                    </div>
                  ) : (
                    <div className="overflow-x-auto rounded-xl border border-white/10">
                      <table className="w-full min-w-[740px] text-left text-xs">
                        <thead className="border-b border-white/10 bg-[#171226] text-slate-400">
                          <tr>
                            <th className="px-4 py-2.5 font-semibold">Ключ</th>
                            <th className="px-4 py-2.5 font-semibold">Тариф</th>
                            <th className="px-4 py-2.5 font-semibold">Срок</th>
                            <th className="px-4 py-2.5 font-semibold">HWID</th>
                            <th className="px-4 py-2.5 font-semibold">Статус</th>
                            <th className="px-4 py-2.5 font-semibold text-right">Действия</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-white/8 bg-[#120e1d]">
                          {filteredKeys.map((rec) => {
                            const expired = Boolean(rec.expiresAt && Date.parse(rec.expiresAt) <= Date.now());
                            return (
                              <tr key={rec.id} className="hover:bg-white/[0.02]">
                                <td className="px-4 py-2.5">
                                  <button
                                    type="button"
                                    onClick={() => handleCopy(rec.key)}
                                    className="inline-flex items-center gap-1.5 font-mono text-violet-200 hover:text-white cursor-pointer"
                                  >
                                    <span>{rec.key}</span>
                                    {copiedKey === rec.key ? (
                                      <Check className="h-3.5 w-3.5 text-emerald-400" />
                                    ) : (
                                      <Copy className="h-3.5 w-3.5 text-slate-500" />
                                    )}
                                  </button>
                                  {rec.note && (
                                    <span className="block text-[11px] text-slate-500">{rec.note}</span>
                                  )}
                                </td>
                                <td className="px-4 py-2.5 font-semibold text-slate-200">{rec.tier}</td>
                                <td className="px-4 py-2.5 text-slate-400 tabular-nums">
                                  {rec.expiresAt
                                    ? new Date(rec.expiresAt).toLocaleDateString('ru-RU')
                                    : 'Lifetime'}
                                </td>
                                <td className="px-4 py-2.5 font-mono text-[11px] text-slate-400">
                                  {rec.hwid ? rec.hwid.slice(0, 12) + '…' : 'Свободен'}
                                </td>
                                <td className="px-4 py-2.5">
                                  <span
                                    className={`font-semibold ${
                                      rec.banned
                                        ? 'text-rose-400'
                                        : expired
                                        ? 'text-amber-400'
                                        : 'text-emerald-400'
                                    }`}
                                  >
                                    {rec.banned ? 'Бан' : expired ? 'Истёк' : 'Активен'}
                                  </span>
                                </td>
                                <td className="px-4 py-2.5 text-right whitespace-nowrap">
                                  <button
                                    type="button"
                                    onClick={() => handleResetHwid(rec.id)}
                                    title="Сбросить HWID"
                                    className="mr-1.5 inline-flex h-7 w-7 items-center justify-center rounded-md border border-white/10 text-slate-300 hover:border-violet-400/50 hover:text-violet-300 cursor-pointer"
                                  >
                                    <RotateCcw className="h-3.5 w-3.5" />
                                  </button>
                                  <button
                                    type="button"
                                    onClick={() => handleToggleBan(rec)}
                                    title={rec.banned ? 'Разблокировать' : 'Забанить'}
                                    className={`mr-1.5 inline-flex h-7 w-7 items-center justify-center rounded-md border cursor-pointer ${
                                      rec.banned
                                        ? 'border-emerald-400/40 text-emerald-300 hover:bg-emerald-500/15'
                                        : 'border-white/10 text-slate-300 hover:border-amber-400/50 hover:text-amber-300'
                                    }`}
                                  >
                                    <Ban className="h-3.5 w-3.5" />
                                  </button>
                                  <button
                                    type="button"
                                    onClick={() => handleDeleteKey(rec.id)}
                                    title="Удалить ключ"
                                    className="inline-flex h-7 w-7 items-center justify-center rounded-md border border-white/10 text-slate-400 hover:border-rose-400/50 hover:text-rose-400 cursor-pointer"
                                  >
                                    <Trash2 className="h-3.5 w-3.5" />
                                  </button>
                                </td>
                              </tr>
                            );
                          })}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>
              )}

              {tab === 'orders' && (
                <div>
                  {orders.length === 0 ? (
                    <div className="rounded-xl border border-white/10 bg-[#120e1d] p-8 text-center">
                      <p className="text-sm font-semibold text-slate-300">Заказов пока нет</p>
                      <p className="mt-1 text-xs text-slate-500">
                        Здесь появятся реальные заказы после подключения любого из 4 платёжных шлюзов.
                      </p>
                    </div>
                  ) : (
                    <div className="overflow-x-auto rounded-xl border border-white/10">
                      <table className="w-full min-w-[680px] text-left text-xs">
                        <thead className="border-b border-white/10 bg-[#171226] text-slate-400">
                          <tr>
                            <th className="px-4 py-2.5 font-semibold">Заказ</th>
                            <th className="px-4 py-2.5 font-semibold">Контакт</th>
                            <th className="px-4 py-2.5 font-semibold">Шлюз</th>
                            <th className="px-4 py-2.5 font-semibold">Сумма</th>
                            <th className="px-4 py-2.5 font-semibold">Статус</th>
                            <th className="px-4 py-2.5 font-semibold">Ключи</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-white/8 bg-[#120e1d]">
                          {orders.map((o) => (
                            <tr key={o.id}>
                              <td className="px-4 py-2.5 font-mono text-white">
                                {o.id}
                                <span className="block font-sans text-[11px] text-slate-500">
                                  {new Date(o.createdAt).toLocaleString('ru-RU')}
                                </span>
                              </td>
                              <td className="px-4 py-2.5 text-slate-300">{o.contact}</td>
                              <td className="px-4 py-2.5 text-slate-400">{o.providerId}</td>
                              <td className="px-4 py-2.5 font-mono text-violet-200 tabular-nums">
                                {formatPrice(o.total, o.currency)}
                              </td>
                              <td className="px-4 py-2.5">
                                <span
                                  className={
                                    o.status === 'paid' ? 'font-semibold text-emerald-400' : 'text-amber-400'
                                  }
                                >
                                  {o.status === 'paid' ? 'Оплачено' : 'Ожидание'}
                                </span>
                              </td>
                              <td className="px-4 py-2.5 font-mono text-[11px] text-slate-300">
                                {o.issuedKeys.length > 0 ? o.issuedKeys.join(', ') : '—'}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>
              )}

              {tab === 'hosting' && (
                <div className="space-y-4 text-sm leading-relaxed text-slate-300">
                  <div className="flex items-start gap-3 rounded-xl border border-violet-400/25 bg-[#171226] p-4">
                    <Server className="mt-0.5 h-5 w-5 shrink-0 text-violet-400" aria-hidden="true" />
                    <div>
                      <h3 className="font-bold text-white">Как запустить сайт бесплатно</h3>
                      <p className="mt-1 text-xs text-slate-400">
                        Этот проект уже собран как полноценный Node.js + Express сервер (основной скрипт лежит в защищённой папке <code className="font-mono text-violet-200">private/ZyroHub.lua</code> и недоступен напрямую из браузера).
                      </p>
                    </div>
                  </div>

                  <ol className="space-y-2.5 text-xs sm:text-sm list-decimal list-inside text-slate-300">
                    <li>
                      <strong className="text-white">Бесплатный сервер:</strong> загрузите проект на GitHub и подключите к <strong className="text-violet-300">Render</strong> (Free Web Service), <strong className="text-violet-300">Koyeb</strong> (Free Eco) или <strong className="text-violet-300">Railway</strong> (trial credits). Команда сборки: <code className="font-mono text-violet-200">npm run build</code>, запуска: <code className="font-mono text-violet-200">npm start</code>.
                    </li>
                    <li>
                      <strong className="text-white">Переменные окружения:</strong> укажите <code className="font-mono text-violet-200">APP_URL</code>, <code className="font-mono text-violet-200">SESSION_SECRET</code>, <code className="font-mono text-violet-200">ADMIN_PASSCODE</code> и ключи нужных шлюзов (<code className="font-mono text-violet-200">CRYPTOBOT_API_TOKEN</code>, <code className="font-mono text-violet-200">CRYPTOMUS_*</code>, <code className="font-mono text-violet-200">AAIO_*</code>, <code className="font-mono text-violet-200">PLATEGA_*</code>).
                    </li>
                    <li>
                      <strong className="text-white">Чтобы бесплатный сервер не засыпал:</strong> добавьте бесплатный пингер (например UptimeRobot) раз в 5 минут на ваш адрес сайта.
                    </li>
                    <li>
                      <strong className="text-white">Ваш лоадер /Exec:</strong>{' '}
                      <code className="font-mono text-violet-200 break-all">
                        loadstring(game:HttpGet(&quot;{execUrl}&quot;))()
                      </code>
                    </li>
                  </ol>
                </div>
              )}
            </div>
          </>
        )}
      </div>
    </div>
  );
}
