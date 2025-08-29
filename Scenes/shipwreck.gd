extends Area2D

var visited: bool = false

func _ready() -> void:
	z_index = -1

func spawnItem(droppedItem: String, droppedLocation: Vector2) -> void:
	var itemInstance = Item.toInstance(droppedItem, droppedLocation)
	get_tree().root.get_node("Game").add_child(itemInstance)
	itemInstance.sprite.play("reactorCorePart")

func _on_body_entered(body: Node) -> void:
	if body.name == "Scout":
		visited = true
