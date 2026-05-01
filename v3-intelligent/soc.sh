#SOC v3 ~INTELLIGENT SECURITY DETECTION SYSTEM
#Applies logic to classify threats, as INFO, WARNING or CRITICAL 
#5+ login failures = CRITICAL alert
#Simple IP tracking


#!/bin/bash
LOG_FILE="/var/log/secure"
OUTPUT_DIR="output"
ALERT_FILE="$OUTPUT_DIR/alerts.txt"

mkdir -p $OUTPUT_DIR

echo "=============================="
echo " SOC v3 FINAL FIXED VERSION"
echo "=============================="

LAST_CHECKED_LINE=$(wc -l < $LOG_FILE)

while true
do
    TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

    TOTAL_LINES=$(wc -l < $LOG_FILE)

    # get only NEW logs
    NEW_LINES=$((TOTAL_LINES - LAST_CHECKED_LINE))

    if [ $NEW_LINES -gt 0 ]; then

        NEW_LOGS=$(tail -n $NEW_LINES $LOG_FILE)

        FAILED=$(echo "$NEW_LOGS" | grep -Ei "Failed password|authentication failure|FAILED")
        INVALID=$(echo "$NEW_LOGS" | grep "Invalid user")

        FAILED_COUNT=$(echo "$FAILED" | wc -l)
        INVALID_COUNT=$(echo "$INVALID" | wc -l)

        TOTAL=$((FAILED_COUNT + INVALID_COUNT))

        if [ $TOTAL -ge 5 ]; then
            LEVEL="CRITICAL"
        elif [ $TOTAL -ge 3 ]; then
            LEVEL="WARNING"
        elif [ $TOTAL -ge 1 ]; then
            LEVEL="INFO"
        else
            LEVEL="NORMAL"
        fi

        echo "[$TIMESTAMP] STATUS: $LEVEL | Failed: $FAILED_COUNT | Invalid: $INVALID_COUNT"

        if [ "$LEVEL" != "NORMAL" ]; then
            echo "[$TIMESTAMP] [$LEVEL] ALERT" >> $ALERT_FILE
            echo "$NEW_LOGS" >> $ALERT_FILE
            echo "-----------------------------" >> $ALERT_FILE
        fi

        LAST_CHECKED_LINE=$TOTAL_LINES
    fi

    sleep 1
done

