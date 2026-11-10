# Panduan Instalasi dan Deployment Server ThingsBoard (IoT Platform)

Dokumen ini memuat panduan teknis peluncuran platform monitoring Internet of Things (IoT) menggunakan ThingsBoard Community Edition dan basis data PostgreSQL. Seluruh layanan diisolasi dan dijalankan menggunakan *container* Docker.

## 1. Arsitektur Layanan (*Services*)
Sistem ini menggunakan dua *container* utama yang terhubung melalui jaringan *bridge* lokal bernama `iot-net`:

*   **Database (postgres-iot):** Menggunakan *image* `postgres:16`. Bertugas sebagai tempat penyimpanan persisten untuk seluruh data telemetri, kredensial pengguna, dan konfigurasi *dashboard*. Dilengkapi dengan *healthcheck* otomatis untuk memastikan *database* siap sebelum aplikasi utama berjalan.
*   **Aplikasi Utama (thingsboard-ce):** Menggunakan *image* `thingsboard/tb-postgres:latest`. Bertugas memproses data masuk (*payload* MQTT dari ESP32), menjalankan *rule engine* untuk alarm, dan menyediakan antarmuka pengguna (UI).

## 2. Pemetaan Port dan Jaringan
Untuk mengakses layanan dari mesin *host* (komputer lokal) ke dalam *container*, berikut adalah konfigurasi *port* yang digunakan:

| Layanan | Port Host | Port Container | Protokol/Fungsi |
| :--- | :--- | :--- | :--- |
| **ThingsBoard UI** | `8080` | `9090` | HTTP (Akses *Dashboard* via *Browser*) |
| **MQTT Broker** | `1883` | `1883` | TCP (Penerimaan data sensor dari ESP32) |
| **ThingsBoard Edge/RPC**| `7070` | `7070` | TCP (Komunikasi *Routing* Lanjutan) |
| **PostgreSQL** | `5432` | `5432` | TCP (Akses langsung ke basis data) |

## 3. Kredensial Sistem
Sistem ini memuat variabel lingkungan (*environment variables*) dengan kredensial basis data sebagai berikut:
*   **Database Name:** `thingsboard`
*   **Database User:** `postgres`
*   **Database Password:** `postgres_password_k02`

*Catatan: Sistem diatur untuk menginisialisasi instalasi baru (`INSTALL_TB: "true"`) dan memuat data demonstrasi awal (`LOAD_DEMO: "true"`).*

## 4. Manajemen Penyimpanan (*Persistent Volumes*)
Agar data tidak hilang ketika *container* dimatikan atau di-restart (`restart: always`), sistem menggunakan Docker Volumes:
1.  `postgres_iot_data`: Menyimpan data mentah PostgreSQL.
2.  `tb_data`: Menyimpan konfigurasi dan *state* ThingsBoard.
3.  `tb_logs`: Menyimpan catatan riwayat sistem (*system logs*) ThingsBoard untuk kebutuhan *troubleshooting*.

## 5. Langkah-langkah Eksekusi (Deployment)
Ikuti prosedur berikut untuk menjalankan server:

1.  Buka terminal atau *command prompt*.
2.  Navigasikan masuk ke dalam folder yang berisi berkas konfigurasi Docker:
    `cd path/to/PJBL-IoT/docker/`
3.  Jalankan perintah berikut untuk mengunduh *image* dan menjalankan *container* di latar belakang:
    `docker-compose up -d`
4.  Pantau proses *startup* dengan melihat log *container* (biasanya memakan waktu 1-3 menit hingga ThingsBoard benar-benar siap):
    `docker-compose logs -f`
5.  Setelah tidak ada *error* pada log, buka *browser* dan akses alamat: `http://localhost:8080`.
6.  Untuk mematikan seluruh layanan tanpa menghapus data telemetri, gunakan perintah:
    `docker-compose down`