#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
export FLATHUNTER_HEADLESS_BROWSER=yes
export CHROME_BIN=/usr/bin/chromium
export CHROME_PATH=/usr/bin/chromium
export GOOGLE_CHROME_BIN=/usr/bin/chromium

# Test chromium version first
echo "Testing Chromium version..."
chromium --version || echo "Chromium --version failed"

# Try running with explicit Chrome path and version
echo "Starting Flathunter with explicit Chrome configuration..."
python -c "
import os
os.environ['CHROME_BIN'] = '/usr/bin/chromium'
os.environ['CHROME_PATH'] = '/usr/bin/chromium'
os.environ['GOOGLE_CHROME_BIN'] = '/usr/bin/chromium'

# Monkey patch the chrome detection
import flathunter.chrome_wrapper as cw
original_get_chrome_version = cw.get_chrome_version

def patched_get_chrome_version():
    try:
        return original_get_chrome_version()
    except cw.ChromeNotFound:
        # Return a default version if detection fails
        print('Chrome detection failed, using default version 120')
        return 120

cw.get_chrome_version = patched_get_chrome_version

# Now run flathunt
import flathunt
flathunt.main()
"
