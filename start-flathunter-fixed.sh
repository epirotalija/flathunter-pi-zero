#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
export FLATHUNTER_HEADLESS_BROWSER=yes
export CHROME_BIN=/usr/bin/chromium
export CHROME_PATH=/usr/bin/chromium
export GOOGLE_CHROME_BIN=/usr/bin/chromium
python flathunt.py
