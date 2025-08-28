extends Area2D
class_name Item

@export_enum("scrap", "upgradeModule", "reactorCoreShard") var itemType: String #Stackable/UpgradeModule/ReactorCoreShard/FuelCell
@export var itemName: String #name of the item itself (metal scraps/big fuel cell)

static var item = preload("res://Scenes/item.tscn")

static func toInstance(itemDetails: Dictionary, spawnLocation: Vector2) -> Variant:
	var itemInstance = item.instantiate()
	itemInstance.itemType = itemDetails.itemType
	itemInstance.itemName = itemDetails.itemName
	itemInstance.global_position = spawnLocation
	return itemInstance


func toDict() -> Dictionary:
	var selfAsDict = {
		"itemType": self.itemType,
		"itemName": self.itemName
	}
	return selfAsDict
"""
func _init(item: Item):
	self.maxStack = item.maxStack
	self.itemType = item.itemType
	self.itemName = item.itemName
	self.amount = item.amount
"""
func _on_body_entered(body:Node2D) -> void:
	if body.has_method("pickup"):
		body.pickup(self)
