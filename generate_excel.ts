import * as XLSX from "xlsx";
import { passengerTemplates } from "./src/data/templates.js";
import { driverTemplates } from "./src/data/templates.js";

const allTemplates = [...passengerTemplates, ...driverTemplates];
console.log(`Найдено шаблонов: ${allTemplates.length}`);

// Фильтруем только универсальные шаблоны
const universalAll = allTemplates.filter((t) => t.isUniversal);
console.log(`Универсальных шаблонов: ${universalAll.length}`);

const workbook = XLSX.utils.book_new();

// =========== ЛИСТ 1: Все универсальные шаблоны ===========
const allRows = universalAll.map((t) => ({
  "ID": t.id,
  "Тип": t.category === "passenger" ? "Пассажиры" : "Водители",
  "Раздел": t.section,
  "Тема": t.topic,
  "Вопрос / Ситуация": t.question,
  "Шаблон ответа": t.template,
  "Примечание по адаптации": t.universalNote || "",
  "Приоритет": t.priority || "-",
}));

const wsAll = XLSX.utils.json_to_sheet(allRows);
wsAll["!cols"] = [
  { wch: 5 },   // ID
  { wch: 14 },  // Тип
  { wch: 22 },  // Раздел
  { wch: 24 },  // Тема
  { wch: 40 },  // Вопрос
  { wch: 80 },  // Шаблон
  { wch: 55 },  // Примечание
  { wch: 12 },  // Приоритет
];
XLSX.utils.book_append_sheet(workbook, wsAll, "Все универсальные шаблоны");

// =========== ЛИСТ 2: Пассажиры ===========
const passengerRows = allTemplates
  .filter((t) => t.category === "passenger" && t.isUniversal)
  .map((t) => ({
    "ID": t.id,
    "Раздел": t.section,
    "Тема": t.topic,
    "Вопрос / Ситуация": t.question,
    "Шаблон ответа": t.template,
    "Примечание по адаптации": t.universalNote || "",
  }));

const wsPass = XLSX.utils.json_to_sheet(passengerRows);
wsPass["!cols"] = [
  { wch: 5 },
  { wch: 22 },
  { wch: 24 },
  { wch: 40 },
  { wch: 80 },
  { wch: 55 },
];
XLSX.utils.book_append_sheet(workbook, wsPass, "Пассажиры");

// =========== ЛИСТ 3: Водители ===========
const driverRows = allTemplates
  .filter((t) => t.category === "driver" && t.isUniversal)
  .map((t) => ({
    "ID": t.id,
    "Раздел": t.section,
    "Тема": t.topic,
    "Вопрос / Ситуация": t.question,
    "Шаблон ответа": t.template,
    "Примечание по адаптации": t.universalNote || "",
    "Приоритет": t.priority || "-",
  }));

const wsDriver = XLSX.utils.json_to_sheet(driverRows);
wsDriver["!cols"] = [
  { wch: 5 },
  { wch: 22 },
  { wch: 24 },
  { wch: 40 },
  { wch: 80 },
  { wch: 55 },
  { wch: 12 },
];
XLSX.utils.book_append_sheet(workbook, wsDriver, "Водители");

// =========== ЛИСТ 4: По разделам — сводная ===========
const sections: Record<string, typeof allTemplates> = {};
universalAll.forEach((t) => {
  const key = `${t.category === "passenger" ? "P" : "D"}_${t.section}`;
  if (!sections[key]) sections[key] = [];
  sections[key].push(t);
});

const summaryRows = Object.entries(sections).map(([, items]) => {
  const first = items[0];
  return {
    "Тип": first.category === "passenger" ? "Пассажиры" : "Водители",
    "Раздел": first.section,
    "Кол-во шаблонов": items.length,
    "Темы": [...new Set(items.map((i) => i.topic))].join(", "),
  };
});

const wsSummary = XLSX.utils.json_to_sheet(summaryRows);
wsSummary["!cols"] = [
  { wch: 14 },
  { wch: 28 },
  { wch: 18 },
  { wch: 70 },
];
XLSX.utils.book_append_sheet(workbook, wsSummary, "Сводная по разделам");

// Сохраняем файл
const fileName = "WBTaxi_Universal_Templates.xlsx";
XLSX.writeFile(workbook, fileName);
console.log(`Файл успешно создан: ${fileName}`);
console.log(`Листов в файле: ${workbook.SheetNames.length}`);
console.log(`Названия листов: ${workbook.SheetNames.join(", ")}`);
