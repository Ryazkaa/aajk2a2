#include <Arduino.h>
#include <WiFi.h>
#include <PubSubClient.h>
#include <DHT.h>
#include <LiquidCrystal_I2C.h>

const char* ssid = "Wokwi-GUEST";
const char* password = "";

const char* mqtt_server = "host.wokwi.internal";
const int mqtt_port = 1884; // Port ThingsBoard MQTT di Docker Host (1883 dipakai Mosquitto)
const char* tb_token = "ESP32_SERVER_ROOM_TOKEN";

#define DHTPIN 15
#define DHTTYPE DHT22

WiFiClient espClient;
PubSubClient client(espClient);
DHT dht(DHTPIN, DHTTYPE);
LiquidCrystal_I2C lcd(0x27, 16, 2);

unsigned long lastMsg = 0;

void reconnect() {
  while (!client.connected()) {
    if (client.connect("ESP32_K02_Client", tb_token, NULL)) {
      Serial.println(">> STATUS MQTT: Terhubung ke ThingsBoard!");
    } else {
      delay(2000);
    }
  }
}

void setup() {
  Serial.begin(115200);
  dht.begin();
  lcd.init();
  lcd.backlight();

  WiFi.begin(ssid, password, 6);
  while (WiFi.status() != WL_CONNECTED) {
    delay(250);
  }
  client.setServer(mqtt_server, mqtt_port);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  unsigned long now = millis();
  if (now - lastMsg > 5000) { // Interval pengiriman 5000 ms (5 detik sesuai standar TOR)
    lastMsg = now;
    
    float temp = dht.readTemperature();
    float hum = dht.readHumidity();

    if (isnan(temp) || isnan(hum)) {
      Serial.println("[ERROR] Gagal membaca dari sensor DHT22!");
      return;
    }

    String status = "NORMAL";
    if (temp > 32.0) status = "CRITICAL_OVERHEAT";
    else if (temp < 10.0) status = "SYSTEM_SENSOR_ANOMALY";
    else if (hum > 70.0) status = "HIGH_HUMIDITY_WARNING";

    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("Temp: " + String(temp, 1) + " C");
    lcd.setCursor(0, 1);
    lcd.print("Hum : " + String(hum, 1) + " %");

    String payload = "{\"temperature\":" + String(temp, 2) +
                     ",\"humidity\":" + String(hum, 2) +
                     ",\"status\":\"" + status + "\"}";

    Serial.printf("Membaca Sensor -> Suhu: %.2fC, Kelembapan: %.2f%% | Status: %s\n",
                  temp, hum, status.c_str());

    if (client.publish("v1/devices/me/telemetry", payload.c_str())) {
      Serial.println(">> STATUS MQTT: BERHASIL kirim data!");
    }
  }
}