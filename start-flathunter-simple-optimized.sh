#!/bin/bash
# Simple optimized Flathunter startup script for Pi Zero W
# Uses basic memory-saving Chrome flags

echo "🍓 Starting Flathunter with simple optimized Chrome settings..."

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

# Create a simple patch for undetected_chromedriver
python3 << 'EOF'
import undetected_chromedriver as uc
from selenium.webdriver.chrome.options import Options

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

# Monkey patch undetected_chromedriver
original_init = uc.Chrome.__init__

def patched_chrome_init(self, *args, **kwargs):
    kwargs['options'] = options
    return original_init(self, *args, **kwargs)

uc.Chrome.__init__ = patched_chrome_init

print("Chrome options patched successfully!")
print("Starting Flathunter...")

# Run Flathunter
import subprocess
import sys
result = subprocess.run([sys.executable, 'flathunt.py', '--config', 'config.yaml'])
sys.exit(result.returncode)
EOF

echo "✅ Flathunter completed!"
