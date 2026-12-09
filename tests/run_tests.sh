#!/usr/bin/env bash
# Menjalankan uji T01-T04 secara otomatis sesuai Modul Pertemuan 15 (bagian 5.4 & 7.5).
# Hasil aktual disimpan ke evidence/ dan tests/hasil_uji_<tanggal>.md
# Pakai: bash tests/run_tests.sh   (port lain: PORT=8081 bash tests/run_tests.sh)
set -u
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${PORT:-8080}"
URL="http://127.0.0.1:${PORT}/"
EVD="$BASE_DIR/evidence"
LOG_FILE="$BASE_DIR/logs/monitor_$(date +%F).log"
REPORT="$BASE_DIR/tests/hasil_uji_$(date +%F).md"
mkdir -p "$EVD" "$BASE_DIR/logs"
SERVER_PID=""

start_server() {
  python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$BASE_DIR/site" \
    >"$EVD/server_output.txt" 2>&1 &
  SERVER_PID=$!
  for _ in $(seq 1 20); do
    curl --noproxy '*' -s -o /dev/null "$URL" && return 0
    sleep 0.25
  done
  return 1
}
stop_server() {
  # Hanya menghentikan server yang dijalankan script ini (bukan killall python)
  if [[ -n "$SERVER_PID" ]]; then kill "$SERVER_PID" 2>/dev/null; wait "$SERVER_PID" 2>/dev/null; SERVER_PID=""; fi
}
trap stop_server EXIT

if curl --noproxy '*' -s -o /dev/null "$URL"; then
  echo "Port $PORT sudah dipakai proses lain. Hentikan server lama (Ctrl+C) atau pakai PORT=8081." >&2
  exit 1
fi

result() { if [[ "$1" == lulus ]]; then echo "LULUS"; else echo "GAGAL"; fi; }
count_entries() { local n; n=$(grep -c '^=== ' "$LOG_FILE" 2>/dev/null); echo "${n:-0}"; }

echo "== T01: server hidup, curl -I =="
start_server
{ date '+%F %T %Z'; echo "\$ ss -lnt | grep :$PORT"; ss -lnt 2>/dev/null | grep ":$PORT" || echo "(ss tidak tersedia/tidak ada baris)";
  echo "\$ curl --noproxy '*' -I $URL"; curl --noproxy '*' -sS -I "$URL"; } | tee "$EVD/T01_curl_http200.txt"
grep -qE '^HTTP/1\.[01] 200' "$EVD/T01_curl_http200.txt" && T01=lulus || T01=gagal

echo "== T02: monitor.sh dua kali =="
BEFORE=$(count_entries)
{ "$BASE_DIR/src/monitor.sh"; "$BASE_DIR/src/monitor.sh"; } > "$EVD/T02_monitor_2x.txt"
AFTER=$(count_entries)
echo "Jumlah entri log: sebelum=$BEFORE sesudah=$AFTER" | tee -a "$EVD/T02_monitor_2x.txt"
grep '^=== ' "$LOG_FILE" | tail -n 2 | tee -a "$EVD/T02_monitor_2x.txt"
[[ $((AFTER - BEFORE)) -eq 2 ]] && T02=lulus || T02=gagal

echo "== T03: server dimatikan =="
stop_server
"$BASE_DIR/src/monitor.sh" > "$EVD/T03_server_down.txt"; EXIT3=$?
echo "Exit code monitor.sh: $EXIT3" | tee -a "$EVD/T03_server_down.txt"
grep 'STATUS:' "$EVD/T03_server_down.txt"
grep -q 'STATUS: DOWN' "$EVD/T03_server_down.txt" && [[ $EXIT3 -eq 0 ]] && T03=lulus || T03=gagal

echo "== T04: server hidup kembali =="
start_server
"$BASE_DIR/src/monitor.sh" > "$EVD/T04_pemulihan.txt"
grep 'STATUS:' "$EVD/T04_pemulihan.txt"
grep -q 'STATUS: OK' "$EVD/T04_pemulihan.txt" && T04=lulus || T04=gagal
stop_server

cat > "$REPORT" <<MD
# Hasil Uji Aktual - $(date '+%F %T %Z') - host: $(hostname)

| ID | Kondisi / langkah | Hasil diharapkan | Hasil aktual | Status | Bukti |
|---|---|---|---|---|---|
| T01 | HTTP server hidup; curl -I ke port $PORT | HTTP 200 | $(grep -m1 '^HTTP/' "$EVD/T01_curl_http200.txt" | tr -d '\r') | $(result $T01) | evidence/T01_curl_http200.txt |
| T02 | monitor.sh dijalankan dua kali | Log bertambah dua timestamp | Entri log $BEFORE -> $AFTER | $(result $T02) | evidence/T02_monitor_2x.txt |
| T03 | Server dimatikan; monitor.sh | STATUS: DOWN; script tidak crash | $(grep -m1 'STATUS:' "$EVD/T03_server_down.txt"), exit code $EXIT3 | $(result $T03) | evidence/T03_server_down.txt |
| T04 | Server hidup kembali; monitor.sh | STATUS: OK; pulih | $(grep -m1 'STATUS:' "$EVD/T04_pemulihan.txt") | $(result $T04) | evidence/T04_pemulihan.txt |
MD
echo; cat "$REPORT"
echo "Ringkasan tersimpan di: $REPORT"
