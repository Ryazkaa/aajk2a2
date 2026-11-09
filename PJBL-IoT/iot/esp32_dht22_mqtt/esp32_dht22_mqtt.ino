/*
 * Proyek PjBL Administrasi Aplikasi Jaringan (TRK2206)
 * Kelompok 2 - Kelas A2
 * Deskripsi: Akuisisi data sensor DHT22 pada ESP32, validasi anomali (<5°C / >32°C),
 *            dan pengiriman telemetri via protokol MQTT ke ThingsBoard CE.
 */

#include <WiFi.h>
#include <PubSubClient.h>
#include <DHT.h>

// 1. Konfigurasi Jaringan Wi-Fi & Server MQTT (Melalui Gateway GNS3 / Loopback Host)
const char* WIFI_SSID = "Lab_Server_WiFi";
const char* WIFI_PASS = "password_wifi";

const char* MQTT_SERVER = "192.168.21.2"; // IP Host Docker / KM-TEST Loopback
const int   MQTT_PORT   = 1883;
const char* TB_TOKEN    = "ESP32_SERVER_ROOM_TOKEN"; // Access Token Device di ThingsBoard
const char* MQTT_TOPIC  = "v1/devices/me/telemetry";

// 2. Konfigurasi Pin & Sensor DHT22
#define DHTPIN 4
#define DHTTYPE DHT22
DHT dht(DHTPIN, DHTTYPE);

WiFiClient espClient;
PubSubClient client(espClient);

unsigned long lastSend = 0;
const long interval = 5000; // Kirim telemetri setiap 5 detik

void setupWiFi() {
  Serial.print("[WiFi] Menghubungkan ke ");
  Serial.println(WIFI_SSID);
  WiFi.begin(WIFI_SSID, WIFI_PASS);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\n[WiFi] Terhubung! IP ESP32: " + WiFi.localIP().toString());
}

void reconnectMQTT() {
  while (!client.connected()) {
    Serial.print("[MQTT] Mencoba koneksi ke Broker ThingsBoard...");
    // Pada ThingsBoard, username diisi dengan Device Access Token
    if (client.connect("ESP32-Node-01", TB_TOKEN, NULL)) {
      Serial.println(" Berhasil Terhubung!");
    } else {
      Serial.print(" Gagal, rc=");
      Serial.print(client.state());
      Serial.println(" -> Coba lagi dalam 5 detik");
      delay(5000);
    }
  }
}

void setup() {
  Serial.begin(115200);
  dht.begin();
  setupWiFi();
  client.setServer(MQTT_SERVER, MQTT_PORT);
}

void loop() {
  if (!client.connected()) {
    reconnectMQTT();
  }
  client.loop();

  unsigned long now = millis();
  if (now - lastSend >= interval) {
    lastSend = now;

    float temperature = dht.readTemperature();
    float humidity = dht.readHumidity();

    // Validasi pembacaan sensor fisik
    if (isnan(temperature) ||isnan(humidity)) {
      Serial.println("[ERROR] Gagal membaca dari sensor DHT22!");
      // Mengirim kode anomali suhu ekstrem bawah agar Rule Engine memicu System Fault Alarm
      String faultPayload = "{\"device_id\":\"ESP32-001\",\"temperature\":-99.0,\"humidity\":0.0,\"status\":\"SENSOR_READ_FAILURE\"}";
      client.publish(MQTT_TOPIC, faultPayload.c_str());
      return;
    }

    // Klasifikasi status lokal berdasarkan ambang batas (Threshold)
    String statusCondition = "NORMAL";
    if (temperature > 32.0) {
      statusCondition = "CRITICAL_OVERHEAT";
    } else if (temperature < 5.0) {
      statusCondition = "SYSTEM_SENSOR_ANOMALY";
    } else if (humidity > 70.0) {
      statusCondition = "HIGH_HUMIDITY_WARNING";
    }

    // Pembentukan Payload JSON
    String payload = "{";
    payload += "\"device_id\":\"ESP32-001\",";
    payload += "\"temperature\":" + String(temperature, 2) + ",";
    payload += "\"humidity\":" + String(humidity, 2) + ",";
    payload += "\"status\":\"" + statusCondition + "\"";
    payload += "}";

    // Publikasi ke MQTT Broker
    Serial.print("[MQTT Publish] Payload: ");
    Serial.println(payload);
    client.publish(MQTT_TOPIC, payload.c_str());
  }
}