extends Node2D

@export var maxHealth: int = 1000
var health: int
var isDestroyed: bool = false

@onready var healthBar = $HealthBarNode/HealthBar
@onready var shield = $ShieldHitBox

func _ready():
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
	shield.canRegen = false
	shield.set_process(false)

func onHitDetection(area: Area2D):
	if area.is_in_group("bullet"):
		print("monarch bullet hit")
		damage(area.damageAmount)
		area.queue_free()
