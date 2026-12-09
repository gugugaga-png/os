# Kontribusi Anggota - LinuxOps Monitor

## Matriks peran

| Anggota | NIM | Tugas utama | Artefak yang dihasilkan | Bukti (commit/kegiatan) |
|---|---|---|---|---|
| Malik Mahogany Sitepu| [2607411022] | Menyiapkan struktur folder, halaman `site/index.html`, menjalankan server HTTP lokal `127.0.0.1:8080` | `site/`, struktur folder | [hash commit / tanggal] |
| Lazwardi Aulia | [2607411005] | Menulis `monitor.sh` dan memvalidasi log | `src/monitor.sh`, `logs/monitor_2026-12-04.log` | Log 2026-12-04 host `lazware`; commit `470315e` |
| Indra Hadi Wibowo | [2607411023] | Menjalankan uji T01–T04, mengumpulkan screenshot & hasil aktual | `tests/`, `evidence/` | [hash commit / tanggal] |
| Syahrul Fahmi | [2607411029] | README, kontribusi, laporan, presentasi, pengemasan ZIP | `README.md`, `kontribusi.md`, `docs/` | [hash commit / tanggal] |

Riwayat commit dapat dilihat dengan `git log --oneline --stat`.

## Refleksi individual

Setiap anggota menulis 3–5 kalimat dengan kata-kata sendiri: apa yang dikerjakan, kendala yang ditemui, apa yang dipelajari tentang konsep OS, dan apa yang akan diperbaiki.

### Malik Mahogany Sitepu
Pada Tahap 1, saya menyiapkan struktur direktori proyek ~/LinuxOps-Kelompok6, membuat halaman site/index.html, menjalankan HTTP server lokal pada 127.0.0.1:8080, serta menyusun skrip src/metrics.sh untuk membaca metrik sistem Linux. Salah satu hal yang perlu diperhatikan saat menyiapkan lingkungan adalah memastikan jalur direktori, izin eksekusi skrip (chmod +x), serta bind alamat lokal 127.0.0.1 agar tidak terbuka ke jaringan luar. Dari tahap ini, saya belajar bagaimana proses HTTP server mendengarkan port TCP (ss -lnt), merespons permintaan (curl -I), dan berinteraksi dengan informasi proses, memori, serta penyimpanan sistem operasi. Ke depannya, saya akan merapikan struktur berkas serta menyelaraskan penamaan direktori proyek sejak awal agar integrasi dengan tahap berikutnya lebih mulus.   

### Lazwardi Aulia
Pada Tahap 2, saya membuat skrip src/monitor.sh, mengatur izin eksekusinya (chmod 755), serta menjalankan pengecekan metrik host dan health-check HTTP ke 127.0.0.1:8080 dengan batas waktu 3 detik (--max-time 3) agar hasilnya tersimpan ke log harian. Kendala yang sempat terlihat antara lain tampilan baris EOF yang tampak bertumpuk saat menempel perintah panjang di terminal serta perbedaan jalur folder log ($HOME/linuxops15/logs) dengan folder proyek utama (~/LinuxOps-Kelompok6). Dari proses ini, saya memahami pentingnya penanganan exit code dan status respons (OK, WARNING, DOWN) supaya skrip tidak crash ketika layanan target sedang tidak merespons, serta pengaruh zona waktu sistem pada timestamp log. Ke depan, saya akan menyeragamkan konfigurasi jalur log sejak awal dan membandingkan load average dengan jumlah core CPU (nproc) untuk analisis yang lebih akurat.   

### Indra Hadi Wibowo
Pada Tahap 3, saya menjalankan dan memverifikasi 4 skenario pengujian (T01 server aktif/OK, T02 eksekusi berulang tanpa menimpa log, T03 server dimatikan/DOWN, dan T04 pemulihan/OK) di Debian sebagai user biasa, lalu menyalin berkas log ke folder evidence/. Kendala yang sempat ditemui adalah berkas skrip belum tersedia saat pemeriksaan awal (Tidak ada berkas atau direktori seperti itu) serta perbedaan nama folder log antarmodul. Melalui pengujian ini, saya semakin memahami mekanisme izin berkas (chmod), append log harian, penanganan kondisi layanan berhenti (Ctrl + C) tanpa crash, serta pentingnya sanitasi data sensitif (password, token, NIM) dan penggunaan bind lokal 127.0.0.1. Ke depannya, saya ingin menguji sistem di luar beban ringan lokal dan mengeksplorasi penjadwalan otomatis (seperti cron atau systemd) serta kelengkapan artefak pendukung yang lebih rapi.   

### Syahrul Fahmi
Pada Tahap 4, saya menyusun dan merapikan dokumentasi proyek—seperti README.md, kontribusi.md, laporan teknis, dan materi presentasi—serta mengemas hasil kerja tim ke dalam arsip untuk pengumpulan. Dalam proses penyusunan dan pengemasan artefak, tantangan utamanya adalah menjaga konsistensi struktur folder, menghindari duplikasi berkas antar-direktori, serta memastikan seluruh bukti uji bebas dari informasi sensitif. Dari tahap ini, saya belajar pentingnya dokumentasi yang reproducible, observable, dan defensible agar penguji dapat menelusuri alur sistem, hasil uji, dan peran tiap anggota dengan jelas. Ke depannya, saya akan melakukan checklist akhir yang lebih ketat terhadap struktur direktori, penamaan arsip, dan kelengkapan bukti sebelum paket proyek dikumpulkan.   
