extends RigidBody2D

class_name MovingBody

@export var COLLISION_DAMAGE_RATE = 0.5

@onready var shieldCooldownTimer = $"Shield Cooldown"
@onready var bulletSpawnNode = $"Bullet Spawn Node"
@onready var bulletSpawnMarker = $"Bullet Spawn Node/Bullet Spawn Marker"
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
@onready var healthBar = $HealthBarNode/HealthBar
@onready var shieldBar = $ShieldBarNode/ShieldBar
var bullet = preload("res://Scenes/bullet.tscn")
var item = preload("res://Scenes/item.tscn")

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
	"accelerationRate" : 305,
	"maxSpeed" : 305,
	"fuel" : 100,
	"maxFuel" : 1000
}

var primaryWeapon = {
	"bulletType" : "light",
	"extraStat" : 0,
	"damage" : 1,
	"speed" : 1000,
	"cooldown" : 0.2,
	"recoil" : (0)*flightModule.maxSpeed,
	"spread" : 0,
	"canShoot": true
}

var secondaryWeapon = {
	"bulletType" : "light",
	"extraStat" : 5,
	"damage" : 20,
	"speed" : 800,
	"cooldown" : 0,
	"recoil" : (0)*flightModule.maxSpeed,
	"spread" : 0.1,
	"canShoot": true
}

var inventoryModule: Dictionary = {
	"equippedModules" : {
		"equippedDefense" : "defaultDefense",
		"equippedFlight" : "defaultFlight",
		"equippedInventory" : "defaultInventory",
		"equippedPrimaryWeapon" : "minigun",
		"equippedSecondaryWeapon" : "defaultSecondary"
	},
	"inventory" : [],
	"maxSize" : 10
}

func _ready():
	defenseModule = Globals.upgradeModules[inventoryModule.equippedModules.equippedDefense]
	flightModule = Globals.upgradeModules[inventoryModule.equippedModules.equippedFlight]
	inventoryModule.maxSize = Globals.upgradeModules[inventoryModule.equippedModules.equippedInventory]
	primaryWeapon = Globals.upgradeModules[inventoryModule.equippedModules.equippedPrimaryWeapon]
	secondaryWeapon = Globals.upgradeModules[inventoryModule.equippedModules.equippedSecondaryWeapon]

	defenseModule.health = defenseModule.maxHealth
	defenseModule.shield = defenseModule.maxShield
	
	healthBar.min_value = 0
	healthBar.max_value = defenseModule.maxHealth
	shieldBar.min_value = 0
	shieldBar.max_value = defenseModule.maxShield
	
	self.updateBars()
	shieldCooldownTimer.timeout.connect(_on_shield_cooldown_timeout)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	state.linear_velocity = linear_velocity.limit_length(flightModule.maxSpeed - 5)

	#collision damage handler
	if get_colliding_bodies() != []:
		damage(COLLISION_DAMAGE_RATE * linear_velocity.length())
		for body in get_colliding_bodies():
			if body.is_in_group("asteroid"):
				body.damage(COLLISION_DAMAGE_RATE * body.linear_velocity.length())

func shoot(weaponModule: Dictionary, direction: Vector2, origin: String) -> void:
	#bullet stat instantiation
	var bulletInstance = bullet.instantiate()
	bulletInstance.origin = origin
	bulletInstance.type = weaponModule.bulletType
	bulletInstance.extraStat = weaponModule.extraStat
	bulletInstance.damageAmount = weaponModule.damage
	bulletInstance.speed = max(weaponModule.speed, weaponModule.speed + linear_velocity.length()) #done so that bullets dont feel slower when shot in the same direction as movement
	bulletInstance.direction = direction.rotated(rng.randf_range(-weaponModule.spread, weaponModule.spread))
	if weaponModule.bulletType == "shell":
		bulletInstance.weaponModule = weaponModule
		bulletInstance.shooter = self
		bulletInstance.initialSpread = weaponModule.spread
		bulletInstance.direction = direction
	bulletInstance.global_position = bulletSpawnMarker.global_position
	bulletInstance.rotation = bulletInstance.direction.angle()
	get_tree().root.add_child(bulletInstance)
	match weaponModule.bulletType:
		"light":
			bulletInstance.sprite.play("light")
		"shell":
			bulletInstance.sprite.play("light")
		"rail":
			bulletInstance.sprite.play("rail")
		"rocket":
			bulletInstance.sprite.play("rocket")
	apply_central_impulse(-direction*weaponModule.recoil)
	#bullet firing cooldown (between subsequent continuous shots)
	weaponModule.canShoot = false
	await get_tree().create_timer(weaponModule.cooldown).timeout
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
			defenseModule.health = 0
			death()
	self.updateBars()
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
		self.updateBars()
