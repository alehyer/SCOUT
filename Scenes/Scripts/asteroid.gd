extends RigidBody2D

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var item = preload("res://Scenes/item.tscn")
@onready var scout: RigidBody2D = $"../Scout"

var is_destroyed: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var classes: Array = [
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

var health: float

var weights: PackedFloat32Array = PackedFloat32Array([10, 2, 1, 0.5])

func _ready() -> void:
	item = load("res://Scenes/item.tscn")
	#randomly selecting a class and assigning its stats to self
	var selfStats = classes[rng.rand_weighted(weights)]
	health = selfStats.health
	mass = mass * selfStats.scale
	sprite.play("defaultAsteroid")
	for nodes in get_children():
		if nodes is not Timer:
			nodes.scale *= selfStats.scale
	var speed = Vector2(randi_range(-selfStats.maxSpeed,selfStats.maxSpeed),randi_range(-selfStats.maxSpeed,selfStats.maxSpeed)).limit_length(selfStats.maxSpeed)
	apply_central_impulse(speed)

func spawnItem(droppedItem: String, droppedLocation):
	if randf_range(0, 1) >= 0.95:
		var itemInstance = Item.toInstance(droppedItem, droppedLocation)
		get_tree().root.get_node("Game").add_child(itemInstance)
		itemInstance.sprite.play("metalScrap")

func damage(damageAmount) -> void:
	if damageAmount < health:
		health -= damageAmount
	else:
		death()

func death():
	if is_destroyed:
		return
	
	is_destroyed = true
	sprite.play("destroyAsteroid")
	await sprite.animation_finished
	spawnItem("metalScrap",global_position)
	queue_free()

func _on_ttl_timeout() -> void:
	if global_position.distance_to(scout.global_position) > 1000:
		queue_free()
