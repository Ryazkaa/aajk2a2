# ARSITEKTUR SISTEM DAN TOPOLOGI JARINGAN IOT
### Mata Kuliah Administrasi Aplikasi Jaringan (TRK2206) – Kelompok 2 Kelas A2

---

## 1. Arsitektur Sistem Berlapis (5-Layer IoT Architecture)

Sistem pemantauan ruang server dan laboratorium ini dirancang menggunakan arsitektur 5 lapisan untuk memisahkan tanggung jawab akuisisi data, komunikasi jaringan, pemrosesan layanan kontainer, hingga visualisasi pengguna:

```mermaid
flowchart LR
    subgraph L1 ["1. Perception Layer"]
        DHT["Sensor DHT22<br/>(Suhu & Kelembapan)"] --> ESP["ESP32 Node<br/>(Validasi & JSON Payload)"]
    end

    subgraph L2 ["2. Network Layer (GNS3)"]
        ESP -- "MQTT (TCP 1883)" --> R["MikroTik CHR Router<br/>(Routing & Firewall)"]
        R <--> CL["Cloud Node<br/>(KM-TEST Loopback)"]
    end

    subgraph L3 ["3. Processing & Data Layer (Docker Host)"]
        CL --> MQ["Mosquitto MQTT Broker<br/>(Container Port 1883)"]
        MQ --> TB["ThingsBoard CE<br/>(Container Port 8080)"]
        TB <--> PG[("PostgreSQL 16<br/>(Port 5432)")]
        PG --- VOL[["Docker Volume<br/>(postgres_iot_data)"]]
    end

    subgraph L4 ["4. Application Layer"]
        TB --> NG["Nginx Reverse Proxy<br/>(HTTP Port 80)"]
        NG --> DASH["Dashboard Real-Time,<br/>Grafik Historis & Rule Alarm"]
    end

    subgraph L5 ["5. User Layer"]
        DASH --> ADM["Administrator / Dosen / Mahasiswa<br/>(Web Browser)"]
    end
```

### Penjelasan Tanggung Jawab Lapisan:
1. **Perception Layer:** Mikrokontroler ESP32 mengakuisisi nilai suhu (°C) dan kelembapan (%RH) dari sensor DHT22, memeriksa validitas pembacaan, dan mengemasnya dalam format JSON.
2. **Network Layer:** Mengatur pengalamatan IP, *routing* antar-subnet menggunakan router MikroTik CHR pada GNS3, dan menjembatani trafik menuju *host* fisik melalui antarmuka *Microsoft KM-TEST Loopback Adapter*.
3. **Processing & Data Layer:** Seluruh layanan *backend* diisolasi menggunakan **Docker Container**. **ThingsBoard CE** memproses telemetri yang masuk dari *broker* MQTT dan menyimpannya ke dalam **PostgreSQL 16** yang dipasangi **Docker Volume (`postgres_iot_data`)** agar data bersifat persisten.
4. **Application Layer:** Menyajikan antarmuka web *dashboard*, grafik deret waktu (*time-series*), serta mesin aturan (*Rule Engine*) untuk memicu alarm apabila suhu `> 32.0°C` (*Overheat*) atau `< 10.0°C` (*Sensor/System Fault*).
5. **User Layer:** Akses pemantauan multi-pengguna melalui peramban web (*Web Browser*) untuk mendukung pengambilan keputusan dan pemeliharaan ruang server.

---

## 2. Topologi Jaringan Fisik dan Logis

Topologi jaringan mengintegrasikan lingkungan simulasi jaringan virtual pada **GNS3** dengan layanan kontainer pada **Docker Host (Windows/Linux)** menggunakan *Cloud Node* (`KM-TEST Loopback`).

