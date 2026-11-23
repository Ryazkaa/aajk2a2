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

Sistem menerapkan 4 status ambang batas alarm otomatis untuk memastikan keandalan lingkungan ruang server:

1. 🟢 **NORMAL:** Suhu 10.0°C – 32.0°C & Kelembapan 40.0% – 60.0% (Kondisi ideal operasional ruang server).
2. 🔴 **CRITICAL_OVERHEAT:** Suhu > 32.0°C (*Severity: CRITICAL* — Memicu peringatan darurat sistem pendingin gagal).
3. 🟡 **SYSTEM_SENSOR_ANOMALY:** Suhu < 10.0°C (*Severity: MAJOR* — Indikasi sensor rusak / beku).
4. 🟠 **HIGH_HUMIDITY_WARNING:** Kelembapan > 70.0% (*Severity: WARNING* — Mencegah potensi kondensasi air pada papan sirkuit).

Berikut adalah matriks aturan alarm (*Rule Engine*) yang dikonfigurasikan pada ThingsBoard:

| Status Alarm | Kondisi Pemicu | Kondisi Pemulihan | Severity | Keterangan Operasional |
|---|---|---|---|---|
| **CRITICAL_OVERHEAT** | `temperature > 32.0°C` | `temperature <= 30.0°C` | CRITICAL | Memicu peringatan darurat sistem pendingin gagal. |
| **SYSTEM_SENSOR_ANOMALY** | `temperature < 10.0°C` | `temperature >= 10.0°C` | MAJOR | Indikasi sensor rusak / beku / pembacaan anomali. |
| **HIGH_HUMIDITY_WARNING** | `humidity > 70.0%` | `humidity <= 65.0%` | WARNING | Mencegah potensi kondensasi air pada papan sirkuit. |
| **NORMAL** | `10.0°C <= temp <= 32.0°C` & `40.0% <= hum <= 60.0%` | - | INFO | Kondisi ideal lingkungan ruang server. |

## 4. Bukti Hasil Pengujian

### 4.1 Dashboard Kondisi Normal

Pada kondisi normal, dashboard menampilkan nilai suhu dan kelembapan yang berada dalam rentang kondisi ideal. Data sensor ditampilkan melalui gauge dan grafik secara real-time.

![Dashboard Normal](dashboard-normal.png)

### 4.2 Dashboard Kondisi Anomali atau Peringatan

Pada pengujian ini, parameter sensor diubah hingga melewati ambang batas anomali (suhu < 10.0°C). Sistem kemudian mendeteksi kegagalan sensor dan mengaktifkan status SYSTEM_SENSOR_ANOMALY.

![Dashboard Anomali](dashboard-anomali.png)

### 4.3 Dashboard Kondisi Critical Overheat

Pada pengujian ini, suhu sensor dinaikkan hingga melebihi 32°C. ThingsBoard mendeteksi kondisi tersebut dan mengaktifkan alarm CRITICAL_OVERHEAT dengan tingkat keparahan CRITICAL.

![Dashboard Critical Overheat](dashboard-critical-overheat.png)

## 5. Kesimpulan

Berdasarkan pengujian, dashboard dapat menampilkan data suhu dan kelembapan secara real-time. Rule Engine juga digunakan untuk mendeteksi kondisi normal, anomali atau peringatan, serta kondisi suhu berlebih (overheat) berdasarkan ambang batas yang telah ditentukan.
