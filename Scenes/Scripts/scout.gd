extends MovingBody

@onready var sprite = $AnimatedSprite2D

var directionToCursor: Vector2 = Vector2.ZERO
var globalMousePosition: Vector2 = Vector2.ZERO
var sprite_facing_offset: float = deg_to_rad(90)
var is_destroyed: bool = false
var canDock: bool = false

func _process(delta: float) -> void:
	if is_destroyed:
		return

	globalMousePosition = get_global_mouse_position()
	directionToCursor = global_position.direction_to(globalMousePosition)

	rechargeShield(delta)

	bulletSpawnNode.look_at(globalMousePosition)

	if Input.is_action_pressed("primary_shoot") and primaryWeapon.canShoot:
		shoot(primaryWeapon, directionToCursor, "player")
	elif Input.is_action_pressed("secondary_shoot") and secondaryWeapon.canShoot:
		shoot(secondaryWeapon, directionToCursor, "player")
	elif Input.is_action_just_pressed("dock") and canDock:
		dock()
	#FOR DEBUGGING PURPOSES ONLY
	elif Input.is_action_just_pressed("ui_accept"):
		if inventoryModule.inventory.size() > 0:
			drop(inventoryModule.inventory.back())

func _physics_process(delta: float) -> void:
	if is_destroyed:
		return

	var xDirection := Input.get_axis("move_left", "move_right")
	var yDirection := Input.get_axis("move_up", "move_down")
	var input_vector = Vector2(xDirection, yDirection)

	if input_vector.length() > 0 and flightModule.fuel > 0 and linear_velocity.length() <= flightModule.maxSpeed:
		apply_central_force(input_vector * flightModule.accelerationRate)
		flightModule.fuel -= 10 * delta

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
	print("docked")
	while Globals.currentRiskRank > 0:
		Globals.currentRiskRank -= 1
		Globals.riskCoinCount[Globals.currentRiskRank] += 1
	Globals.currentRiskRank = 0
	get_parent().resetRiskRank()
	get_parent().riskMeter.max_value = 10
	#get_tree().paused = true

func pickup(item: Item):
	if is_destroyed:
		return

	if inventoryModule.inventory.size() < inventoryModule.maxSize:
		inventoryModule.inventory.append(item.itemType)
		print("After pickup: ", inventoryModule.inventory)
		item.queue_free()
				
func drop(droppedItem: String):
	var angle = rng.randf_range(0, TAU)
	var radius = rng.randf_range(50, 60)
	var offset = Vector2(cos(angle), sin(angle)) * radius

	var dropPosition = bulletSpawnMarker.global_position + offset

	var itemInstance = Item.toInstance(droppedItem, dropPosition)
	inventoryModule.inventory.erase(droppedItem)
	get_tree().root.get_node("Game").add_child(itemInstance)
	itemInstance.sprite.play(droppedItem)
	print("After drop: ", inventoryModule.inventory)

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
	inventoryModule.inventory.clear()

	# Reset sprite animation
	sprite.play("default")
	bulletSpawnNode.visible = true
	sprite.rotation = 0
	print("Respawned at ", spawn_position)

func death():
	if is_destroyed:
		return

	is_destroyed = true
	print("dead")
	for item in inventoryModule.inventory.duplicate():
		drop(item)
	print(inventoryModule.inventory)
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
