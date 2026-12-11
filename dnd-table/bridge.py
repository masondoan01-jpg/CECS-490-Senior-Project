import glob
import socket
import time
import serial

BAUD = 115200
UDP_IP = "127.0.0.1"
UDP_PORT = 4210
RETRY_SECONDS = 2

sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)


def find_port():
    ports = sorted(glob.glob("/dev/ttyUSB*") + glob.glob("/dev/ttyACM*"))
    return ports[0] if ports else None


def run_once():
    port = find_port()
    if port is None:
        raise serial.SerialException("no ESP32 serial port found")
    with serial.Serial(port, BAUD, timeout=1) as ser:
        print(f"Bridging {port} -> UDP {UDP_IP}:{UDP_PORT}", flush=True)
        while True:
            line = ser.readline().decode("utf-8", errors="ignore").strip()
            if line:
                print(f"Serial: {line}", flush=True)
                sock.sendto(line.encode("utf-8"), (UDP_IP, UDP_PORT))


while True:
    try:
        run_once()
    except (serial.SerialException, OSError) as e:
        print(f"Serial problem: {e}. Retrying in {RETRY_SECONDS}s...", flush=True)
        time.sleep(RETRY_SECONDS)
