extends Node2D

@onready var scout: MovingBody = $Scout
@onready var monarch: StaticBody2D = $Monarch
var alien = preload("res://Scenes/baseAlien.tscn")
var asteroid = preload("res://Scenes/Asteroid.tscn")

func _ready() -> void:
	
	for nodes in get_children():
		if nodes.is_in_group("alien"):
			nodes.scoutNode = scout
			nodes.monarchPosition = monarch.global_position
			
	spawnAlienLoop()
	spawnAsteroidLoop()
	
func getRandomPos() -> Vector2:
	var x = randf_range(1000, 1200)
	var y = randf_range(1000, 1200)
	if randi() % 2 == 0:
		x = -x
	if randi() % 2 == 0:
		y = -y
	return Vector2(x, y)

func getRandomScoutPos() -> Vector2:
	var x = randf_range(600, 700)
	var y = randf_range(600, 700)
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

func spawnAlienLoop():
	while true:
		for i in randi_range(4, 8):
			spawnAlien()
		if scout.global_position.distance_to(Vector2.ZERO) >= 1000:
			for i in randi_range(1, 3):
				spawnScoutAlien()
		await get_tree().create_timer(randi_range(30, 45)).timeout

func spawnAsteroid():
	var spawnedAsteroid = asteroid.instantiate()
	add_child(spawnedAsteroid)
	spawnedAsteroid.global_position = scout.global_position + getRandomScoutPos()

func spawnAsteroidLoop():
	while true:
		if scout.global_position.distance_to(Vector2.ZERO) >= 1000:
			for i in randi_range(10, 30):
				spawnAsteroid()
		await get_tree().create_timer(randi_range(5, 10)).timeout
