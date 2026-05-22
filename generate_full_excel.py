#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Скрипт для генерации полного Excel-файла с ВСЕМИ данными из WBTaxi.
Читает данные напрямую из src/data/templates.ts
"""

import re
import json
import openpyxl
from openpyxl.styles import Font, Alignment, Border, Side, PatternFill
from openpyxl.utils import get_column_letter

def parse_templates_ts(filepath):
    """Парсинг файла templates.ts и извлечение всех шаблонов"""
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    templates = []
    
    # Разбиваем на блоки по открывающим скобкам объектов
    # Ищем все объекты { ... } содержащие id и category
    blocks = re.split(r'\n\s*\},\s*\n', content)
    
    for block in blocks:
        if '{' not in block or 'id:' not in block or 'category:' not in block:
            continue
        
        # Добавляем закрывающую скобку если её нет
        if not block.strip().endswith('}'):
            block = block.strip() + '}'
        
        try:
            # Извлекаем поля вручную
            id_match = re.search(r'id:\s*(\d+)', block)
            category_match = re.search(r'category:\s*"([^"]+)"', block)
            section_match = re.search(r'section:\s*"([^"]+)"', block)
            topic_match = re.search(r'topic:\s*"([^"]+)"', block)
            question_match = re.search(r'question:\s*"((?:[^"\\]|\\.)*)"', block, re.DOTALL)
            template_match = re.search(r'template:\s*"((?:[^"\\]|\\.)*)"', block, re.DOTALL)
            is_universal_match = re.search(r'isUniversal:\s*(true|false)', block)
            universal_note_match = re.search(r'universalNote:\s*"((?:[^"\\]|\\.)*)"', block, re.DOTALL)
            priority_match = re.search(r'priority:\s*"([^"]*)"', block)
            
            if not all([id_match, category_match, section_match, topic_match, question_match, template_match, is_universal_match]):
                continue
            
            def clean_string(s):
                if s is None:
                    return ''
                return s.replace('\\n', '\n').replace('\\"', '"').replace('\\\\', '\\')
            
            template = {
                'id': int(id_match.group(1)),
                'category': category_match.group(1),
                'section': section_match.group(1),
                'topic': topic_match.group(1),
                'question': clean_string(question_match.group(1)),
                'template': clean_string(template_match.group(1)),
                'isUniversal': is_universal_match.group(1) == 'true',
                'universalNote': clean_string(universal_note_match.group(1)) if universal_note_match else '',
                'priority': priority_match.group(1) if priority_match else '-'
            }
            templates.append(template)
        except Exception as e:
            print(f"Ошибка при парсинге блока: {e}")
            continue
    
    return templates

def create_styled_cell(ws, row, col, value, font=None, alignment=None, border=None, fill=None):
    """Создание ячейки со стилями"""
    cell = ws.cell(row=row, column=col, value=value)
    if font:
        cell.font = font
    if alignment:
        cell.alignment = alignment
    if border:
        cell.border = border
    if fill:
        cell.fill = fill
    return cell

def set_column_widths(ws, widths):
    """Установка ширины колонок"""
    for col_letter, width in zip('ABCDEFGHI', widths):
        ws.column_dimensions[col_letter].width = width

def create_excel():
    # Парсим данные из templates.ts
    templates = parse_templates_ts('/workspace/src/data/templates.ts')
    
    print(f"Найдено шаблонов: {len(templates)}")
    print(f"Универсальных: {sum(1 for t in templates if t['isUniversal'])}")
    print(f"Пассажиры: {sum(1 for t in templates if t['category'] == 'passenger')}")
    print(f"Водители: {sum(1 for t in templates if t['category'] == 'driver')}")
    
    wb = openpyxl.Workbook()
    
    # Удаляем стандартный лист
    if "Sheet" in wb.sheetnames:
        del wb["Sheet"]
    
    # Стили
    header_font = Font(bold=True, size=11, color="FFFFFF")
    header_fill = PatternFill(start_color="4472C4", end_color="4472C4", fill_type="solid")
    header_alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    cell_alignment = Alignment(vertical="top", wrap_text=True)
    thin_border = Border(
        left=Side(style='thin'),
        right=Side(style='thin'),
        top=Side(style='thin'),
        bottom=Side(style='thin')
    )
    
    # Фильтруем универсальные шаблоны
    universal_templates = [t for t in templates if t['isUniversal']]
    
    # === ЛИСТ 1: Все универсальные шаблоны ===
    ws_all = wb.create_sheet("Все универсальные шаблоны")
    headers_all = ["ID", "Тип", "Раздел", "Тема", "Вопрос / Ситуация", "Шаблон ответа", "Примечание по адаптации", "Приоритет"]
    
    for col, h in enumerate(headers_all, 1):
        create_styled_cell(ws_all, 1, col, h, header_font, header_alignment, thin_border, header_fill)
    
    for row_idx, t in enumerate(universal_templates, 2):
        t_type = "Пассажиры" if t['category'] == 'passenger' else "Водители"
        row_data = [t['id'], t_type, t['section'], t['topic'], t['question'], t['template'], t.get('universalNote', ''), t['priority']]
        for col_idx, val in enumerate(row_data, 1):
            create_styled_cell(ws_all, row_idx, col_idx, val, alignment=cell_alignment, border=thin_border)
    
    set_column_widths(ws_all, [6, 12, 22, 24, 40, 80, 55, 12])
    
    # === ЛИСТ 2: Пассажиры (универсальные) ===
    ws_pass = wb.create_sheet("Пассажиры")
    headers_pass = ["ID", "Раздел", "Тема", "Вопрос / Ситуация", "Шаблон ответа", "Примечание по адаптации"]
    
    for col, h in enumerate(headers_pass, 1):
        create_styled_cell(ws_pass, 1, col, h, header_font, header_alignment, thin_border, header_fill)
    
    row_idx = 2
    for t in universal_templates:
        if t['category'] == 'passenger':
            row_data = [t['id'], t['section'], t['topic'], t['question'], t['template'], t.get('universalNote', '')]
            for col_idx, val in enumerate(row_data, 1):
                create_styled_cell(ws_pass, row_idx, col_idx, val, alignment=cell_alignment, border=thin_border)
            row_idx += 1
    
    set_column_widths(ws_pass, [6, 22, 24, 40, 80, 55])
    
    # === ЛИСТ 3: Водители (универсальные) ===
    ws_driver = wb.create_sheet("Водители")
    headers_driver = ["ID", "Раздел", "Тема", "Вопрос / Ситуация", "Шаблон ответа", "Примечание по адаптации", "Приоритет"]
    
    for col, h in enumerate(headers_driver, 1):
        create_styled_cell(ws_driver, 1, col, h, header_font, header_alignment, thin_border, header_fill)
    
    row_idx = 2
    for t in universal_templates:
        if t['category'] == 'driver':
            row_data = [t['id'], t['section'], t['topic'], t['question'], t['template'], t.get('universalNote', ''), t['priority']]
            for col_idx, val in enumerate(row_data, 1):
                create_styled_cell(ws_driver, row_idx, col_idx, val, alignment=cell_alignment, border=thin_border)
            row_idx += 1
    
    set_column_widths(ws_driver, [6, 22, 24, 40, 80, 55, 12])
    
    # === ЛИСТ 4: Сводная по разделам ===
    ws_summary = wb.create_sheet("Сводная по разделам")
    headers_summary = ["Тип", "Раздел", "Кол-во шаблонов", "Темы"]
    
    for col, h in enumerate(headers_summary, 1):
        create_styled_cell(ws_summary, 1, col, h, header_font, header_alignment, thin_border, header_fill)
    
    # Группируем по разделам
    sections = {}
    for t in universal_templates:
        key = f"{t['category']}_{t['section']}"
        if key not in sections:
            sections[key] = {'category': t['category'], 'section': t['section'], 'topics': set(), 'count': 0}
        sections[key]['topics'].add(t['topic'])
        sections[key]['count'] += 1
    
    row_idx = 2
    for key, data in sorted(sections.items()):
        t_type = "Пассажиры" if data['category'] == 'passenger' else "Водители"
        topics_str = ", ".join(sorted(data['topics']))
        row_data = [t_type, data['section'], data['count'], topics_str]
        for col_idx, val in enumerate(row_data, 1):
            create_styled_cell(ws_summary, row_idx, col_idx, val, alignment=cell_alignment, border=thin_border)
        row_idx += 1
    
    set_column_widths(ws_summary, [14, 28, 18, 70])
    
    # === ЛИСТ 5: ВСЕ шаблоны (полный список) ===
    ws_all_full = wb.create_sheet("ВСЕ шаблоны (полный)")
    headers_all_full = ["ID", "Тип", "Раздел", "Тема", "Вопрос / Ситуация", "Шаблон ответа", "Универсальный", "Примечание", "Приоритет"]
    
    for col, h in enumerate(headers_all_full, 1):
        create_styled_cell(ws_all_full, 1, col, h, header_font, header_alignment, thin_border, header_fill)
    
    for row_idx, t in enumerate(templates, 2):
        t_type = "Пассажиры" if t['category'] == 'passenger' else "Водители"
        is_univ = "Да" if t['isUniversal'] else "Нет"
        row_data = [t['id'], t_type, t['section'], t['topic'], t['question'], t['template'], is_univ, t.get('universalNote', ''), t.get('priority', '-')]
        for col_idx, val in enumerate(row_data, 1):
            create_styled_cell(ws_all_full, row_idx, col_idx, val, alignment=cell_alignment, border=thin_border)
    
    set_column_widths(ws_all_full, [6, 12, 22, 24, 40, 80, 14, 55, 12])
    
    # === ЛИСТ 6: По разделам (детализация) ===
    sections_detail = {}
    for t in templates:
        key = f"{t['section']}"
        if key not in sections_detail:
            sections_detail[key] = []
        sections_detail[key].append(t)
    
    ws_sections = wb.create_sheet("Детализация по разделам")
    
    current_row = 1
    for section_name in sorted(sections_detail.keys()):
        items = sections_detail[section_name]
        
        # Заголовок раздела
        section_header_font = Font(bold=True, size=14, color="FFFFFF")
        section_fill = PatternFill(start_color="2E75B6", end_color="2E75B6", fill_type="solid")
        create_styled_cell(ws_sections, current_row, 1, f"Раздел: {section_name}", section_header_font, 
                          Alignment(horizontal="left", vertical="center"), border=thin_border, fill=section_fill)
        ws_sections.merge_cells(start_row=current_row, start_column=1, end_row=current_row, end_column=8)
        current_row += 1
        
        # Заголовки таблицы
        headers_detail = ["ID", "Тип", "Тема", "Вопрос", "Шаблон", "Унив.", "Примечание", "Приоритет"]
        for col, h in enumerate(headers_detail, 1):
            create_styled_cell(ws_sections, current_row, col, h, header_font, header_alignment, thin_border, header_fill)
        current_row += 1
        
        # Данные
        for t in items:
            t_type = "Пассажиры" if t['category'] == 'passenger' else "Водители"
            is_univ = "Да" if t['isUniversal'] else "Нет"
            row_data = [t['id'], t_type, t['topic'], t['question'], t['template'], is_univ, t.get('universalNote', ''), t.get('priority', '-')]
            for col_idx, val in enumerate(row_data, 1):
                create_styled_cell(ws_sections, current_row, col_idx, val, alignment=cell_alignment, border=thin_border)
            current_row += 1
        
        # Пустая строка между разделами
        current_row += 1
    
    # Сохраняем файл
    filename = '/workspace/WBTaxi_Full_Templates.xlsx'
    wb.save(filename)
    print(f"\nФайл успешно создан: {filename}")
    print(f"Количество листов: {len(wb.sheetnames)}")
    print(f"Листы: {', '.join(wb.sheetnames)}")

if __name__ == '__main__':
    create_excel()
