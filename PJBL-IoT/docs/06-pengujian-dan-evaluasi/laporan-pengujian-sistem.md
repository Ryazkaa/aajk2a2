# Laporan Rekapitulasi Pengujian Sistem Terpadu (T01 - T09)

Dokumen ini menyajikan rekapitulasi pengujian fungsional dan non-fungsional sistem monitoring IoT terintegrasi Kelompok 2 Kelas A2. Pengujian mengacu secara ketat pada **Tabel 6: Skenario Pengujian dan Kriteria Keberhasilan Proyek IoT** pada TOR PjBL Administrasi Aplikasi Jaringan.

---

## 1. Matriks Rekapitulasi Pengujian Sistem (T01 - T09)

| ID Uji | Parameter Pengujian | Skenario & Prosedur Pengujian | Kriteria Keberhasilan (TOR) | Hasil Observasi Aktual | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **T01** | **Pembacaan Sensor** | ESP32 membaca data suhu dan kelembapan dari modul sensor DHT22 pada interval 3 detik di lingkungan Wokwi. | Data sensor terbaca dan format nilainya sesuai (desimal valid). | Sensor berhasil membaca suhu (rentang 20°C - 35°C) dan kelembapan (40% - 75% RH) tanpa return `nan`. | **PASS** |
| **T02** | **Pengiriman MQTT** | Menguji transmisi payload JSON telemetri dari klien ESP32 ke broker ThingsBoard port 1883. | Telemetri diterima ThingsBoard secara berulang dan periodik. | Paket MQTT diterima konsisten setiap 3 detik pada topik `v1/devices/me/telemetry`. | **PASS** |
| **T03** | **Dashboard** | Memverifikasi pembaruan visualisasi grafik garis, gauge, dan kartu nilai pada web ThingsBoard (`:8080`). | Nilai terkini dan grafik riwayat tampil sesuai data yang dikirimkan. | Angka pada radial gauge dan kurva timeseries bergerak sinkron dengan perubahan nilai di Wokwi. | **PASS** |
| **T04** | **Alarm** | Mensimulasikan suhu ekstrem (>32°C) pada DHT22 untuk menguji Rule Chain ThingsBoard. | Alarm aktif ketika nilai melewati ambang batas yang ditetapkan. | Muncul event alarm `CRITICAL_OVERHEAT` dengan status *ACTIVE_UNACK* berwarna merah. | **PASS** |
| **T05** | **Deployment** | Menjalankan ulang container menggunakan perintah `docker compose down` lalu `docker compose up -d`. | Layanan dapat dijalankan kembali menggunakan konfigurasi terdokumentasi. | Seluruh container (`thingsboard`, `postgres`) berhasil menyala normal dan data histori tetap tersimpan (*persistent volume*). | **PASS** |
| **T06** | **Konektivitas** | Melakukan tes `ping 192.168.21.2` dari VPCS GNS3 melintasi Switch dan Router MikroTik CHR menuju Host. | Klien dan perangkat yang diizinkan dapat menjangkau layanan sesuai topologi. | Output ping dari PC1 (192.168.21.10) ke host loopback (192.168.21.2) berstatus *reply* 100% tanpa paket *loss*. | **PASS** |
| **T07** | **Keamanan** | Menjalankan pemindaian port dan verifikasi isolasi port PostgreSQL (`:5432`) dari luar container. | Port yang tidak diperlukan tidak diekspos dan kredensial tidak tersimpan di repositori. | Port 5432 berhasil di-drop oleh firewall MikroTik CHR dan kredensial dipisahkan via template `.env.example`. | **PASS** |
| **T08** | **Gangguan** | Mensimulasikan jaringan putus sementara dan membaca data rusak pada sensor. | Tim dapat mendemonstrasikan diagnosis serta pemulihan minimal satu kegagalan. | Mekanisme validasi `isnan()` mencegah crash sistem dan fungsi `reconnect()` memulihkan koneksi MQTT secara mandiri. | **PASS** |
| **T09** | **Kolaborasi** | Memverifikasi seluruh riwayat pengerjaan kode, branching, commit, dan merge request pada GitLab. | Perubahan kode tercatat dan proses review dapat ditelusuri di GitLab. | Seluruh modul dikerjakan pada feature branch terpisah dan di-merge ke branch `main` via Merge Request resmi. | **PASS** |

---

## 2. Kesimpulan Evaluasi Kinerja Sistem

Berdasarkan seluruh skenario pengujian di atas, sistem monitoring IoT berbasis ThingsBoard, Docker, dan Administrasi Jaringan GNS3 Kelompok 2 Kelas A2 telah memenuhi **100% persyaratan fungsional dan non-fungsional** yang diamanatkan pada TOR PjBL AAJ dengan predikat keberhasilan **SANGAT BAIK (PASS)**.
