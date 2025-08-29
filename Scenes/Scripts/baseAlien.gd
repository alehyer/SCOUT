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
		"defenseModule" : 20,
		"flightModule" : 0.7,
		"primaryWeapon" : 0.7,
		"firingInterval" : 80
	},
	{
		"type":"medium",
		"defenseModule" : 20,
		"flightModule" : 0.7,
		"primaryWeapon" : 0.7,
		"firingInterval" : 80
	},
	{
		"type":"heavy",
		"defenseModule" : 20,
		"flightModule" : 0.7,
		"primaryWeapon" : 0.7,
		"firingInterval" : 80
	},
	{
		"type":"behemoth",
		"defenseModule" : 20,
		"flightModule" : 0.7,
		"primaryWeapon" : 0.7,
		"firingInterval" : 80
	}
]

var weights: PackedFloat32Array = PackedFloat32Array([10, 2, 1, 0.5])

func _ready():
	# Assign random class
	var selfStats = classes[rng.rand_weighted(weights)]
	alienType = selfStats["type"]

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

func death():
	updateBars()
	if isDead:
		return
	isDead = true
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
