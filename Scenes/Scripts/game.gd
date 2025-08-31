extends Node2D

var tween: Tween

@onready var UI: CanvasLayer = $UI
var pauseMenu
var gameOverMenu
var dockScreen
@onready var sfxPlayer = $SFX

@onready var scout: MovingBody = $Scout
var camera: Camera2D
@onready var monarch: StaticBody2D = $Monarch
var alien
var asteroid
var shipwreck 

var currentShipwreck: Node = null
var shipwreckVisited: bool = false

@onready var riskMeter: TextureProgressBar = $CanvasLayer/TopHUD/MarginContainer/RiskMeterStats/RiskMeter
@onready var riskRank: TextureRect = $CanvasLayer/TopHUD/MarginContainer/RiskMeterStats/RiskMeter/Rank
var canIncreaseRiskRank: bool = true

@onready var scoutShieldBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/ScoutStats/Shield
@onready var scoutHealthBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/ScoutStats/Health
@onready var scoutFuelBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/FuelStats/Fuel
@onready var monarchShieldBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/MonarchStats/Shield
@onready var monarchHealthBar: TextureProgressBar = $CanvasLayer/BottomHUD/HBoxContainer/MonarchStats/Health

@onready var dockHelper: Label = $CanvasLayer/BottomHUD/HBoxContainer/FuelStats/Fuel/DockHelp
@onready var destructHelper: Label = $CanvasLayer/BottomHUD/HBoxContainer/FuelStats/Fuel/DestructHelp

func _ready() -> void:
	alien = load("res://Scenes/baseAlien.tscn")
	asteroid = load("res://Scenes/asteroid.tscn")
	shipwreck = load("res://Scenes/shipwreck.tscn")
	sfxPlayer.pitch_scale = 1.0
	var blackScreen = UI.get_node("BlackScreen")
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 0, 1)
	pauseMenu = UI.get_node("Pause Menu")
	gameOverMenu = UI.get_node("Game Over Menu")
	dockScreen = UI.get_node("Dock Screen")
	camera = scout.get_node("Camera")
	# Initialize aliens
	for nodes in get_children():
		if nodes.is_in_group("alien"):
			nodes.scoutNode = scout
			nodes.monarchPosition = monarch.global_position

	# Spawn initial shipwreck
	spawnShipwreck()

	scoutHealthBar.max_value = scout.defenseModule.maxHealth
	scoutShieldBar.max_value = scout.defenseModule.maxShield
	scoutFuelBar.max_value = scout.flightModule.maxFuel
	monarchHealthBar.max_value = monarch.defenseModule.maxHealth
	monarchShieldBar.max_value = monarch.defenseModule.maxShield

	# Start loops
	spawnAlienLoop()
	spawnAsteroidLoop()

func _process(delta):
	updateBars()
	if Input.is_action_just_pressed("pause"):
		pauseMenu.visible = true
		tween = create_tween()
		tween.tween_property(pauseMenu, "modulate:a", 1, 0.1)
		await tween.finished
		pauseMenu.visible = true
		get_tree().paused = true
	if Input.is_action_just_pressed("zoom_in") and camera.zoom < Vector2(1.7,1.7):
		tween = create_tween()
		tween.tween_property(camera, "zoom", camera.zoom + Vector2(0.1,0.1), 0.2)
	elif Input.is_action_just_pressed("zoom_out") and camera.zoom > Vector2(1,1):
		tween = create_tween()
		tween.tween_property(camera, "zoom", camera.zoom - Vector2(0.1,0.1), 0.2)
	if currentShipwreck and currentShipwreck.visited:
		shipwreckVisited = true

	# Check if scout returns to monarch after visiting shipwreck
	if shipwreckVisited and scout.global_position.distance_to(monarch.global_position) < 850:
		if currentShipwreck:
			currentShipwreck.queue_free()  # remove old shipwreck
		spawnShipwreck()  # spawn new shipwreck
		shipwreckVisited = false
	if scout.global_position.distance_to(monarch.global_position) < 800:
		scout.canDock = true
		scout.flightModule.fuel = scout.flightModule.maxFuel
		tween = create_tween()
		tween.tween_property(dockHelper, "modulate:a", 1, 0.3)
	else:
		scout.canDock = false
		tween = create_tween()
		tween.tween_property(dockHelper, "modulate:a", 0, 0.3)
	if scout.global_position.distance_to(monarch.global_position) > 1200 and canIncreaseRiskRank:
		updateRiskRank(delta)

	if scout.flightModule.fuel == 0 and !scout.canDock:
		tween = create_tween()
		tween.tween_property(destructHelper, "modulate:a", 1, 0.3)
	else:
		tween = create_tween()
		tween.tween_property(destructHelper, "modulate:a", 0, 0.3)


