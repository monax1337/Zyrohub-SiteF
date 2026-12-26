import { useState } from 'react';
import { KeyRound, Loader2, Search } from 'lucide-react';
import type { KeyStatusResult } from '../utils/store';

export function KeyCheckSection() {
  const [keyInput, setKeyInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [result, setResult] = useState<KeyStatusResult | null>(null);

  const handleCheck = async (e: React.FormEvent) => {
    e.preventDefault();
    const cleaned = keyInput.trim();
    if (cleaned.length < 6) {
      setResult(null);
      setError('Введите ключ целиком (например, ZYRO-XXXX-XXXX-XXXX).');
      return;
    }
    setLoading(true);
    setError(null);
    setResult(null);
    try {
      const res = await fetch('/api/keys/status', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ key: cleaned }),
      });
      const data = await res.json();
      if (!res.ok || !data.ok) {
        setError(data.error || 'Ключ не найден.');
        return;
      }
      setResult(data as KeyStatusResult);
    } catch {
      setError('Не удалось связаться с сервером. Попробуйте снова.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <section id="check-key" className="mx-auto max-w-3xl px-5 py-14 sm:px-8">
      <div className="rounded-2xl border border-violet-400/20 bg-[#120e1d] p-6 sm:p-8">
        <div className="flex items-start gap-3.5">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-violet-400/30 bg-violet-500/12 text-violet-300">
            <KeyRound className="h-5 w-5" aria-hidden="true" />
          </div>
          <div>
            <h2 className="text-xl sm:text-2xl font-extrabold text-white">
              Проверить статус ключа
            </h2>
            <p className="mt-1 text-sm text-slate-400">
              Проверьте срок действия, тариф и наличие привязки HWID в реальном времени.
            </p>
          </div>
        </div>

        <form onSubmit={handleCheck} className="mt-5 flex flex-col gap-2.5 sm:flex-row">
          <label htmlFor="check-key-input" className="sr-only">
            Лицензионный ключ
          </label>
          <input
            id="check-key-input"
            type="text"
            value={keyInput}
            onChange={(e) => {
              setKeyInput(e.target.value);
              if (error) setError(null);
            }}
            placeholder="ZYRO-XXXX-XXXX-XXXX"
            className="flex-1 min-h-[44px] rounded-lg border border-white/10 bg-[#09070f] px-3.5 font-mono text-sm text-white placeholder:text-slate-500 focus:border-violet-400 focus:outline-none"
          />
          <button
            type="submit"
            disabled={loading}
            className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-lg bg-violet-600 hover:bg-violet-500 disabled:opacity-60 px-5 text-sm font-bold text-white whitespace-nowrap shrink-0 cursor-pointer transition-colors"
          >
            {loading ? (
              <Loader2 className="h-4 w-4 animate-spin" aria-hidden="true" />
            ) : (
              <Search className="h-4 w-4" aria-hidden="true" />
            )}
            Проверить
          </button>
        </form>

        {error && (
          <p role="alert" className="mt-3 text-sm text-rose-400">
            {error}
          </p>
        )}

        {result && (
          <div className="mt-5 grid grid-cols-2 gap-3 border-t border-white/10 pt-5 sm:grid-cols-4">
            <div>
              <p className="text-[11px] uppercase tracking-wider text-slate-500">Ключ</p>
              <p className="mt-1 font-mono text-xs sm:text-sm font-semibold text-white">
                {result.keyPreview}
              </p>
            </div>
            <div>
              <p className="text-[11px] uppercase tracking-wider text-slate-500">Статус</p>
              <p
                className={`mt-1 text-sm font-bold ${
                  result.status === 'active'
                    ? 'text-emerald-400'
                    : result.status === 'expired'
                    ? 'text-amber-400'
                    : 'text-rose-400'
                }`}
              >
                {result.status === 'active'
                  ? 'Активен'
                  : result.status === 'expired'
                  ? 'Истёк'
                  : 'Заблокирован'}
              </p>
            </div>
            <div>
              <p className="text-[11px] uppercase tracking-wider text-slate-500">Тариф / срок</p>
              <p className="mt-1 text-sm font-semibold text-violet-300 tabular-nums">
                {result.tier} · {result.expiresLabel}
              </p>
            </div>
            <div>
              <p className="text-[11px] uppercase tracking-wider text-slate-500">HWID</p>
              <p className="mt-1 text-sm font-semibold text-slate-200">
                {result.hwidBound ? 'Привязан' : 'Свободен'}
              </p>
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
