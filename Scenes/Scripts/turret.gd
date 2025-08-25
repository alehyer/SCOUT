extends Node2D

@export var maxHealth: int = 250
var health: int
var isDestroyed: bool = false

@onready var healthBar = $TurretHealthBar
@onready var hitbox = $TurretHitBox   # The Area2D for detecting hits

func _ready():
	health = maxHealth
	updateHealthBar()

func damage(damageValue: int):
	if isDestroyed:
		return

	# Apply damage directly (no shield on turret)
	health -= damageValue
	if health < 0:
		health = 0
	updateHealthBar()

	if health <= 0:
		destroy()

func repair(repairValue: int):
	if isDestroyed:
		return

	health += repairValue
	if health > maxHealth:
		health = maxHealth
	updateHealthBar()

func updateHealthBar():
	healthBar.value = health

func destroy():
	isDestroyed = true
	hitbox.set_deferred("monitoring", false)
	hitbox.set_deferred("monitorable", false)
	$Sprite2D.modulate = Color(1, 0.3, 0.3)  # Tint red

func onHitDetection(area: Area2D):
	if area.is_in_group("bullet"):
		print("turret bullet hit")
		damage(area.damageAmount)
		area.queue_free()
