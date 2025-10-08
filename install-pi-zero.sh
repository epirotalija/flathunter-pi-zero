#!/bin/bash
# Direct Python installation for Pi Zero W

echo "🍓 Installing Flathunter directly on Pi Zero W..."

# Update system
echo "📦 Updating system packages..."
sudo apt update

# Install Python and dependencies
echo "🐍 Installing Python and dependencies..."
sudo apt install -y python3 python3-pip python3-venv chromium-browser git

# Create virtual environment
echo "🔧 Creating Python virtual environment..."
python3 -m venv venv
source venv/bin/activate

# Install Python packages
echo "📚 Installing Python packages..."
pip install --upgrade pip
pip install -r requirements.txt

# Create startup script
echo "🚀 Creating startup script..."
cat > start-flathunter.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
export FLATHUNTER_HEADLESS_BROWSER=yes
python flathunt.py
EOF

chmod +x start-flathunter.sh

echo "✅ Installation complete!"
echo "🚀 To start Flathunter, run: ./start-flathunter.sh"
echo "📊 To run in background: nohup ./start-flathunter.sh > flathunter.log 2>&1 &"
