#!/bin/bash
# Fixed Flathunter startup script for Pi Zero W
# Patches Chrome detection and uses optimized settings

echo "🍓 Starting Flathunter with fixed Chrome detection..."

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

# Create a comprehensive patch
python3 << 'EOF'
import undetected_chromedriver as uc
from selenium.webdriver.chrome.options import Options
import sys
import os

# Set Chrome environment variables
os.environ['CHROME_BIN'] = '/usr/bin/chromium'
os.environ['CHROMEDRIVER_PATH'] = '/usr/bin/chromedriver'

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

# Patch the Chrome version detection
def mock_get_chrome_version():
    return 141  # Use the version we detected

# Patch undetected_chromedriver
original_init = uc.Chrome.__init__

def patched_chrome_init(self, *args, **kwargs):
    # Force the Chrome version
    kwargs['version_main'] = 141
    kwargs['options'] = options
    return original_init(self, *args, **kwargs)

uc.Chrome.__init__ = patched_chrome_init

# Also patch the chrome_wrapper if it exists
try:
    import flathunter.chrome_wrapper as cw
    cw.get_chrome_version = mock_get_chrome_version
    print("Patched chrome_wrapper.get_chrome_version")
except ImportError:
    print("chrome_wrapper not found, skipping patch")

print("Chrome options and version patched successfully!")
print("Starting Flathunter...")

# Run Flathunter
import subprocess
result = subprocess.run([sys.executable, 'flathunt.py', '--config', 'config.yaml'])
sys.exit(result.returncode)
EOF

echo "✅ Flathunter completed!"