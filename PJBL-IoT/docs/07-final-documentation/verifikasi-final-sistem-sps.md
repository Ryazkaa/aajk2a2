# Dokumentasi Verifikasi Final Sistem Terintegrasi (Ujian Kompetensi & Proyek Kelompok SPS)

Dokumen ini memuat bukti verifikasi menyeluruh (*end-to-end verification*) dari seluruh komponen infrastruktur sistem monitoring IoT **Kelompok 2 Kelas A2** (Mata Kuliah Administrasi Aplikasi Jaringan — TRK2206) sebagai kelengkapan penilaian **Ujian Kompetensi Individu (Domain 1–11 / Soal 1–22)** dan **Penilaian Proyek Kelompok (Aspek 1–10)**.

---

## 1. Verifikasi Antarmuka Loopback Host Windows (SPS Individu No. 8–9 | Kelompok Aspek 1)

Adapter virtual **Microsoft KM-TEST Loopback Adapter (`Ethernet 3`)** pada host Windows telah terkonfigurasi dengan alamat IP statis **`192.168.21.2/24`** dan *Default Gateway* **`192.168.21.1`**, bertindak sebagai jembatan Layer-2/Layer-3 antara jaringan virtual GNS3 dan layanan kontainer Docker di mesin host.

![Verifikasi Loopback Adapter Windows](01-loopback-adapter-windows.png)

---

## 2. Topologi Jaringan Lengkap GNS3 Multi-Segmen + NAT + Webterm (SPS Individu No. 1, 3, 4 | Kelompok Aspek 1)

Seluruh node pada proyek **`PJBL-IoT-Network`** berjalan aktif (indikator hijau) di atas **Local Server (`LOQ_Ryazka`)** dan **GNS3 VM (`VirtualBox`)**:
* **`Cloud1`**: Jembatan ke *Microsoft KM-TEST Loopback Adapter* (`192.168.21.2/24`).
* **`NAT2`**: Gerbang akses keluar (*outbound internet*) via GNS3 VM (`192.168.42.0/24` / standar `libvirt`).
* **`MikroTik-CHR-1`**: Core Router Layer-3, DHCP Client WAN, NAT Masquerade, dan Firewall Filter.
* **`SW-Client` + `PC1-Client` (VPCS) + `Webterm` (Firefox)**: Segmen Client LAN (`192.168.20.0/24`).
* **`SW-IoT` + `PC-IoT` (VPCS)**: Segmen Sensor IoT (`192.168.10.0/24`).

![Topologi Jaringan GNS3 Lengkap](02-topologi-gns3-final-full.png)

---

## 3. Verifikasi Konfigurasi Router MikroTik CHR v7 (SPS Individu No. 5, 6, 7 | Kelompok Aspek 2)

### 3.1 Pengalamatan IP 4 Interface (`ip address print`)
Router mengelola 3 segmen internal statis (`192.168.21.1/24`, `192.168.20.1/24`, `192.168.10.1/24`) serta 1 interface WAN dinamis (`192.168.42.189/24` bertanda `D` pada `ether4-WAN-NAT`):

![MikroTik IP Address](03a-mikrotik-ip-address.png)

### 3.2 Status DHCP Client Sisi WAN (`ip dhcp-client print`)
Interface `ether4-WAN-NAT` berstatus **`bound`** menerima alokasi IP otomatis dari Node NAT GNS3:

![MikroTik DHCP Client](03b-mikrotik-dhcp-client.png)

### 3.3 Konfigurasi NAT Masquerade (`ip firewall nat print`)
Translasi alamat sumber (*Source NAT Masquerade*) aktif pada `out-interface=ether4-WAN-NAT` agar perangkat LAN dapat mengakses jaringan luar:

![MikroTik NAT Masquerade](03c-mikrotik-firewall-nat.png)

### 3.4 Kebijakan Firewall Filter & Keamanan Port (`ip firewall filter print`)
Aturan firewall mengizinkan trafik ICMP, HTTP (`80`/`8080`), dan MQTT (`1883`), serta memblokir keras (**`DROP`**) akses eksternal menuju port database PostgreSQL **`5432`** (Kriteria **T07 Keamanan**):

![MikroTik Firewall Filter](03d-mikrotik-firewall-filter.png)

---

## 4. Uji Konektivitas Lintas Segmen VPCS ke Server Host (SPS Individu No. 8–9 | Kelompok Aspek 1, 9)

Pengujian `ping 192.168.21.2` dari **`PC1-Client`** (`192.168.20.10/24`, gateway `192.168.20.1`) melintasi `SW-Client`, Router `MikroTik-CHR-1`, dan `Cloud1` menuju Host Server berhasil **reply 100%** (latency 1,2–3,5 ms, TTL=127):

![Bukti Ping VPCS ke Server Host](04-ping-vpcs-ke-host-server.png)

---

## 5. Verifikasi Deployment Docker Stack 4-in-1 (SPS Individu No. 2, 10, 11 | Kelompok Aspek 3)