```mermaid
flowchart TB
    subgraph IOT_NET ["Subnet IoT & Klien GNS3 (192.168.21.0/24)"]
        PC1["ESP32 Node 1 / VPCS 1<br/>IP: 192.168.21.10"]
        PC2["ESP32 Node 2 / VPCS 2<br/>IP: 192.168.21.20"]
        PC3["Client Admin / VPCS 3<br/>IP: 192.168.21.30"]
        SW["Ethernet Switch<br/>(GNS3 Switch1)"]
        
        PC1 & PC2 & PC3 --- SW
    end

    subgraph ROUTER ["Gateway & Firewall (GNS3)"]
        CHR["MikroTik CHR (CHRv6.49.21-1)<br/>ether1 (LAN): 192.168.21.3/24<br/>ether0 (Ext): 192.168.21.1/24"]
        SW --- CHR
    end

    subgraph HOST_NET ["Jembatan Host (Loopback Adapter)"]
        LOOP["Cloud1: KM-TEST Loopback<br/>IP Host: 192.168.21.2/24"]
        CHR --- LOOP
    end

    subgraph DOCKER_NET ["Docker Bridge Network (Server Layanan)"]
        LOOP -- "Port Mapping" --> DOCK["Docker Engine"]
        DOCK --> C_MQTT["Container: Mosquitto MQTT<br/>Port: 1883:1883"]
        DOCK --> C_TB["Container: ThingsBoard CE<br/>Port: 8080:9090"]
        DOCK --> C_PG["Container: PostgreSQL 16<br/>Port: 5432:5432"]
        DOCK --> C_NGX["Container: Nginx Proxy<br/>Port: 80:80"]
    end
```

---

## 3. Tabel Alokasi Pengalamatan IP (IP Addressing) dan Port Layanan

Berdasarkan rancangan topologi GNS3 *Cloud Node* dan arsitektur Docker, berikut adalah rincian pengalamatan jaringan yang digunakan:

| Nama Perangkat / Komponen | Interface / Keterangan | Alamat IP | Subnet Mask | Gateway | Port Layanan |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **MikroTik CHR (Router)** | `ether0` (Arah Cloud/Host) | `192.168.21.1` | `255.255.255.0` (`/24`) | - | - |
| **MikroTik CHR (Router)** | `ether1` (Arah Switch LAN) | `192.168.21.3` | `255.255.255.0` (`/24`) | - | - |
| **Laptop Host (Cloud1)** | `KM-TEST Loopback` | `192.168.21.2` | `255.255.255.0` (`/24`) | `192.168.21.1` | `80`, `1883`, `5432`, `8080` |
| **Node IoT 1 / PC1** | `e0` (Terhubung ke Switch `e1`) | `192.168.21.10` | `255.255.255.0` (`/24`) | `192.168.21.3` | MQTT Client |
| **Node IoT 2 / PC2** | `e0` (Terhubung ke Switch `e2`) | `192.168.21.20` | `255.255.255.0` (`/24`) | `192.168.21.3` | MQTT Client |
| **Client Pemantau / PC3** | `e0` (Terhubung ke Switch `e3`) | `192.168.21.30` | `255.255.255.0` (`/24`) | `192.168.21.3` | HTTP Client |
| **ThingsBoard CE** | Docker Container | `192.168.21.2` (Host) | Internal Docker Bridge | - | `8080` (Web UI) |
| **Mosquitto / TB MQTT** | Docker Container | `192.168.21.2` (Host) | Internal Docker Bridge | - | `1883` (MQTT) |
| **PostgreSQL 16** | Docker Container (`postgres-iot`) | `192.168.21.2` (Host) | Internal Docker Bridge | - | `5432` (Database) |

---

## 4. Justifikasi Pemilihan Teknologi (Kesesuaian KKNI Level 6)

1. **Protokol Komunikasi (MQTT vs HTTP):** Dipilih protokol **MQTT** karena bekerja dengan model *Publish/Subscribe* yang memiliki *overhead* paket jauh lebih kecil dibandingkan HTTP REST API, sangat efisien untuk pengiriman data sensor berkala dari mikrokontroler ESP32.
2. **Platform IoT (ThingsBoard Community Edition):** Dipilih karena bersifat *open-source*, mendukung manajemen *device token*, memiliki *Rule Engine* bawaan untuk konfigurasi alarm suhu (`> 32.0°C` dan `< 10.0°C`), serta menyediakan *widget* visualisasi *real-time* yang lengkap.
3. **Penyimpanan Basis Data (PostgreSQL 16 + Docker Volume):** PostgreSQL mampu menangani data relasional dan *time-series* telemetri dengan stabilitas tinggi. Penggunaan **Docker Named Volume (`postgres_iot_data`)** menjamin data historis telemetri tetap aman (*persistent*) meskipun container diperbarui atau dihapus.
4. **Simulasi Jaringan (GNS3 + MikroTik CHR + Loopback):** Memungkinkan pengujian administrasi jaringan nyata (routing, pembatasan firewall, dan uji *ping* lintas interface) yang terhubung langsung dengan container Docker pada mesin *host*.