func updateRiskRank(delta: float):
	if riskMeter.value == riskMeter.max_value:
		if Globals.currentRiskRank < 7:
			Globals.currentRiskRank += 1
			if Globals.currentRiskRank == 7:
				canIncreaseRiskRank = false
			else:
				await resetRiskRank()
				riskMeter.max_value *= 1.3
	else:
		riskMeter.value += 1 * delta

func resetRiskRank():
	canIncreaseRiskRank = true
	tween = create_tween().set_trans(Tween.TRANS_EXPO)
	tween.tween_property(riskMeter, "value", 0, 0.8)
	await tween.finished
	riskRank.texture = Globals.rankTextures[Globals.currentRiskRank]
	sfxPlayer.pitch_scale = 1 + (Globals.currentRiskRank/10.0)
	if Globals.currentRiskRank > 0:
		sfxPlayer.play()

# Pos Generators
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

func getRandomShipwreckPos() -> Vector2:
	var distance = randf_range(4000, 5000)
	var angle = randf_range(0, TAU) # random direction in radians
	return Vector2(cos(angle), sin(angle)) * distance

func getRandomShipwreckAlienOffset() -> Vector2:
	var x = randf_range(50, 100)   # 50-100 units away max
	var y = randf_range(50, 100)
	if randi() % 2 == 0:
		x = -x
	if randi() % 2 == 0:
		y = -y
	return Vector2(x, y)

# Spawn Functions
func spawnShipwreck():
	var spawnedShipwreck = shipwreck.instantiate()
	add_child(spawnedShipwreck)
	spawnedShipwreck.global_position = getRandomShipwreckPos()
	spawnedShipwreck.spawnItem("reactorCorePart", spawnedShipwreck.global_position)
	currentShipwreck = spawnedShipwreck

	# Spawn 4-5 aliens close to the shipwreck
	var numAliens = randi_range(4, 5)
	for i in numAliens:
		var newAlien = alien.instantiate()
		newAlien.scoutNode = scout
		add_child(newAlien)
		newAlien.global_position = spawnedShipwreck.global_position + getRandomShipwreckAlienOffset()
		newAlien.defender = true

func updateBars():
	var barTweener = create_tween()
	barTweener.tween_property(scoutFuelBar, "value", scout.flightModule.fuel, 0.3)
	scoutHealthBar.max_value = scout.defenseModule.maxHealth
	scoutHealthBar.value = scout.defenseModule.health
	scoutShieldBar.max_value = scout.defenseModule.maxShield
	scoutShieldBar.value = scout.defenseModule.shield
	monarchHealthBar.max_value = monarch.defenseModule.maxHealth
	monarchHealthBar.value = monarch.health
	monarchShieldBar.max_value = monarch.defenseModule.maxShield
	monarchShieldBar.value = monarch.shield.shield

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

func _on_monarch_monarch_destroyed() -> void:
	scout.set_process(false)
	scout.set_physics_process(false)
	tween = create_tween()
	var tween2 = create_tween()
	tween.tween_property(camera, "global_position", monarch.global_position, 1)
	tween2.tween_property(camera, "zoom", Vector2(0.5,0.5), 1)
	await tween.finished
	camera.reparent(monarch)
	monarch.sprite.play("destroyMonarch")
	await monarch.sprite.animation_finished
	await get_tree().create_timer(2).timeout
	gameOverMenu.visible = true
	tween = create_tween()
	tween.tween_property(gameOverMenu, "modulate:a", 1, 1)
	await tween.finished
	gameOverMenu.visible = true
	get_tree().paused = true


func _on_scout_docked_signal() -> void:
	dockScreen.updateTab()
	dockScreen.visible = true
	get_tree().paused = true
