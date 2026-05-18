from PIL import Image, ImageDraw, ImageFont
import os

# Create a mockup screenshot of the website
width = 1920
height = 3000

# Create image with white background
img = Image.new('RGB', (width, height), color='#ffffff')
draw = ImageDraw.Draw(img)

# Try to use a nice font, fallback to default if not available
try:
    title_font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 48)
    heading_font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 36)
    text_font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 20)
    small_font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
except:
    title_font = ImageFont.load_default()
    heading_font = ImageFont.load_default()
    text_font = ImageFont.load_default()
    small_font = ImageFont.load_default()

# Colors
purple_gradient_start = (102, 126, 234)
purple_gradient_end = (118, 75, 162)
dark_text = (45, 55, 72)
light_text = (255, 255, 255)
gray_text = (113, 128, 150)
price_color = (102, 126, 234)

# Draw Header (purple gradient bar)
header_height = 80
for y in range(header_height):
    for x in range(width):
        ratio = x / width
        r = int(purple_gradient_start[0] + (purple_gradient_end[0] - purple_gradient_start[0]) * ratio)
        g = int(purple_gradient_start[1] + (purple_gradient_end[1] - purple_gradient_start[1]) * ratio)
        b = int(purple_gradient_start[2] + (purple_gradient_end[2] - purple_gradient_start[2]) * ratio)
        draw.rectangle([(x, y), (x+1, y+1)], fill=(r, g, b))

# Logo
draw.text((50, 20), "🤖 DREAME", fill='white', font=title_font)

# Navigation
nav_items = ["Продукты", "Преимущества", "Контакты"]
nav_x = width - 300
for i, item in enumerate(nav_items):
    draw.text((nav_x + i * 120, 30), item, fill='white', font=text_font)

# Hero Section
hero_y = 80
hero_height = 300
for y in range(hero_y, hero_y + hero_height):
    ratio = (y - hero_y) / hero_height
    r = int(245 + (195 - 245) * ratio)
    g = int(247 + (207 - 247) * ratio)
    b = int(250 + (226 - 250) * ratio)
    draw.rectangle([(0, y), (width, y+1)], fill=(r, g, b))

