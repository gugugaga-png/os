# LinuxOps Monitor

Proyek Akhir Praktikum Sistem Operasi — **TI 1A, Kelompok 6**

LinuxOps Monitor adalah proyek sederhana untuk memantau kondisi sistem operasi Linux dan melakukan *health-check* terhadap layanan HTTP lokal. Proyek ini terdiri dari HTTP server lokal berbasis Python, skrip pengumpul metrik sistem, serta skrip monitoring yang mencatat hasilnya ke file log harian.

## Fitur

- HTTP server lokal (Python 3) yang hanya dapat diakses dari `127.0.0.1:8080`
- Pengumpulan metrik OS: hostname, uptime, load average, memori, disk, jumlah proses, 5 proses teratas berdasarkan CPU, dan port TCP yang LISTEN
- Health-check HTTP dengan batas waktu 3 detik
- Pencatatan log harian (`monitor_YYYY-MM-DD.log`) secara *append*, sehingga log lama tidak tertimpa
- Skrip tetap berjalan (tidak *crash*) ketika server mati dan mencatat `STATUS: DOWN`

## Struktur Direktori

```
LinuxOps-Kelompok6/
├── site/        # halaman web uji (index.html)
├── logs/        # log monitoring harian
├── src/         # skrip: metrics.sh, monitor.sh
├── tests/       # matriks pengujian (test_matrix.md)
├── evidence/    # bukti pengujian (log & screenshot)
└── docs/        # dokumentasi
```

## Prasyarat

- Linux (diuji pada Ubuntu dan Debian)
- `python3`, `curl`, `ss`, `ps`

Cek ketersediaan:

```bash
command -v python3 curl ss ps
```

## Cara Menjalankan

**1. Buat struktur direktori**

```bash
mkdir -p ~/LinuxOps-Kelompok6/{site,logs,src,tests,evidence,docs}
cd ~/LinuxOps-Kelompok6
```

**2. Jalankan HTTP server lokal (Terminal A)**

```bash
python3 -m http.server 8080 --bind 127.0.0.1 --directory site
```

**3. Verifikasi server (Terminal B)**

```bash
ss -lnt | grep ':8080'
curl --noproxy '*' -I http://127.0.0.1:8080/
```

Hasil yang diharapkan: port `8080` berstatus `LISTEN` dan respons `HTTP/1.0 200 OK`.

**4. Beri izin eksekusi pada skrip**

```bash
chmod +x src/metrics.sh src/monitor.sh
```

**5. Jalankan skrip**

```bash
./src/metrics.sh     # tampilkan metrik sistem ke terminal
./src/monitor.sh     # catat metrik + health-check ke file log
```

**6. Lihat log**

```bash
cat logs/monitor_$(date '+%F').log
tail -n 5 logs/monitor_$(date '+%F').log
```

## Skrip

### `src/metrics.sh`

Menampilkan metrik sistem langsung ke terminal: waktu, hostname, uptime & load (`uptime`), memori (`free -h`), disk (`df -h`), jumlah proses (`ps -e --no-headers | wc -l`), 5 proses teratas berdasarkan CPU (`ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6`), dan port TCP LISTEN (`ss -lnt`).

### `src/monitor.sh`

Mengumpulkan metrik yang sama, ditambah health-check HTTP, lalu menambahkannya ke log harian.

Logika status:

| Kondisi | Output log |
|---|---|
| `curl` berhasil dan kode HTTP `200` | `HTTP_CODE: 200 \| STATUS: OK` |
| `curl` berhasil tetapi kode HTTP selain `200` | `HTTP_CODE: <kode> \| STATUS: WARNING` |
| `curl` gagal (server mati / timeout) | `HTTP_CODE: 000 \| STATUS: DOWN (Server tidak merespons)` |

Contoh isi skrip (disesuaikan dengan folder proyek `LinuxOps-Kelompok6`):

```bash
#!/bin/bash
LOG_DIR="$HOME/LinuxOps-Kelompok6/logs"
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
  df -h "$HOME/LinuxOps-Kelompok6"

  echo "--- PORT AKTIF (LISTENING) ---"
  ss -lnt | head -n 10

  echo "--- TOP 5 PROSES (CPU) ---"
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

  echo "--- HEALTH-CHECK HTTP ---"
  CODE=$(curl --noproxy '*' -sS -o /dev/null -w '%{http_code}' --max-time 3 "$URL" 2>/dev/null)
  EXIT_CODE=$?

  if [ "$EXIT_CODE" -eq 0 ] && [ "$CODE" = "200" ]; then
    echo "HTTP_CODE: $CODE | STATUS: OK"
  elif [ "$EXIT_CODE" -eq 0 ]; then
    echo "HTTP_CODE: $CODE | STATUS: WARNING"
  else
    echo "HTTP_CODE: 000 | STATUS: DOWN (Server tidak merespons)"
  fi
  echo ""
} >> "$LOG_FILE"

echo "Monitoring selesai! Hasil tersimpan di: $LOG_FILE"
```

