extends MovingBody

@export var dodgeStrength: int
@export var defender: bool = false
@export var offender: bool = false

var scoutNode: MovingBody
var monarchPosition: Vector2 = Vector2.ZERO

var state: String
var wasChasing: bool = false
var dodgeDirection: Vector2 = Vector2.ZERO
var stopPoint: Vector2 = Vector2.ZERO
var isDead: bool = false

@onready var healthBar = $HealthBarNode/HealthBar
@onready var shieldBar = $ShieldBarNode/ShieldBar

@onready var firingInterval: Timer = $"Firing Interval"
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# store which class this alien rolled
var alienType: String = ""

# collider references
@onready var colliderLight = $ColliderLight
@onready var colliderMedium = $ColliderMedium
@onready var colliderHeavy = $ColliderHeavy
@onready var colliderBehemoth = $ColliderBehemoth

var classes = [
	{
		"type":"light",
		"defenseModule" : {
			"health" : 200,
			"maxHealth" : 100,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
		"flightModule" : {
			"accelerationRate" : 600,
			"maxSpeed" : 600,
			"fuel" : 10000,
			"maxFuel" : 10000
		},
		"primaryWeapon" : {
			"bulletType" : "light",
			"extraStat" : 1,
			"damage" : 50,
			"speed" : 600,
			"cooldown" : 0.5,
			"recoil" : 0.1,
			"spread" : 0.02,
			"canShoot": true
		},
		"firingInterval" : 80
	},
	{
		"type":"medium",
		"defenseModule" : {
			"health" : 300,
			"maxHealth" : 300,
			"shield" : 200,
			"maxShield" : 200,
			"shieldCooldown" : 7,
			"shieldRechargeRate" : 30,
			"canRecharge" : false
		},
		"flightModule" : {
			"accelerationRate" : 700,
			"maxSpeed" : 700,
			"fuel" : 10000,
			"maxFuel" : 10000
		},
		"primaryWeapon" : {
			"bulletType" : "shell",
			"extraStat" : 3,
			"damage" : 80,
			"speed" : 900,
			"cooldown" : 0.8,
			"recoil" : 0.12,
			"spread" : 0.2,
			"canShoot": true
		},
		"firingInterval" : 80
	},
	{
		"type":"heavy",
		"defenseModule" : {
			"health" : 700,
			"maxHealth" : 500,
			"shield" : 400,
			"maxShield" : 400,
			"shieldCooldown" : 3,
			"shieldRechargeRate" : 50,
			"canRecharge" : false
		},
		"flightModule" : {
			"accelerationRate" : 600,
			"maxSpeed" : 600,
			"fuel" : 10000,
			"maxFuel" : 10000
		},
		"primaryWeapon" : {
			"bulletType" : "light",
			"extraStat" : 1,
			"damage" : 200,
			"speed" : 1000,
			"cooldown" : 0.8,
			"recoil" : 0.01,
			"spread" : 0.01,
			"canShoot": true
		},
		"firingInterval" : 80
	},
	{
		"type":"behemoth",
		"defenseModule" : {
			"health" : 1000,
			"maxHealth" : 800,
			"shield" : 700,
			"maxShield" : 700,
			"shieldCooldown" : 7,
			"shieldRechargeRate" : 50,
			"canRecharge" : false
		},
		"flightModule" : {
			"accelerationRate" : 500,
			"maxSpeed" : 500,
			"fuel" : 10000,
			"maxFuel" : 10000
		},
		"primaryWeapon" : {
			"bulletType" : "rocket",
			"extraStat" : 300,
			"damage" : 400,
			"speed" : 1000,
			"cooldown" : 1.5,
			"recoil" : 1,
			"spread" : 0.01,
			"canShoot": true
		},
		"firingInterval" : 80
	}
]

var weights: PackedFloat32Array = PackedFloat32Array([10, 2, 1, 0.5])

func _ready():
	# Assign random class
	var selfStats = classes[rng.rand_weighted(weights)]
	alienType = selfStats["type"]

	self.defenseModule = selfStats.defenseModule
	self.flightModule = selfStats.flightModule
	self.primaryWeapon = selfStats.primaryWeapon

	# play the correct idle animation
	sprite.play("default" + alienType.capitalize())

	# enable only the collider for this class
	colliderLight.disabled = alienType != "light"
	colliderMedium.disabled = alienType != "medium"
	colliderHeavy.disabled = alienType != "heavy"
	colliderBehemoth.disabled = alienType != "behemoth"

	stopPoint = global_position
	if offender:
		state = "chaseScout"
		firingInterval.start()
	elif defender:
		state = "idle"
	else:
		state = "chaseMonarch"
		firingInterval.start()
	
	healthBar.min_value = 0
	healthBar.max_value = defenseModule.maxHealth
	shieldBar.min_value = 0
	shieldBar.max_value = defenseModule.maxShield
	
	updateBars()
		
func _process(delta):
	if isDead:
		return
	rechargeShield(delta)

func _physics_process(delta):
	if isDead:
		return
	
	if state == "idle":
		if linear_velocity.length() > 1:
			pathfind(stopPoint, "_")
	elif state == "chaseMonarch":
		pathfind(monarchPosition, "monarch")
		bulletSpawnNode.look_at(monarchPosition)
		if primaryWeapon.canShoot and firingInterval.time_left > 0 and global_position.distance_to(monarchPosition) < 2000:
			shoot(primaryWeapon, (global_position.direction_to(monarchPosition)), "alien")
	elif state == "chaseScout":
		pathfind(scoutNode.global_position, "scout")
		bulletSpawnNode.look_at(scoutNode.global_position)
		if primaryWeapon.canShoot and firingInterval.time_left > 0:
			shoot(primaryWeapon, (global_position.direction_to(scoutNode.global_position)), "alien")
	elif state == "dodge":
		dodge(dodgeDirection)
	
	# Rotate sprite to face movement
	if linear_velocity.length() > 0.1:
		sprite.rotation = linear_velocity.angle() + deg_to_rad(90)

func updateBars():
	healthBar.value = defenseModule.health
	shieldBar.value = defenseModule.shield

func death():
	updateBars()
	if isDead:
		return
	isDead = true
	sfxPlayer.stream = deathSFX
	sfxPlayer.pitch_scale = randf_range(0.8,1.2)
	sfxPlayer.play()
	primaryWeapon.canShoot = false
	firingInterval.stop()

	# play destroy animation for this alien type
	sprite.play("destroy" + alienType.capitalize())
	await sprite.animation_finished
	queue_free()

func pathfind(targetPosition: Vector2, targetType: String) -> void:
	if defender:
		return
	
	var stopDistance: float
	match targetType:
		"scout":
			stopDistance = 200
		"monarch":
			stopDistance = 1200
		_:
			stopDistance = 1200  # fallback
	
	if linear_velocity.length() < flightModule.maxSpeed and global_position.distance_to(targetPosition) > stopDistance:
		var dir = global_position.direction_to(targetPosition)
		apply_central_force(dir * flightModule.accelerationRate)

func dodge(targetDirection: Vector2) -> void:
	if linear_velocity.length() <= flightModule.maxSpeed:
		apply_central_force(targetDirection * flightModule.accelerationRate)

func _on_body_entered(body:Node2D) -> void:
	if isDead:
		return
	if body == scoutNode:
		state = "chaseScout"
		firingInterval.start()
		wasChasing = true
	else:
		if !(body == self):
			state = "dodge"
			firingInterval.stop()
			dodgeDirection = -global_position.direction_to(body.global_position)

func _on_body_exited(body:Node2D) -> void:
	if isDead:
		return
	if offender:
		state = "chaseScout"
		firingInterval.start()
		return
	
	if body != scoutNode and wasChasing:
		state = "chaseScout"
		firingInterval.start()
	elif body != scoutNode and !wasChasing:
		if defender:
			state = "idle"
		else: 
			state = "chaseMonarch"
			firingInterval.start()

func _on_firing_interval_timeout() -> void:
	if isDead:
		return
	await get_tree().create_timer(3).timeout
	firingInterval.start()
