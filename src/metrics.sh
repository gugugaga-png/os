#!/bin/bash

echo "=================================="
echo "       LINUX HOST METRICS"
echo "=================================="

echo "Waktu: $(date)"
echo "Hostname: $(hostname)"

echo ""
echo "=== UPTIME DAN LOAD ==="
uptime

echo ""
echo "=== PENGGUNAAN MEMORI ==="
free -h

echo ""
echo "=== PENGGUNAAN DISK ==="
df -h

echo ""
echo "=== JUMLAH PROSES ==="
ps -e --no-headers | wc -l

echo ""
echo "=== TOP 5 PROSES CPU ==="
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo ""
echo "=== PORT TCP LISTEN ==="
ss -lnt

echo "=================================="