## Hasil Pengujian

### Tahap 1 — HTTP Service & Metrik OS

| No. | Skenario | Hasil |
|---|---|---|
| 1 | Pembuatan direktori | Berhasil |
| 2 | Pemeriksaan dependensi | Berhasil |
| 3 | Menjalankan HTTP server | Berhasil |
| 4 | Pemeriksaan port 8080 (LISTEN) | Berhasil |
| 5 | Pengujian koneksi HTTP (200 OK) | Berhasil |
| 6 | Pengujian melalui browser | Berhasil |
| 7 | Eksekusi `metrics.sh` | Berhasil |

### Tahap 3 — Uji 4 Skenario (5 Desember 2026)

| ID | Skenario | Hasil yang diharapkan | Status |
|---|---|---|---|
| T01 | Server aktif & cek HTTP 8080 | HTTP 200, log mencatat `STATUS: OK` | Berhasil |
| T02 | Jalankan skrip dua kali | Log bertambah 2 kali tanpa menimpa log lama (`grep -c "WAKTU"` = 2) | Berhasil |
| T03 | Server dimatikan | Skrip tidak *crash*, log mencatat `STATUS: DOWN` | Berhasil |
| T04 | Server dinyalakan ulang | Log mencatat pemulihan `STATUS: OK` | Berhasil |

Bukti pengujian tersimpan di `evidence/log_pengujian_2026-12-05.log`.

## Catatan Troubleshooting

1. **File skrip belum ada saat awal pengecekan** — muncul pesan *"Tidak ada berkas atau direktori seperti itu"*. Cek dengan `ls -la site src tests evidence`, lalu lengkapi `site/index.html` dan `src/monitor.sh` dan beri izin `chmod +x`.
2. **Nama folder log berbeda** — skrip awal memakai `$HOME/linuxops15/logs`, sedangkan folder proyek adalah `~/LinuxOps-Kelompok6`. Diperbaiki dengan menyamakan `LOG_DIR` (dan target `df -h`) ke `$HOME/LinuxOps-Kelompok6/logs`.

## Keamanan

- Server hanya dibuka di `127.0.0.1` (lokal) dan dijalankan tanpa `root`
- Log dan screenshot bukti telah diperiksa agar tidak memuat informasi sensitif (password, token, NIM)

## Keterbatasan

- Diuji pada satu laptop lokal dengan beban ringan menggunakan `python3 -m http.server`
- Skrip masih dijalankan manual (belum otomatis via `cron` atau `systemd`)
- Zona waktu pada salah satu mesin uji tercatat EST; untuk memakai WIB: `sudo timedatectl set-timezone Asia/Jakarta`
- Load average (≈2) belum dibandingkan dengan jumlah core CPU (`nproc`)

## Referensi Perintah

| Perintah | Fungsi |
|---|---|
| `mkdir -p` | Membuat direktori proyek |
| `ls -R` / `ls -lh` | Menampilkan struktur direktori / detail file |
| `command -v` | Memeriksa ketersediaan program |
| `python3 -m http.server` | Menjalankan HTTP server lokal |
| `ss -lnt` | Menampilkan port TCP berstatus LISTEN |
| `curl -I` | Memeriksa header respons HTTP |
| `hostname`, `uptime`, `free -h`, `df -h`, `ps`, `wc -l` | Mengumpulkan metrik sistem |
| `chmod +x` | Memberi izin eksekusi pada skrip |
| `tail -n 5`, `grep -c` | Memeriksa isi dan jumlah entri log |
| `cp` | Menyalin log ke folder `evidence/` |

## Tim

| Tahap | Penanggung jawab | Fokus |
|---|---|---|
| 1 | Malik Mahogany Sitepu | HTTP service & metrik OS (`metrics.sh`) |
| 2 | Lazwardi Aulia | Skrip `monitor.sh` & log |
| 3 | Indra Hadi Wibowo | Uji 4 skenario, bug, & bukti |
| 4 | Fahmi | Tahap lanjutan (menerima hasil Tahap 3) |
