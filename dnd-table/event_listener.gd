extends Node

signal tag_scanned(reader_id: int, uid: String)
signal tag_removed(reader_id: int)

var udp := PacketPeerUDP.new()
const PORT := 4210

func _ready():
	udp.bind(PORT)
	print("Listening for NFC events on UDP port ", PORT)

func _process(_delta):
	while udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var message = packet.get_string_from_utf8()
		handle_event(message)

func handle_event(message: String):
	# Expected formats: "R1:UID:04A1B2C3" or "R2:REMOVED"
	var parts = message.split(":")
	if parts.size() < 2 or not parts[0].begins_with("R"):
		print("Unrecognized message: ", message)
		return

	var reader_id = int(parts[0].substr(1)) # "R1" -> 1

	if parts[1] == "REMOVED":
		print("Reader ", reader_id, ": tag removed")
		tag_removed.emit(reader_id)
	elif parts[1] == "UID" and parts.size() >= 3:
		var uid = parts[2]
		print("Reader ", reader_id, ": scanned UID ", uid)
		tag_scanned.emit(reader_id, uid)
