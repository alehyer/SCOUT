extends StaticBody2D

@export var maxHealth: int = 1000
var health: int
var isDestroyed: bool = false

@onready var healthBar = $HealthBarNode/HealthBar
@onready var shield = $Shield
@onready var scoutNode = $"../Scout"
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shipCollider: CollisionPolygon2D = $ShipCollision

# Upgradeable modules
var defenseModule = {
	"maxHealth" : 1000,
	"maxShield" : 1000,
	"maxTurretHealth": 250,
	"maxCommsLinkHealth": 250,
	"shieldCooldown" : 2.5,
	"shieldRechargeRate" : 200,
}

var turret = {
	"damage" : 50,
	"range": 1000,
	"cooldown" : 0.5,
}

func _ready():
	for nodes in get_tree().get_nodes_in_group("ally"):
		if "Turret" in nodes.name:
			nodes.scoutNode = scoutNode
	health = maxHealth
	updateHealthBar()

func damage(damageValue: int):
	if isDestroyed:
		return

	# First apply damage to the shield if it can absorb
	if shield.canAbsorb:
		var shieldBefore = shield.shield
		shield.damage(damageValue)
		var absorbed = shieldBefore - shield.shield  # Actual damage absorbed
		var remainingDamage = damageValue - absorbed
		if remainingDamage <= 0:
			return  # Shield absorbed all damage
		damageValue = remainingDamage  # Apply leftover damage to health

	# Apply remaining damage to health
	health -= damageValue
	if health < 0:
		health = 0
	updateHealthBar()

	if health <= 0:
		destroy()

func repair(repairValue: int):
	if isDestroyed: return

	health += repairValue
	if health > maxHealth:
		health = maxHealth
	updateHealthBar()

func updateHealthBar():
	healthBar.value = health

func destroy():
	isDestroyed = true
	print("monarch destroyed")
	
	# Stop shield logic
	shield.canRegen = false
	shield.set_process(false)

	# Stop all turrets related to Monarch
	for turretNode in get_tree().get_nodes_in_group("turret"):
		if is_instance_valid(turretNode):
			turretNode.queue_free()
			
	sprite.play("destroyMonarch")
