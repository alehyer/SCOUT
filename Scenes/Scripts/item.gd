extends Area2D
class_name Item

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var scout: RigidBody2D = $"../Scout"

@export_enum("metalScrap", "reactorCorePart") var itemType: String

static var item = preload("res://Scenes/item.tscn")

func _ready():
	match itemType:
		"metalScrap":
			sprite.play("metalScrap")
		"reactorCorePart":
			sprite.play("reactorCorePart")

static func toInstance(itemType: String, spawnLocation: Vector2) -> Variant:
	var itemInstance = item.instantiate()
	itemInstance.itemType = itemType
	itemInstance.global_position = spawnLocation
	return itemInstance

func _on_body_entered(body:Node2D) -> void:
	if body.has_method("pickup"):
		body.pickup(self)

func _on_ttl_timeout() -> void:
	if global_position.distance_to(scout.global_position) > 1000 and itemType == "metalScrap":
		queue_free()
