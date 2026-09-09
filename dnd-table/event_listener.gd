extends Node

signal tag_scanned(uid: String)
signal tag_removed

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
	if message.begins_with("UID:"):
		var uid = message.substr(4)
		print("Tag scanned: ", uid)
		tag_scanned.emit(uid)
	elif message == "REMOVED":
		print("Tag removed")
		tag_removed.emit()
