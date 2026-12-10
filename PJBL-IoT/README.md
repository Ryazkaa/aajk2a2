# 🌐 Sistem Monitoring Lingkungan Ruang Server Berbasis IoT & ThingsBoard

Aplikasi infrastruktur pemantauan kondisi lingkungan ruang server (*Server Room Environmental Monitoring System*) berbasis **Internet of Things (IoT)**, **PlatformIO C++ (ESP32)**, **Docker Containerization**, **Platform ThingsBoard Community Edition**, dan **Simulasi Infrastruktur Jaringan Kampus GNS3 (MikroTik CHR)**. 

Proyek ini dirancang secara terpadu (*end-to-end*) untuk memenuhi tagihan **Project Based Learning (PjBL)** mata kuliah **Administrasi Aplikasi Jaringan (TRK2206)** pada **Program Studi Diploma IV Rekayasa Teknologi Komputer — Sekolah Vokasi Institut Pertanian Bogor (IPB University)**.

---

## 👥 Tim Pengembang (Kelompok 2 — Kelas A2 / P2)

* **Arya Andra Diazka (J0404251155)** — *Project Lead, System Architect & IoT Developer*
* **Aufa Rhaka Aji Kurniawan (J0404251017)** — *Network Security Analyst & Policy Documentation*
* **Yanuar Dwi Prasetya (J0404251022)** — *Network Administrator & GNS3 Infrastructure Integrator*
* **Zadda Fairurrizki Maulana (J0404251103)** — *DevOps, Docker Platform Hardening & Repo Indexing*
* **Najwa Izzus Shufa (J0404251051)** — *Application, Dashboard UI & Rule Engine Alarm Engineer*
* **Kezia Catri Marintias (J0404251088)** — *Quality Assurance (QA), Evaluation & Troubleshooting Engineer*

**Dosen Pengampu / Penilai:** Bayu Widodo, S.T., M.T.

---

## 🌟 Sorotan Fitur & Arsitektur Utama (v1.0 Milestone)

### 1. Arsitektur Sistem 5 Lapisan Terpadu (End-to-End IoT)
* **Perception Layer (Perangkat IoT):** Mikrokontroler ESP32 membaca data suhu (°C) dan kelembapan (%RH) dari sensor DHT22 secara presisi dengan filter pengaman *anti-glitch* (`isnan()`).
* **Network Layer (Infrastruktur Jaringan):** Simulasi topologi jaringan kampus multi-segmen di GNS3 yang menghubungkan segmen Server, segmen Klien LAN, dan segmen IoT melalui Router MikroTik CHR dan Microsoft KM-TEST Loopback Adapter (`192.168.21.0/24`).
* **Processing & Data Layer (Container Stack 4-in-1):** Orkestrasi 4 layanan kontainer Docker terpadu: **ThingsBoard CE**, basis data **PostgreSQL 15**, broker pesan **Eclipse Mosquitto**, dan reverse proxy **Nginx Gateway**.
* **Application Layer (Manajemen Telemetri & Alarm):** Pengelolaan atribut perangkat, persistensi data telemetri historis, dan pemrosesan logika otomatisasi aturan (*Rule Chain*).
* **User Layer (Antarmuka Web Dashboard):** Pemantauan visual real-time melalui gauge digital, kurva tren riwayat, kartu status koneksi, dan tabel insiden alarm.

### 2. Persepsi IoT & Transmisi Telemetri MQTT
* **Komunikasi Data MQTT Standar:** ESP32 mempublikasikan payload JSON berkala setiap 5 detik ke topik `v1/devices/me/telemetry` melalui port 1883/1884.
* **Firmware Tangguh (Auto-Reconnect):** Dilengkapi algoritma rekoneksi otomatis non-blocking sehingga mikrokontroler dapat pulih sendiri saat server atau jaringan mengalami fluktuasi tanpa perlu di-reset manual.

