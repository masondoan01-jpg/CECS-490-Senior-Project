extends Node2D

const SCREEN := Vector2(1920, 1080)
const MAP_ROTATION := PI / 2.0   # 90 degrees clockwise. Use -PI / 2.0 if it turns the wrong way.

# Map card -> image file. The left side must match the card IDs in card_db.gd.
const MAP_FILES := {
	"map_long_winding_path": "res://assets/maps/map2.jpg",
	"map_boss_arena": "res://assets/maps/map1.jpg",
}

var world: Node2D
var map_sprite: Sprite2D
var current_map := ""
var current_track := ""        # path of the music file now playing
var music_tween: Tween
var fx
var overlay: CanvasLayer
var ui: CanvasLayer
var music: AudioStreamPlayer
var toast: Label
var learn_label: Label
var status_label: Label
var learn_mode := false
var learn_index := 0

var down_readers := {}   # reader_id -> true while offline
var mux_down := false
var link_lost := false

func _ready() -> void:
	Engine.max_fps = 60
	RenderingServer.set_default_clear_color(Color.BLACK)

	world = Node2D.new()
	add_child(world)
	map_sprite = Sprite2D.new()
	map_sprite.centered = false
	world.add_child(map_sprite)

	fx = preload("res://effects.gd").new()
	world.add_child(fx)

	overlay = CanvasLayer.new()
	overlay.layer = 5
	add_child(overlay)
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)

	music = AudioStreamPlayer.new()
	add_child(music)

	fx.setup(world, overlay)
	_build_labels()
	_show_map("map_long_winding_path")

	EventListener.tag_scanned.connect(_on_tag_scanned)
	EventListener.reader_status.connect(_on_reader_status)
	EventListener.mux_status.connect(_on_mux_status)
	EventListener.link_changed.connect(_on_link_changed)

	# If the reader board never talks to us, say so after 10 seconds
	get_tree().create_timer(10.0).timeout.connect(_check_initial_link)

# ---------- tag handling ----------

func _on_tag_scanned(reader_id: int, uid: String) -> void:
	print("Reader %d scanned %s" % [reader_id, uid])
	if learn_mode:
		_learn_assign(uid)
		return
	var card_id := CardDB.card_for_uid(uid)
	if card_id == "":
		_toast("Unknown card %s (reader %d)" % [uid, reader_id])
		return
	var card: Dictionary = CardDB.cards[card_id]
	match card["type"]:
		"map":
			_show_map(card_id)
		"enemy":
			fx.play_sfx(card_id)   # summoning sound: res://assets/sfx/<enemy card id>.wav
		"effect", "spell":
			fx.play(card_id)

# ---------- hardware status warnings ----------

func _on_reader_status(reader_id: int, is_up: bool) -> void:
	if is_up:
		down_readers.erase(reader_id)
	else:
		down_readers[reader_id] = true
	_refresh_status()

func _on_mux_status(is_up: bool) -> void:
	mux_down = not is_up
	_refresh_status()

func _on_link_changed(is_alive: bool) -> void:
	link_lost = not is_alive
	_refresh_status()

func _check_initial_link() -> void:
	if not EventListener.link_alive:
		link_lost = true
		_refresh_status()

func _refresh_status() -> void:
	var lines: Array[String] = []
	if link_lost:
		lines.append("Reader board not responding")
	else:
		if mux_down:
			lines.append("Reader multiplexer offline")
		var ids := down_readers.keys()
		ids.sort()
		for id in ids:
			lines.append("Reader %d offline" % id)
	status_label.text = "\n".join(lines)
	status_label.visible = not lines.is_empty()

# ---------- maps and music ----------

func _show_map(card_id: String) -> void:
	var path: String = MAP_FILES.get(card_id, "")
	if path == "" or not ResourceLoader.exists(path):
		push_warning("Map image missing for %s (%s)" % [card_id, path])
		return
	if card_id == current_map:
		return
	if current_map == "":
		_apply_map(card_id)   # first map at startup, no transition
	else:
		fx.play_map_transition(_apply_map.bind(card_id))

