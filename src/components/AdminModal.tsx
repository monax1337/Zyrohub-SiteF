import { useCallback, useEffect, useRef, useState } from 'react';
import {
  Ban,
  Check,
  Copy,
  FileCode2,
  KeyRound,
  Loader2,
  Lock,
  LogOut,
  Plus,
  RefreshCw,
  RotateCcw,
  Save,
  Shield,
  Trash2,
  Upload,
  X,
} from 'lucide-react';
import {
  AdminKeyRecord,
  AdminOrderRecord,
  AdminOverviewStats,
  GatewayMeta,
  KeyTier,
  PlanDuration,
  ScriptMeta,
  buildLoadstring,
  formatPrice,
} from '../utils/store';
import {
  Lang,
  formatKeyOrigin,
  getKeyOrigin,
  getLocale,
  getLocalizedGateway,
} from '../utils/i18n';

interface AdminModalProps {
  open: boolean;
  adminNeedsSetup: boolean;
  execUrl: string;
  lang: Lang;
  onClose: () => void;
  onSetupCompleted: () => void;
}

type AdminTab = 'overview' | 'keys' | 'orders' | 'script';
type KeyFilter = 'all' | 'active' | 'admin' | 'order' | 'free' | 'expired' | 'banned';
type ScriptFileName = 'ZyroHub.lua' | 'ZyroHubKey.lua';

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
}

