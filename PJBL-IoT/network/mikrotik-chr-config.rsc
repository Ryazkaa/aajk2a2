# =====================================================================
# Konfigurasi Router MikroTik CHR v7 - GNS3 Multi-Segment Routing + WAN NAT
# Proyek PjBL Administrasi Aplikasi Jaringan - Kelompok 2 Kelas A2
# Arsitektur:
#   - ether1-Server-DMZ : 192.168.21.1/24 (Cloud1 KM-TEST Loopback Host 192.168.21.2)
#   - ether2-Client-LAN : 192.168.20.1/24 (SW-Client: PC1-Client & Webterm Firefox)
#   - ether3-IoT-WiFi   : 192.168.10.1/24 (SW-IoT: PC-IoT / Segmen Sensor IoT)
#   - ether4-WAN-NAT    : DHCP Client (NAT2 GNS3 VM 192.168.42.0/24 / 192.168.122.0/24)
# Mengacu pada: TOR AAJ & Instrumen Penilaian SPS
# =====================================================================

# 1. Reset konfigurasi dasar tanpa default configuration
/system reset-configuration no-defaults=yes skip-backup=yes

# 2. Penamaan Interface
/interface set [ find default-name=ether1 ] name=ether1-Server-DMZ comment="Segmen Server Host / Cloud Loopback"
/interface set [ find default-name=ether2 ] name=ether2-Client-LAN comment="Segmen Client LAN Workstation"
/interface set [ find default-name=ether3 ] name=ether3-IoT-WiFi comment="Segmen Perangkat Sensor IoT"
/interface set [ find default-name=ether4 ] name=ether4-WAN-NAT comment="WAN ke NAT GNS3 VM"

# 3. Alokasi Alamat IP Gateway untuk Setiap Segmen Internal
/ip address
add address=192.168.21.1/24 interface=ether1-Server-DMZ comment="Gateway Server"
add address=192.168.20.1/24 interface=ether2-Client-LAN comment="Gateway Client LAN"
add address=192.168.10.1/24 interface=ether3-IoT-WiFi comment="Gateway IoT"

# 4. Konfigurasi DHCP Client Sisi WAN (NAT GNS3)
/ip dhcp-client
add interface=ether4-WAN-NAT disabled=no comment="DHCP Client WAN NAT"

# 5. Konfigurasi NAT Masquerade untuk Akses Keluar (Outbound Internet)
/ip firewall nat
add chain=srcnat out-interface=ether4-WAN-NAT action=masquerade comment="NAT Masquerade Internet"

# 6. Kebijakan Keamanan Firewall Filter (Kriteria T07 Keamanan & TOR Tabel 1)
/ip firewall filter
add chain=input connection-state=established,related action=accept comment="Allow Established & Related Input"
add chain=forward connection-state=established,related action=accept comment="Allow Established & Related Forward"
add chain=input protocol=icmp action=accept comment="Allow ICMP Ping to Router"
add chain=forward protocol=icmp action=accept comment="Allow ICMP Ping Inter-Segment"
add chain=forward src-address=192.168.20.0/24 dst-address=192.168.21.2 protocol=tcp dst-port=80 action=accept comment="Allow Client to Nginx (Port 80)"
add chain=forward src-address=192.168.20.0/24 dst-address=192.168.21.2 protocol=tcp dst-port=8080 action=accept comment="Allow Client to TB (Port 8080)"
add chain=forward src-address=192.168.10.0/24 dst-address=192.168.21.2 protocol=tcp dst-port=1883 action=accept comment="Allow IoT to Mosquitto (Port 1883)"
add chain=forward dst-address=192.168.21.2 protocol=tcp dst-port=5432 action=drop comment="BLOCK External Postgres (T07)"
