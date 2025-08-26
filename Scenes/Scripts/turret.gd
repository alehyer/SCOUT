extends Node2D

@export var maxHealth: int = 250
var health: int
var isDestroyed: bool = false

@onready var healthBar = $TurretHealthBar
@onready var hitbox = $TurretCollision	# The Area2D for detecting hits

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
	health += repairValue
	if health > maxHealth:
		health = maxHealth
	updateHealthBar()
	hitbox.set_deferred("disabled", false)

func updateHealthBar():
	healthBar.value = health

func destroy():
	isDestroyed = true
	hitbox.set_deferred("disabled", true)
	$Sprite2D.modulate = Color(1, 0.3, 0.3)  # Tint red
