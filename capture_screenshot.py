from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from webdriver_manager.chrome import ChromeDriverManager
from PIL import Image
import os

# Setup Chrome options for headless mode
chrome_options = Options()
chrome_options.add_argument('--headless')
chrome_options.add_argument('--no-sandbox')
chrome_options.add_argument('--disable-dev-shm-usage')
chrome_options.add_argument('--disable-gpu')
chrome_options.add_argument('--window-size=1920,1080')

# Get absolute path to HTML file
html_file = os.path.abspath('/workspace/dreame-store.html')
file_url = f'file://{html_file}'

print(f"Opening: {file_url}")

try:
    # Initialize the browser
    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=chrome_options)
    
    # Open the HTML file
    driver.get(file_url)
    
    # Wait for page to load
    import time
    time.sleep(2)
    
    # Take screenshot
    driver.save_screenshot('/workspace/dreame-store-screenshot.png')
    print("Screenshot saved as dreame-store-screenshot.png")
    
    # Close browser
    driver.quit()
    
    # Display image info
    img = Image.open('/workspace/dreame-store-screenshot.png')
    print(f"Image size: {img.size[0]}x{img.size[1]} pixels")
    print(f"Image format: {img.format}")
    
except Exception as e:
    print(f"Error: {e}")
    import traceback
    traceback.print_exc()
