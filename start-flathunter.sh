#!/bin/bash
# Flathunter startup method selector for Pi Zero

echo "🍓 Flathunter Pi Zero Startup Options"
echo "====================================="
echo ""
echo "1. Optimized startup (recommended for Pi Zero)"
echo "   - Aggressive Chrome optimizations"
echo "   - Extended timeouts"
echo "   - Memory optimizations"
echo ""
echo "2. Simple startup (basic optimizations)"
echo "   - Standard Chrome optimizations"
echo "   - Regular timeouts"
echo ""
echo "3. Auto-restart optimized (runs continuously)"
echo "   - Uses optimized startup"
echo "   - Handles crashes automatically"
echo "   - Logs everything"
echo ""
echo "4. Auto-restart simple (runs continuously)"
echo "   - Uses simple startup"
echo "   - Basic crash handling"
echo ""

read -p "Choose option (1-4): " choice

case $choice in
    1)
        echo "🚀 Starting Flathunter with optimized settings..."
        chmod +x start-flathunter-optimized.sh
        ./start-flathunter-optimized.sh
        ;;
    2)
        echo "🚀 Starting Flathunter with simple settings..."
        chmod +x start-flathunter-selenium.sh
        ./start-flathunter-selenium.sh
        ;;
    3)
        echo "🔄 Starting Flathunter with optimized auto-restart..."
        chmod +x auto-restart-optimized.sh
        ./auto-restart-optimized.sh
        ;;
    4)
        echo "🔄 Starting Flathunter with simple auto-restart..."
        chmod +x simple-restart.sh
        ./simple-restart.sh
        ;;
    *)
        echo "❌ Invalid option. Please choose 1-4."
        exit 1
        ;;
esac
