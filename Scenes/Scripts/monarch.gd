extends Node2D

@export var maxHealth: int = 1000
var health: int
var isDestroyed: bool = false

@onready var healthBar = $healthBarNode/healthBar
@onready var shield = $ShieldHitBox

func _ready():
	health = maxHealth
	updateHealthBar()
	
	# Testing damage, shield, health
	await get_tree().create_timer(1.0).timeout
	testDamageSequence()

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

func testDamageSequence() -> void:
	print("\n=== TEST SEQUENCE START ===")

	print("Hit 1: 200 damage (shield full, absorbs all)")
	damage(200)
	print("  After Hit 1 -> Shield =", shield.shield, " | Health =", health)
	await get_tree().create_timer(1.0).timeout

	print("Hit 2: 900 damage (shield has 800 left, 100 overflows to health)")
	damage(900)
	print("  After Hit 2 -> Shield =", shield.shield, " | Health =", health)
	await get_tree().create_timer(1.0).timeout

	print("Hit 3: 300 damage (shield at 0, all goes to health)")
	damage(300)
	print("  After Hit 3 -> Shield =", shield.shield, " | Health =", health)
	await get_tree().create_timer(3.0).timeout  # wait for cooldown

	print("Hit 4: 400 damage (shield regen active, absorbs some)")
	damage(400)
	print("  After Hit 4 -> Shield =", shield.shield, " | Health =", health)
	await get_tree().create_timer(1.0).timeout

	print("Hit 5: 2000 damage (kills Monarch regardless of shield)")
	damage(2000)
	print("  After Hit 5 -> Shield =", shield.shield, " | Health =", health)

	print("=== TEST SEQUENCE END ===\n")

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
