#include <SPI.H>
#include <Adafruit_PN532.h>

// CHIP SELECT PINS
#define CS_TOP          5
#define CS_BOTTOM       17
#define CS_LEFT         16
#define CS_RIGHT        4

// Each PN532 shares MOSI/MISO/SCK
// but gets its own CS pin

Adafruit_PN532 nfcTop(CS_TOP);
Adafruit_PN532 nfcBottom(CS_BOTTOM);
Adafruit_PN532 nfcBottom(CS_LEFT);
Adafruit_PN532 nfcRight(CS_RIGHT);



// Scan Zone Code
struct NFCZone {
    const char* name;
    Ada
};
