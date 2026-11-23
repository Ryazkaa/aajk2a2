# SPESIFIKASI PROTOKOL MQTT DAN FORMAT PAYLOAD TELEMETRI
### Minggu ke-11 | Kelompok 2 – Kelas A2

---

## 1. Parameter Koneksi MQTT
Komunikasi data dari perangkat mikrokontroler ESP32 (maupun skrip simulator pengujian) menuju server menggunakan protokol **MQTT v3.1.1** di atas lapisan transport TCP/IP:

* **Broker Host / Endpoint:** `192.168.21.2` (IP Host `KM-TEST Loopback` yang terhubung ke GNS3)
* **Port TCP:** `1883`
* **Topic Publikasi Standar ThingsBoard:** `v1/devices/me/telemetry`
* **Metode Autentikasi:** *Username* menggunakan `Access Token` perangkat pada ThingsBoard (`ESP32_SERVER_ROOM_TOKEN`).
* **Quality of Service (QoS):** `QoS 1` (*At least once delivery*) untuk memastikan data telemetri tidak hilang di jaringan.
* **Interval Transmisi:** `5000 ms` (5 detik).

---

## 2. Struktur Format Payload JSON
Data dikemas dalam bentuk objek JSON ringan (*lightweight*) dengan struktur kunci (*key-value*) sebagai berikut:

```json
{
  "device_id": "ESP32-001",
  "temperature": 24.65,
  "humidity": 52.30,
  "status": "NORMAL"
}
```

### Deskripsi Atribut Payload:
| Key | Tipe Data | Satuan | Keterangan |
| :--- | :--- | :---: | :--- |
| `device_id` | `String` | - | Identitas unik node mikrokontroler pengirim data. |
| `temperature` | `Float / Numeric` | `°C` | Nilai suhu ruang server hasil pembacaan sensor DHT22. |
| `humidity` | `Float / Numeric` | `% RH` | Nilai kelembapan udara relatif ruang server. |
| `status` | `String` | - | Penanda kondisi hasil validasi tepi (*edge validation*): `NORMAL`, `CRITICAL_OVERHEAT`, `SYSTEM_SENSOR_ANOMALY`, atau `HIGH_HUMIDITY_WARNING`. |

---

## 3. Contoh Log Pengiriman Berdasarkan Skenario Uji

```text
 [TERKIRIM] Mode: NORMAL   | Payload: {"device_id": "ESP32-001", "temperature": 23.45, "humidity": 51.2, "status": "NORMAL"}
 [TERKIRIM] Mode: NORMAL   | Payload: {"device_id": "ESP32-001", "temperature": 24.10, "humidity": 50.8, "status": "NORMAL"}
 [TERKIRIM] Mode: OVERHEAT | Payload: {"device_id": "ESP32-001", "temperature": 34.80, "humidity": 55.4, "status": "CRITICAL_OVERHEAT"}
 [TERKIRIM] Mode: ANOMALY  | Payload: {"device_id": "ESP32-001", "temperature": 8.50, "humidity": 52.0, "status": "SYSTEM_SENSOR_ANOMALY"}
 [TERKIRIM] Mode: HUMIDITY | Payload: {"device_id": "ESP32-001", "temperature": 25.00, "humidity": 74.5, "status": "HIGH_HUMIDITY_WARNING"}
```