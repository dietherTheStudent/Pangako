extends Node2D  # Kitchen root

# --- Node references ---
# Adjust these paths if your actual scene tree uses different names.
@onready var cookbook_overlay = $Cookbook              # the overlay container shown/hidden
@onready var page_art = $Cookbook/Cookbook              # TextureRect/Sprite2D showing the recipe page art
@onready var cook_button = $Cookbook/CookButton
@onready var next_button = $Cookbook/NextButton
@onready var exit_button = $Cookbook/Exit
@onready var table_button = $TableButton

# --- Recipe pages ---
# "name" must exactly match the keys in GameState.FOOD_DATA / fridge_inventory.
# Only the page art lives here — cost and fed_gain live in GameState since the
# future feeding scene needs that data too.
var recipe_pages = [
	{
		"name": "Fried Chicken",
		"texture": preload("res://PangakoAssets/FoodUIs/Cookbook/fried_chicken_page.png")
	},
	{
		"name": "Ginisang Monggo",
		"texture": preload("res://PangakoAssets/FoodUIs/Cookbook/ginisang_monggo_page.png")
	},
	{
		"name": "Hotdogs & Eggs",
		"texture": preload("res://PangakoAssets/FoodUIs/Cookbook/hotdogs_eggs_page.png")
	}
]

var current_recipe_index: int = 0

# --- Fridge slot display ---
# Maps each dish name to its icon + number-badge node names under Cookbook/Fridge.
# IMPORTANT: rename the "Hotdogs&Eggs" nodes in your scene if you can — the "&"
# works fine with get_node() below, but it's a common source of typos later.
var fridge_node_names = {
	"Fried Chicken": {"icon": "FriedChicken", "num": "FriedChickenNum"},
	"Ginisang Monggo": {"icon": "GInisangMonggo", "num": "GInisangMonggoNum"},
	"Hotdogs & Eggs": {"icon": "Hotdogs&Eggs", "num": "Hotdogs&EggsNum"}
}

# Illustrated digit badges for counts 1 through 5 (matches your Number/ folder).
# If you ever support more than 5 of one dish, add more textures here.
var digit_textures = [
	preload("res://PangakoAssets/FoodUIs/Cookbook/Number/1.png"),
	preload("res://PangakoAssets/FoodUIs/Cookbook/Number/2.png"),
	preload("res://PangakoAssets/FoodUIs/Cookbook/Number/3.png"),
	preload("res://PangakoAssets/FoodUIs/Cookbook/Number/4.png"),
	preload("res://PangakoAssets/FoodUIs/Cookbook/Number/5.png")
]

func _ready():
	$CanvasLayer/CookingButton.pressed.connect(_on_cookbook_icon_pressed)
	cook_button.pressed.connect(_on_cook_pressed)
	next_button.pressed.connect(_on_next_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	table_button.pressed.connect(_on_table_pressed)
	GameState.fridge_changed.connect(_update_fridge_display)

	cookbook_overlay.visible = false
	GameState.angelo_node.show_variant("default")
	_update_page_display()
	_update_fridge_display()

func _on_table_pressed():
	GameState.room_switch_requested.emit("res://Scene/Rooms/feeding_view.tscn", "feeding_view")

func _on_cookbook_icon_pressed():
	cookbook_overlay.visible = true

func _on_cook_pressed():
	var recipe = recipe_pages[current_recipe_index]
	var food_name = recipe.name
	var cost = GameState.FOOD_DATA[food_name].cost

	if not GameState.fridge_can_accept(food_name):
		print("Fridge is full for this dish")  # placeholder until you have a real UI cue
		return

	if GameState.wallet < cost:
		print("Not enough money to cook this")  # placeholder until you have a real UI cue
		return

	if not GameState.do_action("cook"):
		print("No time left to cook today")  # placeholder until you have a real UI cue
		return

	GameState.wallet -= cost
	GameState.add_food_to_fridge(food_name)

func _on_next_pressed():
	current_recipe_index = (current_recipe_index + 1) % recipe_pages.size()
	_update_page_display()

func _on_exit_pressed():
	cookbook_overlay.visible = false

func _update_page_display():
	page_art.texture = recipe_pages[current_recipe_index].texture

func _update_fridge_display():
	for food_name in fridge_node_names.keys():
		var node_names = fridge_node_names[food_name]
		var icon = $Cookbook/Fridge.get_node(node_names.icon)
		var num = $Cookbook/Fridge.get_node(node_names.num)
		var count = GameState.fridge_inventory.get(food_name, 0)

		icon.visible = count > 0
		num.visible = count > 0
		if count > 0:
			var idx = min(count, digit_textures.size()) - 1
			num.texture = digit_textures[idx]
