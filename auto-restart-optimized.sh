#!/bin/bash
# Robust auto-restart script for Flathunter on Pi Zero
# Handles Chrome timeouts and memory issues

FLATHUNTER_SCRIPT="./start-flathunter-optimized.sh"
LOG_FILE="restart-optimized.log"
RESTART_DELAY=60 # seconds
MAX_RESTART_ATTEMPTS=10
RESTART_COUNT=0

echo "🔄 Starting optimized Flathunter auto-restart..." | tee -a "$LOG_FILE"

while true; do
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$TIMESTAMP] Starting Flathunter (attempt $((RESTART_COUNT + 1)))..." | tee -a "$LOG_FILE"
    
    # Check if we've exceeded max restart attempts
    if [ $RESTART_COUNT -ge $MAX_RESTART_ATTEMPTS ]; then
        echo "[$TIMESTAMP] ⚠️  Maximum restart attempts reached. Waiting 1 hour before resetting..." | tee -a "$LOG_FILE"
        sleep 3600
        RESTART_COUNT=0
        continue
    fi
    
    # Ensure the Flathunter script is executable
    chmod +x "$FLATHUNTER_SCRIPT"
    
    # Clean up any lingering processes before starting
    sudo pkill -f chromium || true
    sudo pkill -f chromedriver || true
    sleep 5
    
    # Run Flathunter with timeout protection
    timeout 1800 "$FLATHUNTER_SCRIPT" >> "$LOG_FILE" 2>&1
    EXIT_CODE=$?
    
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    
    case $EXIT_CODE in
        0)
            echo "[$TIMESTAMP] ✅ Flathunter completed successfully" | tee -a "$LOG_FILE"
            RESTART_COUNT=0  # Reset counter on success
            ;;
        124)
            echo "[$TIMESTAMP] ⏰ Flathunter timed out after 30 minutes" | tee -a "$LOG_FILE"
            RESTART_COUNT=$((RESTART_COUNT + 1))
            ;;
        *)
            echo "[$TIMESTAMP] ❌ Flathunter crashed with exit code $EXIT_CODE" | tee -a "$LOG_FILE"
            RESTART_COUNT=$((RESTART_COUNT + 1))
            ;;
    esac
    
    # Clean up processes
    sudo pkill -f chromium || true
    sudo pkill -f chromedriver || true
    
    # Wait before restarting
    echo "[$TIMESTAMP] 🔄 Restarting in $RESTART_DELAY seconds..." | tee -a "$LOG_FILE"
    sleep "$RESTART_DELAY"
done
