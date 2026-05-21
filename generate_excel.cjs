const XLSX = require("xlsx");
const fs = require("fs");

// Импортируем данные из templates.ts (парсим как текст и извлекаем массивы)
const templatesContent = fs.readFileSync("/workspace/src/data/templates.ts", "utf-8");

// Простой парсер для извлечения объектов Template из TypeScript файла
function parseTemplates(content) {
  const templates = [];
  
  // Находим все объекты с полями id, category, section, topic, question, template, isUniversal
  const objectRegex = /\{\s*id:\s*(\d+),\s*category:\s*"([^"]+)",\s*section:\s*"([^"]+)",\s*topic:\s*"([^"]+)",\s*question:\s*"((?:[^"\\]|\\.)*)",\s*template:\s*"((?:[^"\\]|\\.)*)",\s*isUniversal:\s*(true|false)(?:,\s*universalNote:\s*"((?:[^"\\]|\\.)*)")?(?:,\s*priority:\s*"([^"]*)")?\s*\}/g;
  
  let match;
  while ((match = objectRegex.exec(content)) !== null) {
    const template = {
      id: parseInt(match[1]),
      category: match[2],
      section: match[3],
      topic: match[4],
      question: match[5].replace(/\\"/g, '"').replace(/\\n/g, '\n'),
      template: match[6].replace(/\\"/g, '"').replace(/\\n/g, '\n'),
      isUniversal: match[7] === "true",
      universalNote: match[8] ? match[8].replace(/\\"/g, '"') : "",
      priority: match[9] || "",
    };
    templates.push(template);
  }
  
  return templates;
}

const allTemplates = parseTemplates(templatesContent);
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
const sections = {};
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
