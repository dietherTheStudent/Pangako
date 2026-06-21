extends Node2D  # FeedingView root

# --- Node references ---
# Adjust these paths if your actual node names differ.
@onready var spoon = $Spoon                    # TextureRect, draggable
@onready var food_display = $FoodDisplay        # TextureRect, also acts as the "refill" zone
@onready var mouth_zone = $MouthZone            # Control, invisible, resized over Angelo's mouth
@onready var prev_button = $PrevButton
@onready var next_button = $NextButton
@onready var back_button = $BackButton


var spoon_empty_texture = preload("res://PangakoAssets/FoodUIs/Feeding/spoon(unfinished).png")
var spoon_filled_texture = preload("res://PangakoAssets/FoodUIs/Feeding/Spoon w_Chicken.png")

# Bowl art per dish, shown in FoodDisplay depending on what's selected.
var food_bowl_textures = {
	"Fried Chicken": preload("res://PangakoAssets/FoodUIs/Feeding/Chicken.png"),
	"Ginisang Monggo": preload("res://PangakoAssets/FoodUIs/Feeding/Monggo.png"),
	"Hotdogs & Eggs": preload("res://PangakoAssets/FoodUIs/Feeding/Hotdog & Egg.png")
}

# Name of the Angelo pose variant to show for this close-up.
# Add a child node for this on Anghelo.tscn (e.g. "AngheloFeeding") and
# register it in Anghelo.gd's `variants` dictionary under this same key.
const ANGELO_FEEDING_VARIANT := "feeding"
 
# Brief pause after the spoon reaches his mouth, before it empties and snaps
# back. Purely a feel thing — raise/lower to taste, or set to 0.0 to disable.
 
var spoon_rest_position: Vector2
var spoon_filled: bool = false
var dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
 
var available_foods: Array = []   # dish names currently in the fridge (count > 0)
var current_food_index: int = 0
 
func _ready():
	spoon.texture = spoon_empty_texture
	spoon_rest_position = spoon.global_position
 
	prev_button.pressed.connect(_on_prev_pressed)
	next_button.pressed.connect(_on_next_pressed)
	back_button.pressed.connect(_on_back_pressed)
	spoon.gui_input.connect(_on_spoon_gui_input)
	GameState.fridge_changed.connect(_refresh_available_foods)
 
	_position_angelo_for_closeup()
	_refresh_available_foods()
 
# --- Angelo pose switching ---
 
func _position_angelo_for_closeup():
	GameState.angelo_node.show_variant(ANGELO_FEEDING_VARIANT)
 
func _on_back_pressed():
	GameState.room_switch_requested.emit("res://Scene/Rooms/kitchen.tscn", "kitchen")
 
# --- Choosing which food to feed ---
 
func _refresh_available_foods():
	available_foods.clear()
	for food_name in GameState.fridge_inventory.keys():
		if GameState.fridge_inventory[food_name] > 0:
			available_foods.append(food_name)
 
	if current_food_index >= available_foods.size():
		current_food_index = 0
 
	_update_food_display()
 
func _update_food_display():
	if available_foods.is_empty():
		food_display.visible = false
		return
	food_display.visible = true
	var food_name = available_foods[current_food_index]
	food_display.texture = food_bowl_textures[food_name]
 
func _on_prev_pressed():
	if available_foods.is_empty():
		return
	current_food_index = (current_food_index - 1 + available_foods.size()) % available_foods.size()
	_update_food_display()
 
func _on_next_pressed():
	if available_foods.is_empty():
		return
	current_food_index = (current_food_index + 1) % available_foods.size()
	_update_food_display()
 
# --- Dragging the spoon ---
 
func _on_spoon_gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = spoon.global_position - get_viewport().get_mouse_position()
		else:
			dragging = false
			_on_drag_released()
	elif event is InputEventMouseMotion and dragging:
		spoon.global_position = get_viewport().get_mouse_position() + drag_offset
 
func _on_drag_released():
	if not spoon_filled and _spoon_overlaps(food_display):
		_fill_spoon()
	elif spoon_filled and _spoon_overlaps(mouth_zone):
		_feed_angelo()
	else:
		_snap_spoon_back()
 
# One shared check, used for both the bowl and the mouth, since both
# zones are plain Control rectangles.
func _spoon_overlaps(zone: Control) -> bool:
	if not zone.visible:
		return false
	return zone.get_global_rect().has_point(spoon.get_global_rect().get_center())
 
func _fill_spoon():
	if available_foods.is_empty():
		_snap_spoon_back()
		return
	spoon_filled = true
	spoon.texture = spoon_filled_texture
	_snap_spoon_back()
 
func _feed_angelo():
	var food_name = available_foods[current_food_index]
	GameState.feed_angelo(food_name)  # removes one from fridge, raises GameState.fed
	spoon_filled = false
	spoon.texture = spoon_empty_texture
	_snap_spoon_back()
	# _refresh_available_foods() runs automatically via the fridge_changed signal
 
func _snap_spoon_back():
	spoon.global_position = spoon_rest_position
 
