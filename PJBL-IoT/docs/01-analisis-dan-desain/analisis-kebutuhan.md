# DOKUMEN ANALISIS KEBUTUHAN DAN SKENARIO PROYEK IOT
### Mata Kuliah Administrasi Aplikasi Jaringan (TRK2206) – Kelompok 2 Kelas A2

---

## 1. Studi Kasus dan Latar Belakang Sistem
Sistem monitoring yang dikembangkan pada proyek ini adalah **"Sistem Pemantauan Lingkungan Ruang Server dan Laboratorium Berbasis IoT (*Smart Server Room & Lab Environment Monitoring*)"**. Sistem ini dirancang untuk mengawasi kondisi fisik ruangan secara *real-time* guna mencegah potensi kerusakan perangkat jaringan akibat suhu panas berlebih, menjaga kestabilan kelembapan udara, serta mendeteksi malfungsi pada perangkat sensor sejak dini.

## 2. Parameter Pengukuran Sensor (Perception Layer)
Sistem menggunakan dua parameter telemetri utama dari sensor **DHT22** yang terhubung ke mikrokontroler **ESP32**:
* **Suhu (*Temperature*):** Rentang operasional normal ruang server ditetapkan pada **18°C – 27°C**.
* **Kelembapan (*Humidity*):** Rentang operasional normal ruang server ditetapkan pada **40% – 60% RH**.

## 3. Ambang Batas Peringatan (*Alarm Threshold* & Deteksi Anomali)
Sistem menerapkan aturan (*Rule Engine*) pada *Dashboard* ThingsBoard dengan klasifikasi peringatan bertingkat:

| Jenis Peringatan | Kondisi Parameter | Tingkat (*Severity*) | Indikasi & Tindakan Sistem |
| :--- | :--- | :---: | :--- |
| **Overheating Alarm** | Suhu **`> 32°C`** | *Critical* | Indikasi pendingin ruangan (AC) mati atau beban server berlebih. Memicu alarm darurat panas pada dashboard. |
| **System / Sensor Fault Alarm** | Suhu **`< 5°C`** | *Warning / Error* | **Anomali Sistem / Malfungsi Sensor:** Mustahil ruang server mencapai suhu di bawah 5°C secara alami. Mengindikasikan kegagalan pembacaan sensor, kabel lepas, atau *glitch* transmisi data pada ESP32. |
| **High Humidity Alarm** | Kelembapan **`> 70%`** | *Major* | Indikasi udara terlalu lembap yang berisiko memicu kondensasi pada komponen elektronik server. |

## 4. Alur Komunikasi Data (*Data Flow*) & Arsitektur Jaringan
1. **Perception Layer:** Mikrokontroler ESP32 membaca data suhu dan kelembapan dari sensor DHT22 serta melakukan validasi awal sebelum pengiriman.
2. **Network Layer:** Data dikemas ke dalam format *payload* JSON dan dikirimkan menggunakan protokol **MQTT** (TCP Port `1883`) melewati simulasi router jaringan **MikroTik CHR pada GNS3** yang terhubung ke *host* melalui *KM-TEST Loopback Adapter* (`192.168.21.0/24`).
3. **Processing & Data Layer:** Pesan diterima oleh layanan kontainer **Docker** yang menjalankan **Mosquitto MQTT Broker**, diproses oleh **ThingsBoard Community Edition**, dan disimpan secara persisten ke basis data **PostgreSQL** menggunakan *Docker Volume*.
4. **Application & User Layer:** Administrator dan pengguna memantau metrik terkini, grafik historis, serta log *alarm* melalui antarmuka web *Dashboard* ThingsBoard (HTTP Port `8080` / Nginx Reverse Proxy Port `80`).

## 5. Rencana Skenario Pengujian (Target Minggu 10 - Acuan T01 s.d. T09)
Sebagai bagian dari perancangan awal, sistem akan diuji berdasarkan 9 indikator keberhasilan berikut:
* **T01 (Pembacaan Sensor):** Memastikan nilai suhu dan kelembapan terbaca dalam format numerik yang valid.
* **T02 (Pengiriman MQTT):** Memastikan paket JSON diterima secara periodik oleh ThingsBoard.
* **T03 (Dashboard):** Memastikan *widget* nilai *real-time* dan grafik historis berjalan akurat.
* **T04 (Alarm):** Menguji pemicu alarm saat suhu `> 32°C` (*Overheat*) dan `< 5°C` (*System Problem / Sensor Anomaly*).
* **T05 (Deployment):** Menguji ketahanan layanan Docker Compose dan persistensi data PostgreSQL saat container dimuat ulang.
* **T06 (Konektivitas):** Menguji *routing* dan *ping* antarsubnet melalui GNS3 MikroTik CHR dan Loopback Adapter.
* **T07 (Keamanan):** Memastikan port yang tidak terpakai ditutup dan kredensial database/token tidak terekspos di repositori publik.
* **T08 (Simulasi Gangguan):** Memutus koneksi MQTT / mengirim nilai anomali `< 5°C` dan mendokumentasikan proses diagnosis serta pemulihannya.
* **T09 (Kolaborasi):** Memastikan seluruh perubahan terekam melalui *Issue*, *Branching*, dan *Merge Request* di GitLab.