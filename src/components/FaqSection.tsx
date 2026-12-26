import { useState } from 'react';
import { ChevronDown } from 'lucide-react';

const FAQ_ITEMS = [
  {
    q: 'Как запустить ZyroHub через /Exec?',
    a: 'Скопируйте строку loadstring(game:HttpGet(".../Exec"))() с главного экрана, вставьте её в ваш экзекутор и выполните. Защищённый лоадер сам запросит ключ, проверит его на сервере и привяжет HWID.',
  },
  {
    q: 'Где хранится сам скрипт и защищён ли он?',
    a: 'Исходник скрипта убран из публичной папки сайта и хранится на сервере в закрытой директории. Прямой переход по /ZyroHub.lua вернёт 404 — код выдаётся только по одноразовому подписанному токену после проверки ключа и HWID.',
  },
  {
    q: 'Как оплатить из России без ИП и карт иностранных банков?',
    a: 'Переключите валюту на ₽ RUB и выберите AAIO или Platega (СБП и карты РФ с автовыводом в USDT), либо используйте @CryptoBot прямо в Telegram (USDT / TON / BTC). Для зарубежных покупателей доступны CryptoBot и Cryptomus.',
  },
  {
    q: 'Что делать, если я сменил ПК или экзекутор?',
    a: 'Каждый ключ привязывается к одному HWID при первом входе. Напишите в поддержку — владелец сбросит HWID в один клик в админ-панели.',
  },
  {
    q: 'Можно ли запустить этот сайт бесплатно?',
    a: 'Да. Сайт полностью готов к размещению на бесплатных тарифах Render, Koyeb или аналогичных Node.js-хостингов. Секретные ключи шлюзов добавляются через переменные окружения (.env).',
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