func _apply_map(card_id: String) -> void:
	var path: String = MAP_FILES[card_id]
	var tex: Texture2D = load(path)
	var size := tex.get_size()
	current_map = card_id
	map_sprite.texture = tex
	map_sprite.centered = true
	map_sprite.rotation = MAP_ROTATION
	map_sprite.position = SCREEN * 0.5
	# After a 90 degree turn, the image width runs along the screen height and the height along the screen width.
	map_sprite.scale = Vector2(SCREEN.y / size.x, SCREEN.x / size.y)
	_play_music(card_id)

# Music files: res://assets/music/<map card id>.ogg for each map,
# Formats tried: ogg, mp3, wav.
const MUSIC_EXTS := ["ogg", "mp3", "wav"]

func _find_music(base: String) -> String:
	for ext in MUSIC_EXTS:
		var path: String = "res://assets/music/%s.%s" % [base, ext]
		if ResourceLoader.exists(path):
			return path
	return ""

# Map music, played when a map card is placed.
func _play_music(card_id: String) -> void:
	var path := _find_music(card_id)
	if path == "":
		_stop_music()
	else:
		_switch_track(path)

func _stop_music() -> void:
	current_track = ""
	if music_tween != null and music_tween.is_valid():
		music_tween.kill()
	music.stop()
	music.volume_db = 0.0

# Quick fade out, change track, fade back in. Does nothing if that track is already playing.
func _switch_track(path: String) -> void:
	if path == current_track and music.playing:
		return
	current_track = path
	if music_tween != null and music_tween.is_valid():
		music_tween.kill()
	music_tween = create_tween()
	if music.playing:
		music_tween.tween_property(music, "volume_db", -40.0, 0.4)
	music_tween.tween_callback(_start_track.bind(path))
	music_tween.tween_property(music, "volume_db", 0.0, 0.6)

func _start_track(path: String) -> void:
	var stream: AudioStream = load(path)
	if "loop" in stream:
		stream.loop = true
	music.stream = stream
	music.volume_db = -40.0
	music.play()

# ---------- labels ----------

func _build_labels() -> void:
	toast = _make_label(Vector2(40, 30), 30)
	toast.modulate.a = 0.0
	learn_label = _make_label(Vector2(40, 90), 34)
	learn_label.visible = false
	status_label = _make_label(Vector2(1380, 30), 26)
	status_label.size = Vector2(500, 0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.modulate = Color(1.0, 0.4, 0.3)
	status_label.visible = false

func _make_label(pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(l)
	return l

func _toast(text: String, secs := 2.5) -> void:
	toast.text = text
	toast.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(secs)
	tw.tween_property(toast, "modulate:a", 0.0, 0.5)

# ---------- learn mode (F1): scan each card once to assign its UID ----------

func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_F1:
			_set_learn_mode(not learn_mode)
		KEY_F3:
			# Test key: swap between the two maps to preview the transition.
			_show_map("map_boss_arena" if current_map == "map_long_winding_path" else "map_long_winding_path")
		KEY_ESCAPE:
			if learn_mode:
				_set_learn_mode(false)
		KEY_RIGHT:
			if learn_mode:
				_learn_step(1)
		KEY_LEFT:
			if learn_mode:
				_learn_step(-1)

func _set_learn_mode(on: bool) -> void:
	learn_mode = on
	learn_label.visible = on
	if on:
		learn_index = CardDB.first_unassigned_index()
		_update_learn_label()

func _learn_step(delta: int) -> void:
	learn_index = wrapi(learn_index + delta, 0, CardDB.cards.size())
	_update_learn_label()

func _update_learn_label() -> void:
	var ids := CardDB.cards.keys()
	var id: String = ids[learn_index]
	var note: String = "   (already set, scan to replace)" if CardDB.uid_for_card(id) != "" else ""
	learn_label.text = "LEARN MODE  (%d/%d)\nScan the card for:  %s%s\n[Right] skip   [Left] back   [F1 or Esc] exit" % [
		learn_index + 1, ids.size(), CardDB.label(id), note]

func _learn_assign(uid: String) -> void:
	var ids := CardDB.cards.keys()
	var id: String = ids[learn_index]
	CardDB.assign(uid, id)
	_toast("Saved %s -> %s" % [uid, CardDB.label(id)])
	_learn_step(1)
