#!/bin/bash
LOG_DIR="$HOME/linuxops15/logs"
LOG_FILE="$LOG_DIR/monitor_$(date '+%F').log"
URL="http://127.0.0.1:8080/"

mkdir -p "$LOG_DIR"

{
  echo "=========================================="
  echo "WAKTU    : $(date '+%F %T %Z')"
  echo "HOSTNAME : $(hostname)"

  echo "--- UPTIME & LOAD ---"
  uptime

  echo "--- MEMORI (RAM) ---"
  free -h

  echo "--- PENYIMPANAN DISK ---"
  df -h "$HOME/linuxops15"

  echo "--- PORT AKTIF (LISTENING) ---"
  ss -lnt | head -n 10

  echo "--- TOP 5 PROSES (CPU) ---"
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

  echo "--- HEALTH-CHECK HTTP ---"
  CODE=$(curl --noproxy '*' -sS -o /dev/null -w '%{http_code}' --max-time 3 "$URL" 2>/dev/null)
  EXIT_CODE=$?

  if [ $EXIT_CODE -eq 0 ] && [ "$CODE" = "200" ]; then
    echo "HTTP_CODE: $CODE | STATUS: OK"
  elif [ $EXIT_CODE -eq 0 ]; then
    echo "HTTP_CODE: $CODE | STATUS: WARNING"
  else
    echo "HTTP_CODE: 000 | STATUS: DOWN (Server tidak merespons)"
  fi
  echo ""
} >> "$LOG_FILE"

echo "Monitoring selesai! Hasil tersimpan di: $LOG_FILE"
