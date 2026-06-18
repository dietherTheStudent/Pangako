extends CanvasLayer
func _ready():
	$KitchenIcon.pressed.connect(_on_kitchen_pressed)
	$BedIcon.pressed.connect(_on_bed_pressed)
	$BathIcon.pressed.connect(_on_bath_pressed)
	$OutdoorUi.pressed.connect(_on_outdoor_pressed)
func _on_kitchen_pressed():
	get_parent().switch_room("res://Scene/Rooms/kitchen.tscn", "kitchen")
func _on_bed_pressed():
	get_parent().switch_room("res://Scene/Rooms/bed_room.tscn", "bed_room")
func _on_bath_pressed():
	get_parent().switch_room("res://Scene/Rooms/bath.tscn", "bath")
func _on_outdoor_pressed():
	get_parent().switch_room("res://Scene/Rooms/living_room.tscn", "living_room")
