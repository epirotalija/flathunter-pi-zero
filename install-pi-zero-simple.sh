#!/bin/bash
# Simple Flathunter installation for Pi Zero W (avoiding compilation issues)

echo "🍓 Installing Flathunter on Pi Zero W (simple method)..."

# Update system
echo "📦 Updating system packages..."
sudo apt update

# Install Python, build tools, and Chromium
echo "🐍 Installing Python, build tools, and Chromium..."
sudo apt install -y python3 python3-pip python3-venv chromium git build-essential libffi-dev libssl-dev

# Create virtual environment
echo "🔧 Creating Python virtual environment..."
python3 -m venv venv
source venv/bin/activate

# Install pipenv
echo "📚 Installing pipenv..."
pip install --upgrade pip
pip install pipenv

# Generate requirements.txt
echo "📋 Generating requirements.txt..."
pipenv requirements > requirements.txt

# Install packages one by one, skipping problematic ones
echo "📚 Installing Python packages (this may take a while)..."

# Install basic packages first
pip install requests beautifulsoup4 lxml pyyaml

# Install selenium and undetected-chromedriver
pip install selenium
pip install undetected-chromedriver

# Install other packages, skipping cffi for now
pip install --no-deps flask-api
pip install --no-deps apprise

# Try to install remaining packages, ignoring failures
pip install -r requirements.txt --ignore-installed || echo "Some packages failed to install, continuing..."

# Create startup script
echo "🚀 Creating startup script..."
cat > start-flathunter.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
export FLATHUNTER_HEADLESS_BROWSER=yes
export CHROME_BIN=/usr/bin/chromium
python flathunt.py
EOF

chmod +x start-flathunter.sh

echo "✅ Installation complete!"
echo "🚀 To start Flathunter, run: ./start-flathunter.sh"
echo "📊 To run in background: nohup ./start-flathunter.sh > flathunter.log 2>&1 &"
echo ""
echo "Note: Some packages may not have installed perfectly, but the core functionality should work."