Perintah `docker ps` memastikan seluruh 4 layanan kontainer berjalan stabil (`Up`):
1. **`postgres-iot`** (`postgres:15-alpine`, *healthy*) — Port `5432`
2. **`thingsboard-ce`** (`thingsboard/tb-postgres:latest`) — Port `8080->9090`, `1884->1883`, `7070`
3. **`mosquitto-broker`** (`eclipse-mosquitto:2.0`) — Port `1883`, `9001`
4. **`nginx-proxy`** (`nginx:alpine`) — Port `80`, `443`

![Status 4 Kontainer Docker](05-docker-ps-4-containers.png)

---

## 6. Verifikasi Docker Compose, Persistent Volumes & Internal Network (SPS Individu No. 12, 13, 18 | Kelompok Aspek 4, 7)

### 6.1 Orkestrasi Multi-Service (`docker-compose.yml`)
Menampilkan definisi layanan, dependensi healthcheck PostgreSQL, variabel lingkungan, volume, dan jaringan internal:

![Konfigurasi Docker Compose](06a-docker-compose-config.png)

### 6.2 Persistensi Data (`docker volume ls`)
Seluruh data basis data dan aplikasi disimpan dalam Docker Named Volumes (`tb_postgres_data`, `tb_app_data`, `tb_app_logs`, `tb_mosquitto_data`, `tb_mosquitto_logs`) sehingga aman dari restart kontainer:

![Docker Persistent Volumes](06b-docker-volume-ls.png)

### 6.3 Jaringan Internal Kontainer (`docker network ls`)
Jaringan bridge privat **`tb_iot_network`** memungkinkan komunikasi internal antarlayanan berbasis DNS container (`postgres:5432`, `thingsboard-ce:9090`):

![Docker Internal Network](06c-docker-network-ls.png)

---

## 7. Verifikasi Nginx Reverse Proxy & Perbandingan Endpoint Port 80 vs 8080 (SPS Individu No. 14, 15, 16 | Kelompok Aspek 5, 6)

### 7.1 Endpoint Kesehatan Nginx (`http://localhost/nginx-health`)
Mengembalikan status HTTP 200 dengan respons `Nginx reverse proxy is running healthy!`:

![Nginx Health Check](07a-nginx-health-check.png)

### 7.2 Akses ThingsBoard via Nginx Port 80 (`http://localhost/home`)
Menampilkan antarmuka ThingsBoard melalui reverse proxy port standar HTTP 80 dengan 1 perangkat aktif (`Active: 1`):

![ThingsBoard via Localhost Port 80](07b-thingsboard-via-localhost-port80.png)

### 7.3 Akses ThingsBoard via IP Loopback GNS3 Port 80 (`http://192.168.21.2/home`)
Membuktikan server dapat diakses menggunakan alamat IP segmen Server DMZ (`192.168.21.2`) melalui Nginx port 80:

![ThingsBoard via IP Loopback Port 80](07c-thingsboard-via-ip-loopback-port80.png)

### 7.4 Akses Langsung (*Direct Fallback*) Port 8080 (`http://localhost:8080/home`)
Perbandingan akses langsung ke container ThingsBoard pada port host `8080` tanpa melalui proxy Nginx:

![ThingsBoard Direct Port 8080](07d-thingsboard-direct-port8080.png)

---

## 8. Integrasi End-to-End Wokwi ESP32, MQTT & Dashboard ThingsBoard (SPS Individu No. 17, 19, 20, 21 | Kelompok Aspek 6, 8)

Pengujian *split-screen* menampilkan simulator **ESP32 + DHT22 + LCD 16x2 (Wokwi)** di VS Code mengirimkan payload JSON telemetri secara periodik (interval 5 detik) ke ThingsBoard pada alamat **`192.168.21.2`**:
* Kondisi normal: Suhu **`29.0°C`**, Kelembapan **`55.0%`**, Status **`NORMAL`** tampil real-time di LCD, Serial Monitor, dan tabel Dashboard ThingsBoard.

![Integrasi Wokwi MQTT Kondisi Normal](08-wokwi-mqtt-dashboard-normal.png)

---

## 9. Simulasi 4 Status Alarm & Troubleshooting Sistem (SPS Individu No. 22 | Kelompok Aspek 6, 9)

Pengujian dinamis menggeser parameter sensor DHT22 pada Wokwi secara *real-time* membuktikan sistem berhasil mendeteksi seluruh ambang batas alarm secara akurat:
* Suhu **`29.0°C`** / **`25.6°C`** ➔ **`NORMAL`**
* Suhu **`35.0°C`** (`> 32.0°C`) ➔ **`CRITICAL_OVERHEAT`**
* Suhu **`7.8°C`** & **`6.1°C`** (`< 10.0°C`) ➔ **`SYSTEM_SENSOR_ANOMALY`**

![Simulasi Alarm Overheat dan Anomali](09-wokwi-simulasi-alarm-overheat-anomali.png)

---

## 10. Ringkasan Kesiapan Penilaian

Seluruh 10 aspek penilaian kelompok dan 22 indikator kompetensi individu telah terverifikasi **100% BERFUNGSI, TERINTEGRASI, DAN TERDOKUMENTASI** secara lengkap pada repositori GitLab kelompok.
