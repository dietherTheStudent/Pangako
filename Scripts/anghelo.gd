extends Node2D

# Each entry maps a context name to the child node that shows Angelo's
# look for that context. Add a line here whenever you create a new pose
# (e.g. a feeding close-up, a sick-in-bed look, etc.) so it can be switched to.
@onready var variants := {
	"default": $Sprite2D,
	"shower": $AngheloInShower,
	"feeding":$AngheloFeeding
}

func _ready():
	show_variant("default")

func show_variant(variant_name: String):
	if not variants.has(variant_name):
		push_warning("Anghelo has no variant named '%s'" % variant_name)
		return
	for key in variants.keys():
		variants[key].visible = (key == variant_name)
