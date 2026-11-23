# Laporan Rekapitulasi Pengujian Sistem Terpadu (T01 - T09)

Dokumen ini menyajikan rekapitulasi pengujian fungsional dan non-fungsional sistem monitoring IoT terintegrasi Kelompok 2 Kelas A2. Pengujian mengacu secara ketat pada **Tabel 6: Skenario Pengujian dan Kriteria Keberhasilan Proyek IoT** pada TOR PjBL Administrasi Aplikasi Jaringan.

---

## 1. Matriks Rekapitulasi Pengujian Sistem (T01 - T09)

| ID Uji | Parameter Pengujian | Skenario & Prosedur Pengujian | Kriteria Keberhasilan (TOR) | Hasil Observasi Aktual | Status |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **T01** | **Pembacaan Sensor** | ESP32 membaca data suhu dan kelembapan dari modul sensor DHT22 pada interval 5 detik di lingkungan Wokwi. | Data sensor terbaca dan format nilainya sesuai (desimal valid). | Sensor berhasil membaca suhu (rentang 20°C - 35°C) dan kelembapan (40% - 75% RH) tanpa return `nan`. | **PASS** |
| **T02** | **Pengiriman MQTT** | Menguji transmisi payload JSON telemetri dari klien ESP32 ke broker Mosquitto/ThingsBoard port 1883/1884. | Telemetri diterima broker secara berulang dan periodik. | Paket MQTT diterima konsisten setiap 5 detik pada topik telemetri dengan status koneksi stabil. | **PASS** |
| **T03** | **Dashboard** | Memverifikasi pembaruan visualisasi grafik garis, gauge, dan kartu nilai pada web ThingsBoard melalui Reverse Proxy Nginx (`http://localhost` port 80). | Nilai terkini dan grafik riwayat tampil sesuai data yang dikirimkan. | Angka pada radial gauge dan kurva timeseries bergerak sinkron dengan perubahan nilai di Wokwi secara real-time via WebSocket. | **PASS** |
| **T04** | **Alarm** | Mensimulasikan kondisi ekstrem (suhu >32.0°C untuk Overheat dan <10.0°C untuk Anomali Sensor) pada DHT22 untuk menguji Rule Chain ThingsBoard. | Alarm aktif ketika nilai melewati ambang batas yang ditetapkan. | Muncul event alarm `CRITICAL_OVERHEAT` (suhu > 32.0°C) dan `SYSTEM_SENSOR_ANOMALY` (suhu < 10.0°C) dengan status *ACTIVE_UNACK* sesuai severity. | **PASS** |
| **T05** | **Deployment** | Menjalankan ulang container menggunakan perintah `docker compose down` lalu `docker compose up -d`. | Layanan dapat dijalankan kembali menggunakan konfigurasi terdokumentasi. | Seluruh 4 container (`postgres-iot`, `thingsboard-ce`, `mosquitto-broker`, `nginx-proxy`) berhasil menyala normal dan data histori tetap tersimpan (*persistent volume*). | **PASS** |
| **T06** | **Konektivitas** | Melakukan tes `ping 192.168.21.2` dari PC1-Client (`192.168.20.10`) dan PC-IoT (`192.168.10.10`) melintasi Switch dan Router MikroTik CHR menuju Server Host. | Klien dan perangkat yang diizinkan dapat menjangkau layanan sesuai topologi. | Output ping dari PC1-Client ke host loopback (192.168.21.2) berstatus *reply* 100% tanpa paket *loss* membuktikan routing multi-segmen berfungsi. | **PASS** |
| **T07** | **Keamanan** | Menjalankan pemindaian port dan verifikasi isolasi port PostgreSQL (`:5432`) dari luar container serta filter firewall Router MikroTik. | Port yang tidak diperlukan tidak diekspos dan kredensial tidak tersimpan di repositori. | Port 5432 berhasil di-drop oleh firewall MikroTik CHR, port 80/8080/1883 diizinkan, dan kredensial dipisahkan via template `.env.example`. | **PASS** |
| **T08** | **Gangguan** | Mensimulasikan jaringan putus sementara dan membaca data rusak pada sensor. | Tim dapat mendemonstrasikan diagnosis serta pemulihan minimal satu kegagalan. | Mekanisme validasi `isnan()` mencegah crash sistem dan fungsi `reconnect()` memulihkan koneksi MQTT secara mandiri. | **PASS** |
| **T09** | **Kolaborasi** | Memverifikasi seluruh riwayat pengerjaan kode, branching, commit, dan merge request pada GitLab. | Perubahan kode tercatat dan proses review dapat ditelusuri di GitLab. | Seluruh modul dikerjakan pada feature branch terpisah dan di-merge ke branch `main` via Merge Request resmi. | **PASS** |

---

## 2. Referensi Silang Dokumen dan Bukti Verifikasi

Setiap kriteria pengujian di atas telah dilengkapi dengan dokumen implementasi teknis dan bukti tangkapan layar pendukung:

1. **Pengujian T01 & T02 (Sensor & MQTT)**:
   - Tertera pada dokumen [Spesifikasi Payload MQTT](../02-iot-mqtt/spesifikasi-payload-mqtt.md).
   - Source code firmware pada `iot/esp32-simulation/src/main.cpp`.

2. **Pengujian T03 & T04 (Dashboard & Alarm)**:
   - Tertera pada dokumen [Dokumentasi Dashboard dan Alarm](../05-monitoring-dashboard/dokumentasi-dashboard-dan-alarm.md).
   - Bukti tangkapan layar kondisi normal, anomali, dan overheat pada direktori `docs/05-monitoring-dashboard/`.

3. **Pengujian T05 (Deployment)**:
   - Tertera pada dokumen [Panduan Deployment Docker](../03-docker-deployment/panduan-deployment.md).
   - Bukti tangkapan layar status 4 kontainer aktif (`docker-ps-4-containers.png`), respons Nginx (`nginx-health-check.png`), dan Web UI (`nginx-proxy-thingsboard.png`).

4. **Pengujian T06 & T07 (Konektivitas & Keamanan Jaringan)**:
   - Tertera pada dokumen [Panduan GNS3 & Cloud Loopback](../04-network-security/panduan-gns3-cloud-loopback.md) dan [Kebijakan Keamanan Port](../04-network-security/kebijakan-keamanan-dan-port.md).
   - Bukti tangkapan layar topologi 3 segmen GNS3 (`topologi-gns3.png`), verifikasi Loopback adapter (`ipconfig-loopback.png`), dan hasil ping VPCS Client (`bukti-ping-vpcs.png`).

5. **Pengujian T08 (Troubleshooting Gangguan)**:
   - Tertera pada dokumen [Analisis Gangguan dan Troubleshooting](analisis-gangguan-troubleshooting.md).

---

## 3. Kesimpulan Evaluasi Kinerja Sistem

Berdasarkan seluruh skenario pengujian di atas, sistem monitoring IoT berbasis ThingsBoard, Docker Stack 4-in-1, dan Administrasi Jaringan Multi-Segmen MikroTik GNS3 Kelompok 2 Kelas A2 telah memenuhi **100% persyaratan fungsional dan non-fungsional** yang diamanatkan pada TOR PjBL AAJ dengan predikat keberhasilan **SANGAT BAIK (PASS)**.
