# SISTEM MONITORING LINGKUNGAN BERBASIS IOT (THINGSBOARD & DOCKER)
### PROJECT BASED LEARNING (PJBL) MATA KULIAH ADMINISTRASI APLIKASI JARINGAN (TRK2206)

**Program Studi:** Teknologi Rekayasa Komputer (D4)  
**Sekolah Vokasi – Institut Pertanian Bogor (IPB University)**  
**Dosen Pengampu / Koordinator:** Bayu Widodo, S.T., M.T.  
**Kelas Praktikum:** A2 / P2  
**Kelompok:** 2  

---

## 👥 Anggota Kelompok & Pembagian Peran
Sesuai dengan panduan struktur kolaborasi proyek, berikut adalah pembagian peran dan tanggung jawab anggota kelompok:

1. **Arya Andra Diazka (J0404251155)** – *DevOps / Platform Engineer* (Pengelolaan kontainer Docker, konfigurasi volume, dan integrasi repositori GitLab).
2. **Aufa Rhaka Aji Kurniawan (J0404251017)** – *Network Administrator* (Konfigurasi IP addressing, subnetting GNS3 KM-TEST Loopback, routing MikroTik, dan firewall).
3. **Yanuar Dwi Prasetya (J0404251022)** – *IoT Developer* (Pengembangan program pembacaan sensor pada ESP32 dan format payload komunikasi data MQTT).
4. **Najwa Izzus Shufa (J0404251051)** – *Application & Integration Engineer* (Desain antarmuka dashboard ThingsBoard, visualisasi grafik, dan aturan alarm).
5. **Kezia Catri Marintias (J0404251088)** – *Documentation & Analysis Lead* (Penyusunan TOR analisis kebutuhan, dokumentasi teknis, dan laporan pengujian T01–T09).
6. **Zadda Fairurrizki Maulana (J0404251103)** – *QA & Testing Engineer* (Pengujian integrasi sistem *end-to-end*, skenario gangguan/troubleshooting, dan pemulihan layanan).

---

## 🎯 Deskripsi Proyek
Proyek berbasis pembelajaran (*Project-Based Learning*) ini bertujuan untuk membangun sistem monitoring lingkungan berbasis Internet of Things (IoT) secara *end-to-end*. 

Alur kerja sistem mencakup:
1. **Perception Layer:** Perangkat mikrokontroler ESP32 membaca data parameter lingkungan (seperti suhu dan kelembapan menggunakan sensor DHT22).
2. **Network Layer:** Data ditransmisikan menggunakan protokol komunikasi ringan **MQTT** melalui jaringan lokal/router virtual.
3. **Processing & Data Layer:** Layanan server menjalankan platform **ThingsBoard Community Edition** bersama basis data **PostgreSQL** dan **MQTT Broker** di dalam kontainer **Docker** dengan dukungan *Persistent Volume* agar data telemetri historis tetap aman.
4. **User Layer:** Pengguna dapat memantau metrik secara *real-time*, melihat grafik riwayat, serta menerima notifikasi melalui *Dashboard* ThingsBoard.

---

## 📁 Struktur Direktori Repositori (`PJBL-IoT/`)
Struktur folder di dalam repositori GitLab ini diorganisasikan sebagai berikut untuk memenuhi seluruh komponen penilaian PjBL:

```text
PJBL-IoT/
├── docs/           # Dokumen TOR Kelompok, diagram arsitektur, topologi jaringan, & laporan pengujian (T01-T09)
├── iot/            # Kode program mikrokontroler ESP32 (.ino) / skrip simulator MQTT
├── docker/         # Berkas konfigurasi docker-compose.yml (ThingsBoard, PostgreSQL, Mosquitto, Nginx)
├── network/        # Dokumentasi skema IP Addressing, konfigurasi MikroTik CHR GNS3, & aturan firewall
└── monitoring/     # Berkas ekspor Dashboard ThingsBoard, konfigurasi rule alarm, & log pengujian
```

---

## 📅 Timeline Pelaksanaan Proyek (6 Minggu Pasca-UTS)

* **Minggu 10:** Analisis Kebutuhan, Studi Kasus Sensor, Penyusunan TOR, & Pembuatan Topologi Jaringan.
* **Minggu 11:** Pengembangan Perangkat IoT, Pemrograman Pembacaan Sensor ESP32, & Validasi Protokol MQTT.
* **Minggu 12:** *Deployment* Layanan Server Menggunakan Docker (`docker-compose`, ThingsBoard, PostgreSQL, & Volume Persisten).
* **Minggu 13:** Administrasi Jaringan, Konfigurasi GNS3 Loopback, Pengujian Konektivitas, & Keamanan Port.
* **Minggu 14:** Integrasi Sistem *End-to-End*, Pembuatan Dashboard & Alarm, serta Skenario Uji Coba Gangguan (*Troubleshooting*).
* **Minggu 15:** Finalisasi Laporan Teknis, Evaluasi Keamanan, Demonstrasi Produk, & Presentasi Akhir.

---
*Dokumen ini diperbarui secara berkala seiring dengan progres pengerjaan tugas mingguan kelompok pada repositori GitLab.*