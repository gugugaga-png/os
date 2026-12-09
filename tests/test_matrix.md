# Matriks Pengujian - LinuxOps Monitor

Sesuai Modul Pertemuan 15 bagian 5.4 dan 7.5. Minimal 2 uji normal (T01, T02) dan 2 uji gagal/pemulihan (T03, T04).

| ID | Jenis | Kondisi / langkah | Hasil diharapkan | Hasil aktual & bukti |
|---|---|---|---|---|
| T01 | Normal | HTTP server hidup; `curl --noproxy '*' -I http://127.0.0.1:8080/` | `HTTP/1.0 200 OK` | Lihat `tests/hasil_uji_<tanggal>.md` + `evidence/T01_curl_http200.txt` + screenshot `evidence/T01_*.png` |
| T02 | Normal | `monitor.sh` dijalankan dua kali | Log bertambah dua entri bertimestamp | `evidence/T02_monitor_2x.txt` + screenshot `tail` log |
| T03 | Gagal | Server dihentikan dengan Ctrl+C; jalankan `monitor.sh` | `STATUS: DOWN`; script tidak crash (exit code 0) | `evidence/T03_server_down.txt` + screenshot |
| T04 | Pemulihan | Server dijalankan kembali; jalankan `monitor.sh` | `STATUS: OK (HTTP 200)` | `evidence/T04_pemulihan.txt` + screenshot |

Bukti awal yang sudah ada: `logs/monitor_2026-12-04.log` (host `lazware`) mencatat `HTTP_CODE: 200 | STATUS: OK` saat server hidup (pendukung T01, format script versi awal).

## Cara menjalankan

Otomatis (disarankan, menghasilkan tabel hasil aktual):

```bash
cd ~/linuxops15
bash tests/run_tests.sh
```

Manual (untuk demo live / screenshot), dua terminal:

```bash
# Terminal A
python3 -m http.server 8080 --bind 127.0.0.1 --directory ~/linuxops15/site
# Terminal B
ss -lnt | grep ':8080'
curl --noproxy '*' -I http://127.0.0.1:8080/      # T01
~/linuxops15/monitor.sh; ~/linuxops15/monitor.sh  # T02
grep '^=== ' ~/linuxops15/logs/monitor_$(date +%F).log
# Ctrl+C di Terminal A, lalu:
~/linuxops15/monitor.sh; echo "exit=$?"           # T03
# Jalankan lagi server di Terminal A, lalu:
~/linuxops15/monitor.sh                            # T04
```
