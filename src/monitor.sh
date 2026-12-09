#!/usr/bin/env bash
# LinuxOps Monitor - Kelompok LinuxOps 15
# Mengambil snapshot kondisi OS (beban, memori, disk, port, proses)
# dan melakukan health-check HTTP ke server lokal, lalu mencatatnya ke log harian.
# Tidak membutuhkan sudo/root.
set -u

# Folder proyek = induk dari folder src/ (tidak bergantung pada lokasi $HOME)
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$BASE_DIR/logs"
LOG_FILE="$LOG_DIR/monitor_$(date +%F).log"

# Port dapat diganti tanpa mengedit script, contoh: PORT=8081 ./monitor.sh
PORT="${PORT:-8080}"
URL="http://127.0.0.1:${PORT}/"

mkdir -p "$LOG_DIR"

run_or_note() {
  # Jalankan perintah jika tersedia; jika tidak, catat keterbatasannya (script tidak crash)
  if command -v "$1" >/dev/null 2>&1; then "$@"; else echo "($1 tidak tersedia di sistem ini)"; fi
}

{
  printf '\n=== %s ===\n' "$(date '+%F %T %Z')"
  printf '[Host] '; hostname
  printf '\n[Beban sistem]\n'; run_or_note uptime
  printf '\n[Memori]\n'; run_or_note free -h
  printf '\n[Penyimpanan proyek]\n'; run_or_note df -h "$BASE_DIR"
  printf '\n[Port TCP LISTEN]\n'; run_or_note ss -lnt | head -n 12
  printf '\n[5 proses CPU teratas]\n'
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
  printf '\n[HTTP health-check] %s\n' "$URL"
  if CODE=$(curl --noproxy '*' -sS -o /dev/null -w '%{http_code}' --max-time 3 "$URL" 2>/dev/null); then
    if [[ "$CODE" == 200 ]]; then
      echo "STATUS: OK (HTTP $CODE)"
    else
      echo "STATUS: WARNING (HTTP $CODE)"
    fi
  else
    echo "STATUS: DOWN (tidak dapat terhubung)"
  fi
} | tee -a "$LOG_FILE"

echo "Log tersimpan di: $LOG_FILE"
