#!/bin/bash

LOG_FILE="/var/log/secure"
OUTPUT_DIR="output"
ALERT_FILE="$OUTPUT_DIR/alerts.txt"

mkdir -p $OUTPUT_DIR

echo "================================="
echo " SOC v2 REAL-TIME MONITORING"
echo "================================="

# track file size (better than line counting)
LAST_SIZE=0

while true
do
    TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

    CURRENT_SIZE=$(stat -c%s "$LOG_FILE")

    if [ $CURRENT_SIZE -gt $LAST_SIZE ]; then

        NEW_LOGS=$(tail -c +$LAST_SIZE $LOG_FILE)

        FAILED=$(echo "$NEW_LOGS" | grep "Failed password")
        INVALID=$(echo "$NEW_LOGS" | grep "Invalid user")

        if [[ ! -z "$FAILED" || ! -z "$INVALID" ]]; then
            echo "[$TIMESTAMP] SECURITY ALERT DETECTED" | tee -a $ALERT_FILE
            echo "$FAILED" >> $ALERT_FILE
            echo "$INVALID" >> $ALERT_FILE
            echo "---------------------------------" >> $ALERT_FILE

            echo "[$TIMESTAMP] ALERT FOUND!"
        else
            echo "[$TIMESTAMP] System Normal"
        fi

        LAST_SIZE=$CURRENT_SIZE
    fi

    sleep 5
done



