extends RigidBody2D

@onready var sprite = $Sprite

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var classes = [
	{
		"type":"light",
		"health" : 20,
		"scale" : 0.7,
		"maxSpeed" : 80
	},
	{
		"type":"medium",
		"health" : 50,
		"scale" : 1.3,
		"maxSpeed" : 40
	},
	{
		"type":"heavy",
		"health" : 120,
		"scale" : 2.5,
		"maxSpeed" : 25
	},
	{
		"type":"behemoth",
		"health" : 300,
		"scale" : 4,
		"maxSpeed" : 15
	}
]

var health

var weights = PackedFloat32Array([10, 2, 1, 0.5])

func _ready() -> void:
	var selfStats = classes[rng.rand_weighted(weights)]
	health = selfStats.health
	mass = mass * selfStats.scale
	for nodes in get_children():
		nodes.scale *= selfStats.scale
	var speed = Vector2(randi_range(-selfStats.maxSpeed,selfStats.maxSpeed),randi_range(-selfStats.maxSpeed,selfStats.maxSpeed)).limit_length(selfStats.maxSpeed)
	apply_central_impulse(speed)

func damage(damageAmount):
	if damageAmount < health:
		health -= damageAmount
	else:
		queue_free()
