#!/bin/bash

LOG_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/logs/sys_health.log"
EMAIL="devyanigirase24@gmail.com"

check_disk() {
    echo "===== DISK USAGE ====="
    df -h
}

check_memory() {
    echo "===== MEMORY USAGE ====="
    free -h
}

check_cpu() {
    echo "===== CPU USAGE ====="
    uptime
    top -bn1 | head -5
}

check_services() {
    echo "===== RUNNING SERVICES ====="
    systemctl list-units --type=service \
    --state=running --no-pager
}

generate_report() {
    {
        echo "=================================="
        echo "       SYSTEM HEALTH REPORT"
        echo "=================================="
        echo "Date: $(date)"
        echo "Hostname: $(hostname)"
        echo ""

        check_disk
        echo ""

        check_memory
        echo ""

        check_cpu
        echo ""

        check_services

    } 2>&1
}

send_email() {
    REPORT=$(generate_report)

    echo "$REPORT" >> "$LOG_FILE"

    echo "$REPORT" | mail -s \
    "Linux System Health Report - $(hostname)" "$EMAIL"

    if [ $? -eq 0 ]; then
        echo "Email sent successfully."
    else
        echo "Email sending failed. Check mail configuration."
        return 1
    fi
}

# Automatic email mode
if [ "$1" == "--email" ]; then
    send_email
    exit $?
fi

# Interactive menu
while true
do
    echo ""
    echo "============================="
    echo " SYSTEM HEALTH CHECK MENU"
    echo "============================="
    echo "1. Check Disk Usage"
    echo "2. Check Running Services"
    echo "3. Check Memory Usage"
    echo "4. Check CPU Usage"
    echo "5. Generate Complete Report"
    echo "6. Send Email Report"
    echo "7. Exit"

    read -p "Enter your choice: " choice

    case $choice in
        1) check_disk ;;
        2) check_services ;;
        3) check_memory ;;
        4) check_cpu ;;
        5)
            generate_report | tee -a "$LOG_FILE"
            ;;
        6) send_email ;;
        7) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done
