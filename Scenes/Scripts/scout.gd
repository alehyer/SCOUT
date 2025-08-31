extends MovingBody

var tween: Tween

@onready var sprite = $AnimatedSprite2D
@onready var inventoryDisplay = $Inventory
var camera: Camera2D
var invZoom: Vector2 = Vector2.ZERO

var reactorCoreIcon = preload("res://Assets/reactorCoreInventoryIcon.tres")
var metalScrapIcon = preload("res://Assets/metalScrapInventoryIcon.tres")
var emptyIcon = preload("res://Assets/emptyInventoryItem.tres")

var pickupSFX = preload("res://Assets/pickupItem.mp3")

var directionToCursor: Vector2 = Vector2.ZERO
var globalMousePosition: Vector2 = Vector2.ZERO
var sprite_facing_offset: float = deg_to_rad(90)
var is_destroyed: bool = false
var canDock: bool = false
var docked: bool = false
signal dockedSignal

func _ready():
	if "Game" in get_tree().current_scene.name:
		camera = get_node("Camera")
	defenseModule = Globals.upgradeModules[inventoryModule.equippedModules.equippedDefense]
	flightModule = Globals.upgradeModules[inventoryModule.equippedModules.equippedFlight]
	inventoryModule.maxSize = Globals.upgradeModules[inventoryModule.equippedModules.equippedInventory]
	primaryWeapon = Globals.upgradeModules[inventoryModule.equippedModules.equippedPrimaryWeapon]
	secondaryWeapon = Globals.upgradeModules[inventoryModule.equippedModules.equippedSecondaryWeapon]

	defenseModule.health = defenseModule.maxHealth
	defenseModule.shield = defenseModule.maxShield
	flightModule.fuel = flightModule.maxFuel

	shieldCooldownTimer.timeout.connect(_on_shield_cooldown_timeout)
	for inventoryButton in inventoryDisplay.get_children():
		inventoryButton.connect("pressed", Callable(self,"on_inventoryButton_pressed").bind(int(inventoryButton.name)))

func _process(delta: float) -> void:
	if is_destroyed:
		return

	globalMousePosition = get_global_mouse_position()
	directionToCursor = global_position.direction_to(globalMousePosition)

	rechargeShield(delta)

	bulletSpawnNode.look_at(globalMousePosition)
	if !inventoryDisplay.visible:
		if Input.is_action_pressed("primary_shoot") and primaryWeapon.canShoot:
			shoot(primaryWeapon, directionToCursor, "player")
		elif Input.is_action_pressed("secondary_shoot") and secondaryWeapon.canShoot:
			shoot(secondaryWeapon, directionToCursor, "player")
	
	if Input.is_action_just_pressed("self_destruct") and flightModule.fuel < 5:
		death()
	
	if Input.is_action_just_pressed("dock") and canDock:
		dock()
	elif Input.is_action_just_pressed("inventory") and !docked:
		tween = create_tween()
		invZoom = Vector2(1.3,1.3) if !inventoryDisplay.visible else Vector2(1,1)
		tween.tween_property(camera, "zoom", invZoom, 0.5)
		inventoryDisplay.visible = !inventoryDisplay.visible

func _physics_process(delta: float) -> void:
	if is_destroyed:
		return

	var xDirection := Input.get_axis("move_left", "move_right")
	var yDirection := Input.get_axis("move_up", "move_down")
	var input_vector = Vector2(xDirection, yDirection)

	if input_vector.length() > 0 and flightModule.fuel > 0 and linear_velocity.length() <= flightModule.maxSpeed:
		apply_central_force(input_vector * flightModule.accelerationRate)
		flightModule.fuel -= 10 * delta
		if flightModule.fuel < 0:
			flightModule.fuel = 0

		if sprite.animation != "scoutThrusters":
			sprite.play("scoutThrusters")
	else:
		if sprite.animation != "default":
			sprite.play("default")
			sprite.set_frame(14)

	if linear_velocity.length() > 0.1:
		var target_angle = linear_velocity.angle() + sprite_facing_offset
		sprite.rotation = lerp_angle(sprite.rotation, target_angle, delta * 5)

func dock():
	while Globals.currentRiskRank > 0:
		Globals.currentRiskRank -= 1
		Globals.riskCoinCount[Globals.currentRiskRank] += 1
	Globals.currentRiskRank = 0
	get_parent().resetRiskRank()
	get_parent().riskMeter.max_value = 10
	dockedSignal.emit()

func pickup(item: Item):
	if is_destroyed:
		return

	if "empty" in inventoryModule.inventory.values() and inventoryModule.numberOfItems < inventoryModule.maxSize:
		var itemIcon
		match item.itemType:
			"reactorCorePart":
				itemIcon = reactorCoreIcon
			"metalScrap":
				itemIcon = metalScrapIcon
			_:
				itemIcon = emptyIcon
		var insertPos = inventoryModule.inventory.values().find("empty")
		inventoryDisplay.get_child(insertPos).icon = itemIcon
		inventoryModule.inventory[insertPos] = item.itemType
		inventoryModule.numberOfItems += 1
		sfxPlayer.stream = pickupSFX
		sfxPlayer.pitch_scale = 1
		sfxPlayer.play()
		item.queue_free()

				
func drop(droppedItemIndex: int):
	var droppedItemName = inventoryModule.inventory[droppedItemIndex]
	if droppedItemName != "empty" and droppedItemName != "locked":
		var angle = rng.randf_range(0, TAU)
		var radius = rng.randf_range(50, 60)
		var offset = Vector2(cos(angle), sin(angle)) * radius
		var dropPosition = bulletSpawnMarker.global_position + offset

		var itemInstance = Item.toInstance(droppedItemName, dropPosition)
		inventoryModule.inventory[droppedItemIndex] = "empty"
		inventoryModule.numberOfItems -= 1
		get_tree().root.get_node("Game").add_child(itemInstance)
		itemInstance.sprite.play(droppedItemName)

		sfxPlayer.stream = pickupSFX
		sfxPlayer.pitch_scale = 0.3
		sfxPlayer.play()


func on_inventoryButton_pressed(itemIndex: int):
	if inventoryModule.inventory[itemIndex] != "empty":
		inventoryDisplay.get_child(itemIndex).icon = emptyIcon
		drop(itemIndex)

func respawn(spawn_position: Vector2):
	is_destroyed = false
	
	# Reset physics
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	
	# Reset position
	global_position = spawn_position
	global_rotation = 0
	
	# Reset modules
	flightModule.fuel = flightModule.maxFuel
	defenseModule.shield = defenseModule.maxShield
	defenseModule.health = defenseModule.maxHealth

	# Reset sprite animation
	sprite.play("default")
	bulletSpawnNode.visible = true
	sprite.rotation = 0
	print("Respawned at ", spawn_position)

func death():
	sfxPlayer.stream = deathSFX
	sfxPlayer.pitch_scale = randf_range(0.8,1.2)
	sfxPlayer.play()
	if is_destroyed:
		return

	is_destroyed = true
	print("dead")
	if self.name == "Scout":
		for item in range(inventoryModule.maxSize):
			drop(item)
	sprite.play("scoutDestroy")
	bulletSpawnNode.visible = false
	Globals.currentRiskRank = 0

	# respawn after 3 seconds
	await get_tree().create_timer(3).timeout
	var spawnPoint = Vector2(800, 0)
	respawn(spawnPoint)
	if get_parent().name == "game":
		get_parent().resetRiskRank()
		get_parent().riskMeter.max_value = 10
