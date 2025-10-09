#!/bin/bash
# Optimized Flathunter startup script for Pi Zero
# Handles Chrome timeouts and memory issues

set -e

echo "🍓 Starting Flathunter with optimized settings for Pi Zero..."

# Activate virtual environment
source venv/bin/activate

# Clean up any existing Chrome processes
echo "🧹 Cleaning up existing Chrome processes..."
sudo pkill -f chromium || true
sudo pkill -f chromedriver || true
sleep 2

# Create a backup of the original chrome_wrapper.py
if [ ! -f flathunter/chrome_wrapper.py.backup ]; then
    cp flathunter/chrome_wrapper.py flathunter/chrome_wrapper.py.backup
    echo "📁 Created backup of chrome_wrapper.py"
fi

# Get Chrome version
CHROME_VERSION=$(chromium --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
echo "🔍 Detected Chrome version: $CHROME_VERSION"

# Create optimized Chrome options patch
cat > chrome_patch.py << 'EOF'
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'flathunter'))

# Patch chrome_wrapper.py to use optimized settings
chrome_wrapper_path = 'flathunter/chrome_wrapper.py'

with open(chrome_wrapper_path, 'r') as f:
    content = f.read()

# Replace the get_chrome_driver function with optimized version
optimized_function = '''
def get_chrome_driver(driver_arguments):
    """Get Chrome driver with Pi Zero optimizations"""
    from selenium import webdriver
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.chrome.options import Options
    from selenium.webdriver.common.desired_capabilities import DesiredCapabilities
    import time
    
    # Use system chromedriver
    service = Service('/usr/bin/chromedriver')
    
    # Create optimized Chrome options for Pi Zero
    options = Options()
    
    # Essential headless mode
    options.add_argument('--headless')
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    
    # Memory optimizations
    options.add_argument('--memory-pressure-off')
    options.add_argument('--max_old_space_size=128')
    options.add_argument('--disable-background-timer-throttling')
    options.add_argument('--disable-backgrounding-occluded-windows')
    options.add_argument('--disable-renderer-backgrounding')
    options.add_argument('--disable-features=TranslateUI')
    options.add_argument('--disable-ipc-flooding-protection')
    
    # Performance optimizations
    options.add_argument('--disable-extensions')
    options.add_argument('--disable-plugins')
    options.add_argument('--disable-images')
    options.add_argument('--disable-javascript')
    options.add_argument('--disable-gpu')
    options.add_argument('--disable-software-rasterizer')
    options.add_argument('--disable-background-networking')
    options.add_argument('--disable-default-apps')
    options.add_argument('--disable-sync')
    options.add_argument('--disable-translate')
    options.add_argument('--hide-scrollbars')
    options.add_argument('--mute-audio')
    options.add_argument('--no-first-run')
    options.add_argument('--disable-logging')
    options.add_argument('--disable-permissions-api')
    options.add_argument('--disable-presentation-api')
    options.add_argument('--disable-print-preview')
    options.add_argument('--disable-speech-api')
    options.add_argument('--disable-file-system')
    options.add_argument('--disable-web-security')
    options.add_argument('--disable-features=VizDisplayCompositor')
    
    # Network optimizations
    options.add_argument('--aggressive-cache-discard')
    options.add_argument('--disable-background-downloads')
    options.add_argument('--disable-client-side-phishing-detection')
    options.add_argument('--disable-component-extensions-with-background-pages')
    options.add_argument('--disable-domain-reliability')
    options.add_argument('--disable-hang-monitor')
    options.add_argument('--disable-prompt-on-repost')
    options.add_argument('--disable-web-resources')
    
    # Timeout optimizations
    options.add_argument('--timeout=300')
    options.add_argument('--page-load-strategy=eager')
    
    # Add custom driver arguments
    for arg in driver_arguments:
        options.add_argument(arg)
    
    # Set capabilities for better performance
    caps = DesiredCapabilities.CHROME
    caps['goog:chromeOptions'] = {
        'args': options.arguments,
        'prefs': {
            'profile.default_content_setting_values': {
                'images': 2,  # Block images
                'javascript': 2,  # Block JavaScript
                'plugins': 2,  # Block plugins
                'popups': 2,  # Block popups
                'geolocation': 2,  # Block geolocation
                'notifications': 2,  # Block notifications
                'media_stream': 2,  # Block media stream
            }
        }
    }
    
    # Increase timeouts
    service.start_error_message = "ChromeDriver failed to start"
    
    try:
        print("🚀 Starting Chrome with optimized settings...")
        driver = webdriver.Chrome(service=service, options=options)
        
        # Set timeouts
        driver.set_page_load_timeout(300)  # 5 minutes
        driver.implicitly_wait(30)  # 30 seconds
        
        print("✅ Chrome started successfully!")
        return driver
        
    except Exception as e:
        print(f"❌ Failed to start Chrome: {e}")
        raise ChromeNotFound()
'''

# Find and replace the get_chrome_driver function
import re
pattern = r'def get_chrome_driver\(driver_arguments\):.*?(?=\n\ndef|\nclass|\Z)'
new_content = re.sub(pattern, optimized_function, content, flags=re.DOTALL)

with open(chrome_wrapper_path, 'w') as f:
    f.write(new_content)

print("✅ Patched chrome_wrapper.py with Pi Zero optimizations")
EOF

# Apply the patch
python3 chrome_patch.py

# Clean up patch file
rm chrome_patch.py

# Set environment variables for better performance
export MALLOC_ARENA_MAX=2
export MALLOC_MMAP_THRESHOLD_=131072
export MALLOC_TRIM_THRESHOLD_=131072
export MALLOC_TOP_PAD_=131072
export MALLOC_MMAP_MAX_=65536

# Run Flathunter with timeout protection
echo "🏠 Starting Flathunter..."
timeout 1800 python3 flathunt.py || {
    echo "⏰ Flathunter timed out after 30 minutes"
    exit 1
}

# Restore original file
if [ -f flathunter/chrome_wrapper.py.backup ]; then
    cp flathunter/chrome_wrapper.py.backup flathunter/chrome_wrapper.py
    echo "✅ Flathunter completed and original file restored!"
fi