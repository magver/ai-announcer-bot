import { useState, useMemo } from "react";
import {
  allTemplates,
  passengerTemplates,
  driverTemplates,
  announcementTemplates,
  Template,
} from "./data/templates";
import { exportToExcel } from "./utils/exportExcel";

type TabType = "all" | "passenger" | "driver" | "announcement";
type SortField = "section" | "topic" | "priority";

const SECTION_COLORS: Record<string, string> = {
  "Базовые ответы": "bg-slate-100 text-slate-700",
  "Общая информация": "bg-blue-50 text-blue-700",
  "Оформление заказа": "bg-violet-50 text-violet-700",
  "Поездка": "bg-cyan-50 text-cyan-700",
  "Оплата": "bg-amber-50 text-amber-700",
  "Персональные данные": "bg-rose-50 text-rose-700",
  "Безопасность": "bg-red-50 text-red-700",
  "Технические ошибки": "bg-orange-50 text-orange-700",
  "Подключение": "bg-green-50 text-green-700",
  "Тарифы": "bg-indigo-50 text-indigo-700",
  "Заказы": "bg-teal-50 text-teal-700",
  "Смена": "bg-lime-50 text-lime-700",
  "Авто": "bg-sky-50 text-sky-700",
  "Рейтинг": "bg-yellow-50 text-yellow-700",
  "Мотивации": "bg-purple-50 text-purple-700",
  "Блокировка": "bg-red-50 text-red-700",
  "Фотоконтроль": "bg-fuchsia-50 text-fuchsia-700",
  "Забытые вещи": "bg-emerald-50 text-emerald-700",
  "Маркетинг / Новость": "bg-pink-50 text-pink-700",
};

function getSectionColor(section: string) {
  return SECTION_COLORS[section] || "bg-gray-100 text-gray-700";
}





function StatsCard({
  label,
  count,
  color,
  icon,
}: {
  label: string;
  count: number;
  color: string;
  icon: string;
}) {
  return (
    <div className={`rounded-2xl p-4 ${color} flex items-center gap-4`}>
      <div className="text-3xl">{icon}</div>
      <div>
        <p className="text-2xl font-bold leading-none">{count}</p>
        <p className="text-sm font-medium opacity-80 mt-0.5">{label}</p>
      </div>
    </div>
  );
}

