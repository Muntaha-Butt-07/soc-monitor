#!/bin/bash
mkdir -p output
LOG_FILE="/var/log/secure"
OUTPUT_FILE="output/alerts.txt"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

echo "===== SOC MONITOR [$TIMESTAMP] ====="

# Check if log file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Log file not found!i"
    exit 1
fi

# Detect failed logins
FAILED=$(grep "Failed password" $LOG_FILE)

# Detect invalid users
INVALID=$(grep "Invalid user" $LOG_FILE)

# Save alerts
echo "[$TIMESTAMP] Failed Logins:" > $OUTPUT_FILE
echo "$FAILED" >> $OUTPUT_FILE

echo "" >> $OUTPUT_FILE
echo "[$TIMESTAMP] Invalid Users:" >> $OUTPUT_FILE
echo "$INVALID" >> $OUTPUT_FILE

# Show summary
echo "Scan complete."
echo "Alerts saved to $OUTPUT_FILE"

echo ""
echo "Recent alerts:"
tail -10 $OUTPUT_FILE