### 3. Containerization & Hardening Layanan (Docker Engine)
* **Reverse Proxy Nginx:** Meneruskan trafik HTTP port 80/443 secara aman menuju ThingsBoard Web UI (`:8080`) dan menyaring request mencurigakan.
* **Dedicated MQTT Broker (Mosquitto):** Penanganan antrean pesan telemetri berkecepatan tinggi dengan isolasi jaringan bridge (`tb_isolated_network`).
* **Secrets Separation (`.env.example`):** Kredensial database `postgres` dan token rahasia dipisahkan ke file lingkungan lokal, mencegah kebocoran data sensitif pada repositori publik GitLab (Standar **T07 Keamanan**).
* **Persistensi Data & Healthcheck:** Volume data terproteksi (`./pgdata` dan `./tb-data`) serta pengecekan kesiapan layanan database otomatis (`pg_isready`).

### 4. Administrasi Jaringan & Keamanan Firewall (GNS3 MikroTik CHR)
* **Segmentasi Subnet Multi-Zone:** Pemisahan zona jaringan Server Host (`192.168.21.0/24`), zona Klien Pengguna (`192.168.20.0/24`), dan zona Sensor IoT (`192.168.10.0/24`).
* **Firewall Filtering Rules (Prinsip Least Privilege):** 
  * Mengizinkan port telemetri MQTT `1883/TCP` dan HTTP Dashboard `8080/TCP`.
  * Memblokir (*DROP*) akses publik langsung ke port basis data PostgreSQL `5432/TCP` dari luar kontainer.
* **Pengujian Konektivitas Klien (VPCS):** Verifikasi transmisi paket ICMP Ping dari PC klien menembus Switch dan Router MikroTik CHR menuju Server Docker laptop fisik (**T06 Konektivitas**).

### 5. Dashboard Ruang Server & Logika 4 Status Alarm
* **Visualisasi Komprehensif:** Radial digital gauge suhu instan, gauge kelembapan, grafik tren time-series, dan kartu timestamp data terakhir.
* **4 Status Ambang Batas Alarm Otomatis:**
  * 🟢 **NORMAL:** Suhu 10.0°C – 32.0°C & Kelembapan 40.0% – 60.0% (Kondisi ideal ruang server).
  * 🔴 **CRITICAL_OVERHEAT:** Suhu > 32.0°C (*Severity: CRITICAL* — Memicu peringatan darurat sistem pendingin gagal).
  * 🟡 **SYSTEM_SENSOR_ANOMALY:** Suhu < 10.0°C (*Severity: MAJOR* — Indikasi sensor rusak / beku).
  * 🟠 **HIGH_HUMIDITY_WARNING:** Kelembapan > 70.0% (*Severity: WARNING* — Mencegah potensi kondensasi air pada papan sirkuit).

### 6. Evaluasi Sistem & Rekapitulasi Pengujian (KKNI Level 6)
* **Matriks Pengujian Terpadu T01 – T09:** Pembuktian fungsional dan non-fungsional sistem 100% berstatus **PASS** mengacu pada Tabel 6 TOR AAJ.
* **Troubleshooting Gangguan Nyata (T08):** Dokumentasi investigasi akar masalah (*Root Cause Analysis*) penanganan nilai sensor korup `NaN` dan pemulihan socket MQTT terputus.

---

## 🛠️ Tumpukan Teknologi (Tech Stack)

* **Perangkat & Firmware IoT:** ESP32 Dev Module, Sensor DHT22, PlatformIO IDE, C++ (Arduino Framework), Wokwi Simulator.
* **Protokol Jaringan:** MQTT (v3.1.1 / TCP 1883), HTTP/HTTPS (TCP 80 / 443 / 8080), ICMP (Ping).
* **Containerization & Database:** Docker Engine v24+, Docker Compose v2, PostgreSQL 15 Alpine, Eclipse Mosquitto v2.0, Nginx Alpine Reverse Proxy.
* **Platform Aplikasi IoT:** ThingsBoard Community Edition v3.6+.
* **Infrastruktur Jaringan Virtual:** GNS3 Network Simulator v2.2+, MikroTik Cloud Hosted Router (RouterOS v6.49), VPCS, Microsoft KM-TEST Loopback Adapter.
* **Manajemen Kode & Kolaborasi:** GitLab CI/CD, Git Feature Branching Workflow, Markdown Documentation.

