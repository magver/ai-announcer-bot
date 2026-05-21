import * as XLSX from "xlsx";
import { Template } from "../data/templates";

export function exportToExcel(templates: Template[]) {
  const workbook = XLSX.utils.book_new();

  // =========== ЛИСТ 1: Все универсальные шаблоны ===========
  const universalAll = templates.filter((t) => t.isUniversal);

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
  const passengerRows = templates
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
  const driverRows = templates
    .filter((t) => t.category === "driver" && t.isUniversal)
    .map((t) => ({
      "ID": t.id,
      "Раздел": t.section,
      "Тема": t.topic,
      "Вопрос / Ситуация": t.question,
      "Шаблон ответа": t.template,
      "Примечание по адаптации": t.universalNote || "",
      "Приоритет": t.priority || "—",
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
  const sections: Record<string, Template[]> = {};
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

  // =========== СОХРАНЕНИЕ ФАЙЛА ===========
  const fileName = "WBTaxi_Универсальные_Шаблоны.xlsx";
  
  // Генерируем Excel файл как бинарные данные
  const excelBuffer = XLSX.write(workbook, { bookType: "xlsx", type: "array" });
  
  // Создаем Blob из бинарных данных
  const blob = new Blob([excelBuffer], {
    type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  });
  
  // Создаем URL для скачивания
  const url = URL.createObjectURL(blob);
  
  // Создаем временную ссылку для скачивания
  const link = document.createElement("a");
  link.href = url;
  link.download = fileName;
  link.style.display = "none";
  document.body.appendChild(link);
  link.click();
  
  // Очищаем за собой
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}
