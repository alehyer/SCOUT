extends Node2D

@onready var scout: MovingBody = $Scout
@onready var monarch: StaticBody2D = $Monarch

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#assigning scout as scoutNode for each alien (used in chase AI)
	for nodes in get_children():
		if nodes.is_in_group("alien"):
			nodes.scoutNode = scout
			nodes.monarchPosition = monarch.global_position