---

## 📁 Struktur Direktori Repositori (`PJBL-IoT/`)

```text
PJBL-IoT/
├── docs/                                   # Dokumentasi resmi proyek (Minggu 10 - 15)
│   ├── 00-term-of-reference/               # Acuan baku TOR PjBL AAJ dari dosen pengampu
│   │   └── TOR_PJBL_AAJ.pdf                # Berkas PDF panduan TOR resmi
│   ├── 01-analisis-dan-desain/             # Luaran Minggu 10: Analisis & Arsitektur
│   │   ├── analisis-kebutuhan.md           # Analisis kebutuhan fungsional & non-fungsional
│   │   └── arsitektur-dan-topologi.md      # Perancangan arsitektur 5 lapis & topologi logis
│   ├── 02-iot-mqtt/                        # Luaran Minggu 11: Spesifikasi Protokol IoT
│   │   ├── spesifikasi-payload-mqtt.md     # Struktur skema JSON telemetri sensor
│   │   └── ThingsBoard dan PostgreSQL...png # Bukti verifikasi ThingsBoard & Postgres berjalan
│   ├── 03-docker-deployment/               # Luaran Minggu 12: Panduan Containerization
│   │   └── panduan-deployment.md           # SOP instalasi Docker, volume data, & healthcheck
│   ├── 04-network-security/                # Luaran Minggu 13: Jaringan & Firewall
│   │   ├── panduan-gns3-cloud-loopback.md  # Panduan integrasi loopback host & topologi GNS3
│   │   ├── kebijakan-keamanan-dan-port.md  # Matriks port (1883, 8080, 5432) & threat modeling
│   │   ├── ipconfig-loopback.png           # Bukti konfigurasi IP statis Loopback Windows
│   │   ├── topologi-gns3.png               # Bukti topologi jaringan GNS3 aktif
│   │   └── bukti-ping-vpcs.png             # Bukti uji konektivitas ping VPCS ke Host (T06)
│   ├── 05-monitoring-dashboard/            # Luaran Minggu 14: Visualisasi & Rule Chain
│   │   ├── dokumentasi-dashboard-dan-alarm.md # Panduan konfigurasi widget & 4 threshold alarm
│   │   ├── dashboard-normal.jpg            # Bukti visualisasi dashboard kondisi normal
│   │   ├── dashboard-critical.jpg          # Bukti aktivasi alarm overheat (>32°C)
│   │   └── dashboard-anomali.jpg           # Bukti alarm anomali sensor (<10.0°C)
│   ├── 06-pengujian-dan-evaluasi/          # Luaran Minggu 14-15: QA & Troubleshooting
│   │   ├── laporan-pengujian-sistem.md     # Rekapitulasi matriks pengujian T01 s/d T09 (PASS)
│   │   └── analisis-gangguan-troubleshooting.md # Root Cause Analysis (RCA) kasus sensor NaN & MQTT
│   └── 07-final-documentation/             # Dokumentasi Verifikasi Final & Bukti SPS Lengkap
│       ├── verifikasi-final-sistem-sps.md  # Laporan verifikasi end-to-end 10 aspek & 22 indikator SPS
│       └── 01-*.png s/d 09-*.png           # 17 tangkapan layar bukti live sistem (GNS3, Docker, Wokwi, TB)
├── docker/                                 # Konfigurasi deployment kontainer server
│   ├── docker-compose.yml                  # Konfigurasi dasar layanan ThingsBoard & PostgreSQL
│   ├── docker-compose.production.yml       # Konfigurasi hardened 4-in-1 (TB, Postgres, Mosquitto, Nginx)
│   └── .env.example                        # Template variabel lingkungan rahasia (T07 Keamanan)
├── iot/                                    # Perangkat keras & simulasi mikrokontroler
│   └── esp32-simulation/                   # Proyek firmware PlatformIO ESP32
│       ├── src/
│       │   └── main.cpp                    # Source code C++ pembacaan sensor DHT22 & MQTT client
│       ├── diagram.json                    # Skematik rangkaian pinout komponen Wokwi
│       ├── wokwi.toml                      # Berkas konfigurasi emulator simulator Wokwi
│       └── platformio.ini                  # Konfigurasi dependensi library PlatformIO
├── network/                                # Skrip otomasi infrastruktur jaringan GNS3
│   └── mikrotik-chr-config.rsc             # Skrip RouterOS CLI MikroTik CHR (Bridge, IP, Firewall)
├── monitoring/                             # Berkas artefak dashboard ThingsBoard
│   └── dashboard-ruang-server-k02.json     # File ekspor konfigurasi widget dashboard siap import
└── README.md                               # Panduan navigasi utama repositori proyek
```

