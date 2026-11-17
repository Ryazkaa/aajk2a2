# Kebijakan Keamanan Port Layanan, Jaringan, dan Manajemen Secrets

Dokumen ini mendefinisikan standar keamanan infrastruktur sistem monitoring IoT Kelompok 2 Kelas A2 sesuai amanat **Tabel 1** dan kriteria keberhasilan **T07 Keamanan** pada TOR PjBL Administrasi Aplikasi Jaringan.

---

## 1. Matriks Pemetaan Port Layanan (Port Matrix)

Berikut adalah tabel klasifikasi port yang beroperasi dalam sistem monitoring IoT ruang server:

| Nomor Port | Protokol | Layanan | Status Akses Eksternal | Alasan Keamanan & Peran Fungsional |
| :--- | :--- | :--- | :--- | :--- |
| **`1883`** | TCP | MQTT Broker (ThingsBoard) | **DIBUKA (Public)** | Digunakan perangkat ESP32 (Wokwi) untuk mempublikasikan payload telemetri suhu dan kelembapan. |
| **`8080`** | TCP | Web Dashboard & REST API | **DIBUKA (Public)** | Digunakan administrator dan staf ruang server untuk memantau grafik sensor dan manajemen insiden alarm. |
| **`5432`** | TCP | Database PostgreSQL | **DITUTUP / TERISOLASI (Internal)** | Berisi seluruh kredensial akun, konfigurasi rule chain, dan histori data sensor. Wajib diisolasi dari luar. |
| **`22`** | TCP | SSH Server Host | **DIBATASI (Management Only)** | Jalur kendali administrasi server host (hanya via autentikasi kunci kriptografi publik/privat). |

---

## 2. Analisis Ancaman (Threat Modeling) Port Database 5432

Jika port basis data `5432` dibiarkan terbuka ke jaringan publik atau LAN kampus (`0.0.0.0:5432`), sistem menghadapi risiko keamanan kritis:
1. **Serangan Brute Force & Dictionary Attack**: Pihak tidak bertanggung jawab dapat mencoba ribuan kombinasi kata sandi akun `postgres`.
2. **Pencurian Data Sensitif (Data Exfiltration)**: Penyerang dapat membaca tabel user, kredensial hash, serta token otentikasi ESP32.
3. **Manipulasi Integritas Telemetri**: Penyerang dapat menyuntikkan data palsu langsung ke tabel basis data tanpa melalui validasi ThingsBoard.

### Solusi Pertahanan Berlapis (Defense in Depth) yang Diterapkan:
1. **Level Router (MikroTik CHR di GNS3)**:
   Menerapkan aturan firewall filter dropping pada forward chain:
   ```routeros
   /ip firewall filter add chain=forward protocol=tcp dst-address=192.168.21.2 dst-port=5432 action=drop comment="Block External PostgreSQL Access"
   ```
2. **Level Container (Docker Network)**:
   Port PostgreSQL diisolasi di dalam virtual bridge container (`tb-internal-net`) menggunakan parameter `expose: 5432` tanpa mapping `ports: 5432:5432` ke antarmuka host luar.

---

## 3. Standar Manajemen Kredensial (Environment Secrets)

Untuk memenuhi kriteria **T07 Keamanan**, seluruh kata sandi dan token rahasia dilarang keras ditulis secara langsung (*hardcoded*) di repositori publik GitLab:
* File `.env.example` disediakan di repositori sebagai panduan parameter tanpa memuat nilai rahasia asli.
* File `.env` yang memuat kata sandi produksi wajib didaftarkan di dalam `.gitignore`.
* Setiap anggota yang melakukan deployment lokal wajib menyalin `.env.example` ke `.env` dan mengisi kredensial unik masing-masing.

---

## 4. Checklist Kepatuhan Audit Keamanan (T07)

* [x] Port 1883 MQTT terverifikasi terbuka dan dapat menerima paket telemetri sensor.
* [x] Port 8080 HTTP terverifikasi dapat diakses oleh browser klien.
* [x] Port 5432 PostgreSQL terverifikasi tertutup dan tidak dapat diakses langsung dari segmen LAN / VPCS.
* [x] Tidak ada kredensial sensitif yang tersimpan secara telanjang di riwayat commit GitLab.
* [x] Kontrol akses layanan diuji menggunakan firewall MikroTik CHR dan isolasi jaringan Docker.
