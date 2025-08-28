extends MovingBody

@onready var sprite = $AnimatedSprite2D

var directionToCursor: Vector2 = Vector2.ZERO
var globalMousePosition: Vector2 = Vector2.ZERO
var sprite_facing_offset: float = deg_to_rad(90)
var is_destroyed: bool = false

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
	#FOR DEBUGGING PURPOSES ONLY
	elif Input.is_action_just_pressed("ui_accept"):
		if inventoryModule.inventory.size() > 0:
			drop(inventoryModule.inventory.pop_back())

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

	if linear_velocity.length() > 0.1:
		var target_angle = linear_velocity.angle() + sprite_facing_offset
		sprite.rotation = lerp_angle(sprite.rotation, target_angle, delta * 5)

func pickup(item: Item):
	if inventoryModule.inventory.size() < inventoryModule.maxSize:
		inventoryModule.inventory.append(item.toDict())
		item.queue_free()
				
func drop(droppedItem: Dictionary):
	var itemInstance = Item.toInstance(droppedItem, bulletSpawnMarker.global_position)
	inventoryModule.inventory.erase(droppedItem)
	get_tree().root.add_child(itemInstance)

func death():
	is_destroyed = true
	print("dead")
	sprite.play("scoutDestroy")