---

## 🚀 Panduan Instalasi & Menjalankan Sistem Lokal

### 1. Kebutuhan Sistem Minimum
* **Host OS:** Windows 10/11 Pro atau Linux Ubuntu 22.04 LTS.
* **Hardware:** RAM minimal 8 GB (disarankan 16 GB untuk Docker + GNS3), prosesor multi-core dengan virtualisasi aktif (VT-x/AMD-V).
* **Software:** Docker Desktop (dengan Docker Compose v2), GNS3 & GNS3 VM, WinPcap 4.1.3, VS Code + PlatformIO IDE, Browser Modern (Chrome/Edge).

### 2. Langkah Menjalankan Server (Docker Stack)

1. **Masuk ke folder docker:**
   ```bash
   cd PJBL-IoT/docker
   ```

2. **Siapkan berkas konfigurasi lingkungan:**
   ```bash
   cp .env.example .env
   ```
   *(Buka file `.env` dan sesuaikan password database PostgreSQL bila diperlukan).*

3. **Jalankan seluruh kontainer layanan:**
   ```bash
   docker compose -f docker-compose.production.yml up -d
   ```

4. **Verifikasi status kesehatan kontainer:**
   ```bash
   docker ps
   ```
   *Pastikan kontainer `tb-postgres-prod`, `tb-server-prod`, `tb-mosquitto`, dan `tb-nginx` berstatus `Up (healthy)`.*

### 3. Langkah Menjalankan Simulasi IoT (ESP32 Wokwi)

