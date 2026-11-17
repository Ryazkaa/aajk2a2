# Dokumentasi Dashboard Monitoring dan Rule Engine Alarm ThingsBoard

Dokumen ini menjelaskan implementasi Dashboard Monitoring dan konfigurasi Rule Engine Alarm pada sistem pemantauan lingkungan ruang server Kelompok 2.

## 1. Arsitektur dan Aliran Data Telemetri

Data telemetri dikirimkan secara berkala dari ESP32 melalui sensor DHT22 yang disimulasikan menggunakan Wokwi menuju ThingsBoard melalui protokol MQTT.

Parameter yang dipantau meliputi:
- Temperature (suhu) dalam °C.
- Humidity (kelembapan) dalam %RH.

Data yang diterima ThingsBoard kemudian ditampilkan melalui dashboard secara real-time.

## 2. Struktur Dashboard Monitoring

Dashboard dirancang untuk memantau kondisi lingkungan ruang server melalui beberapa widget, yaitu:

- Gauge Suhu: menampilkan suhu terkini.
- Gauge Kelembapan: menampilkan kelembapan terkini.
- Timeseries Line Chart: menampilkan grafik perubahan suhu dan kelembapan.
- Latest Values Card: menampilkan informasi nilai telemetri terbaru.
- Alarms Table: menampilkan riwayat dan status alarm.

## 3. Konfigurasi Rule Engine Alarm

Terdapat tiga aturan alarm yang digunakan:

| Status Alarm | Kondisi Pemicu | Kondisi Pemulihan | Severity |
|---|---|---|---|
| CRITICAL_OVERHEAT | temperature > 32°C | temperature <= 30°C | CRITICAL |
| SYSTEM_SENSOR_ANOMALY | temperature < 5°C | temperature >= 10°C | MAJOR |
| HIGH_HUMIDITY_WARNING | humidity > 70% | humidity <= 65% | WARNING |

## 4. Bukti Hasil Pengujian

### 4.1 Dashboard Kondisi Normal

Pada kondisi normal, dashboard menampilkan nilai suhu dan kelembapan yang berada dalam rentang kondisi ideal. Data sensor ditampilkan melalui gauge dan grafik secara real-time.

![Dashboard Normal](dashboard-normal.png)

### 4.2 Dashboard Kondisi Anomali atau Peringatan

Pada pengujian ini, parameter sensor diubah hingga melewati ambang batas yang telah ditentukan. Sistem kemudian menampilkan peringatan atau alarm sesuai dengan kondisi yang terdeteksi.

![Dashboard Anomali](dashboard-anomali.png)

### 4.3 Dashboard Kondisi Critical Overheat

Pada pengujian ini, suhu sensor dinaikkan hingga melebihi 32°C. ThingsBoard mendeteksi kondisi tersebut dan mengaktifkan alarm CRITICAL_OVERHEAT dengan tingkat keparahan CRITICAL.

![Dashboard Critical Overheat](dashboard-critical-overheat.png)

## 5. Kesimpulan

Berdasarkan pengujian, dashboard dapat menampilkan data suhu dan kelembapan secara real-time. Rule Engine juga digunakan untuk mendeteksi kondisi normal, anomali atau peringatan, serta kondisi suhu berlebih (overheat) berdasarkan ambang batas yang telah ditentukan.
