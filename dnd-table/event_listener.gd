extends Node

signal tag_scanned(reader_id: int, uid: String)
signal tag_removed(reader_id: int)

const PORT := 4210
var udp := PacketPeerUDP.new()

func _ready() -> void:
	var err := udp.bind(PORT)
	if err != OK:
		push_error("Could not bind UDP port %d (error %d). Is another copy running?" % [PORT, err])
	else:
		print("Listening for NFC events on UDP port ", PORT)

func _process(_delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var message := udp.get_packet().get_string_from_utf8().strip_edges()
		_handle_message(message)

func _handle_message(message: String) -> void:
	# Expected: "R1:UID:04A1B2C3" or "R2:REMOVED". Anything else (INFO lines) is ignored.
	var parts := message.split(":")
	if parts.size() < 2 or not parts[0].begins_with("R"):
		return
	var reader_id := int(parts[0].substr(1))
	if reader_id < 1:
		return
	if parts[1] == "REMOVED":
		tag_removed.emit(reader_id)
	elif parts[1] == "UID" and parts.size() >= 3:
		tag_scanned.emit(reader_id, parts[2])
