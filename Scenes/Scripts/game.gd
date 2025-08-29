extends Node2D

@onready var scout: MovingBody = $Scout
@onready var monarch: StaticBody2D = $Monarch
var alien = preload("res://Scenes/baseAlien.tscn")
var asteroid = preload("res://Scenes/Asteroid.tscn")

@onready var riskMeter: TextureProgressBar = $CanvasLayer/TopHUD/MarginContainer/RiskMeterStats/RiskMeter
@onready var riskRank: TextureRect = $CanvasLayer/TopHUD/MarginContainer/RiskMeterStats/RiskMeter/Rank
var canIncreaseRiskRank: bool = true

@onready var scoutShieldBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/ScoutStats/Shield
@onready var scoutHealthBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/ScoutStats/Health
@onready var scoutFuelBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/FuelStats/Fuel
@onready var monarchShieldBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/MonarchStats/Shield
@onready var monarchHealthBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/MonarchStats/Health

func _ready() -> void:
	for nodes in get_children():
		if nodes.is_in_group("alien"):
			nodes.scoutNode = scout
			nodes.monarchPosition = monarch.global_position
			
	spawnAlienLoop()
	spawnAsteroidLoop()

func _process(delta):
	scout.canDock = true if scout.global_position.distance_to(monarch.global_position) < 800 else false
	if scout.global_position.distance_to(monarch.global_position) > 1200 and canIncreaseRiskRank:
		updateRiskRank(delta)

func updateRiskRank(delta: float):
	if riskMeter.value == riskMeter.max_value:
		if Globals.currentRiskRank < 7:
			Globals.currentRiskRank += 1
			if Globals.currentRiskRank == 7:
				canIncreaseRiskRank = false
			else:
				await resetRiskRank()
				riskMeter.max_value *= 1.5
	else:
		riskMeter.value += 1 * delta

func resetRiskRank():
	canIncreaseRiskRank = true
	var tween := create_tween().set_trans(Tween.TRANS_EXPO)
	tween.tween_property(riskMeter, "value", 0, 0.8)
	await tween.finished
	riskRank.texture = Globals.rankTextures[Globals.currentRiskRank]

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
		if scout.global_position.distance_to(Vector2.ZERO) >= 2000:
			for i in randi_range(1, 3):
				spawnScoutAlien()
		await get_tree().create_timer(randi_range(30, 45)).timeout

func spawnAsteroid():
	var spawnedAsteroid = asteroid.instantiate()
	add_child(spawnedAsteroid)
	spawnedAsteroid.global_position = scout.global_position + getRandomScoutPos()

func spawnAsteroidLoop():
	while true:
		for i in randi_range(20, 40):
			spawnAsteroid()
		await get_tree().create_timer(randi_range(5, 10)).timeout
