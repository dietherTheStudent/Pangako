extends Node2D

@onready var room_container = $RoomContainer

func _ready():
	switch_room("res://Scene/Rooms/living_room.tscn")

func switch_room(room_path: String):
	for child in room_container.get_children():
		child.queue_free()
	var new_room = load(room_path).instantiate()
	room_container.add_child(new_room)
