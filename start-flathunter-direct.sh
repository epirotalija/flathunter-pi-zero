#!/bin/bash
# Direct patch Flathunter startup script for Pi Zero W
# Directly modifies the chrome_wrapper.py file

echo "🍓 Starting Flathunter with direct Chrome wrapper patch..."

# Activate virtual environment
source venv/bin/activate

# Set Chrome environment variables
export CHROME_BIN=/usr/bin/chromium
export CHROMEDRIVER_PATH=/usr/bin/chromedriver

# Clean up any wrong-architecture ChromeDriver
rm -rf ~/.local/share/undetected_chromedriver/

# Get Chrome version
CHROME_VERSION=$(chromium --version 2>&1 | grep -oP '\d+\.\d+\.\d+\.\d+' | head -1 | cut -d. -f1)
echo "Detected Chrome version: $CHROME_VERSION"

# Create a backup of the original chrome_wrapper.py
cp flathunter/chrome_wrapper.py flathunter/chrome_wrapper.py.backup

# Create a patched version of chrome_wrapper.py
cat > flathunter/chrome_wrapper.py << 'EOF'
import os
import subprocess
import re
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.webdriver import WebDriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException
import undetected_chromedriver as uc
from flathunter.exceptions import ChromeNotFound

def get_chrome_version():
    """Get Chrome version - patched for Pi Zero"""
    try:
        # Try to get version from chromium
        result = subprocess.run(['chromium', '--version'], capture_output=True, text=True)
        if result.returncode == 0:
            version_match = re.search(r'(\d+)\.\d+\.\d+\.\d+', result.stdout)
            if version_match:
                return int(version_match.group(1))
    except:
        pass
    
    # Fallback to detected version
    return 141

def get_chrome_driver(driver_arguments):
    """Get Chrome driver with optimized settings for Pi Zero"""
    chrome_version = get_chrome_version()
    
    # Create optimized options
    options = Options()
    options.add_argument("--no-sandbox")
    options.add_argument("--headless")
    options.add_argument("--disable-gpu")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-images")
    options.add_argument("--disable-javascript")
    options.add_argument("--disable-css")
    options.add_argument("--disable-fonts")
    options.add_argument("--disable-extensions")
    options.add_argument("--disable-plugins")
    options.add_argument("--disable-background-timer-throttling")
    options.add_argument("--disable-renderer-backgrounding")
    options.add_argument("--disable-backgrounding-occluded-windows")
    options.add_argument("--window-size=800,600")
    options.add_argument("--memory-pressure-off")
    options.add_argument("--max_old_space_size=64")
    
    # Add any additional driver arguments
    for arg in driver_arguments:
        options.add_argument(arg)
    
    try:
        # Use undetected_chromedriver with our optimized options
        driver = uc.Chrome(version_main=chrome_version, options=options)
        return driver
    except Exception as e:
        print(f"Error creating Chrome driver: {e}")
        raise ChromeNotFound()

def get_chrome_driver_path():
    """Get Chrome driver path"""
    return os.environ.get('CHROMEDRIVER_PATH', '/usr/bin/chromedriver')
EOF

echo "✅ Patched chrome_wrapper.py directly"

# Run Flathunter
python flathunt.py --config config.yaml

# Restore original file
mv flathunter/chrome_wrapper.py.backup flathunter/chrome_wrapper.py

echo "✅ Flathunter completed and original file restored!"
