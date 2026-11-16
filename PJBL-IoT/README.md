# Sistem Monitoring Lingkungan Ruang Server Berbasis IoT & ThingsBoard

Proyek Berbasis Pembelajaran (PjBL) Mata Kuliah **Administrasi Aplikasi Jaringan (AAJ)**
Program Studi **D4 Rekayasa Teknologi Komputer** - Sekolah Vokasi IPB University
Tahun Ajaran 2026 | Kelompok 2 - Kelas A2

---

##    👥 Tim Pengembang (Kelompok 2 - Kelas A2)
1. **Arya** - *Project Lead & System Architect* (ESP32 IoT & Docker Deployment)
2. **Yanuar** - *Network Administrator & GNS3 Integrator* (MikroTik CHR & Loopback)
3. **Aufa** - *Security Documentation Specialist* (Kebijakan Port & Threat Modeling)
4. **Zadda** - *DevOps & Platform Hardening Engineer* (Secrets & Docker Production)
5. **Najwa** - *Application, Dashboard & Alarm Engineer* (ThingsBoard Visualisasi & Rules)
6. **Kezia** - *QA, Evaluation & Troubleshooting Engineer* (Pengujian T01-T09 & Evaluasi)

---

##    📁 Struktur Direktori Repositori
* [`01-analisis-dan-desain/`](docs/01-analisis-dan-desain/): Analisis kebutuhan fungsional & perancangan diagram arsitektur.
* [`02-iot-mqtt/`](docs/02-iot-mqtt/): Spesifikasi format payload JSON & parameter telemetri sensor.
* [`03-docker-deployment/`](docs/03-docker-deployment/): Panduan instalasi dan deployment container ThingsBoard & PostgreSQL.
* [`04-network-security/`](docs/04-network-security/): Konfigurasi administrasi jaringan, topologi GNS3, dan matriks keamanan port.
* [`05-monitoring-dashboard/`](docs/05-monitoring-dashboard/): Desain widget antarmuka dashboard dan logika 4 status alarm.
* [`06-pengujian-dan-evaluasi/`](docs/06-pengujian-dan-evaluasi/): Rekapitulasi pengujian terpadu T01-T09 dan studi kasus troubleshooting.
* [`docker/`](docker/): File `docker-compose.yml`, `docker-compose.production.yml`, dan template `.env.example`.
* [`iot/esp32-simulation/`](iot/esp32-simulation/): Kode firmware PlatformIO C++ dan konfigurasi Wokwi ESP32.
* [`network/`](network/): Skrip RouterOS MikroTik CHR (`.rsc`) untuk konfigurasi jaringan GNS3.
* [`monitoring/`](monitoring/): File ekspor JSON Dashboard ThingsBoard.
