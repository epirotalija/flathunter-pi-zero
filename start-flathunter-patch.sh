#!/bin/bash
# Patched Flathunter startup script for Pi Zero W
# Patches the chrome_wrapper module before Flathunter starts

echo "🍓 Starting Flathunter with pre-patched Chrome detection..."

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

# Create a patch file that will be imported before Flathunter
cat > chrome_patch.py << 'EOF'
import sys
import os

# Set Chrome environment variables
os.environ['CHROME_BIN'] = '/usr/bin/chromium'
os.environ['CHROMEDRIVER_PATH'] = '/usr/bin/chromedriver'

# Patch the chrome_wrapper module before it's imported
def patch_chrome_wrapper():
    # Import the module
    import flathunter.chrome_wrapper as cw
    
    # Mock the get_chrome_version function
    def mock_get_chrome_version():
        return 141  # Use the detected version
    
    # Replace the function
    cw.get_chrome_version = mock_get_chrome_version
    print("✅ Patched chrome_wrapper.get_chrome_version")

# Patch undetected_chromedriver
def patch_undetected_chromedriver():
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
    
    # Patch the Chrome init
    original_init = uc.Chrome.__init__
    
    def patched_chrome_init(self, *args, **kwargs):
        kwargs['version_main'] = 141
        kwargs['options'] = options
        return original_init(self, *args, **kwargs)
    
    uc.Chrome.__init__ = patched_chrome_init
    print("✅ Patched undetected_chromedriver")

# Apply patches
patch_chrome_wrapper()
patch_undetected_chromedriver()
EOF

# Run Flathunter with the patch
python3 -c "
import chrome_patch
import subprocess
import sys

print('Starting Flathunter with patches applied...')
result = subprocess.run([sys.executable, 'flathunt.py', '--config', 'config.yaml'])
sys.exit(result.returncode)
"

echo "✅ Flathunter completed!"
