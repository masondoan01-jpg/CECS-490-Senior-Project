extends Node

signal tag_scanned(reader_id: int, uid: String)
signal tag_removed(reader_id: int)
signal reader_status(reader_id: int, is_up: bool)
signal mux_status(is_up: bool)
signal link_changed(is_alive: bool)

const PORT := 4210
const LINK_TIMEOUT_MS := 15000  # ESP32 sends HB every 5s

var udp := PacketPeerUDP.new()
var link_alive := false
var last_message_ms := 0

func _ready() -> void:
	var err := udp.bind(PORT)
	if err != OK:
		push_error("Could not bind UDP port %d (error %d). Is another copy running?" % [PORT, err])
	else:
		print("Listening for NFC events on UDP port ", PORT)
	last_message_ms = Time.get_ticks_msec()

func _process(_delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var message := udp.get_packet().get_string_from_utf8().strip_edges()
		_mark_alive()
		_handle_message(message)

	if link_alive and Time.get_ticks_msec() - last_message_ms > LINK_TIMEOUT_MS:
		link_alive = false
		link_changed.emit(false)

func _mark_alive() -> void:
	last_message_ms = Time.get_ticks_msec()
	if not link_alive:
		link_alive = true
		link_changed.emit(true)

func _handle_message(message: String) -> void:
	if message == "HB":
		return

	var parts := message.split(":")
	if parts.size() < 2:
		return

	if parts[0] == "MUX":
		mux_status.emit(parts[1] == "UP")
		return

	if not parts[0].begins_with("R"):
		return  # INFO lines and anything else

	var reader_id := int(parts[0].substr(1))
	if reader_id < 1:
		return

	match parts[1]:
		"UID":
			if parts.size() >= 3:
				tag_scanned.emit(reader_id, parts[2])
		"REMOVED":
			tag_removed.emit(reader_id)
		"STATUS":
			if parts.size() >= 3:
				reader_status.emit(reader_id, parts[2] == "UP")
