extends CanvasLayer
@onready var token_dots = [$TimeIcon/TokenDot1, $TimeIcon/TokenDot2]

func _ready():
	$KitchenIcon.pressed.connect(_on_kitchen_pressed)
	$BedIcon.pressed.connect(_on_bed_pressed)
	$BathIcon.pressed.connect(_on_bath_pressed)
	$OutdoorUi.pressed.connect(_on_outdoor_pressed)
	GameState.time_changed.connect(_on_time_changed)
	GameState.stats_changed.connect(update_bars)
	update_bars()

func _on_kitchen_pressed():
	get_parent().switch_room("res://Scene/Rooms/kitchen.tscn", "kitchen")
	update_bars()

func _on_bed_pressed():
	get_parent().switch_room("res://Scene/Rooms/bed_room.tscn", "bed_room")
	update_bars()

func _on_bath_pressed():
	get_parent().switch_room("res://Scene/Rooms/bath.tscn", "bath")
	update_bars()

func _on_outdoor_pressed():
	get_parent().switch_room("res://Scene/Rooms/living_room.tscn", "living_room")
	update_bars()

func update_bars():
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property($KitchenIcon/TextureProgressBar, "value", GameState.fed, 0.4)
	tween.tween_property($BathIcon/TextureProgressBar, "value", GameState.rested, 0.4)

func _on_time_changed(block: int):
	match block:
		GameState.TimeBlock.MORNING:
			$TimeIcon.texture = preload("res://PangakoAssets/Icons/Days/Morning.png")
		GameState.TimeBlock.AFTERNOON:
			$TimeIcon.texture = preload("res://PangakoAssets/Icons/Days/Lunch.png")
		GameState.TimeBlock.EVENING:
			$TimeIcon.texture = preload("res://PangakoAssets/Icons/Days/Late Afternoon.png")
		GameState.TimeBlock.NIGHT:
			$TimeIcon.texture = preload("res://PangakoAssets/Icons/Days/Night.png")
	_update_token_dots()

func _update_token_dots():
	for i in token_dots.size():
		token_dots[i].visible = i < GameState.time_tokens
