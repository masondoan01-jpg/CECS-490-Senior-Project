extends Node2D
## Effects. main.gd calls setup() once, then play(card_id).
## Cards listed in fx_data.gd play a sprite sheet animation plus a rotated rules text panel.
## Any other card falls back to the procedural recipes below.

const FxData := preload("res://fx_data.gd")

const SCREEN := Vector2(1920, 1080)

# ---- Sprite sheet settings ----
const FRAME_SIZE := Vector2(192, 108)   # one frame of the sheet
const SHEET_COLUMNS := 6
const SHEET_ROWS := 6
const SHEET_FPS := 30.0

# ---- Card text settings ----
const SHOW_CARD_TEXT := true            # false = animation only
const DM_AT_LEFT := true                # false = DM at the right short edge, everything rotates 180
const TEXT_TOTAL_SEC := 5.0             # how long the text stays up
const TEXT_FADE_IN_SEC := 0.25
const TEXT_FADE_OUT_SEC := 0.4
const FONT_PATH := "res://assets/fonts/pixel.ttf"   # optional, used only if the file exists

# ---- Map transition (fire sweep) ----
const TRANSITION_SHEET := "res://assets/anim/events/map_transition_fx_sheet.png"
const TRANSITION_FRAMES := 36
const TRANSITION_SWAP_FRAME := 18       # the map underneath is swapped once the screen is fully covered
const TRANSITION_SPEED := 0.5           # 0.5 = 2.4 s total, 1.0 = 1.2 s

var world: Node2D
var overlay: CanvasLayer
var _sfx: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _text_root: Control
var _text_tween: Tween
var _debug_index := 0
var _transition_busy := false

var aliases := {
	"spell_sorcerer_scorching_ray": "spell_wizard_scorching_ray",
}

