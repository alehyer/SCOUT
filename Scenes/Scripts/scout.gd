extends MovingBody

@onready var sprite: Sprite2D = $Sprite

var directionToCursor: Vector2 = Vector2.ZERO
var globalMousePosition: Vector2 = Vector2.ZERO

func _process(delta: float) -> void:
	#direction to mouse cursor
	globalMousePosition = get_global_mouse_position()
	directionToCursor = global_position.direction_to(globalMousePosition)

	rechargeShield(delta)

	#Rotate character sprite to look at mouse cursor to know where the ship is aiming at (for shooting)
	sprite.look_at(globalMousePosition)
	bulletSpawnNode.look_at(globalMousePosition)

	#shoot function
	if Input.is_action_pressed("primary_shoot") and primaryWeapon.canShoot:
		shoot(primaryWeapon, directionToCursor, "player")
	elif Input.is_action_pressed("secondary_shoot") and secondaryWeapon.canShoot:
		shoot(secondaryWeapon, directionToCursor)
	#FOR DEBUGGING PURPOSES ONLY
	elif Input.is_action_just_pressed("ui_accept"):
		if inventoryModule.inventory.size() > 0:
			drop(inventoryModule.inventory.pop_back())

func _physics_process(delta: float) -> void:

	#movement controller
	var xDirection := Input.get_axis("move_left", "move_right")
	var yDirection := Input.get_axis("move_up", "move_down")

	if (xDirection or yDirection) and flightModule.fuel > 0 and linear_velocity.length() <= flightModule.maxSpeed:
		apply_central_force(Vector2(xDirection, yDirection)*flightModule.accelerationRate)
		flightModule.fuel -= 10 * delta

func pickup(item: Item):
	if inventoryModule.inventory.size() < inventoryModule.maxSize:
		inventoryModule.inventory.append(item.toDict())
		item.queue_free()
				
func drop(droppedItem: Dictionary):
	var itemInstance = Item.toInstance(droppedItem, bulletSpawnMarker.global_position)
	inventoryModule.inventory.erase(droppedItem)
	get_tree().root.add_child(itemInstance)

func death():
	print("dead")
