extends Node2D

const SCREEN := Vector2(1920, 1080)
const ENEMY_HIDE_ON_REMOVE := false   # false = enemy panel stays until another card replaces it

# Map card -> image file. The left side must match the card IDs in card_db.gd.
const MAP_FILES := {
	"map_long_winding_path": "res://assets/maps/map2.jpg",
	"map_boss_arena": "res://assets/maps/map1.jpg",
}

var world: Node2D
var map_sprite: Sprite2D
var fx
var overlay: CanvasLayer
var ui: CanvasLayer
var music: AudioStreamPlayer
var slots: Array = []
var slot_tweens := {}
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
	_build_slots()
	_build_labels()
	_show_map("map_long_winding_path")

	EventListener.tag_scanned.connect(_on_tag_scanned)
	EventListener.tag_removed.connect(_on_tag_removed)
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
			_show_enemy(reader_id, card_id, card)
		"effect", "spell":
			fx.play(card_id)

func _on_tag_removed(reader_id: int) -> void:
	# Maps, spells, effects and enemies all stay active until a new card replaces them.
	# Flip ENEMY_HIDE_ON_REMOVE to true if enemy panels should hide on removal.
	if learn_mode or not ENEMY_HIDE_ON_REMOVE:
		return
	_fade_slot(clampi(reader_id - 1, 0, slots.size() - 1), 0.0, 0.3)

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
	var tex: Texture2D = load(path)
	var size := tex.get_size()
	map_sprite.texture = tex
	map_sprite.position = Vector2.ZERO
	map_sprite.scale = Vector2(SCREEN.x / size.x, SCREEN.y / size.y)
	_play_music(card_id)

# Drop res://assets/music/<map card id>.ogg and it loops when that map loads.
func _play_music(card_id: String) -> void:
	var path: String = "res://assets/music/%s.ogg" % card_id
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if "loop" in stream:
		stream.loop = true
	music.stream = stream
	music.play()

# ---------- enemy panels (one slot per reader) ----------

func _build_slots() -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(40, 780)
	row.size = Vector2(1840, 260)
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(row)
	for i in 4:
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(440, 240)
		panel.modulate.a = 0.0
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.04, 0.04, 0.88)
		sb.border_color = Color(0.85, 0.65, 0.3)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(14)
		sb.set_content_margin_all(16)
		panel.add_theme_stylebox_override("panel", sb)

		var box := VBoxContainer.new()
		box.name = "Box"
		var name_label := Label.new()
		name_label.name = "Name"
		name_label.add_theme_font_size_override("font_size", 34)
		var role_label := Label.new()
		role_label.name = "Role"
		role_label.add_theme_font_size_override("font_size", 22)
		role_label.modulate = Color(0.9, 0.7, 0.4)
		var info_label := Label.new()
		info_label.name = "Info"
		info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_label.custom_minimum_size = Vector2(400, 0)
		box.add_child(name_label)
		box.add_child(role_label)
		box.add_child(info_label)
		panel.add_child(box)
		row.add_child(panel)
		slots.append(panel)

func _show_enemy(reader_id: int, card_id: String, card: Dictionary) -> void:
	var idx := clampi(reader_id - 1, 0, slots.size() - 1)
	var panel: PanelContainer = slots[idx]
	(panel.get_node("Box/Name") as Label).text = card["name"]
	(panel.get_node("Box/Role") as Label).text = card.get("role", "")
	(panel.get_node("Box/Info") as Label).text = card.get("info", "")
	_fade_slot(idx, 1.0, 0.35)
	fx.play_sfx(card_id)
	if card.get("boss", false):
		fx.play("boss_intro")

func _fade_slot(idx: int, target: float, dur: float) -> void:
	if slot_tweens.has(idx):
		slot_tweens[idx].kill()
	var tw := create_tween()
	tw.tween_property(slots[idx], "modulate:a", target, dur)
	slot_tweens[idx] = tw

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
