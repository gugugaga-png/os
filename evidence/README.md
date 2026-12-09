# Evidence (bukti uji)

Isi folder ini setelah menjalankan `bash tests/run_tests.sh` dan demo manual.

File teks bukti (otomatis dibuat oleh `tests/run_tests.sh`):
`T01_curl_http200.txt`, `T02_monitor_2x.txt`, `T03_server_down.txt`, `T04_pemulihan.txt`, `server_output.txt`.

Screenshot yang perlu diambil (simpan dengan nama berikut):

| File | Isi screenshot |
|---|---|
| `T01_server_dan_curl.png` | Terminal A server jalan + Terminal B `ss -lnt` dan `curl -I` (HTTP 200) |
| `T01_halaman_web.png` | Browser membuka http://127.0.0.1:8080/ |
| `T02_log_dua_timestamp.png` | `grep '^=== ' logs/monitor_<tanggal>.log` menunjukkan 2 entri baru |
| `T03_status_down.png` | Server dihentikan (Ctrl+C) + output `STATUS: DOWN` dan `exit=0` |
| `T04_status_ok.png` | Server jalan lagi + output `STATUS: OK (HTTP 200)` |

Sanitasi: jangan tampilkan password, token, NIM, atau data pribadi di screenshot/log.
