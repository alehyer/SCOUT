extends CharacterBody2D

@onready var sprite = $Sprite
@onready var shieldCooldownTimer = $"Shield Cooldown"

const COLLISION_DAMAGE = 10

#modules
var defenseModule
var flightModule
var primaryWeapon
var secondaryWeapon
var inventoryModule

var accelerationRate = 3.0
var maxSpeed = 200

var health
var maxHealth = 100

var shield
var maxShield = 100
var shieldCooldown = 5
var shieldRechargeRate = 1
var canRecharge = false

var fuel
var maxFuel = 10000


func _ready():
	health = maxHealth
	shield = maxShield
	fuel = maxFuel
	shieldCooldownTimer.wait_time = shieldCooldown

func _physics_process(delta: float) -> void:

	var xDirection := Input.get_axis("move_left", "move_right")
	var yDirection := Input.get_axis("move_up", "move_down")

	if (xDirection or yDirection) and fuel > 0:
		velocity.x += xDirection * accelerationRate
		velocity.y += yDirection * accelerationRate
		fuel -= 1
	
	#velocity = velocity.clampf(-MAX_SPEED, MAX_SPEED) #faster diagonally
	velocity = velocity.limit_length(maxSpeed) #max speed in any direction is max speed

	#Handling collisions & bounces
	var collision = move_and_collide(velocity * delta)
	if collision:

		#Depleting shield first, then depleting health
		if shield > 0:
			shield -= COLLISION_DAMAGE
			shieldCooldownTimer.start()
			canRecharge = false
		else:
			health -= COLLISION_DAMAGE

		#Bounce logic
		#Reduce speed by 20% if collision occurs
		#Swap velocities/velocitys? (idk the plural) of the 2 colliding objects to obtain a natural bounce
		if collision.get_collider_velocity().length() < 1:
			velocity = velocity.bounce(collision.get_normal()) * 0.8
		else:
			velocity = collision.get_collider_velocity() * 0.8

	#Recharge shield if recharge cooldown is over and shield is not at max capacity
	if canRecharge and (shield < maxShield):
		shield += shieldRechargeRate

	#Rotate character sprite to look at mouse cursor to know where the ship is aiming at (for shooting)
	sprite.look_at(get_global_mouse_position())

func _on_shield_cooldown_timeout() -> void:
	canRecharge = true
