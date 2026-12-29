import { useEffect } from 'react';
import { X } from 'lucide-react';
import type { Lang } from '../utils/i18n';

export type LegalDocKey = 'terms' | 'privacy' | 'refund';

const LEGAL_DOCS_RU: Record<LegalDocKey, { title: string; updated: string; paragraphs: string[] }> = {
  terms: {
    title: 'Условия использования',
    updated: 'Действующая редакция: 2026 год',
    paragraphs: [
      'Каждая лицензия ZyroHub предоставляет доступ на выбранный срок (7 дней, 30 дней или Lifetime) с привязкой к одному устройству (HWID).',
      'Передача, перепродажа ключа или попытка обхода проверки лицензии могут привести к блокировке ключа без возврата средств.',
      'Тариф Lifetime действует всё время, пока проект ZyroHub активно поддерживается.',
    ],
  },
  privacy: {
    title: 'Политика конфиденциальности',
    updated: 'Действующая редакция: 2026 год',
    paragraphs: [
      'Для выдачи ключа и отображения статуса заказа сохраняются только указанный вами контакт (email, Telegram или Discord), сумма и идентификатор платежа.',
      'Реквизиты карт и криптокошельков обрабатываются напрямую на стороне платёжного шлюза (CryptoBot, Cryptomus, AAIO или Platega) и не попадают на наш сервер.',
      'HWID используется исключительно для защиты лицензии от передачи третьим лицам.',
    ],
  },
  refund: {
    title: 'Политика возвратов',
    updated: 'Действующая редакция: 2026 год',
    paragraphs: [
      'Поскольку цифровой ключ выдаётся мгновенно после подтверждения оплаты, возврат после активации ключа невозможен.',
      'Если ключ не активируется при первом запуске по технической причине на нашей стороне, свяжитесь с поддержкой и укажите номер заказа для замены.',
    ],
  },
};

const LEGAL_DOCS_EN: Record<LegalDocKey, { title: string; updated: string; paragraphs: string[] }> = {
  terms: {
    title: 'Terms of Service',
    updated: 'Effective: 2026',
    paragraphs: [
      'Each ZyroHub license grants access for the selected duration (7 Days, 30 Days, or Lifetime) bound to a single device (HWID).',
      'Sharing, reselling keys, or attempting to bypass license verification may result in key termination without refund.',
      'Lifetime access remains valid for the active lifetime of the ZyroHub project.',
    ],
  },
  privacy: {
    title: 'Privacy Policy',
    updated: 'Effective: 2026',
    paragraphs: [
      'To deliver your key and track order status, we store only the contact you provide (email, Telegram, or Discord), order amount, and payment identifier.',
      'Card and wallet details are processed directly by the payment gateway (CryptoBot, Cryptomus, AAIO, or Platega) and never touch our servers.',
      'HWID values are used solely to prevent unauthorized key sharing.',
    ],
  },
  refund: {
    title: 'Refund Policy',
    updated: 'Effective: 2026',
    paragraphs: [
      'Because digital license keys are issued instantly after payment confirmation, refunds are not available once a key has been activated.',
      'If a key fails to activate on first launch due to a technical issue on our side, contact support with your order ID for a replacement.',
    ],
  },
};

interface LegalModalProps {
  docKey: LegalDocKey | null;
  lang: Lang;
  onClose: () => void;
}

export function LegalModal({ docKey, lang, onClose }: LegalModalProps) {
  useEffect(() => {
    if (!docKey) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [docKey, onClose]);

  if (!docKey) return null;

  const ru = lang === 'ru';
  const doc = (ru ? LEGAL_DOCS_RU : LEGAL_DOCS_EN)[docKey];

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4"
      role="dialog"
      aria-modal="true"
      aria-label={doc.title}
    >
      <div
        className="fixed inset-0 bg-black/75 backdrop-blur-[2px]"
        onClick={onClose}
        aria-hidden="true"
      />

      <div className="relative z-10 w-full max-w-lg rounded-2xl border border-violet-400/25 bg-[#100c1a] p-6 shadow-2xl">
        <div className="flex items-start justify-between gap-4 border-b border-white/10 pb-4">
          <div>
            <h2 className="text-lg font-bold text-white">{doc.title}</h2>
            <p className="text-xs text-slate-400">{doc.updated}</p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label={ru ? 'Закрыть документ' : 'Close document'}
            className="flex h-9 w-9 items-center justify-center rounded-lg text-slate-400 hover:bg-white/5 hover:text-white cursor-pointer"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="mt-5 space-y-3 text-sm leading-relaxed text-slate-300">
          {doc.paragraphs.map((p) => (
            <p key={p}>{p}</p>
          ))}
        </div>

        <button
          type="button"
          onClick={onClose}
          className="mt-6 w-full min-h-[40px] rounded-lg bg-violet-600 hover:bg-violet-500 text-sm font-bold text-white cursor-pointer transition-colors"
        >
          {ru ? 'Закрыть' : 'Close'}
        </button>
      </div>
    </div>
  );
}
