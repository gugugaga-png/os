# Matriks Pengujian - LinuxOps Monitor

Proyek Akhir Praktikum Sistem Operasi - TI 1A, Kelompok 6.
Penanggung jawab pengujian: Indra Hadi Wibowo.

Pengujian dijalankan pada **5 Desember 2026** di laptop Debian (`indrabow@debian`), folder `~/LinuxOps-Kelompok6`, sebagai user biasa tanpa `sudo`/root. Server HTTP hanya di-bind ke `127.0.0.1:8080`.

Cakupan sesuai modul: minimal 2 uji normal (T01, T02) dan 2 uji gagal/pemulihan (T03, T04).

## Matriks

| ID | Jenis | Skenario | Langkah | Hasil diharapkan | Hasil aktual | Bukti | Status |
|---|---|---|---|---|---|---|---|
| T01 | Normal | Server aktif dan pengecekan status | Jalankan server di Terminal A: `python3 -m http.server 8080 --bind 127.0.0.1 --directory site`. Di Terminal B: `ss -lnt \| grep ':8080'`, `curl --noproxy '*' -I http://127.0.0.1:8080/`, lalu `./src/monitor.sh` | Port 8080 LISTEN, HTTP 200, dan log menulis `STATUS: OK` | Port `127.0.0.1:8080` berstatus LISTEN; `curl -I` membalas `HTTP/1.0 200 OK` (SimpleHTTP/0.6 Python/3.13.5, Content-Length 204); log menulis `HTTP_CODE: 200 \| STATUS: OK` | Output terminal dan halaman web di browser | Berhasil |
| T02 | Normal | Skrip dijalankan dua kali | Saat server masih hidup, jalankan `./src/monitor.sh` lagi, lalu `grep -c "WAKTU" logs/monitor_$(date '+%F').log` | Log bertambah satu entri baru tanpa menimpa entri lama | `grep -c` menghasilkan `2`; log baru ditambahkan di bawah catatan sebelumnya | Output terminal `grep -c` | Berhasil |
| T03 | Gagal | Server dimatikan | Hentikan server di Terminal A dengan `Ctrl+C`, lalu jalankan `./src/monitor.sh` di Terminal B | Skrip tidak crash dan mencatat `STATUS: DOWN` | Server berhenti (`Keyboard interrupt received, exiting.`); skrip selesai tanpa error dan menulis `HTTP_CODE: 000 \| STATUS: DOWN (Server tidak merespons)` | Output terminal server dan log | Berhasil |
| T04 | Pemulihan | Server dinyalakan kembali | Jalankan ulang server di Terminal A, lalu `./src/monitor.sh` di Terminal B | Log mencatat status kembali menjadi `STATUS: OK` | Log server menampilkan `GET / HTTP/1.1 200`; skrip menulis `HTTP_CODE: 200 \| STATUS: OK` | Output terminal server dan log | Berhasil |

## Hasil pengujian

### T01 - Server aktif, HTTP 200

Port `127.0.0.1:8080` berstatus LISTEN, `curl -I` membalas `HTTP/1.0 200 OK`, dan `./src/monitor.sh` mencatat `HTTP_CODE: 200 | STATUS: OK`.

Halaman `site/index.html` juga berhasil dibuka melalui browser di `http://127.0.0.1:8080`.

### T02 - Skrip dijalankan dua kali

Setelah `./src/monitor.sh` dijalankan lagi, `grep -c "WAKTU"` menghasilkan `2`. Artinya log ditambahkan (append) dan entri lama tidak tertimpa.

### T03 - Server dimatikan

Server di Terminal A dihentikan dengan `Ctrl+C`. Saat `./src/monitor.sh` dijalankan di Terminal B, skrip tetap selesai tanpa crash dan mencatat `HTTP_CODE: 000 | STATUS: DOWN (Server tidak merespons)`.

### T04 - Server dinyalakan ulang

Server dijalankan kembali di Terminal A dan menerima request `GET / HTTP/1.1 200`. Skrip di Terminal B mencatat pemulihan: `HTTP_CODE: 200 | STATUS: OK`.

## Catatan troubleshooting

| Kendala | Gejala | Penyebab | Perbaikan |
|---|---|---|---|
| File skrip belum ada saat awal dicek | `chmod +x src/metrics.sh` dan `./src/metrics.sh` menampilkan "Tidak ada berkas atau direktori seperti itu" | File belum masuk ke folder `src/` di laptop yang dipakai menguji (dicek dengan `ls -la site src tests evidence`) | Melengkapi `site/index.html` dan `src/monitor.sh` di `~/LinuxOps-Kelompok6`, lalu `chmod +x` sebelum menguji T01-T04 |
| Nama folder log berbeda | Skrip awal memakai `$HOME/linuxops15/logs`, sedangkan folder kerja `~/LinuxOps-Kelompok6` | Path di `LOG_DIR` dan `df -h` pada `src/monitor.sh` belum disamakan | Semua path disamakan ke `$HOME/LinuxOps-Kelompok6/logs` agar log dan bukti terkumpul di satu folder |

## Keamanan bukti dan keterbatasan

- Log harian disalin ke `evidence/log_pengujian_2026-12-05.log` (4,2 KB) dengan `cp logs/monitor_$(date '+%F').log evidence/log_pengujian_$(date '+%F').log`.
- Log dan screenshot sudah diperiksa agar tidak memuat password, token, atau NIM.
- Server hanya dibuka di `127.0.0.1` dan dijalankan tanpa root.
- Pengujian baru dilakukan di satu laptop lokal dengan beban ringan memakai `python3 -m http.server`.
- Skrip masih dijalankan manual, belum dipasang otomatis lewat `cron` atau `systemd`.

## Kesimpulan

Dari hasil uji T01 sampai T04, LinuxOps Monitor berjalan sesuai alur. `monitor.sh` mencatat metrik sistem, menambah log harian tanpa menimpa data lama, tidak crash saat server mati (`STATUS: DOWN`), dan mendeteksi kembali saat server hidup (`STATUS: OK`).