var recipes := {
	"boss_intro": [
		{"kind": "flash", "color": Color(0.8, 0.0, 0.0, 0.6), "dur": 0.9},
		{"kind": "shake", "amp": 16.0, "dur": 0.7},
	],

	# ---- Seal Surge ----
	"fx_seal_blinding_light": [
		{"kind": "flash", "color": Color(1.0, 1.0, 0.9, 1.0), "dur": 1.4},
		{"kind": "ring", "color": Color(1.0, 1.0, 0.8, 0.9), "dur": 1.2, "radius": 900.0},
	],
	"fx_seal_fire_damage_burst": [
		{"kind": "flash", "color": Color(1.0, 0.5, 0.1, 0.6), "dur": 0.5},
		{"kind": "boom", "count": 7, "over": 0.9, "scale": 0.4},
		{"kind": "shake", "amp": 14.0, "dur": 0.6},
	],
	"fx_seal_firebolt": [
		{"kind": "bolt", "color": Color(1.0, 0.55, 0.1), "count": 1, "over": 0.0, "boom": true},
	],
	"fx_seal_burning_hands": [
		{"kind": "line_boom", "from": Vector2(200, 540), "to": Vector2(1500, 300), "count": 5, "over": 0.7, "scale": 0.25},
		{"kind": "line_boom", "from": Vector2(200, 540), "to": Vector2(1600, 540), "count": 5, "over": 0.7, "scale": 0.25},
		{"kind": "line_boom", "from": Vector2(200, 540), "to": Vector2(1500, 780), "count": 5, "over": 0.7, "scale": 0.25},
	],

	# ---- War-Wagon ----
	"fx_warwagon_road_kill": [
		{"kind": "shake", "amp": 18.0, "dur": 0.9},
		{"kind": "line_boom", "from": Vector2(100, 820), "to": Vector2(1820, 820), "count": 9, "over": 1.0, "scale": 0.3},
	],
	"fx_warwagon_repulse": [
		{"kind": "ring", "color": Color(0.6, 0.8, 1.0, 0.9), "dur": 0.8, "radius": 1000.0},
		{"at": 0.25, "kind": "ring", "color": Color(0.6, 0.8, 1.0, 0.7), "dur": 0.8, "radius": 1000.0},
		{"kind": "shake", "amp": 10.0, "dur": 0.5},
	],
	"fx_warwagon_thunder_thrower": [
		{"kind": "flash", "color": Color(0.85, 0.9, 1.0, 0.9), "dur": 0.2},
		{"at": 0.25, "kind": "flash", "color": Color(0.85, 0.9, 1.0, 0.9), "dur": 0.3},
		{"at": 0.3, "kind": "bolt", "color": Color(0.8, 0.9, 1.0), "count": 3, "over": 0.5, "boom": true},
		{"kind": "shake", "amp": 12.0, "dur": 0.8},
	],

	# ---- Vinnarock ----
	"fx_vinnarock_fire_burst": [
		{"kind": "flash", "color": Color(1.0, 0.2, 0.05, 0.6), "dur": 0.7},
		{"kind": "boom", "count": 12, "over": 1.2, "scale": 0.45},
		{"kind": "shake", "amp": 20.0, "dur": 1.0},
	],
	"fx_vinnarock_flamestride": [
		{"kind": "flash", "color": Color(1.0, 0.45, 0.1, 0.35), "dur": 1.4},
		{"kind": "line_boom", "from": Vector2(150, 700), "to": Vector2(1770, 700), "count": 12, "over": 1.6, "scale": 0.35},
		{"kind": "shake", "amp": 8.0, "dur": 1.6},
	],

	# ---- Spells (placeholders, used only if a sprite sheet is missing) ----
	"spell_paladin_divine_smite": [
		{"kind": "flash", "color": Color(1.0, 0.85, 0.3, 0.8), "dur": 0.6},
		{"kind": "ring", "color": Color(1.0, 0.85, 0.3, 0.9), "dur": 0.8, "radius": 700.0},
		{"kind": "boom", "count": 1, "over": 0.0, "scale": 0.7, "area": Rect2(860, 440, 200, 200)},
		{"kind": "shake", "amp": 10.0, "dur": 0.4},
	],
	"spell_wizard_scorching_ray": [
		{"kind": "bolt", "color": Color(1.0, 0.55, 0.1), "count": 3, "over": 0.5, "boom": true},
	],
	"spell_cleric_guiding_bolt": [
		{"kind": "bolt", "color": Color(1.0, 1.0, 0.7), "count": 1, "over": 0.0, "boom": true},
		{"at": 0.35, "kind": "flash", "color": Color(1.0, 1.0, 0.7, 0.5), "dur": 0.5},
	],
	"spell_rogue_sneak_attack": [
		{"kind": "slash", "color": Color(1.0, 1.0, 1.0)},
		{"kind": "shake", "amp": 6.0, "dur": 0.25},
	],
	"spell_fighter_action_surge": [
		{"kind": "flash", "color": Color(0.3, 0.6, 1.0, 0.35), "dur": 0.8},
		{"kind": "ring", "color": Color(0.3, 0.6, 1.0, 0.9), "dur": 0.6, "radius": 800.0},
		{"at": 0.2, "kind": "ring", "color": Color(0.3, 0.6, 1.0, 0.7), "dur": 0.6, "radius": 800.0},
	],
	"spell_ranger_hunters_mark": [
		{"kind": "ring", "color": Color(1.0, 0.2, 0.2, 0.9), "dur": 0.5, "radius": 180.0, "pos": Vector2(960, 540)},
		{"at": 0.3, "kind": "ring", "color": Color(1.0, 0.2, 0.2, 0.9), "dur": 0.5, "radius": 180.0, "pos": Vector2(960, 540)},
		{"at": 0.6, "kind": "ring", "color": Color(1.0, 0.2, 0.2, 0.9), "dur": 0.5, "radius": 180.0, "pos": Vector2(960, 540)},
	],
	"spell_barbarian_rage": [
		{"kind": "flash", "color": Color(0.9, 0.05, 0.05, 0.55), "dur": 1.6},
		{"kind": "shake", "amp": 16.0, "dur": 1.2},
	],
	"spell_druid_thunderwave": [
		{"kind": "flash", "color": Color(0.9, 0.95, 1.0, 0.4), "dur": 0.4},
		{"kind": "ring", "color": Color(0.7, 0.85, 1.0, 0.9), "dur": 0.7, "radius": 1100.0},
		{"kind": "shake", "amp": 22.0, "dur": 0.6},
	],
	"spell_bard_dissonant_whispers": [
		{"kind": "ring", "color": Color(0.7, 0.3, 0.9, 0.9), "dur": 0.7, "radius": 260.0, "random": true},
		{"at": 0.25, "kind": "ring", "color": Color(0.7, 0.3, 0.9, 0.9), "dur": 0.7, "radius": 260.0, "random": true},
		{"at": 0.5, "kind": "ring", "color": Color(0.7, 0.3, 0.9, 0.9), "dur": 0.7, "radius": 260.0, "random": true},
		{"kind": "shake", "amp": 4.0, "dur": 0.8},
	],
	"spell_warlock_hex": [
		{"kind": "flash", "color": Color(0.35, 0.0, 0.5, 0.55), "dur": 1.2},
		{"kind": "ring", "color": Color(0.6, 0.2, 0.8, 0.9), "dur": 1.0, "radius": 600.0},
	],
	"spell_monk_flurry_of_blows": [
		{"kind": "boom", "count": 9, "over": 0.8, "scale": 0.15, "area": Rect2(560, 300, 800, 480)},
		{"kind": "slash", "color": Color(1.0, 1.0, 1.0)},
		{"at": 0.2, "kind": "slash", "color": Color(1.0, 1.0, 1.0)},
		{"at": 0.4, "kind": "slash", "color": Color(1.0, 1.0, 1.0)},
		{"kind": "shake", "amp": 5.0, "dur": 0.8},
	],
}

