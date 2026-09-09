extends Node2D

@onready var map1 = $MapLayer/Map1
@onready var map2 = $MapLayer/Map2

const EXPLOSION_SCENE = preload("res://explosion.tscn")

# Replace these with your actual scanned UIDs
var uid_map = {
	"UID_FOR_RIVERSIDE": "riverside_map",
	"UID_FOR_DESERT": "desert_map",
	"UID_FOR_FIREBREATH": "fire_breath"
}

func _ready():
	EventListener.tag_scanned.connect(_on_tag_scanned)
	EventListener.tag_removed.connect(_on_tag_removed)

func _on_tag_scanned(uid: String):
	if not uid_map.has(uid):
		print("Unknown UID: ", uid)
		return

	match uid_map[uid]:
		"riverside_map":
			map1.visible = true
			map2.visible = false
		"desert_map":
			map1.visible = false
			map2.visible = true
		"fire_breath":
			spawn_bombardment()

func _on_tag_removed():
	pass # nothing to clean up right now

func spawn_bombardment(count: int = 8):
	for i in range(count):
		var delay = randf_range(0.0, 1.5)
		get_tree().create_timer(delay).timeout.connect(func():
			var explosion = EXPLOSION_SCENE.instantiate()
			explosion.position = Vector2(
				randf_range(150, 1920 - 150),
				randf_range(150, 1080 - 150)
			)
			add_child(explosion)
		)
   3.769954] systemd[1]: Starting modprobe@drm.service - Load Kernel Module drm...
