extends Node2D

@onready var map1 = $MapLayer/Map1
@onready var map2 = $MapLayer/Map2

const EXPLOSION_SCENE = preload("res://explosion.tscn")

var uid_map = {
	"YOUR_RIVERSIDE_UID": "riverside_map",
	"YOUR_DESERT_UID": "desert_map",
	"YOUR_FIREBREATH_UID": "fire_breath"
}

func _ready():
	EventListener.tag_scanned.connect(_on_tag_scanned)
	EventListener.tag_removed.connect(_on_tag_removed)

func _on_tag_scanned(reader_id: int, uid: String):
	if not uid_map.has(uid):
		print("Unknown UID: ", uid, " on reader ", reader_id)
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

func _on_tag_removed(reader_id: int):
	pass # nothing to clean up right now

func spawn_bombardment(count: int = 8):
	for i in range(count):
		var delay = randf_range(0.0, 1.5)
		get_tree().create_timer(delay).timeout.connect(func():
			var explosion = EXPLOSION_SCENE.instantiate()
			explosion.scale = Vector2.ONE * 0.3
			explosion.position = Vector2(
				randf_range(150, 1920 - 150),
				randf_range(150, 1080 - 150)
			)
			add_child(explosion)
		)
