extends Node

const SAVE_PATH := "user://uid_map.json"

# type: "map" | "enemy" | "effect" | "spell"
# Enemy cards only play their summoning sound: res://assets/sfx/<enemy card id>.wav
var cards := {
	# Maps
	"map_long_winding_path": {"type": "map", "name": "The Long and Winding Path"},
	"map_boss_arena": {"type": "map", "name": "Final Approach / Boss Arena"},

	# Enemies and encounters
	"enemy_screwfoot_goblins": {"type": "enemy", "name": "Screwfoot Goblins", "role": "", "info": ""},
	"enemy_worgs": {"type": "enemy", "name": "Worgs", "role": "", "info": ""},
	"enemy_harpy_sisters": {"type": "enemy", "name": "Harpy Sisters", "role": "", "info": ""},
	"enemy_giant_spider": {"type": "enemy", "name": "Giant Spider", "role": "", "info": ""},
	"enemy_roc_juvenile": {"type": "enemy", "name": "Roc", "role": "Juvenile", "info": ""},
	"enemy_tear_the_worg": {"type": "enemy", "name": "Tear the Worg", "role": "", "info": ""},
	"enemy_rip_screwfoot": {"type": "enemy", "name": "Rip Screwfoot", "role": "Hobgoblin boss", "info": "", "boss": true},
	"enemy_vinnarock": {"type": "enemy", "name": "Vinnarock of the Flames", "role": "Demon", "info": "", "boss": true},

	# Event and effect cards
	"fx_seal_blinding_light": {"type": "effect", "name": "Seal Surge: Blinding Light"},
	"fx_seal_fire_damage_burst": {"type": "effect", "name": "Seal Surge: Fire Damage Burst"},
	"fx_seal_firebolt": {"type": "effect", "name": "Seal Surge: Firebolt"},
	"fx_seal_burning_hands": {"type": "effect", "name": "Seal Surge: Burning Hands"},
	"fx_warwagon_road_kill": {"type": "effect", "name": "War-Wagon: Road Kill"},
	"fx_warwagon_repulse": {"type": "effect", "name": "War-Wagon: Repulse"},
	"fx_warwagon_thunder_thrower": {"type": "effect", "name": "War-Wagon: Thunder Thrower"},
	"fx_vinnarock_fire_burst": {"type": "effect", "name": "Vinnarock: Fire Burst"},
	"fx_vinnarock_flamestride": {"type": "effect", "name": "Vinnarock: Flamestride"},
	"fx_vinnarock_flamethrower": {"type": "effect", "name": "Vinnarock: Flamethrower"},
	"fx_vinnarock_fire_swipe": {"type": "effect", "name": "Vinnarock: Fire Swipe"},
	"fx_rip_give_em_the_boot": {"type": "effect", "name": "Rip Screwfoot: Giv'em the Boot"},
	"fx_harpy_luring_song": {"type": "effect", "name": "Harpy Sisters: Luring Song"},
	"fx_spider_web": {"type": "effect", "name": "Giant Spider: Web"},
	"fx_roc_swoop": {"type": "effect", "name": "Juvenile Roc: Swoop"},
	"fx_worg_bite": {"type": "effect", "name": "Worgs: Bite"},

	# Game-flow cards
	"generic_enemy_defeated": {"type": "effect", "name": "Generic: Enemy Defeated"},
	"generic_victory": {"type": "effect", "name": "Generic: Victory"},

	# Spell cards, one per class
	"spell_paladin_divine_smite": {"type": "spell", "name": "Paladin: Divine Smite"},
	"spell_wizard_scorching_ray": {"type": "spell", "name": "Wizard: Scorching Ray"},
	"spell_cleric_guiding_bolt": {"type": "spell", "name": "Cleric: Guiding Bolt"},
	"spell_rogue_sneak_attack": {"type": "spell", "name": "Rogue: Sneak Attack"},
	"spell_fighter_action_surge": {"type": "spell", "name": "Fighter: Action Surge"},
	"spell_ranger_hunters_mark": {"type": "spell", "name": "Ranger: Hunter's Mark"},
	"spell_barbarian_rage": {"type": "spell", "name": "Barbarian: Rage"},
	"spell_druid_thunderwave": {"type": "spell", "name": "Druid: Thunderwave"},
	"spell_bard_dissonant_whispers": {"type": "spell", "name": "Bard: Dissonant Whispers"},
	"spell_warlock_hex": {"type": "spell", "name": "Warlock: Hex"},
	"spell_sorcerer_scorching_ray": {"type": "spell", "name": "Sorcerer: Scorching Ray"},
	"spell_monk_flurry_of_blows": {"type": "spell", "name": "Monk: Flurry of Blows"},
}

var uid_to_card: Dictionary = {}

func _ready() -> void:
	_load()

func card_for_uid(uid: String) -> String:
	return uid_to_card.get(uid, "")

func uid_for_card(card_id: String) -> String:
	for uid in uid_to_card:
		if uid_to_card[uid] == card_id:
			return uid
	return ""

func label(card_id: String) -> String:
	var c: Dictionary = cards[card_id]
	return "[%s] %s" % [String(c["type"]).capitalize(), c["name"]]

func first_unassigned_index() -> int:
	var i := 0
	for id in cards:
		if uid_for_card(id) == "":
			return i
		i += 1
	return 0

# One UID per card, one card per UID. Assigning again replaces the old link.
func assign(uid: String, card_id: String) -> void:
	uid_to_card.erase(uid)
	for u in uid_to_card.keys():
		if uid_to_card[u] == card_id:
			uid_to_card.erase(u)
	uid_to_card[uid] = card_id
	_save()

func _save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(uid_to_card, "\t"))

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) == TYPE_DICTIONARY:
		uid_to_card = data
