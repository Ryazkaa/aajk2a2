# =====================================================================
# Konfigurasi Router MikroTik CHR v7 - GNS3 Multi-Segment Routing
# Proyek PjBL Administrasi Aplikasi Jaringan - Kelompok 2 Kelas A2
# Arsitektur: 3 Segmen (Server 192.168.21.0/24, Client 192.168.20.0/24, IoT 192.168.10.0/24)
# Mengacu pada: TOR AAJ Halaman 3 (Gambar 1), Halaman 4/10 (Gambar 2), & Evaluasi Dosen
# =====================================================================

# 1. Reset konfigurasi dasar tanpa default configuration
/system reset-configuration no-defaults=yes skip-backup=yes

# 2. Penamaan Interface
/interface set [ find default-name=ether1 ] name=ether1-Server-DMZ comment="Segmen Server Host / Cloud Loopback"
/interface set [ find default-name=ether2 ] name=ether2-Client-LAN comment="Segmen Client LAN Workstation"
/interface set [ find default-name=ether3 ] name=ether3-IoT-WiFi comment="Segmen Perangkat Sensor IoT"

# 3. Alokasi Alamat IP Gateway untuk Setiap Segmen
/ip address
add address=192.168.21.1/24 interface=ether1-Server-DMZ comment="Gateway Segmen Server Host (Docker ThingsBoard, Nginx, Mosquitto, Postgres)"
add address=192.168.20.1/24 interface=ether2-Client-LAN comment="Gateway Segmen Client LAN (PC / VPCS Client)"
add address=192.168.10.1/24 interface=ether3-IoT-WiFi comment="Gateway Segmen IoT Sensor (ESP32 Wokwi / IoT Node)"

# 4. Pengaturan DNS (Opsional untuk resolusi nama lokal)
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,1.1.1.1

# 5. Kebijakan Keamanan Firewall Filter (Kriteria T07 Keamanan & TOR Tabel 1)
/ip firewall filter
# Menerima koneksi yang sudah terbentuk (Established & Related)
add chain=input connection-state=established,related action=accept comment="Allow Established & Related Input"
add chain=forward connection-state=established,related action=accept comment="Allow Established & Related Forward"

# Mengizinkan protokol ICMP (Ping) untuk validasi konektivitas antarsegmen (Kriteria T06)
add chain=input protocol=icmp action=accept comment="Allow ICMP Ping to Router"
add chain=forward protocol=icmp action=accept comment="Allow ICMP Ping Inter-Segment (T06 Connectivity)"

# Mengizinkan akses HTTP (Port 80 Nginx & Port 8080 ThingsBoard) dari Client LAN ke Server Host
add chain=forward src-address=192.168.20.0/24 dst-address=192.168.21.2 protocol=tcp dst-port=80 action=accept comment="Allow Client to Nginx Reverse Proxy (Port 80)"
add chain=forward src-address=192.168.20.0/24 dst-address=192.168.21.2 protocol=tcp dst-port=8080 action=accept comment="Allow Client to ThingsBoard Direct Web (Port 8080)"

# Mengizinkan akses MQTT Broker (Port 1883 Mosquitto) dari Segmen IoT ke Server Host
add chain=forward src-address=192.168.10.0/24 dst-address=192.168.21.2 protocol=tcp dst-port=1883 action=accept comment="Allow IoT Telemetry to Mosquitto MQTT Broker (Port 1883)"

# BLOKIR KETAT: Akses langsung ke port database PostgreSQL (Port 5432) dari segmen manapun (T07)
add chain=forward dst-address=192.168.21.2 protocol=tcp dst-port=5432 action=drop comment="BLOCK External PostgreSQL Database Access (T07 Security)"

# Drop trafik liar lainnya yang tidak terotorisasi menuju server
add chain=forward dst-address=192.168.21.0/24 action=drop comment="Drop Unauthorized Traffic to Server Subnet"
