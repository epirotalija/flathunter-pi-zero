#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
export FLATHUNTER_HEADLESS_BROWSER=yes
export CHROME_BIN=/usr/bin/chromium
export CHROME_PATH=/usr/bin/chromium
export GOOGLE_CHROME_BIN=/usr/bin/chromium

echo "Chromium version detected: $(chromium --version | head -1)"
echo "Starting Flathunter..."

# Clean up any existing wrong-architecture ChromeDriver
rm -rf /home/epi/.local/share/undetected_chromedriver/

# Create a Python script to patch Chrome detection and download correct ChromeDriver
python3 << 'EOF'
import os
import sys
import subprocess
import platform

# Set environment variables
os.environ['CHROME_BIN'] = '/usr/bin/chromium'
os.environ['CHROME_PATH'] = '/usr/bin/chromium'
os.environ['GOOGLE_CHROME_BIN'] = '/usr/bin/chromium'

# Patch the chrome_wrapper module
import flathunter.chrome_wrapper as cw

# Override the get_chrome_version function
def get_chrome_version_patched():
    """Patched version that works with Pi Zero Chromium"""
    try:
        # Try to get version from chromium
        result = subprocess.run(['/usr/bin/chromium', '--version'], 
                              capture_output=True, text=True, timeout=10)
        if result.returncode == 0:
            version_line = result.stdout.strip()
            print(f"Chromium version output: {version_line}")
            # Extract version number (e.g., "Chromium 141.0.7390.54" -> 141)
            import re
            match = re.search(r'(\d+)\.', version_line)
            if match:
                version = int(match.group(1))
                print(f"Detected Chrome version: {version}")
                return version
    except Exception as e:
        print(f"Error detecting Chrome version: {e}")
    
    # Fallback to version 141 (current Chromium version)
    print("Using fallback Chrome version: 141")
    return 141

# Replace the function
cw.get_chrome_version = get_chrome_version_patched

# Also patch undetected_chromedriver to use correct architecture
import undetected_chromedriver as uc

# Override the Chrome class to force ARM architecture
original_chrome_init = uc.Chrome.__init__

def patched_chrome_init(self, *args, **kwargs):
    """Patched Chrome init that forces ARM architecture"""
    print("Patching ChromeDriver for ARM architecture...")
    
    # Force the binary path to use system chromedriver or download ARM version
    if 'options' not in kwargs:
        kwargs['options'] = uc.ChromeOptions()
    
    # Add ARM-specific arguments
    kwargs['options'].add_argument('--no-sandbox')
    kwargs['options'].add_argument('--disable-dev-shm-usage')
    kwargs['options'].add_argument('--disable-gpu')
    kwargs['options'].add_argument('--headless=new')
    
    # Try to use system chromedriver first
    try:
        import shutil
        chromedriver_path = shutil.which('chromedriver')
        if chromedriver_path:
            print(f"Using system chromedriver: {chromedriver_path}")
            kwargs['driver_executable_path'] = chromedriver_path
    except:
        pass
    
    return original_chrome_init(self, *args, **kwargs)

uc.Chrome.__init__ = patched_chrome_init

# Now run flathunt
import flathunt
flathunt.main()
EOF
