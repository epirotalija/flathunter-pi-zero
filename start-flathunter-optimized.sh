#!/bin/bash
# Optimized Flathunter startup script for Pi Zero W
# Uses aggressive memory-saving Chrome flags to reduce crashes

echo "🍓 Starting Flathunter with optimized Chrome settings for Pi Zero..."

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

# Create optimized Chrome options
cat > chrome_options.py << 'EOF'
import undetected_chromedriver as uc
from selenium.webdriver.chrome.options import Options

def get_optimized_chrome_options():
    options = Options()
    
    # Aggressive memory-saving flags for Pi Zero
    options.add_argument("--no-sandbox")
    options.add_argument("--headless")
    options.add_argument("--disable-gpu")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-background-timer-throttling")
    options.add_argument("--disable-renderer-backgrounding")
    options.add_argument("--disable-backgrounding-occluded-windows")
    options.add_argument("--disable-features=TranslateUI")
    options.add_argument("--disable-ipc-flooding-protection")
    options.add_argument("--disable-hang-monitor")
    options.add_argument("--disable-prompt-on-repost")
    options.add_argument("--disable-sync")
    options.add_argument("--disable-web-security")
    options.add_argument("--disable-features=VizDisplayCompositor")
    options.add_argument("--disable-extensions")
    options.add_argument("--disable-plugins")
    options.add_argument("--disable-images")
    options.add_argument("--disable-javascript")
    options.add_argument("--disable-css")
    options.add_argument("--disable-fonts")
    options.add_argument("--disable-background-networking")
    options.add_argument("--disable-default-apps")
    options.add_argument("--disable-sync")
    options.add_argument("--disable-translate")
    options.add_argument("--disable-logging")
    options.add_argument("--disable-permissions-api")
    options.add_argument("--disable-presentation-api")
    options.add_argument("--disable-print-preview")
    options.add_argument("--disable-speech-api")
    options.add_argument("--disable-file-system")
    options.add_argument("--disable-forms")
    options.add_argument("--disable-geolocation")
    options.add_argument("--disable-media-stream")
    options.add_argument("--disable-notifications")
    options.add_argument("--disable-payment-request")
    options.add_argument("--disable-speech-synthesis")
    options.add_argument("--disable-usb")
    options.add_argument("--disable-webgl")
    options.add_argument("--disable-webgl2")
    options.add_argument("--disable-3d-apis")
    options.add_argument("--disable-accelerated-2d-canvas")
    options.add_argument("--disable-accelerated-jpeg-decoding")
    options.add_argument("--disable-accelerated-mjpeg-decode")
    options.add_argument("--disable-accelerated-video-decode")
    options.add_argument("--disable-gpu-compositing")
    options.add_argument("--disable-gpu-rasterization")
    options.add_argument("--disable-gpu-sandbox")
    options.add_argument("--disable-software-rasterizer")
    options.add_argument("--disable-threaded-compositing")
    options.add_argument("--disable-threaded-scrolling")
    options.add_argument("--disable-checker-imaging")
    options.add_argument("--disable-new-tab-first-run")
    options.add_argument("--disable-background-mode")
    options.add_argument("--disable-client-side-phishing-detection")
    options.add_argument("--disable-component-extensions-with-background-pages")
    options.add_argument("--disable-domain-reliability")
    options.add_argument("--disable-features=AudioServiceOutOfProcess")
    options.add_argument("--disable-features=MediaRouter")
    options.add_argument("--disable-features=TranslateUI")
    options.add_argument("--disable-features=VizDisplayCompositor")
    options.add_argument("--disable-ipc-flooding-protection")
    options.add_argument("--disable-hang-monitor")
    options.add_argument("--disable-prompt-on-repost")
    options.add_argument("--disable-sync")
    options.add_argument("--disable-web-security")
    options.add_argument("--disable-features=VizDisplayCompositor")
    
    # Memory limits
    options.add_argument("--memory-pressure-off")
    options.add_argument("--max_old_space_size=64")
    options.add_argument("--js-flags=--max-old-space-size=64")
    
    # Window size (smaller = less memory)
    options.add_argument("--window-size=800,600")
    
    # Process limits
    options.add_argument("--single-process")
    options.add_argument("--no-zygote")
    options.add_argument("--disable-zygote")
    
    return options
EOF

# Patch undetected_chromedriver to use optimized options
python3 << EOF
import sys
sys.path.insert(0, '.')

# Monkey patch undetected_chromedriver
import undetected_chromedriver as uc
from chrome_options import get_optimized_chrome_options

# Override the Chrome options
original_init = uc.Chrome.__init__

def patched_chrome_init(self, *args, **kwargs):
    # Use our optimized options
    kwargs['options'] = get_optimized_chrome_options()
    return original_init(self, *args, **kwargs)

uc.Chrome.__init__ = patched_chrome_init

# Run Flathunter
import subprocess
subprocess.run(['python', 'flathunt.py', '--config', 'config.yaml'])
EOF

echo "✅ Flathunter completed with optimized Chrome settings!"
