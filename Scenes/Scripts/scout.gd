extends MovingBody

@onready var sprite = $Sprite
@export var COLLISION_DAMAGE_RATE = 0.5

func _process(delta: float) -> void:
	
	rechargeShield(delta)
	#Rotate character sprite to look at mouse cursor to know where the ship is aiming at (for shooting)
	sprite.look_at(get_global_mouse_position())

	bulletSpawnNode.look_at(get_global_mouse_position())

	if Input.is_action_pressed("primary_shoot") and primaryWeapon.canShoot:
		shoot(primaryWeapon)
	elif Input.is_action_pressed("secondary_shoot") and secondaryWeapon.canShoot:
		shoot(secondaryWeapon)

func _physics_process(delta: float) -> void:

	var xDirection := Input.get_axis("move_left", "move_right")
	var yDirection := Input.get_axis("move_up", "move_down")

	if (xDirection or yDirection) and flightModule.fuel > 0 and linear_velocity.length() <= flightModule.maxSpeed:
		apply_central_force(Vector2(xDirection, yDirection)*flightModule.accelerationRate)
		flightModule.fuel -= 10 * delta
	
	if get_colliding_bodies() != []:
		damage(COLLISION_DAMAGE_RATE * linear_velocity.length())

