extends Node2D
@onready var room_container = $RoomContainer

func _ready():
	switch_room("res://Scene/Rooms/living_room.tscn", "living_room")

func switch_room(room_path: String, room_name: String):
	for child in room_container.get_children():
		child.queue_free()
	var new_room = load(room_path).instantiate()
	room_container.add_child(new_room)
	
	trigger_room_intro(room_name)

func trigger_room_intro(room_name: String):
	if GameState.visited_rooms[room_name] == false:
		GameState.visited_rooms[room_name] = true
		var layout = Dialogic.start(get_intro_timeline(room_name))
		layout.register_character(load("res://Timelines/Anghelo.dch"), $Anghelo)

func get_intro_timeline(room_name: String) -> String:
	match room_name:
		"living_room": return "living_room_intro"
		"kitchen": return "kitchen_intro"
		"bed_room": return "bed_room_intro"
		"bath": return "bath_intro"
	return ""
