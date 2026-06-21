extends Node

var fed: float = 40.0
var rested: float = 100.0
var mental_health: float = 50.0
var current_day: int = 1

var wallet: int = 1500
var daily_income: int = 200
# Track which rooms have been toured today
var visited_rooms: Dictionary = {
	"living_room": false,
	"kitchen": false,
	"bed_room": false,
	"bath": false
}

signal time_changed(block: int)
signal day_advanced(new_day: int)
signal fridge_changed()
signal stats_changed()
signal room_switch_requested(room_path: String, room_name: String)

# Set once by main.gd on startup so any room script can call
# GameState.angelo_node.show_variant("...") to switch his pose.
var angelo_node: Node2D = null

enum TimeBlock { MORNING, AFTERNOON, EVENING, NIGHT }
const TOKENS_PER_BLOCK := 2

const ACTION_COSTS := {
	"shower": 1,
	"cook": 1,
	"buy_food": 1,
	"work": 2,
}

var current_time_block: int = TimeBlock.MORNING
var time_tokens: int = TOKENS_PER_BLOCK

# --- Food Data ---
# Shared by the Cookbook (cooking) and the future table-feeding scene,
# so both know the cost and fed_gain for each dish without duplicating it.
const FOOD_DATA := {
	"Fried Chicken": {"cost": 200, "fed_gain": 30},
	"Ginisang Monggo": {"cost": 150, "fed_gain": 25},
	"Hotdogs & Eggs": {"cost": 130, "fed_gain": 22}
}

# --- Fridge Inventory ---
# One slot per dish type, each holding a stack count (not a flat list of items).
var fridge_inventory: Dictionary = {
	"Fried Chicken": 0,
	"Ginisang Monggo": 0,
	"Hotdogs & Eggs": 0
}
const FRIDGE_STACK_CAP := 5  # matches the 1-5 digit badge art you have; change if that's wrong

func fridge_can_accept(food_name: String) -> bool:
	if not fridge_inventory.has(food_name):
		return false
	return fridge_inventory[food_name] < FRIDGE_STACK_CAP

func add_food_to_fridge(food_name: String) -> bool:
	if not fridge_can_accept(food_name):
		return false  # that slot is full — caller can show a "fridge full" cue
	fridge_inventory[food_name] += 1
	fridge_changed.emit()
	return true

func remove_food_from_fridge(food_name: String) -> bool:
	if not fridge_inventory.has(food_name) or fridge_inventory[food_name] <= 0:
		return false
	fridge_inventory[food_name] -= 1
	fridge_changed.emit()
	return true

# Called when the player finishes the drag-the-spoon feeding interaction.
func feed_angelo(food_name: String) -> bool:
	if not remove_food_from_fridge(food_name):
		return false
	var fed_gain = FOOD_DATA.get(food_name, {}).get("fed_gain", 0)
	fed = min(fed + fed_gain, 100)
	stats_changed.emit()
	return true

func do_action(action: String) -> bool:
	var cost = ACTION_COSTS.get(action, 1)
	if time_tokens < cost:
		return false  # not enough time left in this block — UI can show a "no time" cue
	time_tokens -= cost
	if time_tokens <= 0:
		_advance_time_block()
	time_changed.emit(current_time_block)
	return true

func _advance_time_block():
	current_time_block += 1
	if current_time_block > TimeBlock.NIGHT:
		current_time_block = TimeBlock.MORNING
		advance_day()
	time_tokens = TOKENS_PER_BLOCK

func advance_day():
	current_day += 1
	wallet += daily_income
	day_advanced.emit(current_day)
