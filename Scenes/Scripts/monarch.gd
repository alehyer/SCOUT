extends StaticBody2D

@export var maxHealth: int = 1000
var health: int
var isDestroyed: bool = false
signal monarchDestroyed

@onready var shield = $Shield
@onready var scoutNode = $"../Scout"
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shipCollider: CollisionPolygon2D = $ShipCollision
@onready var sfxPlayer = $SFX

# Upgradeable modules
var defenseModule = {
	"maxHealth" : 100000,
	"maxShield" : 100000,
	"maxTurretHealth": 8000,
	"maxCommsLinkHealth": 250,
	"shieldCooldown": 5,
	"shieldRechargeRate": 400,
}

var turretArray: Array = []

var turret = {
	"damage" : 50,
	"range": 2000,
	"cooldown" : 0.5,
}

func _ready():
	for nodes in get_tree().get_nodes_in_group("ally"):
		if "Turret" in nodes.name:
			turretArray.append(nodes)
			nodes.scoutNode = scoutNode
	health = defenseModule.maxHealth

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

	if health <= 0:
		destroy()

func repair(repairValue: int):
	if isDestroyed: return

	health += repairValue
	if health > defenseModule.maxHealth:
		health = defenseModule.maxHealth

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
	monarchDestroyed.emit()
	sfxPlayer.play()