export function AdminModal({
  open,
  adminNeedsSetup,
  execUrl,
  lang,
  onClose,
  onSetupCompleted,
}: AdminModalProps) {
  const ru = lang === 'ru';
  const locale = getLocale(lang);

  // Keep admin bearer token in React state memory ONLY (never localStorage/sessionStorage)
  const [token, setToken] = useState<string | null>(null);
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [authError, setAuthError] = useState<string | null>(null);
  const [authBusy, setAuthBusy] = useState(false);

  const [tab, setTab] = useState<AdminTab>('overview');
  const [stats, setStats] = useState<AdminOverviewStats | null>(null);
  const [gateways, setGateways] = useState<GatewayMeta[]>([]);
  const [keys, setKeys] = useState<AdminKeyRecord[]>([]);
  const [orders, setOrders] = useState<AdminOrderRecord[]>([]);
  const [scripts, setScripts] = useState<ScriptMeta[]>([]);
  const [loadingData, setLoadingData] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);

  const [newTier, setNewTier] = useState<KeyTier>('Premium');
  const [newDuration, setNewDuration] = useState<PlanDuration>('30d');
  const [newCount, setNewCount] = useState(1);
  const [newNote, setNewNote] = useState('');
  const [creatingKeys, setCreatingKeys] = useState(false);
  const [lastCreatedKeys, setLastCreatedKeys] = useState<string[]>([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [keyFilter, setKeyFilter] = useState<KeyFilter>('all');
  const [copiedKey, setCopiedKey] = useState<string | null>(null);

  // Script upload / editor state
  const [selectedFile, setSelectedFile] = useState<ScriptFileName>('ZyroHub.lua');
  const [scriptEditor, setScriptEditor] = useState('');
  const [scriptLoadedFor, setScriptLoadedFor] = useState<ScriptFileName | null>(null);
  const [scriptLoading, setScriptLoading] = useState(false);
  const [scriptSaving, setScriptSaving] = useState(false);
  const [scriptStatus, setScriptStatus] = useState<{ type: 'ok' | 'err'; text: string } | null>(null);
  const [dragActive, setDragActive] = useState(false);
  const [pendingUploadName, setPendingUploadName] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const loadAll = useCallback(
    async (activeToken: string) => {
      setLoadingData(true);
      setActionError(null);
      const headers = { Authorization: `Bearer ${activeToken}` };
      try {
        const [ovRes, kRes, oRes, sRes] = await Promise.all([
          fetch('/api/admin/overview', { headers }),
          fetch('/api/admin/keys', { headers }),
          fetch('/api/admin/orders', { headers }),
          fetch('/api/admin/scripts', { headers }),
        ]);
        if (ovRes.status === 401 || kRes.status === 401) {
          setToken(null);
          setAuthError(ru ? 'Сессия истекла, войдите снова.' : 'Session expired. Please sign in again.');
          return;
        }
        const [ov, k, o, s] = await Promise.all([
          ovRes.json(),
          kRes.json(),
          oRes.json(),
          sRes.ok ? sRes.json() : Promise.resolve({ ok: false }),
        ]);
        if (ov.ok) {
          setStats(ov.stats);
          setGateways(ov.gateways);
        }
        if (k.ok && Array.isArray(k.keys)) setKeys(k.keys);
        if (o.ok && Array.isArray(o.orders)) setOrders(o.orders);
        if (s.ok && Array.isArray(s.scripts)) setScripts(s.scripts);
      } catch {
        setActionError(ru ? 'Ошибка загрузки данных с сервера.' : 'Failed to load data from server.');
      } finally {
        setLoadingData(false);
      }
    },
    [ru]
  );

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
        setAuthError(ru ? 'Минимум 8 символов.' : 'Minimum 8 characters required.');
        return;
      }
      if (password !== confirmPassword) {
        setAuthError(ru ? 'Пароли не совпадают.' : 'Passwords do not match.');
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
        setAuthError(
          ru
            ? data.error || 'Не удалось войти.'
            : data.error || 'Unable to sign in.'
        );
        return;
      }
      setToken(data.token);
      setPassword('');
      setConfirmPassword('');
      if (adminNeedsSetup) onSetupCompleted();
    } catch {
      setAuthError(ru ? 'Ошибка соединения с сервером.' : 'Server connection error.');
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
        setActionError(data.error || (ru ? 'Не удалось создать ключи.' : 'Failed to generate keys.'));
        return;
      }
      setLastCreatedKeys((data.keys as AdminKeyRecord[]).map((k) => k.key));
      setNewNote('');
      setSearchQuery('');
      setKeyFilter('all');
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

  const handleLoadScriptContent = async (file: ScriptFileName) => {
    if (!token) return;
    setScriptLoading(true);
    setScriptStatus(null);
    try {
      const res = await fetch(
        `/api/admin/script?file=${encodeURIComponent(file)}&includeContent=1`,
        { headers: { Authorization: `Bearer ${token}` } }
      );
      const data = await res.json();
      if (!res.ok || !data.ok) {
        setScriptStatus({
          type: 'err',
          text: data.error || (ru ? 'Не удалось загрузить файл.' : 'Failed to load script.'),
        });
        return;
      }
      setScriptEditor(typeof data.content === 'string' ? data.content : '');
      setScriptLoadedFor(file);
      setPendingUploadName(null);
    } catch {
      setScriptStatus({
        type: 'err',
        text: ru ? 'Ошибка соединения с сервером.' : 'Server connection error.',
      });
    } finally {
      setScriptLoading(false);
    }
  };

  const handlePickScriptFile = async (file: File | null) => {
    if (!file) return;
    setScriptStatus(null);
    if (file.size > 4 * 1024 * 1024) {
      setScriptStatus({
        type: 'err',
        text: ru ? 'Файл превышает лимит 4 МБ.' : 'File exceeds the 4 MB limit.',
      });
      return;
    }
    const lower = file.name.toLowerCase();
    if (!lower.endsWith('.lua') && !lower.endsWith('.luau') && !lower.endsWith('.txt')) {
      setScriptStatus({
        type: 'err',
        text: ru
          ? 'Разрешены только файлы .lua, .luau или .txt.'
          : 'Only .lua, .luau, or .txt files are allowed.',
      });
      return;
    }
    try {
      const text = await file.text();
      if (!text.trim()) {
        setScriptStatus({
          type: 'err',
          text: ru ? 'Выбранный файл пуст.' : 'Selected file is empty.',
        });
        return;
      }
      setScriptEditor(text);
      setScriptLoadedFor(selectedFile);
      setPendingUploadName(file.name);
      setScriptStatus({
        type: 'ok',
        text: ru
          ? `Файл «${file.name}» загружен в редактор. Нажмите «Сохранить скрипт», чтобы обновить лоадер.`
          : `Loaded "${file.name}". Click "Save Script" to update the loader.`,
      });
    } catch {
      setScriptStatus({
        type: 'err',
        text: ru ? 'Не удалось прочитать файл.' : 'Failed to read file.',
      });
    }
  };

  const handleSaveScript = async () => {
    if (!token || scriptSaving) return;
    if (!scriptEditor.trim()) {
      setScriptStatus({
        type: 'err',
        text: ru ? 'Содержимое скрипта не может быть пустым.' : 'Script content cannot be empty.',
      });
      return;
    }
    setScriptSaving(true);
    setScriptStatus(null);
    try {
      const res = await fetch('/api/admin/script', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          filename: selectedFile,
          content: scriptEditor,
        }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok) {
        setScriptStatus({
          type: 'err',
          text: data.error || (ru ? 'Не удалось сохранить скрипт.' : 'Failed to save script.'),
        });
        return;
      }
      setPendingUploadName(null);
      setScriptStatus({
        type: 'ok',
        text: ru
          ? `${selectedFile} успешно обновлён! Лоадер уже отдаёт новую версию.`
          : `${selectedFile} updated successfully! The loader now serves the new version.`,
      });
      if (data.script) {
        setScripts((prev) => {
          const next = prev.filter((item) => item.filename !== data.script.filename);
          return [...next, data.script].sort((a, b) => a.filename.localeCompare(b.filename));
        });
      }
    } catch {
      setScriptStatus({
        type: 'err',
        text: ru ? 'Ошибка сети при сохранении скрипта.' : 'Network error while saving script.',
      });
    } finally {
      setScriptSaving(false);
    }
  };

  const now = Date.now();
  const filteredKeys = keys.filter((k) => {
    const expired = Boolean(k.expiresAt && Date.parse(k.expiresAt) <= now);
    const origin = getKeyOrigin(k);
    if (keyFilter === 'active' && (k.banned || expired)) return false;
    if (keyFilter === 'banned' && !k.banned) return false;
    if (keyFilter === 'expired' && !expired) return false;
    if (keyFilter === 'admin' && origin !== 'admin') return false;
    if (keyFilter === 'order' && origin !== 'order') return false;
    if (keyFilter === 'free' && origin !== 'free') return false;

    const q = searchQuery.trim().toLowerCase();
    if (!q) return true;
    return (
      k.key.toLowerCase().includes(q) ||
      (k.note || '').toLowerCase().includes(q) ||
      (k.orderId || '').toLowerCase().includes(q) ||
      k.tier.toLowerCase().includes(q) ||
      origin.toLowerCase().includes(q)
    );
  });

  const activeScriptMeta = scripts.find((s) => s.filename === selectedFile);
  const origin = execUrl.replace(/\/Exec$/i, '');
  const loaderCmd = buildLoadstring(execUrl);

  const filterChips: { id: KeyFilter; label: string; count: number }[] = [
    { id: 'all', label: ru ? 'Все' : 'All', count: keys.length },
    {
      id: 'active',
      label: ru ? 'Активные' : 'Active',
      count: keys.filter((k) => !k.banned && !(k.expiresAt && Date.parse(k.expiresAt) <= now)).length,
    },
    {
      id: 'admin',
      label: ru ? 'Админ' : 'Admin',
      count: keys.filter((k) => getKeyOrigin(k) === 'admin').length,
    },
    {
      id: 'order',
      label: ru ? 'Заказы' : 'Orders',
      count: keys.filter((k) => getKeyOrigin(k) === 'order').length,
    },
    {
      id: 'free',
      label: ru ? 'Бесплатные' : 'Free',
      count: keys.filter((k) => getKeyOrigin(k) === 'free').length,
    },
    {
      id: 'expired',
      label: ru ? 'Истёкшие' : 'Expired',
      count: keys.filter((k) => Boolean(k.expiresAt && Date.parse(k.expiresAt) <= now)).length,
    },
    {
      id: 'banned',
      label: ru ? 'Бан' : 'Banned',
      count: keys.filter((k) => k.banned).length,
    },
  ];

  const editorLineCount = scriptEditor ? scriptEditor.split(/\r\n|\r|\n/).length : 0;
  const editorByteCount = scriptEditor ? new TextEncoder().encode(scriptEditor).length : 0;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-3 sm:p-5"
      role="dialog"
      aria-modal="true"
      aria-label={ru ? 'Панель управления ZyroHub' : 'ZyroHub Admin Panel'}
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
                {ru ? 'Админ-панель ZyroHub' : 'ZyroHub Admin Panel'}
              </h2>
              <p className="text-xs text-slate-400 truncate">
                {ru
                  ? 'Управление ключами, заказами, HWID и загрузкой скрипта'
                  : 'Manage keys, orders, HWID bindings, and loader scripts'}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2 shrink-0">
            {token && (
              <>
                <button
                  type="button"
                  onClick={() => loadAll(token)}
                  aria-label={ru ? 'Обновить данные' : 'Refresh data'}
                  className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-white/10 bg-[#181228] px-3 text-xs font-medium text-slate-200 hover:border-violet-400/45 cursor-pointer"
                >
                  <RefreshCw className={`h-3.5 w-3.5 ${loadingData ? 'animate-spin' : ''}`} aria-hidden="true" />
                  <span className="hidden sm:inline">{ru ? 'Обновить' : 'Refresh'}</span>
                </button>
                <button
                  type="button"
                  onClick={() => setToken(null)}
                  className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-white/10 bg-[#181228] px-3 text-xs font-medium text-slate-300 hover:border-rose-400/45 hover:text-rose-300 cursor-pointer"
                >
                  <LogOut className="h-3.5 w-3.5" aria-hidden="true" />
                  <span className="hidden sm:inline">{ru ? 'Выйти' : 'Sign out'}</span>
                </button>
              </>
            )}
            <button
              type="button"
              onClick={onClose}
              aria-label={ru ? 'Закрыть админ-панель' : 'Close admin panel'}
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
                  {adminNeedsSetup
                    ? ru
                      ? 'Задайте пароль администратора'
                      : 'Set Admin Password'
                    : ru
                    ? 'Вход в панель управления'
                    : 'Admin Sign In'}
                </h3>
              </div>
              <p className="text-xs leading-relaxed text-slate-400">
                {adminNeedsSetup
                  ? ru
                    ? 'Первый запуск: придумайте пароль (минимум 8 символов). Он сохранится на сервере в зашифрованном виде.'
                    : 'First run: choose a password (minimum 8 characters). It will be securely hashed on the server.'
                  : ru
                  ? 'Введите пароль администратора. Сессия хранится только в памяти вкладки.'
                  : 'Enter the admin password. The session token is stored in memory only.'}
              </p>

              <div>
                <label htmlFor="admin-pass" className="block text-xs font-medium text-slate-300 mb-1.5">
                  {ru ? 'Пароль' : 'Password'}
                </label>
                <input
                  id="admin-pass"
                  type="password"
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    if (authError) setAuthError(null);
                  }}
                  placeholder={ru ? 'Минимум 8 символов' : 'Minimum 8 characters'}
                  className="w-full min-h-[42px] rounded-lg border border-white/10 bg-[#09070f] px-3 text-sm text-white focus:border-violet-400 focus:outline-none"
                />
              </div>

              {adminNeedsSetup && (
                <div>
                  <label htmlFor="admin-pass-confirm" className="block text-xs font-medium text-slate-300 mb-1.5">
                    {ru ? 'Повторите пароль' : 'Confirm password'}
                  </label>
                  <input
                    id="admin-pass-confirm"
                    type="password"
                    value={confirmPassword}
                    onChange={(e) => {
                      setConfirmPassword(e.target.value);
                      if (authError) setAuthError(null);
                    }}
                    placeholder={ru ? 'Повторите пароль' : 'Repeat password'}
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
                {adminNeedsSetup
                  ? ru
                    ? 'Сохранить пароль и войти'
                    : 'Save & Sign In'
                  : ru
                  ? 'Войти'
                  : 'Sign In'}
              </button>
            </form>
          </div>
        ) : (
          <>
            {/* Navigation tabs */}
            <div className="flex items-center gap-1 overflow-x-auto border-b border-white/10 bg-[#0b0813] px-6 py-2">
              {(
                [
                  { id: 'overview', label: ru ? 'Обзор и шлюзы' : 'Overview & Gateways' },
                  { id: 'keys', label: ru ? `Ключи (${keys.length})` : `Keys (${keys.length})` },
                  { id: 'orders', label: ru ? `Заказы (${orders.length})` : `Orders (${orders.length})` },
                  { id: 'script', label: ru ? 'Скрипт' : 'Script' },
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
                      <p className="text-xs text-slate-400">{ru ? 'Активные ключи' : 'Active keys'}</p>
                      <p className="mt-1.5 font-mono text-2xl font-bold text-white tabular-nums">
                        {stats?.activeKeys ?? 0}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">{ru ? 'Привязано HWID' : 'HWID bound'}</p>
                      <p className="mt-1.5 font-mono text-2xl font-bold text-violet-300 tabular-nums">
                        {stats?.boundKeys ?? 0}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">{ru ? 'Оплачено заказов' : 'Paid orders'}</p>
                      <p className="mt-1.5 font-mono text-2xl font-bold text-emerald-400 tabular-nums">
                        {stats?.paidOrders ?? 0}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-4">
                      <p className="text-xs text-slate-400">{ru ? 'Выручка' : 'Revenue'}</p>
                      <p className="mt-1.5 font-mono text-sm sm:text-base font-bold text-white tabular-nums">
                        {formatPrice(stats?.revenueRub ?? 0, 'RUB')} / {formatPrice(stats?.revenueUsd ?? 0, 'USD')}
                      </p>
                    </div>
                  </div>

                  <div>
                    <h3 className="text-sm font-bold text-white">
                      {ru ? 'Статус платёжных шлюзов' : 'Payment Gateway Status'}
                    </h3>
                    <p className="mt-1 text-xs text-slate-400">
                      {ru
                        ? 'Секретные ключи задаются только через переменные окружения на сервере.'
                        : 'Secret API keys are configured exclusively via server environment variables.'}
                    </p>
                    <div className="mt-3 overflow-x-auto rounded-xl border border-white/10">
                      <table className="w-full min-w-[640px] text-left text-xs">
                        <thead className="border-b border-white/10 bg-[#171226] text-slate-400">
                          <tr>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Шлюз' : 'Gateway'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Статус' : 'Status'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Переменные окружения' : 'Environment Vars'}</th>
                            <th className="px-4 py-2.5 font-semibold">Webhook URL</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-white/8 bg-[#120e1d]">
                          {gateways.map((g) => {
                            const loc = getLocalizedGateway(g, lang);
                            return (
                              <tr key={g.id}>
                                <td className="px-4 py-3 font-medium text-white">
                                  {loc.shortLabel}
                                  <span className="block text-[11px] font-normal text-slate-400">
                                    {loc.payoutNote}
                                  </span>
                                </td>
                                <td className="px-4 py-3">
                                  <span
                                    className={`font-semibold ${
                                      g.configured ? 'text-emerald-400' : 'text-amber-400'
                                    }`}
                                  >
                                    {g.configured
                                      ? ru
                                        ? 'Подключён'
                                        : 'Connected'
                                      : ru
                                      ? 'Нужны ключи'
                                      : 'Keys required'}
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
                            );
                          })}
                        </tbody>
                      </table>
                    </div>
                  </div>
                </div>
              )}

              {tab === 'keys' && (
                <div className="space-y-5">
                  <form
                    onSubmit={handleCreateKeys}
                    className="grid grid-cols-1 gap-3 rounded-xl border border-violet-400/20 bg-[#171226] p-4 sm:grid-cols-12 sm:items-end"
                  >
                    <div className="sm:col-span-2">
                      <label htmlFor="gen-tier" className="block text-[11px] text-slate-400 mb-1">
                        {ru ? 'Тариф' : 'Tier'}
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
                        {ru ? 'Срок' : 'Duration'}
                      </label>
                      <select
                        id="gen-duration"
                        value={newDuration}
                        onChange={(e) => setNewDuration(e.target.value as PlanDuration)}
                        className="w-full min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-2.5 text-xs text-white focus:border-violet-400 focus:outline-none"
                      >
                        <option value="1d">{ru ? '1 день' : '1 Day'}</option>
                        <option value="7d">{ru ? '7 дней' : '7 Days'}</option>
                        <option value="30d">{ru ? '30 дней' : '30 Days'}</option>
                        <option value="90d">{ru ? '90 дней' : '90 Days'}</option>
                        <option value="lifetime">{ru ? 'Навсегда' : 'Lifetime'}</option>
                      </select>
                    </div>
                    <div className="sm:col-span-2">
                      <label htmlFor="gen-count" className="block text-[11px] text-slate-400 mb-1">
                        {ru ? 'Кол-во' : 'Count'}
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
                        {ru ? 'Заметка' : 'Note'}
                      </label>
                      <input
                        id="gen-note"
                        type="text"
                        value={newNote}
                        onChange={(e) => setNewNote(e.target.value)}
                        placeholder={ru ? '@buyer или тест' : '@buyer or test'}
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
                        {ru ? 'Сгенерировать' : 'Generate'}
                      </button>
                    </div>
                  </form>

                  {lastCreatedKeys.length > 0 && (
                    <div className="rounded-xl border border-emerald-400/35 bg-emerald-500/10 p-4">
                      <div className="flex items-center justify-between gap-2 mb-2">
                        <p className="text-xs font-bold text-emerald-300">
                          {ru ? `Создано ключей: ${lastCreatedKeys.length}` : `Created keys: ${lastCreatedKeys.length}`}
                        </p>
                        <button
                          type="button"
                          onClick={() => handleCopy(lastCreatedKeys.join('\n'))}
                          className="inline-flex items-center gap-1 text-xs font-semibold text-emerald-200 hover:text-white cursor-pointer"
                        >
                          <Copy className="h-3.5 w-3.5" />
                          {ru ? 'Скопировать все' : 'Copy all'}
                        </button>
                      </div>
                      <pre className="font-mono text-xs text-emerald-100 whitespace-pre-wrap break-all">
                        {lastCreatedKeys.join('\n')}
                      </pre>
                    </div>
                  )}

                  <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                    <input
                      type="text"
                      value={searchQuery}
                      onChange={(e) => setSearchQuery(e.target.value)}
                      placeholder={
                        ru
                          ? 'Поиск по ключу, тарифу, заказу или заметке...'
                          : 'Search by key, tier, order, or note...'
                      }
                      className="w-full sm:max-w-xs min-h-[38px] rounded-lg border border-white/10 bg-[#09070f] px-3 text-xs text-white placeholder:text-slate-500 focus:border-violet-400 focus:outline-none"
                    />

                    <div className="flex flex-wrap gap-1.5">
                      {filterChips.map((chip) => (
                        <button
                          key={chip.id}
                          type="button"
                          onClick={() => setKeyFilter(chip.id)}
                          className={`rounded-md px-2.5 py-1 text-[11px] font-semibold cursor-pointer transition-colors ${
                            keyFilter === chip.id
                              ? 'bg-violet-600 text-white'
                              : 'border border-white/10 bg-[#171226] text-slate-400 hover:text-white'
                          }`}
                        >
                          {chip.label} ({chip.count})
                        </button>
                      ))}
                    </div>
                  </div>

                  {filteredKeys.length === 0 ? (
                    <div className="rounded-xl border border-white/10 bg-[#120e1d] p-8 text-center">
                      <KeyRound className="mx-auto h-6 w-6 text-slate-500" aria-hidden="true" />
                      <p className="mt-2 text-sm font-semibold text-slate-300">
                        {keys.length === 0
                          ? ru
                            ? 'Ключей пока нет'
                            : 'No keys yet'
                          : ru
                          ? 'Нет совпадений по фильтру'
                          : 'No keys match the filter'}
                      </p>
                      <p className="mt-1 text-xs text-slate-500">
                        {keys.length === 0
                          ? ru
                            ? 'Сгенерируйте ключ выше, получите бесплатный через Lootlabs или примите оплату.'
                            : 'Generate a key above, claim a free Lootlabs key, or accept an order.'
                          : ru
                          ? 'Сбросьте поиск или выберите другой фильтр, чтобы увидеть все ключи.'
                          : 'Clear search or switch filters to see all keys.'}
                      </p>
                      {keys.length > 0 && (
                        <button
                          type="button"
                          onClick={() => {
                            setSearchQuery('');
                            setKeyFilter('all');
                          }}
                          className="mt-3 rounded-lg border border-violet-400/40 bg-violet-500/15 px-3 py-1.5 text-xs font-semibold text-violet-200 hover:bg-violet-500/25 cursor-pointer"
                        >
                          {ru ? 'Показать все ключи' : 'Show all keys'}
                        </button>
                      )}
                    </div>
                  ) : (
                    <div className="overflow-x-auto rounded-xl border border-white/10">
                      <table className="w-full min-w-[820px] text-left text-xs">
                        <thead className="border-b border-white/10 bg-[#171226] text-slate-400">
                          <tr>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Ключ и заметка' : 'Key & note'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Тариф' : 'Tier'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Источник' : 'Source'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Создан' : 'Created'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Истекает' : 'Expires'}</th>
                            <th className="px-4 py-2.5 font-semibold">HWID</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Статус' : 'Status'}</th>
                            <th className="px-4 py-2.5 font-semibold text-right">{ru ? 'Действия' : 'Actions'}</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-white/8 bg-[#120e1d]">
                          {filteredKeys.map((rec) => {
                            const expired = Boolean(rec.expiresAt && Date.parse(rec.expiresAt) <= now);
                            const keyOrigin = getKeyOrigin(rec);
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
                                  {(rec.note || rec.orderId) && (
                                    <span className="block text-[11px] text-slate-500">
                                      {rec.note || rec.orderId}
                                    </span>
                                  )}
                                </td>
                                <td className="px-4 py-2.5 font-semibold text-slate-200">{rec.tier}</td>
                                <td className="px-4 py-2.5">
                                  <span
                                    className={`inline-block rounded px-1.5 py-0.5 text-[10px] font-bold uppercase ${
                                      keyOrigin === 'order'
                                        ? 'bg-emerald-500/15 text-emerald-300'
                                        : keyOrigin === 'free'
                                        ? 'bg-sky-500/15 text-sky-300'
                                        : 'bg-violet-500/15 text-violet-300'
                                    }`}
                                  >
                                    {formatKeyOrigin(keyOrigin, lang)}
                                  </span>
                                </td>
                                <td className="px-4 py-2.5 text-slate-400 tabular-nums whitespace-nowrap">
                                  {new Date(rec.createdAt).toLocaleString(locale, {
                                    dateStyle: 'short',
                                    timeStyle: 'short',
                                  })}
                                </td>
                                <td className="px-4 py-2.5 text-slate-400 tabular-nums whitespace-nowrap">
                                  {rec.expiresAt
                                    ? new Date(rec.expiresAt).toLocaleDateString(locale)
                                    : ru
                                    ? 'Навсегда'
                                    : 'Lifetime'}
                                </td>
                                <td className="px-4 py-2.5 font-mono text-[11px] text-slate-400">
                                  {rec.hwid
                                    ? `${rec.hwid.slice(0, 10)}…`
                                    : ru
                                    ? 'Свободен'
                                    : 'Unbound'}
                                  <span className="block font-sans text-[10px] text-slate-500">
                                    {ru ? `Акт.: ${rec.activations}` : `Uses: ${rec.activations}`}
                                  </span>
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
                                    {rec.banned
                                      ? ru
                                        ? 'Бан'
                                        : 'Banned'
                                      : expired
                                      ? ru
                                        ? 'Истёк'
                                        : 'Expired'
                                      : ru
                                      ? 'Активен'
                                      : 'Active'}
                                  </span>
                                </td>
                                <td className="px-4 py-2.5 text-right whitespace-nowrap">
                                  <button
                                    type="button"
                                    onClick={() => handleResetHwid(rec.id)}
                                    title={ru ? 'Сбросить HWID' : 'Reset HWID'}
                                    aria-label={ru ? 'Сбросить HWID' : 'Reset HWID'}
                                    className="mr-1.5 inline-flex h-7 w-7 items-center justify-center rounded-md border border-white/10 text-slate-300 hover:border-violet-400/50 hover:text-violet-300 cursor-pointer"
                                  >
                                    <RotateCcw className="h-3.5 w-3.5" />
                                  </button>
                                  <button
                                    type="button"
                                    onClick={() => handleToggleBan(rec)}
                                    title={
                                      rec.banned
                                        ? ru
                                          ? 'Разблокировать'
                                          : 'Unban'
                                        : ru
                                        ? 'Забанить'
                                        : 'Ban'
                                    }
                                    aria-label={
                                      rec.banned
                                        ? ru
                                          ? 'Разблокировать ключ'
                                          : 'Unban key'
                                        : ru
                                        ? 'Забанить ключ'
                                        : 'Ban key'
                                    }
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
                                    title={ru ? 'Удалить ключ' : 'Delete key'}
                                    aria-label={ru ? 'Удалить ключ' : 'Delete key'}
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
                      <p className="text-sm font-semibold text-slate-300">
                        {ru ? 'Заказов пока нет' : 'No orders yet'}
                      </p>
                      <p className="mt-1 text-xs text-slate-500">
                        {ru
                          ? 'Здесь появятся заказы после подключения любого из платёжных шлюзов.'
                          : 'Real customer orders will appear here once payment gateways are configured.'}
                      </p>
                    </div>
                  ) : (
                    <div className="overflow-x-auto rounded-xl border border-white/10">
                      <table className="w-full min-w-[680px] text-left text-xs">
                        <thead className="border-b border-white/10 bg-[#171226] text-slate-400">
                          <tr>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Заказ' : 'Order'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Контакт' : 'Contact'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Шлюз' : 'Gateway'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Сумма' : 'Amount'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Статус' : 'Status'}</th>
                            <th className="px-4 py-2.5 font-semibold">{ru ? 'Ключи' : 'Keys'}</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-white/8 bg-[#120e1d]">
                          {orders.map((o) => (
                            <tr key={o.id}>
                              <td className="px-4 py-2.5 font-mono text-white">
                                {o.id}
                                <span className="block font-sans text-[11px] text-slate-500">
                                  {new Date(o.createdAt).toLocaleString(locale)}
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
                                  {o.status === 'paid'
                                    ? ru
                                      ? 'Оплачено'
                                      : 'Paid'
                                    : ru
                                    ? 'Ожидание'
                                    : 'Pending'}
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

              {tab === 'script' && (
                <div className="space-y-5">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div className="flex items-center gap-2">
                      {(['ZyroHub.lua', 'ZyroHubKey.lua'] as ScriptFileName[]).map((name) => (
                        <button
                          key={name}
                          type="button"
                          onClick={() => {
                            setSelectedFile(name);
                            setScriptStatus(null);
                            if (scriptLoadedFor !== name) {
                              setScriptEditor('');
                              setScriptLoadedFor(null);
                              setPendingUploadName(null);
                            }
                          }}
                          className={`inline-flex min-h-[36px] items-center gap-2 rounded-lg px-3.5 text-xs font-mono font-bold cursor-pointer transition-colors ${
                            selectedFile === name
                              ? 'bg-violet-600 text-white'
                              : 'border border-white/10 bg-[#171226] text-slate-300 hover:border-violet-400/45'
                          }`}
                        >
                          <FileCode2 className="h-3.5 w-3.5" aria-hidden="true" />
                          {name}
                        </button>
                      ))}
                    </div>

                    <button
                      type="button"
                      onClick={() => handleLoadScriptContent(selectedFile)}
                      disabled={scriptLoading}
                      className="inline-flex min-h-[36px] items-center gap-1.5 rounded-lg border border-white/10 bg-[#171226] px-3 text-xs font-semibold text-slate-200 hover:border-violet-400/45 cursor-pointer disabled:opacity-60"
                    >
                      {scriptLoading ? (
                        <Loader2 className="h-3.5 w-3.5 animate-spin" aria-hidden="true" />
                      ) : (
                        <RefreshCw className="h-3.5 w-3.5" aria-hidden="true" />
                      )}
                      {ru ? 'Загрузить текущий код' : 'Load Current Code'}
                    </button>
                  </div>

                  {/* Metadata cards */}
                  <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-3.5">
                      <p className="text-[11px] text-slate-400">{ru ? 'Статус' : 'Status'}</p>
                      <p
                        className={`mt-1 text-sm font-bold ${
                          activeScriptMeta?.exists ? 'text-emerald-400' : 'text-amber-400'
                        }`}
                      >
                        {activeScriptMeta?.exists
                          ? ru
                            ? 'Готов'
                            : 'Ready'
                          : ru
                          ? 'Не найден'
                          : 'Missing'}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-3.5">
                      <p className="text-[11px] text-slate-400">{ru ? 'Размер' : 'File Size'}</p>
                      <p className="mt-1 font-mono text-sm font-bold text-white tabular-nums">
                        {formatBytes(activeScriptMeta?.sizeBytes ?? 0)}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-3.5">
                      <p className="text-[11px] text-slate-400">{ru ? 'Строк' : 'Lines'}</p>
                      <p className="mt-1 font-mono text-sm font-bold text-violet-300 tabular-nums">
                        {(activeScriptMeta?.lineCount ?? 0).toLocaleString(locale)}
                      </p>
                    </div>
                    <div className="rounded-xl border border-white/10 bg-[#171226] p-3.5">
                      <p className="text-[11px] text-slate-400">{ru ? 'Обновлён' : 'Updated'}</p>
                      <p className="mt-1 text-xs font-semibold text-slate-200 tabular-nums">
                        {activeScriptMeta?.updatedAt
                          ? new Date(activeScriptMeta.updatedAt).toLocaleString(locale, {
                              dateStyle: 'short',
                              timeStyle: 'short',
                            })
                          : '—'}
                      </p>
                    </div>
                  </div>

                  {/* Loader snippet */}
                  <div className="flex flex-col gap-2 rounded-xl border border-violet-400/20 bg-[#0d0a16] px-4 py-3 sm:flex-row sm:items-center sm:justify-between">
                    <code className="font-mono text-xs text-violet-200 break-all">{loaderCmd}</code>
                    <button
                      type="button"
                      onClick={() => handleCopy(loaderCmd)}
                      className="inline-flex shrink-0 items-center justify-center gap-1.5 rounded-lg border border-violet-400/35 bg-violet-500/15 hover:bg-violet-500/25 px-3 py-1.5 text-xs font-semibold text-violet-200 cursor-pointer"
                    >
                      {copiedKey === loaderCmd ? (
                        <>
                          <Check className="h-3.5 w-3.5 text-emerald-400" />
                          {ru ? 'Скопировано' : 'Copied'}
                        </>
                      ) : (
                        <>
                          <Copy className="h-3.5 w-3.5" />
                          {ru ? 'Копировать' : 'Copy'}
                        </>
                      )}
                    </button>
                  </div>

                  {/* Drag & drop upload zone */}
                  <div
                    onDragOver={(e) => {
                      e.preventDefault();
                      setDragActive(true);
                    }}
                    onDragLeave={() => setDragActive(false)}
                    onDrop={(e) => {
                      e.preventDefault();
                      setDragActive(false);
                      const file = e.dataTransfer.files?.[0] ?? null;
                      void handlePickScriptFile(file);
                    }}
                    className={`rounded-xl border-2 border-dashed p-5 text-center transition-colors ${
                      dragActive
                        ? 'border-violet-400 bg-violet-500/15'
                        : 'border-white/15 bg-[#140f22] hover:border-violet-400/45'
                    }`}
                  >
                    <Upload className="mx-auto h-6 w-6 text-violet-400" aria-hidden="true" />
                    <p className="mt-2 text-sm font-semibold text-white">
                      {ru
                        ? `Загрузите новый файл для ${selectedFile}`
                        : `Upload a new file for ${selectedFile}`}
                    </p>
                    <p className="mt-1 text-xs text-slate-400">
                      {ru
                        ? 'Перетащите .lua, .luau или .txt файл сюда (до 4 МБ) или выберите с диска.'
                        : 'Drag & drop a .lua, .luau, or .txt file here (up to 4 MB), or browse from disk.'}
                    </p>
                    <input
                      ref={fileInputRef}
                      type="file"
                      accept=".lua,.luau,.txt"
                      className="hidden"
                      onChange={(e) => {
                        const file = e.target.files?.[0] ?? null;
                        void handlePickScriptFile(file);
                        e.target.value = '';
                      }}
                    />
                    <button
                      type="button"
                      onClick={() => fileInputRef.current?.click()}
                      className="mt-3 inline-flex min-h-[38px] items-center gap-2 rounded-lg border border-violet-400/45 bg-violet-500/15 hover:bg-violet-500/25 px-4 text-xs font-bold text-violet-100 cursor-pointer"
                    >
                      <Upload className="h-3.5 w-3.5" aria-hidden="true" />
                      {ru ? 'Выбрать файл' : 'Choose File'}
                    </button>
                    {pendingUploadName && (
                      <p className="mt-2 text-xs text-emerald-300 font-mono">{pendingUploadName}</p>
                    )}
                  </div>

                  {/* Inline editor */}
                  <div>
                    <div className="mb-1.5 flex items-center justify-between text-xs text-slate-400">
                      <label htmlFor="admin-script-editor" className="font-semibold text-slate-300">
                        {ru ? `Редактор кода (${selectedFile})` : `Code editor (${selectedFile})`}
                      </label>
                      <span className="font-mono text-[11px] tabular-nums">
                        {editorLineCount.toLocaleString(locale)} {ru ? 'строк' : 'lines'} · {formatBytes(editorByteCount)}
                      </span>
                    </div>
                    <textarea
                      id="admin-script-editor"
                      value={scriptEditor}
                      onChange={(e) => {
                        setScriptEditor(e.target.value);
                        if (scriptStatus) setScriptStatus(null);
                      }}
                      spellCheck={false}
                      rows={12}
                      placeholder={
                        ru
                          ? 'Загрузите файл выше, нажмите «Загрузить текущий код» или вставьте ваш Lua скрипт сюда...'
                          : 'Upload a file above, click "Load Current Code", or paste your Lua script here...'
                      }
                      className="w-full rounded-xl border border-white/10 bg-[#09070f] p-3.5 font-mono text-xs leading-relaxed text-violet-100 placeholder:text-slate-600 focus:border-violet-400 focus:outline-none"
                    />
                  </div>

                  {scriptStatus && (
                    <p
                      role={scriptStatus.type === 'err' ? 'alert' : 'status'}
                      className={`rounded-lg border px-3.5 py-2.5 text-xs ${
                        scriptStatus.type === 'ok'
                          ? 'border-emerald-400/35 bg-emerald-500/10 text-emerald-300'
                          : 'border-rose-400/35 bg-rose-500/10 text-rose-300'
                      }`}
                    >
                      {scriptStatus.text}
                    </p>
                  )}

                  <div className="flex flex-wrap items-center justify-end gap-2.5">
                    {scriptEditor && (
                      <button
                        type="button"
                        onClick={() => {
                          setScriptEditor('');
                          setPendingUploadName(null);
                          setScriptLoadedFor(null);
                          setScriptStatus(null);
                        }}
                        className="min-h-[40px] rounded-lg border border-white/10 bg-[#181228] px-4 text-xs font-semibold text-slate-300 hover:border-white/25 cursor-pointer"
                      >
                        {ru ? 'Очистить' : 'Clear'}
                      </button>
                    )}
                    <button
                      type="button"
                      onClick={handleSaveScript}
                      disabled={scriptSaving || !scriptEditor.trim()}
                      className="inline-flex min-h-[40px] items-center justify-center gap-2 rounded-lg bg-gradient-to-r from-violet-600 to-fuchsia-600 hover:from-violet-500 hover:to-fuchsia-500 disabled:opacity-50 px-5 text-xs font-bold text-white cursor-pointer"
                    >
                      {scriptSaving ? (
                        <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />
                      ) : (
                        <Save className="h-4 w-4" aria-hidden="true" />
                      )}
                      {ru ? `Сохранить ${selectedFile}` : `Save ${selectedFile}`}
                    </button>
                  </div>
                </div>
              )}
            </div>
          </>
        )}
      </div>
    </div>
  );
}
