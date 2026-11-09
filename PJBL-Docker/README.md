# Implementasi Infrastruktur Aplikasi Manajemen Laboratorium Berbasis Web

Identitas Proyek
* Mata Kuliah: Administrasi Aplikasi Jaringan (TRK2206)
* Program Studi: Teknologi Rekayasa Komputer (TRK)
* Kelas / Praktikum: Kelas A / P2
* Kelompok: K02
* Dosen Pengampu: Bayu Widodo, S.T., M.T.
* Asisten Dosen: Muhammad Faisal

Anggota Kelompok
1. Arya Andra Diazka - J0404251155 (Ketua Kelompok)
2. Aufa Rhaka Aji Kurniawan - J0404251017 (Network Admin)
3. Yanuar Dwi Prasetya - J0404251022 (Developer / DBA)
4. Najwa Izzus Shufa - J0404251051 (Server Admin)
5. Kezia Catri Marintias - J0404251088 (Server Admin)
6. Zadda Fairurrizki Maulana - J0404251103 (Network Admin)

Deskripsi Proyek
Perancangan, implementasi, pengamanan, dan pengadministrasian infrastruktur server berbasis container untuk mendukung operasional Sistem Manajemen Laboratorium. Sistem ini dirancang untuk mengatasi inefisiensi pencatatan manual inventaris alat, jadwal peminjaman perangkat komputer praktikum, serta penggunaan ruang laboratorium. Infrastruktur dibangun di atas host Ubuntu Server menggunakan Docker dan Docker Compose untuk menciptakan lingkungan layanan multi-container yang terisolasi, aman, dan mudah direplikasi.

Arsitektur Sistem
* Host Server: Ubuntu Server 22.04 LTS (192.168.10.50)
* Gateway & Proxy: Nginx Reverse Proxy (SSL/TLS 1.3, Port 80, 443)
* Web Application: CRUD Lab Management App (Node.js/PHP, Port 8080)
* Database Server: MySQL 8.0 dengan Docker Persistent Volume (Port 3306)
* Monitoring Stack: Prometheus (Port 9090) & Grafana Dashboard (Port 3000)
* Security & Backup: UFW Firewall Hardening dan Automated Bash Script via Cron Job

Struktur Folder Proyek
* docs/ : Dokumentasi teknis proyek, arsitektur, SOP, dan pengujian
* network/ : Konfigurasi jaringan, bridge Docker, dan DNS mapping
* server/ : Konfigurasi host Ubuntu Server dan deployment service
* docker/ : Berkas Dockerfile dan compose.yaml
* security/ : Konfigurasi rule UFW firewall dan sertifikat SSL/TLS
* monitoring/ : Konfigurasi scraper Prometheus dan dashboard Grafana
* backup/ : Skrip otomasi backup.sh, restore.sh, dan jadwal crontab

Progress Proyek
* [x] Project Charter & Inisialisasi Repositori
* [ ] Konfigurasi Host Server & Jaringan Docker
* [ ] Konfigurasi Reverse Proxy Nginx & SSL
* [ ] Integrasi Database MySQL & Web App
* [ ] Hardening Keamanan (UFW Firewall)
* [ ] Setup Monitoring (Prometheus & Grafana)
* [ ] Otomasi Backup & Uji Pemulihan (Restore Drill)
* [ ] Finalisasi Dokumentasi Teknis & Demo
