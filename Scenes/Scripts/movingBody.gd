extends RigidBody2D

class_name MovingBody

@export var COLLISION_DAMAGE_RATE = 0.5

@onready var shieldCooldownTimer = $"Shield Cooldown"
@onready var bulletSpawnNode = $"Bullet Spawn Node"
@onready var bulletSpawnMarker = $"Bullet Spawn Node/Bullet Spawn Marker"
@onready var healthBar = $HealthBarNode/HealthBar
@onready var shieldBar = $ShieldBarNode/ShieldBar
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
	"accelerationRate" : 200,
	"maxSpeed" : 300,
	"fuel" : 100,
	"maxFuel" : 10000
}

var primaryWeapon = {
	"bullet_type" : "light",
	"damage" : 10,
	"speed" : 300,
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
	updateBars()
	flightModule.fuel = flightModule.maxFuel
	shieldCooldownTimer.wait_time = defenseModule.shieldCooldown
	shieldCooldownTimer.timeout.connect(_on_shield_cooldown_timeout)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	state.linear_velocity = linear_velocity.limit_length(flightModule.maxSpeed - 5)

	#collision damage handler
	if get_colliding_bodies() != []:
		damage(COLLISION_DAMAGE_RATE * linear_velocity.length())
		for body in get_colliding_bodies():
			if body.is_in_group("asteroid"):
				body.damage(COLLISION_DAMAGE_RATE * body.linear_velocity.length())

func shoot(weaponModule: Dictionary, direction: Vector2) -> void:
	#bullet stat instantiation
	var bulletInstance = bullet.instantiate()
	bulletInstance.damageAmount = weaponModule.damage
	bulletInstance.speed = weaponModule.speed
	bulletInstance.direction = direction
	bulletInstance.global_position = bulletSpawnMarker.global_position
	bulletInstance.rotation = bulletSpawnNode.rotation
	get_tree().root.add_child(bulletInstance)
	#bullet firing cooldown (between subsequent continuous shots)
	weaponModule.canShoot = false
	await get_tree().create_timer(primaryWeapon.cooldown).timeout
	weaponModule.canShoot = true

func damage(damageAmount: float) -> void:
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
			death()
	updateBars()
	shieldCooldownTimer.start()
	defenseModule.canRecharge = false
	
func updateBars():
	healthBar.value = defenseModule.health
	shieldBar.value = defenseModule.shield

func death() -> void:
	pass

func _on_shield_cooldown_timeout() -> void:
	defenseModule.canRecharge = true

func rechargeShield(delta) -> void:
	#Recharge shield if recharge cooldown is over and shield is not at max capacity
	if defenseModule.canRecharge and (defenseModule.shield < defenseModule.maxShield):
		defenseModule.shield += defenseModule.shieldRechargeRate * delta
		if defenseModule.shield > defenseModule.maxShield:
			defenseModule.shield = defenseModule.maxShield
	updateBars()
