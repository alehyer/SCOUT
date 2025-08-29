extends Area2D
class_name Item

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var scout: RigidBody2D = $"../Scout"

@export_enum("scrap", "reactorCoreShard") var itemType: String #Stackable/UpgradeModule/ReactorCoreShard/FuelCell

static var item = preload("res://Scenes/item.tscn")

static func toInstance(itemType: String, spawnLocation: Vector2) -> Variant:
	var itemInstance = item.instantiate()
	itemInstance.itemType = itemType
	itemInstance.global_position = spawnLocation
	return itemInstance

func _on_body_entered(body:Node2D) -> void:
	if body.has_method("pickup"):
		body.pickup(self)

func _on_ttl_timeout() -> void:
	if global_position.distance_to(scout.global_position) > 1000:
		queue_free()
