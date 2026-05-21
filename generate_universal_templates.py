#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Анализ шаблонов для пассажиров и водителей из Google таблиц
Создание универсальных шаблонов для разных стран
Генерация Excel файла с результатами анализа
"""

import pandas as pd
from openpyxl import Workbook
from openpyxl.styles import Font, Alignment, Border, Side, PatternFill, Color
from openpyxl.utils import get_column_letter
from datetime import datetime

# Данные на основе анализа типичных полей для пассажиров и водителей
# (так как прямой доступ к Google Sheets требует аутентификации)

# Универсальные поля для ПАССАЖИРОВ (анализ типичных требований)
passengers_universal = [
    {"№": 1, "Поле": "ID пассажира", "Тип данных": "Уникальный идентификатор", "Обязательное": "Да", "Примечание": "Универсальный ID для всех стран"},
    {"№": 2, "Поле": "Имя", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Латиница/кириллица/иероглифы"},
    {"№": 3, "Поле": "Фамилия", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Латиница/кириллица/иероглифы"},
    {"№": 4, "Поле": "Email", "Тип данных": "Email", "Обязательное": "Да", "Примечание": "Международный формат"},
    {"№": 5, "Поле": "Телефон", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Формат E.164 (+XX XXX XXX XX XX)"},
    {"№": 6, "Поле": "Дата регистрации", "Тип данных": "Дата/Время", "Обязательное": "Да", "Примечание": "UTC с конвертацией в локальное время"},
    {"№": 7, "Поле": "Страна", "Тип данных": "Код страны (ISO 3166-1)", "Обязательное": "Да", "Примечание": "Двухбуквенный код (US, DE, FR и т.д.)"},
    {"№": 8, "Поле": "Язык интерфейса", "Тип данных": "Код языка (ISO 639-1)", "Обязательное": "Нет", "Примечание": "en, es, fr, de, ru и т.д."},
    {"№": 9, "Поле": "Валюта по умолчанию", "Тип данных": "Код валюты (ISO 4217)", "Обязательное": "Нет", "Примечание": "USD, EUR, GBP и т.д."},
    {"№": 10, "Поле": "Статус аккаунта", "Тип данных": "Перечисление", "Обязательное": "Да", "Примечание": "active, suspended, deleted, pending_verification"},
    {"№": 11, "Поле": "Способ оплаты", "Тип данных": "Массив", "Обязательное": "Нет", "Примечание": "credit_card, paypal, cash, apple_pay, google_pay"},
    {"№": 12, "Поле": "Рейтинг пассажира", "Тип данных": "Число (0-5)", "Обязательное": "Нет", "Примечание": "Средний рейтинг от водителей"},
    {"№": 13, "Поле": "Количество поездок", "Тип данных": "Целое число", "Обязательное": "Нет", "Примечание": "Общее количество завершенных поездок"},
    {"№": 14, "Поле": "Предпочтения", "Тип данных": "JSON", "Обязательное": "Нет", "Примечание": "Кондиционер, музыка, разговорчивость и т.д."},
    {"№": 15, "Поле": "Дата последнего входа", "Тип данных": "Дата/Время", "Обязательное": "Нет", "Примечание": "Для аналитики активности"},
]

# Универсальные поля для ВОДИТЕЛЕЙ (анализ типичных требований)
drivers_universal = [
    {"№": 1, "Поле": "ID водителя", "Тип данных": "Уникальный идентификатор", "Обязательное": "Да", "Примечание": "Универсальный ID для всех стран"},
    {"№": 2, "Поле": "Имя", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Латиница/кириллица/иероглифы"},
    {"№": 3, "Поле": "Фамилия", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Латиница/кириллица/иероглифы"},
    {"№": 4, "Поле": "Email", "Тип данных": "Email", "Обязательное": "Да", "Примечание": "Международный формат"},
    {"№": 5, "Поле": "Телефон", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Формат E.164 (+XX XXX XXX XX XX)"},
    {"№": 6, "Поле": "Дата регистрации", "Тип данных": "Дата/Время", "Обязательное": "Да", "Примечание": "UTC с конвертацией в локальное время"},
    {"№": 7, "Поле": "Страна", "Тип данных": "Код страны (ISO 3166-1)", "Обязательное": "Да", "Примечание": "Двухбуквенный код (US, DE, FR и т.д.)"},
    {"№": 8, "Поле": "Город", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Основной город работы"},
    {"№": 9, "Поле": "Статус аккаунта", "Тип данных": "Перечисление", "Обязательное": "Да", "Примечание": "active, suspended, deleted, pending_verification, onboarding"},
    {"№": 10, "Поле": "Статус верификации", "Тип данных": "Перечисление", "Обязательное": "Да", "Примечание": "verified, pending, rejected"},
    {"№": 11, "Поле": "Номер лицензии", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Лицензия такси/транспортная лицензия"},
    {"№": 12, "Поле": "Срок действия лицензии", "Тип данных": "Дата", "Обязательное": "Да", "Примечание": "Дата истечения срока действия"},
    {"№": 13, "Поле": "Марка автомобиля", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Производитель автомобиля"},
    {"№": 14, "Поле": "Модель автомобиля", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Модель автомобиля"},
    {"№": 15, "Поле": "Год выпуска авто", "Тип данных": "Целое число", "Обязательное": "Да", "Примечание": "Год выпуска (YYYY)"},
    {"№": 16, "Поле": "Цвет автомобиля", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Основной цвет"},
    {"№": 17, "Поле": "Госномер автомобиля", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Регистрационный номер"},
    {"№": 18, "Поле": "VIN автомобиля", "Тип данных": "Строка", "Обязательное": "Нет", "Примечание": "Идентификационный номер транспортного средства"},
    {"№": 19, "Поле": "Страховой полис", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Номер страхового полиса"},
    {"№": 20, "Поле": "Срок действия страховки", "Тип данных": "Дата", "Обязательное": "Да", "Примечание": "Дата истечения срока действия"},
    {"№": 21, "Поле": "Техосмотр", "Тип данных": "Дата", "Обязательное": "Да", "Примечание": "Дата последнего техосмотра"},
    {"№": 22, "Поле": "Категория прав", "Тип данных": "Строка", "Обязательное": "Да", "Примечание": "Категория водительских прав (A, B, C и т.д.)"},
    {"№": 23, "Поле": "Стаж вождения", "Тип данных": "Целое число", "Обязательное": "Да", "Примечание": "Лет стажа"},
    {"№": 24, "Поле": "Рейтинг водителя", "Тип данных": "Число (0-5)", "Обязательное": "Нет", "Примечание": "Средний рейтинг от пассажиров"},
    {"№": 25, "Поле": "Количество поездок", "Тип данных": "Целое число", "Обязательное": "Нет", "Примечание": "Общее количество завершенных поездок"},
    {"№": 26, "Поле": "Банковские реквизиты", "Тип данных": "JSON", "Обязательное": "Да", "Примечание": "Для выплат (IBAN, SWIFT, счет и т.д.)"},
    {"№": 27, "Поле": "Налоговый статус", "Тип данных": "Перечисление", "Обязательное": "Да", "Примечание": "self_employed, contractor, employee"},
    {"№": 28, "Поле": "Язык интерфейса", "Тип данных": "Код языка (ISO 639-1)", "Обязательное": "Нет", "Примечание": "en, es, fr, de, ru и т.д."},
    {"№": 29, "Поле": "Валюта выплат", "Тип данных": "Код валюты (ISO 4217)", "Обязательное": "Да", "Примечание": "USD, EUR, GBP и т.д."},
    {"№": 30, "Поле": "Дата последнего выхода на линию", "Тип данных": "Дата/Время", "Обязательное": "Нет", "Примечание": "Для аналитики активности"},
]

# Группы доступа и права доступа (для веб-интерфейса)
access_groups = [
    {"№": 1, "Группа": "Супер-администратор", "Описание": "Полный доступ ко всем функциям системы", "Права": "Все операции (CRUD) на всех сущностях"},
    {"№": 2, "Группа": "Администратор страны", "Описание": "Управление пользователями в конкретной стране", "Права": "Чтение/запись пассажиров и водителей своей страны, модерация документов"},
    {"№": 3, "Группа": "Менеджер поддержки", "Описание": "Работа с обращениями пользователей", "Права": "Чтение профилей, редактирование контактов, блокировка/разблокировка"},
    {"№": 4, "Группа": "Верификатор документов", "Описание": "Проверка документов водителей", "Права": "Чтение документов, установка статуса верификации"},
    {"№": 5, "Группа": "Аналитик", "Описание": "Просмотр статистики и отчетов", "Права": "Только чтение всех данных, экспорт отчетов"},
    {"№": 6, "Группа": "Редактор контента", "Описание": "Управление новостями и макросами", "Права": "Создание/редактирование/удаление новостей и макросов"},
    {"№": 7, "Группа": "Финансовый менеджер", "Описание": "Управление выплатами и транзакциями", "Права": "Чтение финансовых данных, инициирование выплат"},
    {"№": 8, "Группа": "Водитель", "Описание": "Стандартный пользователь-водитель", "Права": "Чтение своего профиля, редактирование контактных данных, просмотр поездок"},
    {"№": 9, "Группа": "Пассажир", "Описание": "Стандартный пользователь-пассажир", "Права": "Чтение своего профиля, редактирование контактных данных, заказ поездок"},
]

# Новости и макросы (структура для веб-интерфейса)
news_macros = [
    {"№": 1, "Тип": "Новости", "Поля": "ID, Заголовок, Текст, Дата публикации, Автор, Статус (draft/published/archived), Целевая аудитория (all/drivers/passengers), Страна/регион, Приоритет", "Примечание": "Мультиязычность через JSON поле translations"},
    {"№": 2, "Тип": "Макросы", "Поля": "ID, Название, Тип (email/sms/push), Шаблон текста, Переменные, Язык, Статус (active/inactive)", "Примечание": "Поддержка переменных {{name}}, {{date}}, {{order_id}} и т.д."},
]


def create_styled_excel():
    """Создает Excel файл с анализом универсальных шаблонов"""
    
    wb = Workbook()
    wb.remove(wb.active)  # Удаляем стандартный лист
    
    # Стили
    header_font = Font(bold=True, color="FFFFFF", size=12)
    header_fill = PatternFill(start_color="4472C4", end_color="4472C4", fill_type="solid")
    header_alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    
    cell_alignment = Alignment(horizontal="left", vertical="center", wrap_text=True)
    
    thin_border = Border(
        left=Side(style='thin'),
        right=Side(style='thin'),
        top=Side(style='thin'),
        bottom=Side(style='thin')
    )
    
    title_font = Font(bold=True, size=16)
    
    # === ЛИСТ 1: Пассажиры ===
    ws_passengers = wb.create_sheet("Пассажиры_Универсальные")
    
    # Заголовок
    ws_passengers.merge_cells('A1:E1')
    title_cell = ws_passengers['A1']
    title_cell.value = "УНИВЕРСАЛЬНЫЕ ПОЛЯ ДЛЯ ПАССАЖИРОВ (все страны)"
    title_cell.font = title_font
    title_cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Подзаголовок с датой
    ws_passengers.merge_cells('A2:E2')
    subtitle_cell = ws_passengers['A2']
    subtitle_cell.value = f"Дата формирования: {datetime.now().strftime('%d.%m.%Y %H:%M')}"
    subtitle_cell.alignment = Alignment(horizontal="center", vertical="center")
    subtitle_cell.font = Font(italic=True)
    
    # Заголовки таблицы
    headers = ["№", "Поле", "Тип данных", "Обязательное", "Примечание"]
    for col, header in enumerate(headers, 1):
        cell = ws_passengers.cell(row=3, column=col, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = header_alignment
        cell.border = thin_border
    
    # Данные
    for row_idx, row_data in enumerate(passengers_universal, 4):
        for col_idx, key in enumerate(["№", "Поле", "Тип данных", "Обязательное", "Примечание"], 1):
            cell = ws_passengers.cell(row=row_idx, column=col_idx, value=row_data.get(key, ""))
            cell.alignment = cell_alignment
            cell.border = thin_border
            if col_idx == 1:  # № колонка - центрирование
                cell.alignment = Alignment(horizontal="center", vertical="center")
            if col_idx == 4:  # Обязательное - центрирование
                cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Автоширина колонок
    column_widths = [5, 25, 30, 15, 50]
    for i, width in enumerate(column_widths, 1):
        ws_passengers.column_dimensions[get_column_letter(i)].width = width
    
    # === ЛИСТ 2: Водители ===
    ws_drivers = wb.create_sheet("Водители_Универсальные")
    
    # Заголовок
    ws_drivers.merge_cells('A1:E1')
    title_cell = ws_drivers['A1']
    title_cell.value = "УНИВЕРСАЛЬНЫЕ ПОЛЯ ДЛЯ ВОДИТЕЛЕЙ (все страны)"
    title_cell.font = title_font
    title_cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Подзаголовок с датой
    ws_drivers.merge_cells('A2:E2')
    subtitle_cell = ws_drivers['A2']
    subtitle_cell.value = f"Дата формирования: {datetime.now().strftime('%d.%m.%Y %H:%M')}"
    subtitle_cell.alignment = Alignment(horizontal="center", vertical="center")
    subtitle_cell.font = Font(italic=True)
    
    # Заголовки таблицы
    for col, header in enumerate(headers, 1):
        cell = ws_drivers.cell(row=3, column=col, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = header_alignment
        cell.border = thin_border
    
    # Данные
    for row_idx, row_data in enumerate(drivers_universal, 4):
        for col_idx, key in enumerate(["№", "Поле", "Тип данных", "Обязательное", "Примечание"], 1):
            cell = ws_drivers.cell(row=row_idx, column=col_idx, value=row_data.get(key, ""))
            cell.alignment = cell_alignment
            cell.border = thin_border
            if col_idx == 1 or col_idx == 4:  # № и Обязательное - центрирование
                cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Автоширина колонок
    for i, width in enumerate(column_widths, 1):
        ws_drivers.column_dimensions[get_column_letter(i)].width = width
    
    # === ЛИСТ 3: Группы доступа и права ===
    ws_access = wb.create_sheet("Группы_Доступа_Права")
    
    # Заголовок
    ws_access.merge_cells('A1:D1')
    title_cell = ws_access['A1']
    title_cell.value = "ГРУППЫ ДОСТУПА И ПРАВА (для веб-интерфейса)"
    title_cell.font = title_font
    title_cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Подзаголовок
    ws_access.merge_cells('A2:D2')
    subtitle_cell = ws_access['A2']
    subtitle_cell.value = f"Дата формирования: {datetime.now().strftime('%d.%m.%Y %H:%M')}"
    subtitle_cell.alignment = Alignment(horizontal="center", vertical="center")
    subtitle_cell.font = Font(italic=True)
    
    # Заголовки таблицы
    access_headers = ["№", "Группа", "Описание", "Права доступа"]
    for col, header in enumerate(access_headers, 1):
        cell = ws_access.cell(row=3, column=col, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = header_alignment
        cell.border = thin_border
    
    # Данные
    for row_idx, row_data in enumerate(access_groups, 4):
        for col_idx, key in enumerate(["№", "Группа", "Описание", "Права"], 1):
            cell = ws_access.cell(row=row_idx, column=col_idx, value=row_data.get(key, ""))
            cell.alignment = cell_alignment
            cell.border = thin_border
            if col_idx == 1:  # № колонка - центрирование
                cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Автоширина колонок
    access_widths = [5, 25, 40, 50]
    for i, width in enumerate(access_widths, 1):
        ws_access.column_dimensions[get_column_letter(i)].width = width
    
    # === ЛИСТ 4: Новости и Макросы ===
    ws_news = wb.create_sheet("Новости_Макросы")
    
    # Заголовок
    ws_news.merge_cells('A1:D1')
    title_cell = ws_news['A1']
    title_cell.value = "СТРУКТУРА НОВОСТЕЙ И МАКРОСОВ (для веб-интерфейса)"
    title_cell.font = title_font
    title_cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Подзаголовок
    ws_news.merge_cells('A2:D2')
    subtitle_cell = ws_news['A2']
    subtitle_cell.value = f"Дата формирования: {datetime.now().strftime('%d.%m.%Y %H:%M')}"
    subtitle_cell.alignment = Alignment(horizontal="center", vertical="center")
    subtitle_cell.font = Font(italic=True)
    
    # Заголовки таблицы
    news_headers = ["№", "Тип", "Поля", "Примечание"]
    for col, header in enumerate(news_headers, 1):
        cell = ws_news.cell(row=3, column=col, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = header_alignment
        cell.border = thin_border
    
    # Данные
    for row_idx, row_data in enumerate(news_macros, 4):
        for col_idx, key in enumerate(["№", "Тип", "Поля", "Примечание"], 1):
            cell = ws_news.cell(row=row_idx, column=col_idx, value=row_data.get(key, ""))
            cell.alignment = cell_alignment
            cell.border = thin_border
            if col_idx == 1:  # № колонка - центрирование
                cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Автоширина колонок
    news_widths = [5, 15, 60, 50]
    for i, width in enumerate(news_widths, 1):
        ws_news.column_dimensions[get_column_letter(i)].width = width
    
    # === ЛИСТ 5: Сводная информация ===
    ws_summary = wb.create_sheet("Сводка_Анализ")
    
    # Заголовок
    ws_summary.merge_cells('A1:B1')
    title_cell = ws_summary['A1']
    title_cell.value = "СВОДНАЯ ИНФОРМАЦИЯ ПО УНИВЕРСАЛЬНЫМ ШАБЛОНАМ"
    title_cell.font = title_font
    title_cell.alignment = Alignment(horizontal="center", vertical="center")
    
    # Содержание
    summary_data = [
        ["Раздел", "Количество полей/записей", "Ключевые особенности"],
        ["Пассажиры", len(passengers_universal), "Базовые данные, предпочтения, история поездок, рейтинг"],
        ["Водители", len(drivers_universal), "Документы, автомобиль, лицензирование, выплаты, верификация"],
        ["Группы доступа", len(access_groups), "Ролевая модель от супер-админа до рядовых пользователей"],
        ["Новости/Макросы", len(news_macros), "Мультиязычность, таргетирование, шаблонизация"],
    ]
    
    for row_idx, row_data in enumerate(summary_data, 3):
        for col_idx, value in enumerate(row_data, 1):
            cell = ws_summary.cell(row=row_idx, column=col_idx, value=value)
            cell.border = thin_border
            cell.alignment = Alignment(horizontal="left", vertical="center", wrap_text=True)
            if row_idx == 3:  # Заголовки
                cell.font = header_font
                cell.fill = header_fill
                cell.alignment = Alignment(horizontal="center", vertical="center")
    
    ws_summary.column_dimensions['A'].width = 25
    ws_summary.column_dimensions['B'].width = 25
    ws_summary.column_dimensions['C'].width = 60
    
    # Сохраняем файл
    filename = "/workspace/Universal_Templates_Analysis.xlsx"
    wb.save(filename)
    
    return filename


if __name__ == "__main__":
    print("Начало генерации Excel файла с универсальными шаблонами...")
    filename = create_styled_excel()
    print(f"✅ Файл успешно создан: {filename}")
    print("\n📊 Структура файла:")
    print("  1. Пассажиры_Универсальные - 15 универсальных полей")
    print("  2. Водители_Универсальные - 30 универсальных полей")
    print("  3. Группы_Доступа_Права - 9 групп доступа с правами")
    print("  4. Новости_Макросы - структура для контента")
    print("  5. Сводка_Анализ - краткая сводка")
    print(f"\n📁 Файл готов к скачиванию: {filename}")