# Hero text
draw.text((width//2 - 400, hero_y + 60), "Умные роботы-пылесосы Dreame", fill=dark_text, font=title_font)
draw.text((width//2 - 300, hero_y + 130), "Технологии будущего для чистоты вашего дома уже сегодня", fill=gray_text, font=text_font)

# Products section title
products_y = hero_y + hero_height + 50
draw.text((width//2 - 150, products_y), "Наши модели", fill=dark_text, font=heading_font)

# Product cards
product_data = [
    ("🌀", "Dreame L10s Ultra", "Флагманская модель с автоматической станцией самоочистки", 
     ["Мощность всасывания 5300 Па", "Лазерная навигация LiDAR", "Автоматическая мойка швабры", 
      "Время работы до 210 минут", "Умное картографирование"], "89 990 ₽"),
    ("⚡", "Dreame D10 Plus", "Оптимальное соотношение цены и качества",
     ["Мощность всасывания 4000 Па", "Навигация LiDAR", "Станция самоочистки",
      "Время работы до 170 минут", "Поддержка Alexa и Google"], "54 990 ₽"),
    ("🎯", "Dreame W10 Pro", "Профессиональная уборка с функцией мытья полов",
     ["Мощность всасывания 4000 Па", "Вращающиеся швабры", "Автоматическая сушка",
      "Время работы до 190 минут", "3D-обход препятствий"], "69 990 ₽"),
    ("💎", "Dreame X40 Ultra", "Премиум модель с максимальным функционалом",
     ["Мощность всасывания 12000 Па", "Двойные вращающиеся швабры", "Расширение кромок MopExtend",
      "Время работы до 260 минут", "ИИ-распознавание объектов"], "119 990 ₽"),
]

card_width = 400
card_height = 420
start_x = 160
card_y = products_y + 60

for i, (emoji, name, desc, features, price) in enumerate(product_data):
    card_x = start_x + i * (card_width + 40)
    
    # Card shadow
    draw.rectangle([(card_x+5, card_y+5), (card_x+card_width+5, card_y+card_height+5)], fill=(200, 200, 200))
    
    # Card background
    draw.rectangle([(card_x, card_y), (card_x+card_width, card_y+card_height)], fill='white')
    
    # Product image area (gradient background)
    img_area_height = 120
    for y in range(card_y, card_y + img_area_height):
        ratio = (y - card_y) / img_area_height
        r = int(224 + (245 - 224) * ratio)
        g = int(229 + (247 - 229) * ratio)
        b = int(236 + (250 - 236) * ratio)
        draw.rectangle([(card_x, y), (card_x+card_width, y+1)], fill=(r, g, b))
    
    # Emoji
    draw.text((card_x + card_width//2 - 20, card_y + 35), emoji, font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 60) if os.path.exists("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf") else ImageFont.load_default())
    
    # Product name
    draw.text((card_x + 20, card_y + img_area_height + 15), name, fill=dark_text, font=heading_font if i == 0 else ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 24) if os.path.exists("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") else ImageFont.load_default())
    
    # Description
    draw.text((card_x + 20, card_y + img_area_height + 50), desc[:40] + "..." if len(desc) > 40 else desc, fill=gray_text, font=small_font)
    
    # Features
    feature_y = card_y + img_area_height + 85
    for j, feature in enumerate(features[:3]):
        draw.text((card_x + 20, feature_y + j * 25), f"✓ {feature}", fill=gray_text, font=small_font)
    
    # Price
    draw.text((card_x + 20, card_y + card_height - 60), price, fill=price_color, font=heading_font)
    
    # Button
    btn_y = card_y + card_height - 45
    draw.rounded_rectangle([(card_x + 20, btn_y), (card_x + card_width - 20, btn_y + 35)], radius=17, fill=purple_gradient_start)
    draw.text((card_x + card_width//2 - 50, btn_y + 8), "Заказать", fill='white', font=small_font)

# Features section
features_y = card_y + card_height + 80
features_bg_height = 350
for y in range(features_y, features_y + features_bg_height):
    ratio = y / features_bg_height
    r = int(purple_gradient_start[0] + (purple_gradient_end[0] - purple_gradient_start[0]) * ratio)
    g = int(purple_gradient_start[1] + (purple_gradient_end[1] - purple_gradient_start[1]) * ratio)
    b = int(purple_gradient_start[2] + (purple_gradient_end[2] - purple_gradient_start[2]) * ratio)
    draw.rectangle([(0, y), (width, y+1)], fill=(r, g, b))

draw.text((width//2 - 220, features_y + 30), "Почему выбирают Dreame", fill='white', font=heading_font)

feature_items = [
    ("🧠", "Умная навигация", "LiDAR сканирование и построение точной карты"),
    ("🔋", "Долгая работа", "До 260 минут автономной работы на одном заряде"),
    ("📱", "Управление со смартфона", "Полный контроль через мобильное приложение"),
    ("🛡️", "Гарантия качества", "2 года официальной гарантии и поддержка"),
]

for i, (emoji, title, desc) in enumerate(feature_items):
    fx = 150 + i * 420
    fy = features_y + 100
    draw.text((fx, fy), emoji, font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 50) if os.path.exists("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf") else ImageFont.load_default())
    draw.text((fx, fy + 60), title, fill='white', font=text_font)
    draw.text((fx, fy + 95), desc, fill=(220, 220, 255), font=small_font)

# Contact section
contact_y = features_y + features_bg_height + 50
draw.text((width//2 - 150, contact_y), "Оформить заказ", fill=dark_text, font=heading_font)

# Form mockup
form_x = width//2 - 300
form_y = contact_y + 50
form_width = 600
form_height = 350
draw.rectangle([(form_x, form_y), (form_x + form_width, form_y + form_height)], fill='white')
draw.rectangle([(form_x-2, form_y-2), (form_x + form_width+2, form_y + form_height+2)], outline=(226, 232, 240), width=2)

# Form fields
form_fields = ["Ваше имя", "Телефон", "Email", "Выберите модель", "Комментарий"]
field_y = form_y + 30
for field in form_fields:
    draw.text((form_x + 20, field_y), field, fill=dark_text, font=small_font)
    draw.rectangle([(form_x + 20, field_y + 25), (form_x + form_width - 20, field_y + 55)], outline=(226, 232, 240), width=2, fill=(250, 250, 250))
    field_y += 70

# Submit button
btn_y = form_y + form_height - 50
draw.rounded_rectangle([(form_x + 20, btn_y), (form_x + form_width - 20, btn_y + 45)], radius=22, fill=purple_gradient_start)
draw.text((width//2 - 80, btn_y + 13), "Отправить заявку", fill='white', font=text_font)

# Footer
footer_y = form_y + form_height + 50
footer_height = 150
draw.rectangle([(0, footer_y), (width, footer_y + footer_height)], fill=dark_text)

draw.text((width//2 - 200, footer_y + 20), "О компании  Доставка и оплата  Гарантия  Сервисные центры", fill=(226, 232, 240), font=small_font)
draw.text((width//2 - 150, footer_y + 60), "© 2024 Dreame Russia. Все права защищены.", fill='white', font=small_font)
draw.text((width//2 - 150, footer_y + 90), "📞 8 (800) 000-00-00 | 📧 info@dreame-russia.ru", fill='white', font=small_font)

# Save the image
output_path = '/workspace/dreame-store-mockup.png'
img.save(output_path)
print(f"Mockup saved as {output_path}")
print(f"Image size: {width}x{height} pixels")
