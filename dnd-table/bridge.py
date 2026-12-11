import serial
import socket

SERIAL_PORT = "/dev/ttyUSB0"  # confirm with ls /dev/ttyACM* or /dev/ttyUSB*
BAUD = 115200

UDP_IP = "127.0.0.1"
UDP_PORT = 4210

ser = serial.Serial(SERIAL_PORT, BAUD, timeout=1)
sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

print(f"Bridging {SERIAL_PORT} -> UDP {UDP_IP}:{UDP_PORT}")

while True:
    line = ser.readline().decode("utf-8", errors="ignore").strip()
    if line:
        print(f"Serial: {line}")
        sock.sendto(line.encode("utf-8"), (UDP_IP, UDP_PORT))
