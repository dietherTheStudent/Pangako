extends Node

var fed: float = 100.0
var rested: float = 100.0
var sick: float = 0.0
var mental_health: float = 50.0
var current_day: int = 1

# Track which rooms have been toured today
var visited_rooms: Dictionary = {
	"living_room": false,
	"kitchen": false,
	"bed_room": false,
	"bath": false
}
