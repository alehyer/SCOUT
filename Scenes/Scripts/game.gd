extends Node2D

@onready var scout: MovingBody = $Scout
@onready var monarch: StaticBody2D = $Monarch
var alien = preload("res://Scenes/baseAlien.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# assigning scout as scoutNode for each alien (used in chase AI)
	for nodes in get_children():
		if nodes.is_in_group("alien"):
			nodes.scoutNode = scout
			nodes.monarchPosition = monarch.global_position
			
	spawnAlienLoop()
			
func getRandomPos() -> Vector2:
	var x = randf_range(1000, 1200)
	var y = randf_range(1000, 1200)

	# Randomly flip sign
	if randi() % 2 == 0:
		x = -x
	if randi() % 2 == 0:
		y = -y
		
	return Vector2(x, y)

func getRandomScoutPos() -> Vector2:
	var x = randf_range(1000, 1200)
	var y = randf_range(1000, 1200)

	# Randomly flip sign
	if randi() % 2 == 0:
		x = -x
	if randi() % 2 == 0:
		y = -y
		
	return Vector2(x, y)

func spawnAlien():
	var spawnedAlien = alien.instantiate()
	spawnedAlien.scoutNode = scout
	add_child(spawnedAlien)
	spawnedAlien.global_position = getRandomPos()
	
func spawnScoutAlien():
	var spawnedAlien = alien.instantiate()
	spawnedAlien.offender = true
	spawnedAlien.scoutNode = scout
	add_child(spawnedAlien)
	spawnedAlien.global_position = scout.global_position + getRandomScoutPos()
	print("Spawned scout alien at: ", spawnedAlien.global_position)

func spawnAlienLoop():
	while true:
		for i in randi_range(4, 8):
			spawnAlien()
			
		if scout.global_position.distance_to(Vector2.ZERO) >= 2000:
			for i in randi_range(2, 4):
				spawnScoutAlien()
		await get_tree().create_timer(randi_range(5, 15)).timeout
