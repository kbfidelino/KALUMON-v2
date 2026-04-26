extends Node

# Persistent session state: party, inventory, progress flags.
# Kept thin on purpose — the 15-minute tutorial scope does not need save files.

const MAX_PARTY := 6

signal party_changed
signal inventory_changed
signal flag_changed(flag: String, value: Variant)

var party: Array[KaluluwaInstance] = []
var inventory: Dictionary = {
	"food": 3,
	"therapy_book": 1,
	"phone": 1,
	"stress_med": 2,
	"memosphere": 5,
}
var flags: Dictionary = {
	"intro_done": false,
	"final_boss_beaten": false,
}

# Pending battle config, set by an encounter zone before loading the battle scene.
var pending_encounter: Dictionary = {}
# Kaluluwa that just got captured and needs a post-battle dialogue choice.
var pending_capture: KaluluwaInstance = null
# Where to spawn the player when the overworld scene next loads. Unset (null)
# means use the overworld's own default start tile — e.g. a new game.
var overworld_return_tile: Variant = null
var overworld_return_facing: Variant = null


func _ready() -> void:
	if party.is_empty():
		_grant_starter()


func _grant_starter() -> void:
	var starter_species := KaluluwaData.get_species("healy")
	if starter_species == null:
		return
	var starter := KaluluwaInstance.new(starter_species, 5)
	starter.set_healed()
	add_to_party(starter)


func add_to_party(kal: KaluluwaInstance) -> bool:
	if party.size() >= MAX_PARTY:
		return false
	party.append(kal)
	party_changed.emit()
	return true


func first_able_party_member() -> KaluluwaInstance:
	for k in party:
		if not k.is_fainted():
			return k
	return null


func heal_party() -> void:
	for k in party:
		k.full_heal()
	party_changed.emit()


func use_item(item_id: String) -> bool:
	if int(inventory.get(item_id, 0)) <= 0:
		return false
	inventory[item_id] -= 1
	inventory_changed.emit()
	return true


func add_item(item_id: String, amount: int = 1) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	inventory_changed.emit()


func set_flag(flag: String, value: Variant) -> void:
	flags[flag] = value
	flag_changed.emit(flag, value)


func has_flag(flag: String) -> bool:
	return bool(flags.get(flag, false))