export default function App() {
  const [tab, setTab] = useState<TabType>("all");
  const [search, setSearch] = useState("");
  const [selectedSection, setSelectedSection] = useState<string>("Все");
  const [sortBy, setSortBy] = useState<SortField>("section");
  const [expandAll, setExpandAll] = useState(false);

  const baseTemplates = useMemo(() => {
    switch (tab) {
      case "passenger":
        return passengerTemplates;
      case "driver":
        return driverTemplates;
      case "announcement":
        return announcementTemplates;
      default:
        return allTemplates;
    }
  }, [tab]);

  const sections = useMemo(() => {
    const s = ["Все", ...new Set(baseTemplates.map((t) => t.section))];
    return s;
  }, [baseTemplates]);

  const filtered = useMemo(() => {
    let result = baseTemplates.filter((t) => t.isUniversal);
    if (selectedSection !== "Все") {
      result = result.filter((t) => t.section === selectedSection);
    }
    if (search.trim()) {
      const q = search.toLowerCase();
      result = result.filter(
        (t) =>
          t.question.toLowerCase().includes(q) ||
          t.template.toLowerCase().includes(q) ||
          t.section.toLowerCase().includes(q) ||
          t.topic.toLowerCase().includes(q)
      );
    }
    result = [...result].sort((a, b) => {
      if (sortBy === "priority") {
        const order: Record<string, number> = {
          Высокий: 0,
          Средний: 1,
          Низкий: 2,
          "—": 3,
        };
        return (
          (order[a.priority || "—"] || 3) - (order[b.priority || "—"] || 3)
        );
      }
      return (a[sortBy] || "").localeCompare(b[sortBy] || "", "ru");
    });
    return result;
  }, [baseTemplates, selectedSection, search, sortBy]);

  // Summary by section
  const sectionStats = useMemo(() => {
    const map: Record<string, number> = {};
    allTemplates
      .filter((t) => t.isUniversal)
      .forEach((t) => {
        map[t.section] = (map[t.section] || 0) + 1;
      });
    return Object.entries(map).sort((a, b) => b[1] - a[1]);
  }, []);

  const TABS: { key: TabType; label: string; icon: string }[] = [
    { key: "all", label: "Все шаблоны", icon: "📋" },
    { key: "passenger", label: "Пассажиры", icon: "🧑" },
    { key: "driver", label: "Водители", icon: "🚗" },
    { key: "announcement", label: "Новости / Запуск", icon: "📢" },
  ];

  const totalUniversal = allTemplates.filter((t) => t.isUniversal).length;
  const passUniversal = passengerTemplates.filter((t) => t.isUniversal).length;
  const driverUniversal = driverTemplates.filter((t) => t.isUniversal).length;

  return (
    <div className="min-h-screen bg-gray-50 font-sans">
      {/* Header */}
      <header className="bg-white border-b border-gray-200 sticky top-0 z-30 shadow-sm">
        <div className="max-w-7xl mx-auto px-4 py-3 flex items-center justify-between gap-4 flex-wrap">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-indigo-500 to-violet-600 flex items-center justify-center shadow">
              <span className="text-white text-xl">🚖</span>
            </div>
            <div>
              <h1 className="text-lg font-bold text-gray-900 leading-none">
                WB Taxi — Универсальные шаблоны
              </h1>
              <p className="text-xs text-gray-500 mt-0.5">
                Анализ и экспорт шаблонов поддержки для разных стран
              </p>
            </div>
          </div>
          <button
            onClick={() => exportToExcel(allTemplates)}
            className="flex items-center gap-2 bg-gradient-to-r from-green-500 to-emerald-600 hover:from-green-600 hover:to-emerald-700 text-white text-sm font-semibold px-5 py-2.5 rounded-xl shadow-sm transition-all duration-200 active:scale-95"
          >
            <span>⬇️</span>
            <span>Скачать Excel</span>
          </button>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 py-6 space-y-6">
        {/* Stats */}
        <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
          <StatsCard
            label="Всего универсальных"
            count={totalUniversal}
            color="bg-indigo-50 text-indigo-800"
            icon="📋"
          />
          <StatsCard
            label="Для пассажиров"
            count={passUniversal}
            color="bg-blue-50 text-blue-800"
            icon="🧑"
          />
          <StatsCard
            label="Для водителей"
            count={driverUniversal}
            color="bg-green-50 text-green-800"
            icon="🚗"
          />
          <StatsCard
            label="Разделов"
            count={sectionStats.length}
            color="bg-violet-50 text-violet-800"
            icon="📂"
          />
        </div>

        {/* Info banner */}
        <div className="bg-amber-50 border border-amber-200 rounded-2xl p-4 flex gap-3">
          <span className="text-2xl flex-shrink-0">💡</span>
          <div>
            <p className="text-sm font-semibold text-amber-800 mb-1">
              Критерии универсальности
            </p>
            <p className="text-xs text-amber-700 leading-relaxed">
              Шаблон считается универсальным, если он:{" "}
              <strong>не содержит</strong> привязки к конкретной стране, городу,
              номеру экстренных служб или локальной ссылке. Переменные, которые
              нужно адаптировать, обозначены в{" "}
              <span className="text-emerald-700 font-semibold">
                [квадратных скобках]
              </span>{" "}
              и описаны в блоке{" "}
              <span className="text-emerald-700 font-semibold">
                ✅ Примечание
              </span>
              .
            </p>
          </div>
        </div>

        {/* Section summary */}
        <div className="bg-white rounded-2xl border border-gray-200 p-4">
          <h2 className="text-sm font-bold text-gray-700 mb-3">
            📊 Шаблоны по разделам
          </h2>
          <div className="flex flex-wrap gap-2">
            {sectionStats.map(([section, count]) => (
              <span
                key={section}
                className={`text-xs font-medium px-3 py-1 rounded-full cursor-pointer hover:ring-2 hover:ring-offset-1 hover:ring-indigo-300 transition-all ${getSectionColor(section)}`}
                onClick={() => {
                  setTab("all");
                  setSelectedSection(section);
                }}
              >
                {section} — {count}
              </span>
            ))}
          </div>
        </div>

        {/* Tabs */}
        <div className="flex gap-2 flex-wrap">
          {TABS.map((t) => (
            <button
              key={t.key}
              onClick={() => {
                setTab(t.key);
                setSelectedSection("Все");
              }}
              className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-semibold transition-all duration-150 ${
                tab === t.key
                  ? "bg-indigo-600 text-white shadow"
                  : "bg-white border border-gray-200 text-gray-600 hover:bg-gray-50"
              }`}
            >
              <span>{t.icon}</span>
              {t.label}
            </button>
          ))}
        </div>

        {/* Filters */}
        <div className="bg-white rounded-2xl border border-gray-200 p-4 flex flex-col sm:flex-row gap-3">
          <input
            type="text"
            placeholder="🔍 Поиск по вопросу, разделу или тексту шаблона…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="flex-1 border border-gray-200 rounded-xl px-4 py-2 text-sm text-gray-800 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-indigo-300"
          />
          <select
            value={selectedSection}
            onChange={(e) => setSelectedSection(e.target.value)}
            className="border border-gray-200 rounded-xl px-3 py-2 text-sm text-gray-700 focus:outline-none focus:ring-2 focus:ring-indigo-300"
          >
            {sections.map((s) => (
              <option key={s} value={s}>
                {s}
              </option>
            ))}
          </select>
          <select
            value={sortBy}
            onChange={(e) => setSortBy(e.target.value as SortField)}
            className="border border-gray-200 rounded-xl px-3 py-2 text-sm text-gray-700 focus:outline-none focus:ring-2 focus:ring-indigo-300"
          >
            <option value="section">Сортировка: по разделу</option>
            <option value="topic">Сортировка: по теме</option>
            <option value="priority">Сортировка: по приоритету</option>
          </select>
          <button
            onClick={() => setExpandAll(!expandAll)}
            className="px-4 py-2 text-sm font-medium bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl transition-colors whitespace-nowrap"
          >
            {expandAll ? "Свернуть все" : "Развернуть все"}
          </button>
        </div>

        {/* Results count */}
        <div className="flex items-center justify-between">
          <p className="text-sm text-gray-500">
            Найдено:{" "}
            <span className="font-bold text-gray-800">{filtered.length}</span>{" "}
            шаблонов
          </p>
          <button
            onClick={() => exportToExcel(allTemplates)}
            className="text-xs text-indigo-600 hover:text-indigo-800 font-medium underline underline-offset-2"
          >
            Экспортировать всё в Excel ↗
          </button>
        </div>

        {/* Template grid */}
        {filtered.length === 0 ? (
          <div className="text-center py-20 text-gray-400">
            <div className="text-5xl mb-3">🔍</div>
            <p className="text-lg font-semibold">Ничего не найдено</p>
            <p className="text-sm">Попробуйте изменить поисковый запрос или фильтры</p>
          </div>
        ) : (
          <div
            key={expandAll ? "expanded" : "collapsed"}
            className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4"
          >
            {filtered.map((t) => (
              <TemplateCardWrapped key={t.id} t={t} forceExpanded={expandAll} />
            ))}
          </div>
        )}

        {/* Legend */}
        <div className="bg-white rounded-2xl border border-gray-200 p-4">
          <h2 className="text-sm font-bold text-gray-700 mb-3">
            📌 Легенда переменных для адаптации под страну
          </h2>
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3">
            {[
              {
                var: "[СЕРВИС]",
                desc: "Название сервиса (WB Taxi, WB Flot и др.)",
              },
              { var: "[ГОРОД]", desc: "Город запуска (Ташкент, Минск, Бишкек и др.)" },
              {
                var: "[НОМЕР ЭКСТРЕННОЙ СЛУЖБЫ]",
                desc: "Экстренный номер страны (112 — ЕС, 102 — СНГ и др.)",
              },
              {
                var: "[ССЫЛКА]",
                desc: "Ссылка на Политику конфиденциальности страны",
              },
              {
                var: "[БОНУСЫ]",
                desc: "Название внутренней валюты (арбузы, баллы и др.)",
              },
              {
                var: "[ВАЛЮТА СТРАНЫ]",
                desc: "Валюта (BYN, UZS, KGS и др.)",
              },
            ].map((item) => (
              <div
                key={item.var}
                className="bg-gray-50 rounded-xl p-3 flex gap-2 items-start"
              >
                <code className="text-indigo-600 font-bold text-xs whitespace-nowrap bg-indigo-50 px-2 py-0.5 rounded flex-shrink-0">
                  {item.var}
                </code>
                <p className="text-xs text-gray-600">{item.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </main>

      <footer className="text-center py-6 text-xs text-gray-400 border-t border-gray-100 mt-6">
        WB Taxi — Анализ универсальных шаблонов поддержки &middot; 2025
      </footer>
    </div>
  );
}

function TemplateCardWrapped({
  t,
  forceExpanded,
}: {
  t: Template;
  forceExpanded: boolean;
}) {
  const [expanded, setExpanded] = useState(false);
  const isOpen = forceExpanded || expanded;

  const SECTION_COLORS: Record<string, string> = {
    "Базовые ответы": "bg-slate-100 text-slate-700",
    "Общая информация": "bg-blue-50 text-blue-700",
    "Оформление заказа": "bg-violet-50 text-violet-700",
    "Поездка": "bg-cyan-50 text-cyan-700",
    "Оплата": "bg-amber-50 text-amber-700",
    "Персональные данные": "bg-rose-50 text-rose-700",
    "Безопасность": "bg-red-50 text-red-700",
    "Технические ошибки": "bg-orange-50 text-orange-700",
    "Подключение": "bg-green-50 text-green-700",
    "Тарифы": "bg-indigo-50 text-indigo-700",
    "Заказы": "bg-teal-50 text-teal-700",
    "Смена": "bg-lime-50 text-lime-700",
    "Авто": "bg-sky-50 text-sky-700",
    "Рейтинг": "bg-yellow-50 text-yellow-700",
    "Мотивации": "bg-purple-50 text-purple-700",
    "Блокировка": "bg-red-50 text-red-700",
    "Фотоконтроль": "bg-fuchsia-50 text-fuchsia-700",
    "Забытые вещи": "bg-emerald-50 text-emerald-700",
    "Маркетинг / Новость": "bg-pink-50 text-pink-700",
  };

  const PRIORITY_COLORS: Record<string, string> = {
    Высокий: "bg-red-100 text-red-700 border border-red-200",
    Средний: "bg-yellow-100 text-yellow-700 border border-yellow-200",
    Низкий: "bg-green-100 text-green-700 border border-green-200",
  };

  const getSectionColor = (section: string) =>
    SECTION_COLORS[section] || "bg-gray-100 text-gray-700";

  return (
    <div className="bg-white rounded-2xl border border-gray-200 shadow-sm hover:shadow-md transition-shadow duration-200 overflow-hidden flex flex-col">
      <div className="p-4 flex flex-col flex-1">
        <div className="flex flex-wrap gap-2 mb-3">
          <span
            className={`text-xs font-semibold px-2 py-0.5 rounded-full ${getSectionColor(t.section)}`}
          >
            {t.section}
          </span>
          <span className="text-xs font-medium px-2 py-0.5 rounded-full bg-gray-100 text-gray-500">
            {t.topic}
          </span>
          {t.priority && (
            <span
              className={`text-xs font-semibold px-2 py-0.5 rounded-full ${PRIORITY_COLORS[t.priority] || "bg-gray-100 text-gray-500"}`}
            >
              {t.priority}
            </span>
          )}
          <span
            className={`text-xs font-semibold px-2 py-0.5 rounded-full ml-auto ${
              t.category === "passenger"
                ? "bg-blue-100 text-blue-700"
                : t.category === "driver"
                  ? "bg-green-100 text-green-700"
                  : "bg-pink-100 text-pink-700"
            }`}
          >
            {t.category === "passenger"
              ? "🧑 Пассажир"
              : t.category === "driver"
                ? "🚗 Водитель"
                : "📢 Новость"}
          </span>
        </div>
        <h3 className="text-sm font-semibold text-gray-800 mb-2 leading-snug">
          {t.question}
        </h3>
        <div
          className={`text-xs text-gray-600 whitespace-pre-wrap leading-relaxed transition-all duration-200 flex-1 ${!isOpen ? "line-clamp-3" : ""}`}
        >
          {t.template}
        </div>
        {!forceExpanded && (
          <button
            onClick={() => setExpanded(!expanded)}
            className="mt-2 text-xs font-medium text-indigo-600 hover:text-indigo-800 transition-colors text-left"
          >
            {isOpen ? "Свернуть ▲" : "Читать полностью ▼"}
          </button>
        )}
        {t.universalNote && (
          <div className="mt-3 flex items-start gap-1.5 bg-emerald-50 border border-emerald-200 rounded-lg px-3 py-2">
            <span className="text-emerald-500 text-xs mt-0.5 flex-shrink-0">✅</span>
            <p className="text-xs text-emerald-700">{t.universalNote}</p>
          </div>
        )}
      </div>
    </div>
  );
}
