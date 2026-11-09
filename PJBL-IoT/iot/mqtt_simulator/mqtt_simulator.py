"""
Simulator Telemetri IoT ESP32 (MQTT Publisher)
Kelompok 2 - Kelas A2 | Administrasi Aplikasi Jaringan
Mendukung 3 Mode Pengujian:
1. Mode Normal (Suhu 20°C - 27°C, Kelembapan 45% - 60%)
2. Mode Overheat Alarm (Suhu > 32°C)
3. Mode Anomali Sistem / Sensor Fault (Suhu < 5°C)
"""

import json
import random
import time
import paho.mqtt.client as mqtt

# Konfigurasi Endpoint MQTT (Sesuaikan dengan IP Loopback / Container)
BROKER_HOST = "192.168.21.2"
BROKER_PORT = 1883
ACCESS_TOKEN = "ESP32_SERVER_ROOM_TOKEN"
TOPIC = "v1/devices/me/telemetry"

def generate_payload(mode="normal"):
    if mode == "overheat":
        temp = round(random.uniform(32.5, 38.0), 2)
        hum = round(random.uniform(50.0, 65.0), 2)
        status = "CRITICAL_OVERHEAT"
    elif mode == "anomaly":
        temp = round(random.uniform(-5.0, 4.5), 2)
        hum = round(random.uniform(10.0, 95.0), 2)
        status = "SYSTEM_SENSOR_ANOMALY"
    else:
        temp = round(random.uniform(20.0, 26.8), 2)
        hum = round(random.uniform(45.0, 58.0), 2)
        status = "NORMAL"

    return {
        "device_id": "ESP32-001",
        "temperature": temp,
        "humidity": hum,
        "status": status
    }

def main():
    client = mqtt.Client(client_id="ESP32-Simulator-K02")
    client.username_pw_set(ACCESS_TOKEN)

    print(f"[INFO] Menghubungkan ke MQTT Broker {BROKER_HOST}:{BROKER_PORT}...")
    try:
        client.connect(BROKER_HOST, BROKER_PORT, 60)
        client.loop_start()
        print("[SUCCESS] Terhubung ke Broker! Memulai pengiriman telemetri...\n")

        counter = 1
        while True:
            # Setiap siklus ke-5 kirim simulasi Overheat, siklus ke-8 kirim simulasi Anomali <5°C
            if counter % 8 == 0:
                mode = "anomaly"
            elif counter % 5 == 0:
                mode = "overheat"
            else:
                mode = "normal"

            payload = generate_payload(mode)
            payload_str = json.dumps(payload)
            
            result = client.publish(TOPIC, payload_str, qos=1)
            status_send = "TERKIRIM" if result.rc == mqtt.MQTT_ERR_SUCCESS else "GAGAL"
            
            print(f"[{time.strftime('%H:%M:%S')}] [{status_send}] Mode: {mode.upper():8s} | Payload: {payload_str}")
            
            counter += 1
            time.sleep(5)

    except KeyboardInterrupt:
        print("\n[STOP] Pengiriman telemetri dihentikan oleh pengguna.")
        client.loop_stop()
        client.disconnect()
    except Exception as e:
        print(f"[ERROR] Gagal terhubung ke Broker MQTT: {e}")

if __name__ == "__main__":
    main()