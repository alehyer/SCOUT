extends RigidBody2D

class_name MovingBody

@onready var shieldCooldownTimer = $"Shield Cooldown"
@onready var bulletSpawnNode = $"Bullet Spawn Node"
@onready var bulletSpawnMarker = $"Bullet Spawn Node/Bullet Spawn Marker"
var bullet = preload("res://Scenes/bullet.tscn")

#modules
var defenseModule = {
	"health" : 100,
	"maxHealth" : 100,
	"shield" : 100,
	"maxShield" : 100,
	"shieldCooldown" : 5,
	"shieldRechargeRate" : 10,
	"canRecharge" : false
}

var flightModule = {
	"accelerationRate" : 75,
	"maxSpeed" : 200,
	"fuel" : 100,
	"maxFuel" : 10000
}

var primaryWeapon = {
	"bullet_type" : "light",
	"damage" : 10,
	"speed" : 200,
	"cooldown" : 0.5,
	"recoil" : 10,
	"canShoot": true
}

var secondaryWeapon = {
	"bullet_type" : "light",
	"damage" : 500,
	"speed" : 100,
	"cooldown" : 3,
	"recoil" : 10,
	"canShoot": true
}

var inventoryModule

func _ready():
	defenseModule.health = defenseModule.maxHealth
	defenseModule.shield = defenseModule.maxShield
	flightModule.fuel = flightModule.maxFuel
	shieldCooldownTimer.wait_time = defenseModule.shieldCooldown
	shieldCooldownTimer.timeout.connect(_on_shield_cooldown_timeout)

func _integrate_forces(_state: PhysicsDirectBodyState2D) -> void:
	linear_velocity.limit_length(flightModule.maxSpeed)

func shoot(weaponModule: Dictionary):
	var bulletInstance = bullet.instantiate()
	bulletInstance.damageAmount = weaponModule.damage
	bulletInstance.speed = weaponModule.speed + linear_velocity.length()
	bulletInstance.direction = global_position.direction_to(get_global_mouse_position())
	bulletInstance.global_position = bulletSpawnMarker.global_position
	bulletInstance.rotation = bulletSpawnNode.rotation
	get_tree().root.add_child(bulletInstance)
	weaponModule.canShoot = false
	await get_tree().create_timer(primaryWeapon.cooldown).timeout
	weaponModule.canShoot = true

func damage(damageAmount: float):
	#damage less than shield -> reduce shield
	#damage more than shield, less than shield+health -> reduce remainder from health and set shield = 0
	#damage more than shield, more than shield+health -> just die
	if damageAmount < defenseModule.shield:
		defenseModule.shield -= damageAmount
	else:
		if damageAmount < (defenseModule.shield + defenseModule.health):
			var remainingDamage = damageAmount - defenseModule.shield
			defenseModule.shield = 0
			defenseModule.health -= remainingDamage
		else:
			queue_free()
	shieldCooldownTimer.start()
	defenseModule.canRecharge = false

func _on_shield_cooldown_timeout() -> void:
	defenseModule.canRecharge = true

func rechargeShield(delta):
	#Recharge shield if recharge cooldown is over and shield is not at max capacity
	if defenseModule.canRecharge and (defenseModule.shield < defenseModule.maxShield):
		defenseModule.shield += defenseModule.shieldRechargeRate * delta
		if defenseModule.shield > defenseModule.maxShield:
			defenseModule.shield = defenseModule.maxShield