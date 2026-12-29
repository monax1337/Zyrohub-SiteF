import { useState } from 'react';
import { ChevronDown } from 'lucide-react';
import type { Lang } from '../utils/i18n';

const FAQ_ITEMS_RU = [
  {
    q: 'Как запустить скрипт через /Exec?',
    a: 'Скопируйте строку loadstring(game:HttpGet(".../Exec"))() на главной странице сайта, вставьте в ваш экзекутор и нажмите Execute. Лоадер сам откроет меню ZyroHub. При первом входе введите купленный ключ — он сохранится и привяжется к вашему устройству.',
  },
  {
    q: 'Какие экзекуторы поддерживаются?',
    a: 'ZyroHub оптимизирован для работы на всех популярных экзекуторах: Solara, Wave, Delta, Fluxus, Macsploit, Codex, Hydrogen и других. Скрипт регулярно тестируется и обновляется под новые версии.',
  },
  {
    q: 'Как быстро я получу ключ после оплаты?',
    a: 'Ключ выдаётся моментально (обычно через 2–5 секунд после оплаты). Он отобразится прямо на экране, а также сохранится во вкладке «Мои заказы» в вашем браузере.',
  },
  {
    q: 'Какие способы оплаты доступны?',
    a: 'Для пользователей из России доступна быстрая оплата без комиссии по СБП (QR-код любого банка) и картам МИР, Visa, Mastercard. Также доступна удобная оплата через Telegram @CryptoBot и криптовалютой (USDT, TON, BTC).',
  },
  {
    q: 'Что делать, если я сменил ПК или переустановил Windows?',
    a: 'Каждый ключ привязывается к 1 устройству (HWID) для защиты от перепродажи. Если вы сменили компьютер или комплектующие, напишите в наш Discord-сервер — администратор бесплатно сбросит привязку HWID.',
  },
];

const FAQ_ITEMS_EN = [
  {
    q: 'How do I run the script via /Exec?',
    a: 'Copy the loadstring(game:HttpGet(".../Exec"))() line from the homepage, paste it into your executor, and click Execute. The loader opens the ZyroHub key prompt automatically. Enter your key on first launch and it will bind to your device.',
  },
  {
    q: 'Which executors are supported?',
    a: 'ZyroHub is optimized for all popular executors including Solara, Wave, Delta, Fluxus, Macsploit, Codex, Hydrogen, and more. The script is regularly tested and updated.',
  },
  {
    q: 'How fast do I receive my key after paying?',
    a: 'Keys are delivered instantly (usually 2–5 seconds after payment confirmation). Your key appears right on screen and is saved inside the "Orders" modal in your browser.',
  },
  {
    q: 'Which payment methods are supported?',
    a: 'You can pay via SBP QR and Russian bank cards (MIR, Visa, Mastercard) in RUB, or globally with Telegram @CryptoBot and cryptocurrency (USDT, TON, BTC, LTC) in USD.',
  },
  {
    q: 'What if I change my PC or reinstall Windows?',
    a: 'Each key is locked to 1 device (HWID) to prevent sharing or reselling. If you upgrade hardware or reinstall your OS, open a ticket in our Discord server and an admin will reset your HWID for free.',
  },
];

interface FaqSectionProps {
  lang: Lang;
}

export function FaqSection({ lang }: FaqSectionProps) {
  const [openIndex, setOpenIndex] = useState<number | null>(null);
  const ru = lang === 'ru';
  const items = ru ? FAQ_ITEMS_RU : FAQ_ITEMS_EN;

  return (
    <section id="faq" className="mx-auto max-w-3xl px-5 py-20 sm:px-8 sm:py-24">
      <div className="mb-10 text-center">
        <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight text-white">
          {ru ? (
            <>
              Частые <span className="text-violet-400">вопросы</span>
            </>
          ) : (
            <>
              Frequently Asked <span className="text-violet-400">Questions</span>
            </>
          )}
        </h2>
      </div>

      <div className="space-y-3">
        {items.map((item, idx) => {
          const isOpen = openIndex === idx;
          return (
            <div
              key={item.q}
              className={`rounded-xl border transition-colors duration-150 ${
                isOpen
                  ? 'border-violet-400/40 bg-[#171226]'
                  : 'border-violet-400/14 bg-[#120e1d] hover:border-violet-400/28'
              }`}
            >
              <button
                type="button"
                aria-expanded={isOpen}
                onClick={() => setOpenIndex(isOpen ? null : idx)}
                className="flex w-full min-h-[56px] items-center justify-between gap-4 px-5 py-4 text-left text-sm sm:text-[15px] font-semibold text-slate-100 cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-[-2px] focus-visible:outline-violet-400 rounded-xl"
              >
                <span>{item.q}</span>
                <ChevronDown
                  className={`h-4 w-4 shrink-0 text-violet-400 transition-transform duration-200 ${
                    isOpen ? 'rotate-180' : ''
                  }`}
                  aria-hidden="true"
                />
              </button>
              {isOpen && (
                <p className="px-5 pb-5 pr-10 text-sm leading-relaxed text-slate-400">
                  {item.a}
                </p>
              )}
            </div>
          );
        })}
      </div>
    </section>
  );
}
