# =====================================================================
# Konfigurasi Router MikroTik CHR (CHRv6.49.21-1) - GNS3
# Proyek PjBL Administrasi Aplikasi Jaringan - Kelompok 2 Kelas A2
# Subnet Jaringan: 192.168.21.0/24
# Penanggung Jawab: Yanuar (Network Administrator)
# =====================================================================

/system reset-configuration no-defaults=yes

/interface bridge
add name=bridge-iot comment="Bridge Segmen Jaringan IoT & Server 192.168.21.0/24"

/interface bridge port
add bridge=bridge-iot interface=ether1 comment="Port e0 menuju Cloud1 (KM-TEST Loopback)"
add bridge=bridge-iot interface=ether2 comment="Port e1 menuju Switch1 (VPCS Client)"

/ip bridge settings
set use-ip-firewall=yes

/ip address
add address=192.168.21.1/24 interface=ether1 comment="IP Router arah Cloud Loopback"
add address=192.168.21.3/24 interface=bridge-iot comment="Default Gateway untuk VPCS Client"

/ip firewall filter
add chain=input connection-state=established,related action=accept comment="Allow Established/Related Connections"
add chain=input protocol=icmp action=accept comment="Allow Ping/ICMP untuk Pengujian Konektivitas (T06)"
add chain=forward protocol=tcp dst-address=192.168.21.2 dst-port=1883 action=accept comment="Allow Trafik Telemetri MQTT (Port 1883)"
add chain=forward protocol=tcp dst-address=192.168.21.2 dst-port=8080 action=accept comment="Allow Akses HTTP Web Dashboard ThingsBoard (Port 8080)"
add chain=forward protocol=tcp dst-address=192.168.21.2 dst-port=5432 action=drop comment="Block Akses Eksternal Langsung ke PostgreSQL (T07 Keamanan)"
