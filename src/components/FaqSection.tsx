import { useState } from 'react';
import { ChevronDown } from 'lucide-react';

const FAQ_ITEMS = [
  {
    q: 'Как запустить скрипт через /Exec?',
    a: 'Скопируйте строку loadstring(game:HttpGet(".../Exec"))() на главной странице сайта, вставьте в ваш экзекутор и нажмите Execute. Лоадер сам откроет меню ZyroHub. При первом входе введите купленный ключ — он сохранится и привяжется к вашему аккаунту.',
  },
  {
    q: 'Какие экзекуторы поддерживаются?',
    a: 'ZyroHub оптимизирован для работы на всех популярных экзекуторах: Solara, Wave, Delta, Fluxus, Macsploit, Codex, Hydrogen и других. Скрипт регулярно тестируется и обновляется под новые версии.',
  },
  {
    q: 'Как быстро я получу ключ после оплаты?',
    a: 'Ключ выдаётся моментально (обычно через 2–5 секунд после оплаты). Он отобразится прямо на экране, а также навсегда сохранится во вкладке «Мои заказы» в вашем браузере.',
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

export function FaqSection() {
  const [openIndex, setOpenIndex] = useState<number | null>(null);

  return (
    <section id="faq" className="mx-auto max-w-3xl px-5 py-20 sm:px-8 sm:py-24">
      <div className="mb-10 text-center">
        <h2 className="text-3xl sm:text-4xl font-extrabold tracking-tight text-white">
          Частые <span className="text-violet-400">вопросы</span>
        </h2>
      </div>

      <div className="space-y-3">
        {FAQ_ITEMS.map((item, idx) => {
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
