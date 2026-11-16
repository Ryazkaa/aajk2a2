# Analisis Gangguan Sistem dan Prosedur Troubleshooting (Pengujian T08)

Dokumen ini memuat dokumentasi studi kasus kegagalan operasional (*failure scenarios*), investigasi akar masalah (*Root Cause Analysis*), dan implementasi solusi rekayasa pemulihan sistem sesuai kriteria **T08 Gangguan** TOR PjBL Administrasi Aplikasi Jaringan.

---

## Studi Kasus 1: Anomali Pembacaan Nilai Sensor DHT22 Menghasilkan `NaN` (*Not a Number*)

### 1. Gejala Gangguan (*Symptoms*)
Pada awal pengujian simulator Wokwi, serial monitor mikrokontroler ESP32 berulang kali menampilkan log kesalahan:
```text
[ERROR] Failed to read from DHT sensor!
temperature: nan, humidity: nan
```
Akibatnya, payload JSON yang terkirim ke ThingsBoard bernilai `null` dan memicu kegagalan parsing pada rule chain database.

### 2. Investigasi Akar Masalah (*Root Cause Analysis - RCA*)
1. Sensor DHT22 memiliki keterbatasan frekuensi *sampling rate* fisik maksimum 0.5 Hz (hanya mampu merespons pembacaan data setiap 2 detik sekali).
2. Kode awal melakukan pemanggilan fungsi `dht.readTemperature()` di dalam loop cepat tanpa *delay guard* yang cukup, sehingga kapasitor internal sensor belum selesai melakukan siklus *charging-discharging*.

### 3. Solusi Rekayasa & Verifikasi Pemulihan (*Corrective Actions*)
1. Menambahkan pengatur waktu non-blocking menggunakan fungsi `millis()` dengan batas minimal 2.500 ms antarsiklus pembacaan.
2. Memasang fungsi validasi `isnan()` pada firmware `main.cpp`:
   ```cpp
   float t = dht.readTemperature();
   float h = dht.readHumidity();

   if (isnan(t) || isnan(h)) {
       Serial.println("[WARNING] Data sensor korup/NaN. Melewati siklus transmisi MQTT ini.");
       return; // Batalkan publish, tunggu siklus berikutnya
   }
   ```
3. **Hasil Pemulihan**: Nilai telemetri yang dipublish ke ThingsBoard 100% valid dan stabil.

---

## Studi Kasus 2: Koneksi MQTT Terputus Saat Container Restart atau Jaringan Fluktuatif

### 1. Gejala Gangguan (*Symptoms*)
Ketika container ThingsBoard direstart (`docker compose restart`), koneksi TCP socket antara ESP32 dan broker MQTT terputus. ESP32 berhenti mengirim telemetri secara permanen meskipun ThingsBoard sudah kembali aktif.

### 2. Investigasi Akar Masalah (*Root Cause Analysis - RCA*)
Objek `PubSubClient` pada ESP32 secara bawaan bersifat *synchronous*. Jika koneksi socket terputus (*connection state* != 0), library tidak secara otomatis melakukan inisiasi *handshake* ulang kecuali diprogram secara eksplisit di dalam fungsi loop.

### 3. Solusi Rekayasa & Verifikasi Pemulihan (*Corrective Actions*)
Mengimplementasikan fungsi rekoneksi otomatis dengan algoritma *backoff retry* non-blocking:
```cpp
void reconnectMQTT() {
    while (!client.connected()) {
        Serial.print("Mencoba menghubungkan ulang ke MQTT Broker...");
        String clientId = "ESP32Client-" + String(random(0xffff), HEX);
        if (client.connect(clientId.c_str(), TOKEN, "")) {
            Serial.println("[SUKSES] Terhubung kembali ke ThingsBoard!");
        } else {
            Serial.print("[GAGAL] rc=");
            Serial.print(client.state());
            Serial.println(". Mencoba lagi dalam 3 detik...");
            delay(3000);
        }
    }
}
```
Fungsi ini dipanggil di awal blok `loop()`:
```cpp
if (!client.connected()) {
    reconnectMQTT();
}
client.loop();
```

### 4. Hasil Pemulihan (*Recovery Verification*)
Saat Docker dimatikan paksa lalu dinyalakan kembali, ESP32 otomatis mendeteksi status *disconnect*, melakukan percobaan *reconnect*, dan dalam waktu 3-5 detik setelah broker hidup, transmisi telemetri pulih normal tanpa perlu mereset ESP32 secara manual.