class Ring extends Node2D:
	var color := Color.WHITE
	var radius := 0.0
	func set_radius(r: float) -> void:
		radius = r
		queue_redraw()
	func _draw() -> void:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, color, 10.0, true)

func setup(p_world: Node2D, p_overlay: CanvasLayer) -> void:
	world = p_world
	overlay = p_overlay
	for i in 4:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx.append(p)

func play(card_id: String) -> void:
	play_sfx(card_id)
	if FxData.DATA.has(card_id) and _play_sheet(card_id):
		return
	var recipe_id: String = aliases.get(card_id, card_id)
	if not recipes.has(recipe_id):
		push_warning("No effect recipe for " + card_id)
		return
	for step in recipes[recipe_id]:
		var delay: float = step.get("at", 0.0)
		if delay <= 0.0:
			_run_step(step)
		else:
			get_tree().create_timer(delay).timeout.connect(_run_step.bind(step))

# Drop res://assets/sfx/<card_id>.wav (or .ogg / .mp3) and it plays automatically.
# For an enemy card this is its war cry.
func play_sfx(card_id: String) -> void:
	var path := ""
	for ext in ["wav", "ogg", "mp3"]:
		var p: String = "res://assets/sfx/%s.%s" % [card_id, ext]
		if ResourceLoader.exists(p):
			path = p
			break
	if path == "":
		return
	var player := _sfx[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx.size()
	player.stream = load(path)
	player.play()

# F2 previews each unique sprite sheet in order, no NFC card needed.
func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.keycode != KEY_F2:
		return
	var ids: Array = []
	var seen := {}
	for id in FxData.DATA.keys():
		var sheet: String = FxData.DATA[id]["sheet"]
		if not seen.has(sheet):
			seen[sheet] = true
			ids.append(id)
	play(ids[_debug_index % ids.size()])
	_debug_index += 1

# Fire sweep over the screen. on_swap is called once the screen is fully covered,
# so the caller can switch the map underneath. Falls back to an instant swap.
func play_map_transition(on_swap: Callable) -> void:
	if _transition_busy or not ResourceLoader.exists(TRANSITION_SHEET):
		on_swap.call()
		return
	_transition_busy = true
	var sprite := Sprite2D.new()
	sprite.texture = load(TRANSITION_SHEET)
	sprite.hframes = SHEET_COLUMNS
	sprite.vframes = SHEET_ROWS
	sprite.frame = 0
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = SCREEN * 0.5
	sprite.scale = SCREEN / FRAME_SIZE
	if not DM_AT_LEFT:
		sprite.rotation = PI
	overlay.add_child(sprite)
	var half := float(TRANSITION_SWAP_FRAME)
	var full := float(TRANSITION_FRAMES)
	var fps := SHEET_FPS * TRANSITION_SPEED
	var tw := create_tween()
	tw.tween_method(_set_sheet_frame.bind(sprite, TRANSITION_FRAMES), 0.0, half, half / fps)
	tw.tween_callback(on_swap)
	tw.tween_method(_set_sheet_frame.bind(sprite, TRANSITION_FRAMES), half, full, (full - half) / fps)
	tw.tween_callback(_end_transition.bind(sprite))

func _end_transition(sprite: Sprite2D) -> void:
	_transition_busy = false
	if is_instance_valid(sprite):
		sprite.queue_free()

# ---------- sprite sheet playback ----------

func _play_sheet(card_id: String) -> bool:
	var d: Dictionary = FxData.DATA[card_id]
	var path: String = d["sheet"]
	if not ResourceLoader.exists(path):
		push_warning("Sprite sheet missing: " + path)
		return false

	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.hframes = SHEET_COLUMNS
	sprite.vframes = SHEET_ROWS
	sprite.frame = 0
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.material = mat
	sprite.position = SCREEN * 0.5
	sprite.scale = SCREEN / FRAME_SIZE
	if not DM_AT_LEFT:
		sprite.rotation = PI
	overlay.add_child(sprite)

	var frames: int = d.get("frames", 36)
	var speed: float = d.get("speed", 1.0)
	var dur := float(frames) / (SHEET_FPS * speed)
	var tw := create_tween()
	tw.tween_method(_set_sheet_frame.bind(sprite, frames), 0.0, float(frames), dur)
	tw.tween_callback(sprite.queue_free)

	if SHOW_CARD_TEXT:
		_show_card_text(d, speed)
	return true

func _set_sheet_frame(t: float, sprite: Sprite2D, frames: int) -> void:
	if is_instance_valid(sprite):
		sprite.frame = mini(int(t), frames - 1)

# ---------- rotated card text ----------

func _clear_text() -> void:
	if _text_tween != null and _text_tween.is_valid():
		_text_tween.kill()
	if is_instance_valid(_text_root):
		_text_root.queue_free()

func _card_label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	if ResourceLoader.exists(FONT_PATH):
		l.add_theme_font_override("font", load(FONT_PATH))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _show_card_text(d: Dictionary, speed: float) -> void:
	_clear_text()

	# Layout is designed upright (1080 wide, 1920 tall), then the whole root is rotated.
	# Rotated 90 degrees clockwise: upright top = screen right, upright bottom = screen left (DM side).
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size = Vector2(SCREEN.y, SCREEN.x)
	if DM_AT_LEFT:
		root.rotation = PI / 2.0
		root.position = Vector2(SCREEN.x, 0.0)
	else:
		root.rotation = -PI / 2.0
		root.position = Vector2(0.0, SCREEN.y)
	overlay.add_child(root)
	_text_root = root

	var col := VBoxContainer.new()
	col.position = Vector2(50.0, 130.0)
	col.size = Vector2(980.0, 1735.0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(col)

	var title_text: String = d["title"]
	var title_size := 110 if title_text.length() <= 13 else 80
	var title := _card_label(title_text, title_size, d["c_title"])
	var subtitle := _card_label(d["subtitle"], 52, Color(1.0, 0.96, 0.8))
	col.add_child(title)
	col.add_child(subtitle)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(spacer)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.12, 0.92)
	sb.border_color = d["c_border"]
	sb.set_border_width_all(8)
	sb.set_content_margin_all(36)
	var accent: Color = d["c_accent"]
	sb.shadow_color = Color(accent.r, accent.g, accent.b, 0.6)
	sb.shadow_size = 14
	panel.add_theme_stylebox_override("panel", sb)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 20)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_card_label(d["stat"], 64, d["c_stat"]))
	var desc_text: String = d["desc"]
	if desc_text != "":
		inner.add_child(_card_label(desc_text, 44, Color(0.95, 0.95, 1.0)))
	panel.add_child(inner)
	col.add_child(panel)

	title.modulate.a = 0.0
	subtitle.modulate.a = 0.0
	panel.modulate.a = 0.0

	# Start times are frame numbers at 30 fps, scaled by the card's speed.
	var sec_per_frame := 1.0 / (SHEET_FPS * speed)
	var starts: Dictionary = d["text_start"]
	var tw := create_tween()
	_text_tween = tw
	tw.set_parallel(true)
	tw.tween_property(title, "modulate:a", 1.0, TEXT_FADE_IN_SEC).set_delay(starts["title"] * sec_per_frame)
	tw.tween_property(subtitle, "modulate:a", 1.0, TEXT_FADE_IN_SEC).set_delay(starts["subtitle"] * sec_per_frame)
	tw.tween_property(panel, "modulate:a", 1.0, TEXT_FADE_IN_SEC).set_delay(starts["panel"] * sec_per_frame)
	tw.tween_property(root, "modulate:a", 0.0, TEXT_FADE_OUT_SEC).set_delay(TEXT_TOTAL_SEC - TEXT_FADE_OUT_SEC)
	tw.chain().tween_callback(root.queue_free)