1. Buka folder `PJBL-IoT/iot/esp32-simulation` di VS Code atau akses proyek simulasi di [Wokwi](https://wokwi.com/).
2. Pastikan alamat broker MQTT pada `src/main.cpp` mengarah ke IP Server Host (`192.168.21.2` atau `host.wokwi.internal`) pada port `1883`.
3. Klik tombol **Start Simulation** di Wokwi.
4. Buka Serial Monitor untuk memverifikasi log pembacaan suhu DHT22 dan pesan konfirmasi `[SUKSES] Terhubung ke ThingsBoard!`.

### 4. Langkah Menghubungkan Jaringan GNS3 (Cloud Loopback)

1. Pasang adapter **Microsoft KM-TEST Loopback Adapter** pada Windows dan beri IP statis `192.168.21.2` netmask `255.255.255.0`.
2. Buka software GNS3, buka project `Cloud Node`.
3. Konfigurasi node `Cloud1` agar di-binding ke adapter `KM-TEST Loopback`.
4. Buka Console Router MikroTik CHR, jalankan script konfigurasi:
   ```routeros
   /import file-name=mikrotik-chr-config.rsc
   ```
5. Buka Console VPCS `PC1`, pasang IP `192.168.21.10` gateway `192.168.21.3`, lalu lakukan uji konektivitas:
   ```bash
   ping 192.168.21.2
   ```

### 5. Mengakses Antarmuka Dashboard ThingsBoard

* Buka browser pada alamat: `http://localhost:8080` (atau melalui Nginx reverse proxy di `http://localhost:80`).
* **Login Tenant:** `tenant@thingsboard.org` | Password: `tenant`
* Buka menu **Dashboards** $\rightarrow$ buka **Monitoring Lingkungan Ruang Server Kelompok 2** untuk memantau grafik sensor secara real-time.

---

## 👥 Pembagian Tugas & Tanggung Jawab Anggota (Kelompok 2)

| Anggota Kelompok | Modul Utama | Status Integrasi | Luaran & Komponen yang Dihasilkan |
|---|---|:---:|---|
| **Arya Andra Diazka**<br>*(J0404251155)* | **Modul 1:** Project Lead, IoT Perception & Arsitektur | ✅ **Terintegrasi (v1.0)** | Firmware ESP32 C++ PlatformIO (`main.cpp`), skematik Wokwi (`diagram.json`), spesifikasi payload JSON MQTT, perancangan arsitektur 5 lapis (`01-analisis-dan-desain`), dan orkestrasi Git. |
| **Aufa Rhaka Aji Kurniawan**<br>*(J0404251017)* | **Modul 2:** Keamanan Port Layanan & Analisis Jaringan | ✅ **Terintegrasi (v1.0)** | Dokumen kebijakan keamanan port (`kebijakan-keamanan-dan-port.md`), analisis ancaman eksfiltrasi port database 5432, prinsip Defense in Depth, dan verifikasi checklist audit **T07**. |
| **Yanuar Dwi Prasetya**<br>*(J0404251022)* | **Modul 3:** Administrasi Jaringan & Integrasi GNS3 | ✅ **Terintegrasi (v1.0)** | Skrip RouterOS CLI MikroTik CHR (`mikrotik-chr-config.rsc`), integrasi Microsoft KM-TEST Loopback Adapter, panduan topologi GNS3, dan pengujian konektivitas ping VPCS (**T06**). |
| **Zadda Fairurrizki Maulana**<br>*(J0404251103)* | **Modul 4:** DevOps, Docker Hardening & Indexing | ✅ **Terintegrasi (v1.0)** | Berkas `docker-compose.production.yml` (Nginx, Mosquitto, ThingsBoard, Postgres), template environment `.env.example`, healthcheck otomatis, dan pembaruan direktori `README.md`. |
| **Najwa Izzus Shufa**<br>*(J0404251051)* | **Modul 5:** Visualisasi Dashboard & Rule Engine Alarm | ✅ **Terintegrasi (v1.0)** | Ekspor konfigurasi dashboard JSON (`dashboard-ruang-server-k02.json`), desain widget radial gauge & time-series chart (**T03**), dan konfigurasi 4 status alarm otomatis (**T04**). |
| **Kezia Catri Marintias**<br>*(J0404251088)* | **Modul 6:** QA, Rekapitulasi Pengujian & Troubleshooting | ✅ **Terintegrasi (v1.0)** | Laporan pengujian sistem terpadu matriks **T01 s/d T09** (`laporan-pengujian-sistem.md`) dan analisis investigasi gangguan operasional sensor NaN & auto-reconnect MQTT (**T08**). |

---

## 📄 Lisensi & Hak Cipta
Dikembangkan untuk keperluan akademik praktikum mata kuliah **Administrasi Aplikasi Jaringan (TRK2206)** — Program Studi Teknologi Rekayasa Komputer, Sekolah Vokasi Institut Pertanian Bogor (IPB University).  
Hak Cipta © 2026 Kelompok 2 Kelas A2.
