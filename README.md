# LinuxOps Monitor + Web Lokal (LinuxOps 15)

Proyek akhir Sistem Operasi, Pertemuan 15, tema **A. LinuxOps Monitor + Web Lokal**.

## Tujuan

Admin lab/mahasiswa butuh cara cepat dan terekam untuk mengetahui apakah layanan web lokal hidup dan bagaimana kondisi sistem saat itu. `monitor.sh` mengambil snapshot kondisi OS (beban, memori, disk, port LISTEN, proses CPU teratas), melakukan health-check HTTP ke `127.0.0.1:8080`, lalu menyimpan semuanya ke log harian bertimestamp.

- **Input:** status sistem dari `uptime`, `free`, `df`, `ss`, `ps`, dan respons `curl`.
- **Output:** tampilan terminal + `logs/monitor_YYYY-MM-DD.log` dengan `STATUS: OK / WARNING / DOWN`.
- **Konsep OS:** proses & layanan, memori, penyimpanan, socket/port jaringan, log.

Diagram arsitektur: `docs/arsitektur.png` (sumber: `docs/arsitektur.dot`).

## Struktur folder

```
linuxops15/
├── README.md
├── monitor.sh            # pintasan -> src/monitor.sh
├── src/monitor.sh        # script monitoring utama
├── site/index.html       # halaman yang dilayani server HTTP lokal
├── logs/                 # contoh log (sudah disanitasi)
├── tests/test_matrix.md  # skenario uji T01–T04
├── tests/run_tests.sh    # uji otomatis T01–T04 -> evidence/ + hasil_uji_<tgl>.md
├── evidence/             # bukti uji (teks + screenshot)
├── docs/arsitektur.png
├── docs/laporan.docx
├── docs/presentasi.pptx
└── kontribusi.md
```

## Prasyarat

Linux (laptop/VM), Bash, Python 3, `curl`, `ss` (iproute2), `ps`/`free`/`uptime` (procps), `df` (coreutils). **Tidak butuh sudo.**

```bash
command -v python3 curl ss ps free df
```

Jika ada yang tidak tersedia, jangan memasang paket dengan hak admin tanpa izin; pakai lab/VM yang sudah disiapkan. Script tetap berjalan dan mencatat "(... tidak tersedia)".

## Instalasi

```bash
# ekstrak ZIP ke home, lalu:
cd ~/linuxops15
chmod +x monitor.sh src/monitor.sh tests/run_tests.sh
```

## Menjalankan

Terminal A (server HTTP lokal, hanya 127.0.0.1):

```bash
python3 -m http.server 8080 --bind 127.0.0.1 --directory ~/linuxops15/site
```

Terminal B:

```bash
ss -lnt | grep ':8080'
curl --noproxy '*' -I http://127.0.0.1:8080/   # harus HTTP 200
~/linuxops15/monitor.sh
tail -n 35 ~/linuxops15/logs/monitor_$(date +%F).log
```

Uji otomatis T01–T04 (server tidak perlu dinyalakan manual; script menyalakan dan mematikan server ujinya sendiri):

```bash
bash ~/linuxops15/tests/run_tests.sh
```

## Menghentikan layanan

Tekan **Ctrl+C** di Terminal A. Jangan memakai `killall python3` karena bisa mematikan proses Python lain milik pengguna.

## Konfigurasi

| Variabel | Default | Keterangan |
|---|---|---|
| `PORT` | `8080` | Port yang dicek. Contoh: `PORT=8081 ./monitor.sh` (server juga harus dijalankan di 8081) |
| Bind address | `127.0.0.1` | Sengaja tidak `0.0.0.0` agar tidak terbuka ke jaringan |
| Log | `logs/monitor_YYYY-MM-DD.log` | Satu file per hari, entri ditambahkan (`tee -a`) |

## Known issues / batasan

- Health-check hanya memeriksa satu endpoint (`/`). HTTP 200 tidak menjamin seluruh layanan sehat (latency, isi halaman, dependensi tidak diuji).
- Monitoring bersifat snapshot saat script dijalankan, belum berkala (belum ada cron/systemd timer) dan belum ada notifikasi.
- `%CPU` dari `ps` adalah rata-rata selama umur proses, bukan pemakaian CPU total saat itu; load average di `uptime` juga bukan persentase CPU.
- Log tidak dirotasi otomatis; file harian bisa membesar jika script dijalankan sangat sering.
- `python3 -m http.server` hanya untuk pembelajaran lokal, bukan untuk produksi.

## Anggota

| Nama | Peran |
|---|---|
| Malik | Struktur folder & server HTTP lokal |
| Lazuar | Script `monitor.sh` & log |
| Indra | Pengujian T01–T04 & bukti |
| Fahmi | Dokumentasi (README, kontribusi, laporan, presentasi) & pengemasan ZIP |

Detail: `kontribusi.md`.

## Referensi & penggunaan AI

Modul Sistem Operasi Pertemuan 15 (PNJ); Linux man-pages (man7.org); GNU Bash Reference Manual; Python docs `http.server`; curl docs. Sebagian dokumentasi dan script disusun dengan bantuan AI (Claude) lalu diperiksa dan diuji oleh kelompok, sesuai kebijakan akademik kampus.