# ---------- procedural effects (fallback) ----------

func _run_step(step: Dictionary) -> void:
	match step["kind"]:
		"flash":
			_flash(step.get("color", Color.WHITE), step.get("dur", 0.5))
		"shake":
			_shake(step.get("amp", 10.0), step.get("dur", 0.5))
		"ring":
			_ring(step)
		"boom":
			_boom_burst(step)
		"line_boom":
			_line_boom(step)
		"bolt":
			_bolt(step)
		"slash":
			_slash(step)

func _random_point(margin: float) -> Vector2:
	return Vector2(randf_range(margin, SCREEN.x - margin), randf_range(margin, SCREEN.y - margin))

func _flash(color: Color, dur: float) -> void:
	var rect := ColorRect.new()
	rect.color = color
	rect.size = SCREEN
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(rect)
	var tw := create_tween()
	tw.tween_property(rect, "modulate:a", 0.0, dur).from(1.0)
	tw.tween_callback(rect.queue_free)

func _shake(amp: float, dur: float) -> void:
	var tw := create_tween()
	var steps := int(dur / 0.03)
	for i in steps:
		var strength: float = amp * (1.0 - float(i) / float(steps))
		tw.tween_property(world, "position", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.03)
	tw.tween_property(world, "position", Vector2.ZERO, 0.03)

