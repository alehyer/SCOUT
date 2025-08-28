extends Node2D

@export var maxHealth: int
@export var damageInterval: float
@export var damageValue: int = 10
@export var attackRange: float

@onready var healthBar = $TurretHealthBar
@onready var hitbox = $TurretCollision
@onready var bulletSpawnNode = $"Bullet Spawn Node"
@onready var bulletSpawnMarker = $"Bullet Spawn Node/Bullet Spawn Marker"
@onready var monarch = get_parent()
@onready var ray: RayCast2D = $RayCast2D
@onready var rayLaser: Line2D = $RayCast2D/Line2D
@onready var damageTimer: Timer = Timer.new()

var scoutNode: MovingBody
var health: int
var isDestroyed: bool = false
var bullet = preload("res://Scenes/bullet.tscn")
var enemies
var closestEnemy
var direction

func _ready():
	# init stats
	health = monarch.defenseModule.maxTurretHealth
	maxHealth = monarch.defenseModule.maxTurretHealth
	damageValue = monarch.turret.damage
	damageInterval = monarch.turret.cooldown
	attackRange = monarch.turret.range
	healthBar.z_index = 10
	updateHealthBar()

	# setup timer for ray damage
	damageTimer.wait_time = damageInterval
	damageTimer.one_shot = false
	damageTimer.timeout.connect(_on_damage_timer_timeout)
	add_child(damageTimer)
	damageTimer.start()

func _physics_process(delta: float) -> void:
	
	var turret = monarch.turret
	enemies = get_tree().get_nodes_in_group("alien")
	if enemies:
		closestEnemy = enemies[0]
	for enemy in enemies:
		if global_position.distance_to(enemy.global_position) < global_position.distance_to(closestEnemy.global_position):
			closestEnemy = enemy
	
	
	if closestEnemy:
		#look_at(closestEnemy.global_position)
		rotation = lerp_angle(rotation, (closestEnemy.global_position - global_position).angle(), delta * 10)

	# keep ray length aligned to turret aim
	ray.target_position = Vector2(attackRange, 0)

func _on_damage_timer_timeout():
	if isDestroyed:
		return
	if ray.is_colliding():
		var collider = ray.get_collider()
		if collider and collider.is_in_group("alien"):
			if global_position.distance_to(collider.global_position) <= attackRange:
				if collider.has_method("damage"):
					if global_position.distance_to(scoutNode.global_position) < 1000:
						collider.damage(damageValue)
						#laser anim
						rayLaser.set_point_position(1,Vector2(1000000000,0))
						var tween1 := create_tween()
						tween1.tween_property(rayLaser, "self_modulate:a", 1, 0.1)
						await get_tree().create_timer(0.35).timeout
						var tween2 := create_tween()
						tween2.tween_property(rayLaser, "self_modulate:a", 0, 0.1)
						rayLaser.set_point_position(1,Vector2(16,0))
					else:
						collider.damage(damageValue)

func damage(damageValue: int):
	if isDestroyed:
		return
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
