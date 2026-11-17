# Dokumentasi Administrasi Jaringan, GNS3 Cloud Node, dan Keamanan Layanan

Dokumen ini memuat implementasi konfigurasi jaringan menggunakan GNS3 (MikroTik CHR & Cloud Loopback Adapter), tabel pengalamatan IP, serta aturan keamanan firewall filter sesuai ketentuan TOR PjBL AAJ Minggu 13 dan 14.

---

## 1. Tabel Pengalamatan IP (IP Addressing & Subnetting)

Sistem menggunakan blok subnet `192.168.21.0/24` (`255.255.255.0`) yang menjembatani jaringan simulasi di GNS3 dengan server host container Docker:

| Nama Perangkat / Node | Interface | IP Address | Subnet Mask | Default Gateway | Peran dalam Arsitektur |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Host Server (Docker)** | `KM-TEST Loopback` | `192.168.21.2` | `255.255.255.0` | - | Server ThingsBoard (`:8080`) & MQTT Broker (`:1883`) |
| **MikroTik CHR** | `ether1` (`e0`) | `192.168.21.1` | `255.255.255.0` | - | Interface Router menuju `Cloud1` (Host Server) |
| **MikroTik CHR** | `bridge-iot` (`e1`) | `192.168.21.3` | `255.255.255.0` | - | Default Gateway menuju `Switch1` & Klien LAN |
| **PC1 (VPCS)** | `e0` | `192.168.21.10` | `255.255.255.0` | `192.168.21.3` | Klien Penguji Konektivitas Jaringan 1 |
| **PC2 (VPCS)** | `e0` | `192.168.21.20` | `255.255.255.0` | `192.168.21.3` | Klien Penguji Konektivitas Jaringan 2 |
| **PC3 (VPCS)** | `e0` | `192.168.21.30` | `255.255.255.0` | `192.168.21.3` | Klien Penguji Konektivitas Jaringan 3 |
| **ESP32 (Wokwi Node)** | `WiFi (Wokwi-GUEST)` | `host.wokwi.internal` | `255.255.255.0` | `192.168.21.2` | Sensor IoT pengirim payload telemetri MQTT |

---

## 2. Prosedur Integrasi Cloud Node GNS3 dengan Host Server

1. **Instalasi Loopback Adapter**: Menambahkan hardware virtual `Microsoft KM-TEST Loopback Adapter` via Device Manager.
2. **Konfigurasi IP Host**: Menetapkan IP statis `192.168.21.2/24` pada adapter loopback Windows.
3. **Binding Cloud Node GNS3**: Menautkan node `Cloud1` pada server lokal GNS3 ke adapter loopback.
4. **Konfigurasi MikroTik CHR**: Mengatur bridge interface antara `ether1` dan `ether2` serta menerapkan firewall filter rules.

---

## 3. Kebijakan Firewall & Keamanan Port Layanan (Pengujian T07)

* **Port `1883/TCP` (MQTT Broker)**: **DIIZINKAN (`ACCEPT`)** — Untuk aliran data telemetri ESP32.
* **Port `8080/TCP` (HTTP Dashboard)**: **DIIZINKAN (`ACCEPT`)** — Untuk akses dashboard ThingsBoard dari browser.
* **Port `5432/TCP` (PostgreSQL Database)**: **DIBLOKIR (`DROP`)** — Mencegah akses database langsung dari luar container.
* **Protokol `ICMP` (Ping)**: **DIIZINKAN (`ACCEPT`)** — Untuk verifikasi konektivitas antarsegmen.

---

## 4. Bukti Pengujian Konektivitas (Pengujian T06)

1. **Verifikasi IP Loopback pada Host (`ipconfig /all`)**:
   ![Konfigurasi IP Loopback](ipconfig-loopback.png)

2. **Topologi Jaringan GNS3 (`192.168.21.0/24`)**:
   ![Topologi GNS3](topologi-gns3.png)

3. **Hasil Uji `ping` dari VPCS ke Gateway CHR dan Server Host**:
   ![Bukti Ping VPCS](bukti-ping-vpcs.png)
