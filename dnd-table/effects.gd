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

var world: Node2D
var overlay: CanvasLayer
var _sfx: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _text_root: Control
var _text_tween: Tween
var _debug_index := 0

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

	#