func _ring(step: Dictionary) -> void:
	var ring := Ring.new()
	ring.color = step.get("color", Color.WHITE)
	ring.position = _random_point(200.0) if step.get("random", false) else step.get("pos", SCREEN * 0.5)
	world.add_child(ring)
	var max_r: float = step.get("radius", 600.0)
	var dur: float = step.get("dur", 0.8)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(ring.set_radius, 20.0, max_r, dur)
	tw.tween_property(ring, "modulate:a", 0.0, dur).from(1.0)
	tw.chain().tween_callback(ring.queue_free)

# Placeholder "boom": a quick orange ring pop (no explosion sprite needed).
func _spawn_boom(pos: Vector2, scale_f: float) -> void:
	var ring := Ring.new()
	ring.color = Color(1.0, 0.6, 0.15, 0.95)
	ring.position = pos
	world.add_child(ring)
	var max_r := 420.0 * scale_f
	var tw := create_tween().set_parallel(true)
	tw.tween_method(ring.set_radius, 10.0, max_r, 0.4)
	tw.tween_property(ring, "modulate:a", 0.0, 0.4).from(1.0)
	tw.chain().tween_callback(ring.queue_free)

func _spawn_boom_later(delay: float, pos: Vector2, scale_f: float) -> void:
	if delay <= 0.0:
		_spawn_boom(pos, scale_f)
	else:
		get_tree().create_timer(delay).timeout.connect(_spawn_boom.bind(pos, scale_f))

func _boom_burst(step: Dictionary) -> void:
	var count: int = step.get("count", 6)
	var over: float = step.get("over", 1.0)
	var area: Rect2 = step.get("area", Rect2(150, 150, SCREEN.x - 300, SCREEN.y - 300))
	for i in count:
		var pos := Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		_spawn_boom_later(randf_range(0.0, over), pos, step.get("scale", 0.3))

func _line_boom(step: Dictionary) -> void:
	var from: Vector2 = step["from"]
	var to: Vector2 = step["to"]
	var count: int = step.get("count", 6)
	var over: float = step.get("over", 1.0)
	for i in count:
		var t: float = float(i) / float(maxi(count - 1, 1))
		var pos := from.lerp(to, t) + Vector2(randf_range(-30.0, 30.0), randf_range(-30.0, 30.0))
		_spawn_boom_later(over * t, pos, step.get("scale", 0.3))

func _bolt(step: Dictionary) -> void:
	var count: int = step.get("count", 1)
	var over: float = step.get("over", 0.0)
	for i in count:
		var delay: float = over * float(i) / float(maxi(count, 1))
		get_tree().create_timer(delay).timeout.connect(_launch_bolt.bind(step))

func _launch_bolt(step: Dictionary) -> void:
	var target := _random_point(250.0)
	var start := Vector2(-60.0, randf_range(100.0, SCREEN.y - 100.0))
	var dir := (target - start).normalized()
	var streak := Line2D.new()
	streak.width = 14.0
	streak.default_color = step.get("color", Color.WHITE)
	streak.add_point(Vector2.ZERO)
	streak.add_point(-dir * 120.0)
	streak.position = start
	world.add_child(streak)
	var tw := create_tween()
	tw.tween_property(streak, "position", target, 0.35).set_ease(Tween.EASE_IN)
	tw.tween_callback(streak.queue_free)
	if step.get("boom", false):
		tw.tween_callback(_spawn_boom.bind(target, 0.35))

func _slash(step: Dictionary) -> void:
	var center := _random_point(300.0)
	var half := Vector2.RIGHT.rotated(randf_range(-0.9, 0.9)) * 320.0
	var line := Line2D.new()
	line.width = 10.0
	line.default_color = step.get("color", Color.WHITE)
	line.add_point(center - half)
	line.add_point(center + half)
	world.add_child(line)
	var tw := create_tween()
	tw.tween_property(line, "modulate:a", 0.0, 0.25).from(1.0)
	tw.tween_callback(line.queue_free)
