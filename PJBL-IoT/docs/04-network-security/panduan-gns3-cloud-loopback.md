# Dokumentasi Administrasi Jaringan, GNS3 Cloud Node, dan Routing Multi-Segmen

Dokumen ini memuat implementasi konfigurasi infrastruktur jaringan menggunakan **GNS3**, **MikroTik Cloud Hosted Router (CHR) v7**, **Cloud Node (Microsoft KM-TEST Loopback Adapter)**, tabel pengalamatan IP multi-segmen, serta matriks firewall filter sesuai acuan **TOR PjBL AAJ Halaman 3 (Gambar 1)**, **Halaman 4 & 10 (Gambar 2)**, dan kriteria pengujian **T06 Konektivitas** & **T07 Keamanan**.

---

## 1. Arsitektur Jaringan Multi-Segmen (*3-Segment Routing*)

Sesuai arahan dosen pengampu untuk menghubungkan seluruh segmen arsitektur secara komprehensif di GNS3, router MikroTik CHR membagi jaringan menjadi 3 subnet terisolasi dengan routing Layer-3:

```mermaid
flowchart TD
    subgraph S1["Segmen IoT (192.168.10.0/24)"]
        ESP["ESP32 Sensor / VPCS-IoT<br>IP: 192.168.10.10/24<br>GW: 192.168.10.1"]
        SW_IOT["Switch IoT"]
        ESP --- SW_IOT
    end

    subgraph S2["Segmen Client LAN (192.168.20.0/24)"]
        PC1["PC1-Client (VPCS)<br>IP: 192.168.20.10/24<br>GW: 192.168.20.1"]
        SW_LAN["Switch Client LAN"]
        PC1 --- SW_LAN
    end

    subgraph R["Core Router MikroTik CHR v7"]
        E3["ether3: 192.168.10.1/24"]
        E2["ether2: 192.168.20.1/24"]
        E1["ether1: 192.168.21.1/24"]
    end

    subgraph S3["Segmen Server Farm / DMZ (192.168.21.0/24)"]
        CLOUD["GNS3 Cloud1 Node<br>(KM-TEST Loopback Host)<br>IP: 192.168.21.2/24"]
        subgraph DOCKER["Host Docker Stack (4-in-1)"]
            NGINX["Nginx Proxy (:80)"]
            TB["ThingsBoard (:8080)"]
            MOSQ["Mosquitto MQTT (:1883)"]
            PG["PostgreSQL (:5432 - BLOCKED)"]
        end
        CLOUD --- DOCKER
    end

    SW_IOT --- E3
    SW_LAN --- E2
    E1 --- CLOUD
```

---

## 2. Tabel Pengalamatan IP (*IP Addressing & Subnetting*)

| Segmen Jaringan | Node / Perangkat | Interface | IP Address | Netmask | Default Gateway | Fungsi & Peran |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Server Farm / DMZ** | **MikroTik CHR** | `ether1` | `192.168.21.1` | `/24` | - | Gateway router menuju subnet server host |
| **Server Farm / DMZ** | **Host Server (Docker)** | `KM-TEST Loopback` | `192.168.21.2` | `/24` | `192.168.21.1` | Menjalankan Nginx (:80), Mosquitto (:1883), ThingsBoard (:8080), PostgreSQL |
| **Client LAN** | **MikroTik CHR** | `ether2` | `192.168.20.1` | `/24` | - | Gateway router menuju subnet workstation klien |
| **Client LAN** | **PC1-Client (VPCS)** | `e0` | `192.168.20.10` | `/24` | `192.168.20.1` | Klien penguji web dashboard & latency jaringan |
| **Client LAN** | **Webterm (Firefox)** | `eth0` | `192.168.20.15` | `/24` | `192.168.20.1` | Klien browser GUI di dalam GNS3 VM untuk akses ThingsBoard |
| **IoT Sensor** | **MikroTik CHR** | `ether3` | `192.168.10.1` | `/24` | - | Gateway router menuju subnet perangkat IoT |
| **IoT Sensor** | **Node-IoT (VPCS)** | `e0` | `192.168.10.10` | `/24` | `192.168.10.1` | Node penguji konektivitas segmen sensor |
| **WAN Outbound** | **MikroTik CHR (NAT2)** | `ether4` | `DHCP (192.168.42.x)` | `/24` | `NAT GNS3 VM` | Interface WAN DHCP Client + NAT Masquerade untuk akses internet keluar |
| **IoT Sensor** | **ESP32 (Wokwi)** | `WiFi Wokwi` | Dinamis / Host-NAT | `/24` | `192.168.21.2` | Mengirim payload MQTT ke `192.168.21.2:1883` |

---

## 3. Kebijakan Keamanan Port & Firewall Filter (*Pengujian T07*)

Router MikroTik CHR menerapkan aturan firewall filter pada chain `forward` dan `input`:

1. **ICMP / Ping (`ACCEPT`)**: Diizinkan antarsegmen untuk pengujian diagnostik konektivitas (**T06**).
2. **HTTP Port 80 (Nginx) & 8080 (ThingsBoard) (`ACCEPT`)**: Hanya diizinkan dari Client LAN (`192.168.20.0/24`) menuju Server (`192.168.21.2`).
3. **MQTT Port 1883 (Mosquitto) (`ACCEPT`)**: Hanya diizinkan dari IoT Segment (`192.168.10.0/24`) menuju Server (`192.168.21.2`).
4. **PostgreSQL Port 5432 (`DROP`)**: Diblokir keras dari seluruh akses eksternal di luar server lokal untuk menjaga integritas database.

Skrip konfigurasi lengkap tersimpan pada [mikrotik-chr-config.rsc](../../network/mikrotik-chr-config.rsc).

---

## 4. Bukti Hasil Implementasi & Pengujian Jaringan (T06 & T07)

Berikut adalah dokumentasi hasil konfigurasi dan validasi:

### 4.1 Topologi Jaringan Multi-Segmen di GNS3
Menampilkan router MikroTik CHR v7 menghubungkan 3 segmen (Server Cloud, Client LAN Switch, IoT Switch):

![Topologi Jaringan GNS3 Lengkap](topologi-gns3.png)

### 4.2 Verifikasi Konfigurasi IP Loopback Server Host (`ipconfig /all`)
Menampilkan adapter Microsoft KM-TEST Loopback pada Windows host terkonfigurasi IP `192.168.21.2/24`:

![Konfigurasi IP Loopback Host](ipconfig-loopback.png)

### 4.3 Bukti Uji Ping Konektivitas Antarsegmen (VPCS ke Server & Router)
Pengujian ICMP dari VPCS Client (`192.168.20.10`) sukses menjangkau Gateway (`192.168.20.1`) dan Server Host (`192.168.21.2`):

![Bukti Ping VPCS Sukses](bukti-ping-vpcs.png)
