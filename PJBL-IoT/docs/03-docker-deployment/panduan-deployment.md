# Panduan Instalasi dan Deployment Server IoT Terpadu (Docker Stack 4-in-1)

Dokumen ini memuat panduan teknis peluncuran platform monitoring Internet of Things (IoT) menggunakan arsitektur lengkap 4 kontainer: **ThingsBoard Community Edition**, **PostgreSQL 15**, **Eclipse Mosquitto (MQTT Broker)**, dan **Nginx (Reverse Proxy)**. Seluruh layanan diisolasi dan dijalankan menggunakan *container* Docker terorkestrasi sesuai acuan **TOR PjBL AAJ Halaman 3 (Gambar 1)** dan **Halaman 4 & 10 (Gambar 2)**.

---

## 1. Arsitektur Layanan (*Services Architecture*)

Sistem mengorkestrasi 4 layanan kontainer utama yang terhubung dalam satu jaringan bridge privat (`tb_iot_network`):

1. **Database Relasional (`postgres-iot`):**
   * **Image:** `postgres:15-alpine`
   * **Fungsi:** Menyimpan data mentah telemetri historis, data akun pengguna, rule chains, dan konfigurasi dashboard secara persisten.
   * **Healthcheck:** Otomatis memverifikasi kesiapan engine dengan `pg_isready -U postgres -d thingsboard` sebelum layanan lain diinisialisasi.

2. **Platform Aplikasi Utama (`thingsboard-ce`):**
   * **Image:** `thingsboard/tb-postgres:latest`
   * **Fungsi:** Memproses data masuk telemetri, mengeksekusi mesin aturan (*Rule Engine*) untuk deteksi ambang batas alarm, serta menyediakan antarmuka web dashboard interaktif.

3. **Dedicated MQTT Broker (`mosquitto-broker`):**
   * **Image:** `eclipse-mosquitto:2.0`
   * **Fungsi:** Bertindak sebagai broker protokol MQTT murni berkecepatan tinggi yang melayani koneksi pub/sub dari mikrokontroler ESP32 pada port resmi `1883/TCP` dan antarmuka WebSocket pada port `9001/TCP`.

4. **Reverse Proxy & HTTP Gateway (`nginx-proxy`):**
   * **Image:** `nginx:alpine`
   * **Fungsi:** Pintu gerbang utama HTTP pada port `80/TCP` (dan `443/TCP`) yang meneruskan permintaan peramban web menuju port internal ThingsBoard (`:9090`). Nginx juga mengelola *WebSocket upgrade* agar visualisasi kurva grafik real-time berjalan mulus.

---

## 2. Pemetaan Port dan Jaringan Layanan

Berikut adalah pemetaan port antara komputer *host* (laptop/server) dan kontainer Docker:

| Layanan | Port Host | Port Kontainer | Protokol | Fungsi & Aliran Akses |
| :--- | :---: | :---: | :---: | :--- |
| **Nginx HTTP Gateway** | `80` | `80` | TCP / HTTP | Pintu masuk utama peramban klien menuju ThingsBoard Web Dashboard. |
| **Mosquitto MQTT Broker** | `1883` | `1883` | TCP / MQTT | Titik penerimaan payload telemetri suhu & kelembapan dari ESP32 Wokwi. |
| **Mosquitto WebSocket** | `9001` | `9001` | TCP / WS | Protokol komunikasi data real-time berbasis WebSocket. |
| **ThingsBoard Direct Web** | `8080` | `9090` | TCP / HTTP | Jalur alternatif langsung (*fallback*) ke antarmuka web ThingsBoard. |
| **ThingsBoard Internal MQTT** | `1884` | `1883` | TCP / MQTT | Port MQTT internal ThingsBoard (di-offset agar port 1883 dipegang Mosquitto). |
| **ThingsBoard Edge/RPC** | `7070` | `7070` | TCP / RPC | Komunikasi RPC antarlayanan ThingsBoard. |
| **PostgreSQL Database** | `5432` | `5432` | TCP / SQL | Penyimpanan basis data relasional (terisolasi di jaringan internal). |

---

## 3. Manajemen Penyimpanan (*Persistent Volumes*)

Untuk menjamin kriteria **T05 Deployment** bahwa data tidak hilang saat kontainer direstart atau dimatikan (`restart: always`), sistem menggunakan Docker Named Volumes:

* `tb_postgres_data`: Menyimpan seluruh tabel, indeks, dan catatan telemetri PostgreSQL.
* `tb_app_data`: Menyimpan konfigurasi state ThingsBoard dan cache plugin.
* `tb_app_logs`: Menyimpan catatan riwayat sistem ThingsBoard untuk audit dan troubleshooting.
* `tb_mosquitto_data`: Menyimpan persistensi antrean pesan dan client session Mosquitto.
* `tb_mosquitto_logs`: Menyimpan log aktivitas koneksi perangkat IoT.

---

## 4. Langkah-Langkah Eksekusi Deployment (SOP)

Ikuti urutan perintah berikut di terminal / Git Bash:

1. **Masuk ke folder konfigurasi Docker:**
   ```bash
   cd PJBL-IoT/docker
   ```

2. **Matikan layanan lama (bila ada) dan bersihkan state:**
   ```bash
   docker compose down
   ```

3. **Jalankan seluruh 4 kontainer layanan:**
   ```bash
   docker compose up -d
   ```

4. **Verifikasi status kesehatan kontainer:**
   ```bash
   docker ps
   ```
   *Pastikan kontainer `postgres-iot`, `thingsboard-ce`, `mosquitto-broker`, dan `nginx-proxy` semuanya berstatus `Up`.*

5. **Pengujian Akses Dashboard:**
   * Buka peramban dan akses melalui Reverse Proxy Nginx: `http://localhost` (port 80).
   * Atau akses langsung via port ThingsBoard: `http://localhost:8080`.
   * Login default tenant: `tenant@thingsboard.org` / `tenant`.

6. **Pengujian MQTT Broker Mosquitto:**
   * Uji listening port 1883 menggunakan terminal:
     ```bash
     curl -v telnet://localhost:1883
     ```
   * Atau arahkan firmware ESP32 Wokwi ke host port `1883` untuk mulai mengirim payload telemetri.

---

## 5. Bukti Hasil Implementasi & Verifikasi Deployment

Berikut adalah dokumentasi hasil verifikasi eksekusi sistem 4 kontainer terpadu:

### 5.1 Status Kesehatan 4 Kontainer (`docker ps`)
Menampilkan seluruh kontainer (`postgres-iot`, `thingsboard-ce`, `mosquitto-broker`, dan `nginx-proxy`) dalam kondisi `Up`:

![Status 4 Kontainer Docker](img/docker-ps-4-containers.png)

### 5.2 Verifikasi Nginx Reverse Proxy Health Check
Pengujian respons endpoint `/nginx-health` membuktikan Nginx aktif dan siap merutekan trafik:

![Endpoint Nginx Health Check](img/nginx-health-check.png)

### 5.3 Akses Web Dashboard ThingsBoard via Port 80 (Nginx)
Akses Web UI ThingsBoard berhasil dimuat melalui Reverse Proxy Nginx pada port HTTP standar 80 (`http://localhost`):

![Antarmuka ThingsBoard via Nginx Reverse Proxy](img/nginx-proxy-thingsboard.png)

