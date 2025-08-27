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

@onready var firingInterval: Timer = $"Firing Interval"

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
	#assigning random classes to aliens
	var selfStats = classes[rng.rand_weighted(weights)]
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
	rechargeShield(delta)

func _physics_process(delta):
	
	if state == "idle":
		if linear_velocity.length() > 1:
			pathfind(stopPoint)
	elif state == "chaseMonarch":
		pathfind(monarchPosition)
		bulletSpawnNode.look_at(monarchPosition)
		if primaryWeapon.canShoot and firingInterval.time_left > 0 and global_position.distance_to(monarchPosition) < 1000:
			shoot(primaryWeapon, (global_position.direction_to(monarchPosition)), "alien")
	elif state == "chaseScout":
		pathfind(scoutNode.global_position)
		bulletSpawnNode.look_at(scoutNode.global_position)
		if primaryWeapon.canShoot and firingInterval.time_left > 0:
			shoot(primaryWeapon, (global_position.direction_to(scoutNode.global_position)), "alien")
	elif state == "dodge":
		dodge(dodgeDirection)

func death():
	queue_free()

func pathfind(targetPosition: Vector2) -> void:
	if linear_velocity.length() <= flightModule.maxSpeed and (global_position.distance_to(targetPosition) > 400):
		apply_central_force(global_position.direction_to(targetPosition) * flightModule.accelerationRate)

func dodge(targetDirection: Vector2) -> void:
	if linear_velocity.length() <= flightModule.maxSpeed:
		apply_central_force(targetDirection * flightModule.accelerationRate)

func _on_body_entered(body:Node2D) -> void:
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
	await get_tree().create_timer(3).timeout
	firingInterval.start()