[    3.775051] systemd[1]: Starting modprobe@efi_pstore.service - Load Kernel Module efi_pstore...
[    3.781938] systemd[1]: Starting modprobe@fuse.service - Load Kernel Module fuse...
[    3.782270] systemd[1]: systemd-fsck-root.service - File System Check on Root Device skipped, unmet condition check ConditionPathExists=!/run/initramfs/fsck-root
[    3.782404] systemd[1]: systemd-hibernate-clear.service - Clear Stale Hibernate Storage Info skipped, unmet condition check ConditionPathExists=/sys/firmware/efi/efivars/HibernateLocation-8cf2644b-4b0b-428f-9387-6d876050dc67
[    3.793088] systemd[1]: Starting systemd-journald.service - Journal Service...
[    3.801826] systemd[1]: Starting systemd-modules-load.service - Load Kernel Modules...
[    3.801922] systemd[1]: systemd-pcrmachine.service - TPM PCR Machine ID Measurement skipped, unmet condition check ConditionSecurity=measured-uki
[    3.809928] systemd[1]: Starting systemd-remount-fs.service - Remount Root and Kernel File Systems...
[    3.810114] systemd[1]: systemd-tpm2-setup-early.service - Early TPM SRK Setup skipped, unmet condition check ConditionSecurity=measured-uki
[    3.826847] systemd[1]: Starting systemd-udev-load-credentials.service - Load udev Rules from Credentials...
[    3.837456] systemd[1]: Starting systemd-udev-trigger.service - Coldplug All udev Devices...
[    3.846817] systemd[1]: Mounted dev-mqueue.mount - POSIX Message Queue File System.
[    3.847285] systemd[1]: Mounted run-lock.mount - Legacy Locks Directory /run/lock.
[    3.847609] systemd[1]: Mounted sys-kernel-debug.mount - Kernel Debug File System.
[    3.847920] systemd[1]: Mounted sys-kernel-tracing.mount - Kernel Trace File System.
[    3.848604] systemd[1]: Finished kmod-static-nodes.service - Create List of Static Device Nodes.
[    3.854886] systemd[1]: modprobe@configfs.service: Deactivated successfully.
[    3.855375] systemd[1]: Finished modprobe@configfs.service - Load Kernel Module configfs.
[    3.856328] systemd[1]: modprobe@drm.service: Deactivated successfully.
[    3.856740] systemd[1]: Finished modprobe@drm.service - Load Kernel Module drm.
[    3.862176] systemd[1]: modprobe@efi_pstore.service: Deactivated successfully.
[    3.862584] systemd[1]: Finished modprobe@efi_pstore.service - Load Kernel Module efi_pstore.
[    3.866552] systemd[1]: Mounting sys-kernel-config.mount - Kernel Configuration File System...
[    3.873487] systemd[1]: Starting systemd-tmpfiles-setup-dev-early.service - Create Static Device Nodes in /dev gracefully...
[    3.879746] fuse: init (API version 7.45)
[    3.882753] systemd[1]: modprobe@fuse.service: Deactivated successfully.
[    3.883395] systemd[1]: Finished modprobe@fuse.service - Load Kernel Module fuse.
[    3.886124] zram: Added device: zram0
[    3.893719] i2c_dev: i2c /dev entries driver
[    3.905029] systemd[1]: Mounting sys-fs-fuse-connections.mount - FUSE Control File System...
[    3.912032] systemd[1]: Finished systemd-modules-load.service - Load Kernel Modules.
[    3.916706] systemd[1]: Mounted sys-kernel-config.mount - Kernel Configuration File System.
[    3.923789] EXT4-fs (mmcblk0p2): re-mounted 8abab6b9-ef90-4fee-ae3d-91079bfae7c1 r/w.
[    3.927185] systemd[1]: Starting systemd-sysctl.service - Apply Kernel Variables...
[    3.928095] systemd-journald[311]: Collecting audit messages is disabled.
[    3.934475] systemd[1]: Finished systemd-remount-fs.service - Remount Root and Kernel File Systems.
[    3.936374] systemd[1]: Finished systemd-udev-load-credentials.service - Load udev Rules from Credentials.
[    3.939552] systemd[1]: Mounted sys-fs-fuse-connections.mount - FUSE Control File System.
[    3.940312] systemd[1]: regenerate_ssh_host_keys.service - Regenerate SSH host keys skipped, unmet condition check ConditionFirstBoot=yes
[    3.942714] systemd[1]: Starting rpi-resize-swap-file.service - rpi-resize-var-swap-service - resize swapfile...
[    3.952361] systemd[1]: systemd-hwdb-update.service - Rebuild Hardware Database skipped, unmet condition check ConditionNeedsUpdate=/etc
[    3.952521] systemd[1]: systemd-pstore.service - Platform Persistent Storage Archival skipped, unmet condition check ConditionDirectoryNotEmpty=/sys/fs/pstore
[    3.958590] systemd[1]: Starting systemd-random-seed.service - Load/Save OS Random Seed...
[    3.958673] systemd[1]: systemd-tpm2-setup.service - TPM SRK Setup skipped, unmet condition check ConditionSecurity=measured-uki
[    4.006412] systemd[1]: Finished keyboard-setup.service - Set the console keyboard layout.
[    4.027635] systemd[1]: Started systemd-journald.service - Journal Service.
[    4.130819] systemd-journald[311]: Received client request to flush runtime journal.
[    4.319301] loop0: detected capacity change from 0 to 3776512
[    4.469879] zram: setup backing device /dev/disk/by-backingfile/var-swap
[    4.476616] zram0: detected capacity change from 0 to 3776512
[    4.635090] Adding 1888252k swap on /dev/zram0.  Priority:100 extents:1 across:1888252k SS
[    4.842369] mc: Linux media interface: v0.10
[    4.842592] snd_bcm2835: module is from the staging directory, the quality is unknown, you have been warned.
[    4.843216] rpi-gpiomem fe200000.gpiomem: window base 0xfe200000 size 0x00001000
[    4.846528] bcm2835-audio bcm2835-audio: card created with 8 channels
[    4.847461] rpi-gpiomem fe200000.gpiomem: initialised 1 regions as /dev/gpiomem
[    4.975887] videodev: Linux video capture interface: v2.00
[    5.180955] vc_sm_cma: module is from the staging directory, the quality is unknown, you have been warned.
[    5.194076] bcm2835_vc_sm_cma_probe: Videocore shared memory driver
[    5.194096] [vc_sm_connected_init]: start
[    5.199306] [vc_sm_connected_init]: installed successfully
[    5.207930] bcm2835_mmal_vchiq: module is from the staging directory, the quality is unknown, you have been warned.
[    5.222277] bcm2835_isp: module is from the staging directory, the quality is unknown, you have been warned.
[    5.226250] bcm2835_v4l2: module is from the staging directory, the quality is unknown, you have been warned.
[    5.230090] bcm2835_codec: module is from the staging directory, the quality is unknown, you have been warned.
[    5.231310] bcm2835-isp bcm2835-isp: Device node output[0] registered as /dev/video13
[    5.231554] bcm2835-isp bcm2835-isp: Device node capture[0] registered as /dev/video14
[    5.231743] bcm2835-isp bcm2835-isp: Device node capture[1] registered as /dev/video15
[    5.231887] bcm2835-isp bcm2835-isp: Device node stats[2] registered as /dev/video16
[    5.231900] bcm2835-isp bcm2835-isp: Register output node 0 with media controller
[    5.231908] bcm2835-isp bcm2835-isp: Register capture node 1 with media controller
[    5.231913] bcm2835-isp bcm2835-isp: Register capture node 2 with media controller
[    5.231922] bcm2835-isp bcm2835-isp: Register capture node 3 with media controller
[    5.235681] rpi-hevc-dec feb00000.codec: Device registered as /dev/video19
[    5.242822] bcm2835-isp bcm2835-isp: Device node output[0] registered as /dev/video20
[    5.243423] bcm2835-isp bcm2835-isp: Device node capture[0] registered as /dev/video21
[    5.244144] bcm2835-isp bcm2835-isp: Device node capture[1] registered as /dev/video22
[    5.244345] bcm2835-isp bcm2835-isp: Device node stats[2] registered as /dev/video23
[    5.244361] bcm2835-isp bcm2835-isp: Register output node 0 with media controller
[    5.244370] bcm2835-isp bcm2835-isp: Register capture node 1 with media controller
[    5.244375] bcm2835-isp bcm2835-isp: Register capture node 2 with media controller
[    5.244380] bcm2835-isp bcm2835-isp: Register capture node 3 with media controller
[    5.244488] bcm2835-isp bcm2835-isp: Loaded V4L2 bcm2835-isp
[    5.259326] bcm2835-codec bcm2835-codec: Device registered as /dev/video10
[    5.259357] bcm2835-codec bcm2835-codec: Loaded V4L2 decode
[    5.263657] bcm2835-codec bcm2835-codec: Device registered as /dev/video11
[    5.263686] bcm2835-codec bcm2835-codec: Loaded V4L2 encode
[    5.267572] bcm2835-codec bcm2835-codec: Device registered as /dev/video12
[    5.267604] bcm2835-codec bcm2835-codec: Loaded V4L2 isp
[    5.269822] bcm2835-codec bcm2835-codec: Device registered as /dev/video18
[    5.269848] bcm2835-codec bcm2835-codec: Loaded V4L2 image_fx
[    5.270151] Bluetooth: Core ver 2.22
[    5.270216] NET: Registered PF_BLUETOOTH protocol family
[    5.270219] Bluetooth: HCI device and connection manager initialized
[    5.270232] Bluetooth: HCI socket layer initialized
[    5.270238] Bluetooth: L2CAP socket layer initialized
[    5.270247] Bluetooth: SCO socket layer initialized
[    5.271967] bcm2835-codec bcm2835-codec: Device registered as /dev/video31
[    5.271991] bcm2835-codec bcm2835-codec: Loaded V4L2 encode_image
[    5.326317] Bluetooth: HCI UART driver ver 2.3
[    5.326339] Bluetooth: HCI UART protocol H4 registered
[    5.326393] Bluetooth: HCI UART protocol Three-wire (H5) registered
[    5.326518] Bluetooth: HCI UART protocol Broadcom registered
[    5.326769] cfg80211: Loading compiled-in X.509 certificates for regulatory database
[    5.328017] hci_uart_bcm serial0-0: supply vbat not found, using dummy regulator
[    5.328190] hci_uart_bcm serial0-0: supply vddio not found, using dummy regulator
[    5.341094] Loaded X.509 cert 'benh@debian.org: 577e021cb980e0e820821ba7b54b4961b8b4fadf'
[    5.341696] Loaded X.509 cert 'romain.perier@gmail.com: 3abbc6ec146e09d1b6016ab9d6cf71dd233f0328'
[    5.342011] Loaded X.509 cert 'sforshee: 00b28ddf47aef9cea7'
[    5.342294] Loaded X.509 cert 'wens: 61c038651aabdcf94bd0ac7ff06c7248db18c600'
[    5.450898] usbcore: registered new interface driver usbserial_generic
[    5.450940] usbserial: USB Serial support registered for generic
[    5.578853] usbcore: registered new interface driver cp210x
[    5.598424] usbserial: USB Serial support registered for cp210x
[    5.598533] cp210x 1-1.4:1.0: cp210x converter detected
[    5.602292] usb 1-1.4: cp210x converter now attached to ttyUSB0
[    5.671246] brcmfmac: F1 signature read @0x18000000=0x15264345
[    5.682326] Bluetooth: hci0: BCM: chip id 107
[    5.682618] Bluetooth: hci0: BCM: features 0x2f
[    5.683717] Bluetooth: hci0: BCM4345C0
[    5.683748] Bluetooth: hci0: BCM4345C0 (003.001.025) build 0000
[    5.701535] brcmfmac: brcmf_fw_alloc_request: using brcm/brcmfmac43455-sdio for chip BCM4345/6
[    5.701941] usbcore: registered new interface driver brcmfmac
[    5.703472] Bluetooth: hci0: BCM4345C0 'brcm/BCM4345C0.raspberrypi,4-model-b.hcd' Patch
[    5.953006] brcmfmac: brcmf_c_process_txcap_blob: no txcap_blob available (err=-2)
[    5.953676] brcmfmac: brcmf_c_preinit_dcmds: Firmware: BCM4345/6 wl0: Aug 29 2023 01:47:08 version 7.45.265 (28bca26 CY) FWID 01-b677b91b
[    6.409949] Bluetooth: hci0: BCM: features 0x2f
[    6.411248] Bluetooth: hci0: BCM43455 37.4MHz Raspberry Pi 3+-0190
[    6.411253] Bluetooth: hci0: BCM4345C0 (003.001.025) build 0382
[    8.527333] Bluetooth: BNEP (Ethernet Emulation) ver 1.3
[    8.527353] Bluetooth: BNEP filters: protocol multicast
[    8.527366] Bluetooth: BNEP socket layer initialized
[    8.549704] Bluetooth: MGMT ver 1.23
[    8.566401] NET: Registered PF_ALG protocol family
[    8.874473] Bluetooth: RFCOMM TTY layer initialized
[    8.874501] Bluetooth: RFCOMM socket layer initialized
[    8.874524] Bluetooth: RFCOMM ver 1.11
[   14.435981] bcmgenet fd580000.ethernet: configuring instance for external RGMII (RX delay)
[   14.438591] bcmgenet fd580000.ethernet eth0: Link is Down
[   14.469043] brcmfmac: brcmf_cfg80211_set_power_mgmt: power save enabled
[   69.170228] hdmi-audio-codec hdmi-audio-codec.1.auto: HDMI: Unknown ELD version 0
[   69.171280] hdmi-audio-codec hdmi-audio-codec.1.auto: HDMI: Unknown ELD version 0
[   69.176165] Console: switching to colour frame buffer device 128x48
[   69.176225] vc4-drm gpu: [drm] fb0: vc4drmfb frame buffer device
[   69.490362] vc4-drm gpu: [drm] The core clock cannot reach frequencies high enough to support 4k @ 60Hz.
[   69.490382] vc4-drm gpu: [drm] Please change your config.txt file to add hdmi_enable_4kp60.
[  152.487662] usb 1-1.1: new full-speed USB device number 4 using xhci_hcd
[  152.586720] usb 1-1.1: New USB device found, idVendor=046d, idProduct=c52b, bcdDevice=12.03
[  152.586745] usb 1-1.1: New USB device strings: Mfr=1, Product=2, SerialNumber=0
[  152.586760] usb 1-1.1: Product: USB Receiver
[  152.586773] usb 1-1.1: Manufacturer: Logitech
[  152.604033] input: Logitech USB Receiver as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.1/1-1.1:1.0/0003:046D:C52B.0001/input/input4
[  152.704039] hid-generic 0003:046D:C52B.0001: input,hidraw0: USB HID v1.11 Keyboard [Logitech USB Receiver] on usb-0000:01:00.0-1.1/input0
[  152.713470] input: Logitech USB Receiver Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.1/1-1.1:1.1/0003:046D:C52B.0002/input/input5
[  152.714011] input: Logitech USB Receiver Consumer Control as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.1/1-1.1:1.1/0003:046D:C52B.0002/input/input6
[  152.767940] input: Logitech USB Receiver System Control as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.1/1-1.1:1.1/0003:046D:C52B.0002/input/input7
[  152.768388] hid-generic 0003:046D:C52B.0002: input,hiddev96,hidraw1: USB HID v1.11 Mouse [Logitech USB Receiver] on usb-0000:01:00.0-1.1/input1
[  152.776829] hid-generic 0003:046D:C52B.0003: hiddev97,hidraw2: USB HID v1.11 Device [Logitech USB Receiver] on usb-0000:01:00.0-1.1/input2
[  153.083405] logitech-djreceiver 0003:046D:C52B.0003: hiddev96,hidraw0: USB HID v1.11 Device [Logitech USB Receiver] on usb-0000:01:00.0-1.1/input2
[  153.209701] input: Logitech Wireless Device PID:400a Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.1/1-1.1:1.2/0003:046D:C52B.0003/0003:046D:400A.0004/input/input9
[  153.271995] hid-generic 0003:046D:400A.0004: input,hidraw1: USB HID v1.11 Mouse [Logitech Wireless Device PID:400a] on usb-0000:01:00.0-1.1/input2:1
[  153.439201] input: Logitech M325 as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.1/1-1.1:1.2/0003:046D:C52B.0003/0003:046D:400A.0004/input/input13
[  153.439477] logitech-hidpp-device 0003:046D:400A.0004: input,hidraw1: USB HID v1.11 Mouse [Logitech M325] on usb-0000:01:00.0-1.1/input2:1
[  189.200643] logitech-hidpp-device 0003:046D:400A.0004: HID++ 2.0 device connected.
[  332.227231] usb 1-1.3: new high-speed USB device number 5 using xhci_hcd
[  332.315898] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[  332.315923] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[  332.315936] usb 1-1.3: Product: HYZEN67@Lofree
[  332.315949] usb 1-1.3: Manufacturer: Lofree
[  332.315959] usb 1-1.3: SerialNumber: 0123456789
[  332.322961] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.0005/input/input14
[  332.411639] hid-generic 0003:388D:0024.0005: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[  332.418173] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0006/input/input15
[  332.471598] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0006/input/input16
[  332.471878] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0006/input/input17
[  332.472515] hid-generic 0003:388D:0024.0006: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[  332.474081] hid-generic 0003:388D:0024.0007: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
[  345.445400] vc4-drm gpu: swiotlb buffer is full (sz: 524288 bytes), total 32768 (slots), used 676 (slots)
[  345.472436] vc4-drm gpu: swiotlb buffer is full (sz: 2281472 bytes), total 32768 (slots), used 0 (slots)
[  345.786693] vc4-drm gpu: swiotlb buffer is full (sz: 561152 bytes), total 32768 (slots), used 0 (slots)
[  356.814555] vc4-drm gpu: swiotlb buffer is full (sz: 524288 bytes), total 32768 (slots), used 982 (slots)
[  357.145338] vc4-drm gpu: swiotlb buffer is full (sz: 552960 bytes), total 32768 (slots), used 602 (slots)
[  357.154979] vc4-drm gpu: swiotlb buffer is full (sz: 524288 bytes), total 32768 (slots), used 982 (slots)
[  366.593913] usb 1-1.3: USB disconnect, device number 5
[ 2025.385872] usb 2-2: new SuperSpeed USB device number 2 using xhci_hcd
[ 2025.402869] usb 2-2: New USB device found, idVendor=0781, idProduct=5591, bcdDevice= 1.00
[ 2025.402889] usb 2-2: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 2025.402894] usb 2-2: Product:  SanDisk 3.2Gen1
[ 2025.402898] usb 2-2: Manufacturer:  USB
[ 2025.402901] usb 2-2: SerialNumber: 0401ced269b85ce0b0ebe7b8862b101c48f44014702e09efdf211aa3302602685f74000000000000000000008e5cad620010791891558107b7b281ea
[ 2025.404596] usb-storage 2-2:1.0: USB Mass Storage device detected
[ 2025.405001] scsi host0: usb-storage 2-2:1.0
[ 2026.430292] scsi 0:0:0:0: Direct-Access      USB      SanDisk 3.2Gen1 1.00 PQ: 0 ANSI: 6
[ 2026.434149] sd 0:0:0:0: [sda] 30081024 512-byte logical blocks: (15.4 GB/14.3 GiB)
[ 2026.435263] sd 0:0:0:0: [sda] Write Protect is off
[ 2026.435273] sd 0:0:0:0: [sda] Mode Sense: 43 00 00 00
[ 2026.435843] sd 0:0:0:0: [sda] Write cache: disabled, read cache: enabled, doesn't support DPO or FUA
[ 2026.447433] sd 0:0:0:0: Attached scsi generic sg0 type 0
[ 2026.494937]  sda: sda1
[ 2026.496106] sd 0:0:0:0: [sda] Attached SCSI removable disk
[ 2074.574157] usb 1-1.3: new high-speed USB device number 6 using xhci_hcd
[ 2074.662669] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[ 2074.662702] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 2074.662714] usb 1-1.3: Product: HYZEN67@Lofree
[ 2074.662722] usb 1-1.3: Manufacturer: Lofree
[ 2074.662730] usb 1-1.3: SerialNumber: 0123456789
[ 2074.675115] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.0008/input/input18
[ 2074.762651] hid-generic 0003:388D:0024.0008: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[ 2074.769159] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0009/input/input19
[ 2074.822678] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0009/input/input20
[ 2074.823030] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0009/input/input21
[ 2074.823602] hid-generic 0003:388D:0024.0009: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[ 2074.825114] hid-generic 0003:388D:0024.000A: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
[ 2158.310113] vc4-drm gpu: swiotlb buffer is full (sz: 561152 bytes), total 32768 (slots), used 0 (slots)
[ 2899.088766] vc4-drm gpu: swiotlb buffer is full (sz: 307200 bytes), total 32768 (slots), used 50 (slots)
[ 2899.097578] vc4-drm gpu: swiotlb buffer is full (sz: 299008 bytes), total 32768 (slots), used 1308 (slots)
[ 3185.012190] vc4-drm gpu: swiotlb buffer is full (sz: 1933312 bytes), total 32768 (slots), used 236 (slots)
[ 3239.916344] vc4-drm gpu: swiotlb buffer is full (sz: 524288 bytes), total 32768 (slots), used 382 (slots)
[ 4200.425566] warning: `ThreadPoolForeg' uses wireless extensions which will stop working for Wi-Fi 7 hardware; use nl80211
[ 4439.157344] usb 1-1.3: USB disconnect, device number 6
[ 5278.909621] usb 1-1.3: new high-speed USB device number 7 using xhci_hcd
[ 5278.998172] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[ 5278.998201] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 5278.998210] usb 1-1.3: Product: HYZEN67@Lofree
[ 5278.998218] usb 1-1.3: Manufacturer: Lofree
[ 5278.998225] usb 1-1.3: SerialNumber: 0123456789
[ 5279.005878] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.000B/input/input22
[ 5279.126115] hid-generic 0003:388D:0024.000B: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[ 5279.131861] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.000C/input/input23
[ 5279.186209] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.000C/input/input24
[ 5279.186643] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.000C/input/input25
[ 5279.187180] hid-generic 0003:388D:0024.000C: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[ 5279.188648] hid-generic 0003:388D:0024.000D: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
[ 5441.851862] logitech-hidpp-device 0003:046D:400A.0004: hidpp20_batterylevel_get_battery_info: received protocol error 0x09
[ 5494.510811] vc4-drm gpu: swiotlb buffer is full (sz: 303104 bytes), total 32768 (slots), used 86 (slots)
[ 5812.297791] usb 1-1.3: USB disconnect, device number 7
[ 5993.266218] usb 1-1.3: new high-speed USB device number 8 using xhci_hcd
[ 5993.354916] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[ 5993.354951] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 5993.354962] usb 1-1.3: Product: HYZEN67@Lofree
[ 5993.354973] usb 1-1.3: Manufacturer: Lofree
[ 5993.354981] usb 1-1.3: SerialNumber: 0123456789
[ 5993.360274] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.000E/input/input26
[ 5993.454854] hid-generic 0003:388D:0024.000E: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[ 5993.461562] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.000F/input/input27
[ 5993.514678] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.000F/input/input28
[ 5993.515079] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.000F/input/input29
[ 5993.515788] hid-generic 0003:388D:0024.000F: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[ 5993.517464] hid-generic 0003:388D:0024.0010: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
[ 6048.366352] usb 1-1.3: USB disconnect, device number 8
[ 6107.452165] usb 1-1.3: new high-speed USB device number 9 using xhci_hcd
[ 6107.540938] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[ 6107.540972] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 6107.540984] usb 1-1.3: Product: HYZEN67@Lofree
[ 6107.540994] usb 1-1.3: Manufacturer: Lofree
[ 6107.541002] usb 1-1.3: SerialNumber: 0123456789
[ 6107.546766] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.0011/input/input30
[ 6107.632949] hid-generic 0003:388D:0024.0011: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[ 6107.640546] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0012/input/input31
[ 6107.696623] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0012/input/input32
[ 6107.697258] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0012/input/input33
[ 6107.697917] hid-generic 0003:388D:0024.0012: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[ 6107.699596] hid-generic 0003:388D:0024.0013: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
[ 6146.173282] usb 1-1.3: USB disconnect, device number 9
[ 6246.982683] usb 2-2: USB disconnect, device number 2
[ 6247.283495] FAT-fs (sda1): unable to read boot sector to mark fs as dirty
[ 6249.824783] cp210x ttyUSB0: usb_serial_generic_read_bulk_callback - urb stopped: -32
[ 6249.825166] cp210x ttyUSB0: usb_serial_generic_read_bulk_callback - urb stopped: -32
[ 6249.869317] usb 1-1.4: USB disconnect, device number 3
[ 6249.869473] cp210x ttyUSB0: failed set request 0x7 status: -19
[ 6249.869483] cp210x ttyUSB0: failed set request 0x12 status: -19
[ 6249.869488] cp210x ttyUSB0: failed set request 0x0 status: -19
[ 6249.869712] cp210x ttyUSB0: cp210x converter now disconnected from ttyUSB0
[ 6249.869766] cp210x 1-1.4:1.0: device disconnected
[ 6296.411290] usb 1-1.3: new high-speed USB device number 11 using xhci_hcd
[ 6296.499868] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[ 6296.499904] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 6296.499916] usb 1-1.3: Product: HYZEN67@Lofree
[ 6296.499926] usb 1-1.3: Manufacturer: Lofree
[ 6296.499935] usb 1-1.3: SerialNumber: 0123456789
[ 6296.505642] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.0014/input/input34
[ 6296.599832] hid-generic 0003:388D:0024.0014: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[ 6296.606543] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0015/input/input35
[ 6296.659809] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0015/input/input36
[ 6296.660154] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0015/input/input37
[ 6296.660746] hid-generic 0003:388D:0024.0015: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[ 6296.662417] hid-generic 0003:388D:0024.0016: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
[ 6381.473461] usb 1-1.3: USB disconnect, device number 11
[ 6441.585270] usb 1-1.3: new high-speed USB device number 12 using xhci_hcd
[ 6441.677861] usb 1-1.3: New USB device found, idVendor=388d, idProduct=0024, bcdDevice= 1.31
[ 6441.677905] usb 1-1.3: New USB device strings: Mfr=1, Product=2, SerialNumber=3
[ 6441.677917] usb 1-1.3: Product: HYZEN67@Lofree
[ 6441.677927] usb 1-1.3: Manufacturer: Lofree
[ 6441.677936] usb 1-1.3: SerialNumber: 0123456789
[ 6441.684616] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.0/0003:388D:0024.0017/input/input38
[ 6441.781812] hid-generic 0003:388D:0024.0017: input,hidraw2: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input0
[ 6441.788685] input: Lofree HYZEN67@Lofree Keyboard as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0018/input/input39
[ 6441.845563] input: Lofree HYZEN67@Lofree as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0018/input/input40
[ 6441.846271] input: Lofree HYZEN67@Lofree Mouse as /devices/platform/scb/fd500000.pcie/pci0000:00/0000:00:00.0/0000:01:00.0/usb1/1-1/1-1.3/1-1.3:1.1/0003:388D:0024.0018/input/input41
[ 6441.847041] hid-generic 0003:388D:0024.0018: input,hiddev97,hidraw3: USB HID v1.11 Keyboard [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input1
[ 6441.848686] hid-generic 0003:388D:0024.0019: hidraw4: USB HID v1.11 Device [Lofree HYZEN67@Lofree] on usb-0000:01:00.0-1.3/input2
host@dnd-table-local:~ $ 



