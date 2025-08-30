extends Control

@onready var reactorCoreSlots = $"CenterContainer/VerticalSpllit/Main Panel/ReactorPage/ReactorCorePartSlots"
@onready var gameOverBlackScreen = $Overlay2
var scoutNode: MovingBody
var reactorCoreIcon = preload("res://Assets/reactorCoreInventoryIcon.tres")
var emptyIcon = preload("res://Assets/emptyInventoryItem.tres")
var gameFinishedScene = preload("res://Scenes/endCutscene.tscn")
var reactorProgress: int = 0

func _ready():
	scoutNode = get_tree().root.get_node("Game/Scout")
	for reactorCoreButton in reactorCoreSlots.get_children():
		reactorCoreButton.connect("pressed", Callable(self,"on_reactorCorePartButton_pressed").bind(int(reactorCoreButton.name)))

func _input(event):
	if event.is_action_pressed("pause"):
		visible = false
		get_tree().paused = false

func on_reactorCorePartButton_pressed(slotIndex: int):
	if Globals.reactorCorePartSlotsProgress[slotIndex] == "empty" and "reactorCorePart" in scoutNode.inventoryModule.inventory.values():
		reactorCoreSlots.get_child(slotIndex).icon = reactorCoreIcon
		var itemIndex = scoutNode.inventoryModule.inventory.values().find("reactorCorePart")
		scoutNode.inventoryModule.inventory[itemIndex] = "empty"
		scoutNode.inventoryModule.numberOfItems -= 1
		scoutNode.inventoryDisplay.get_child(itemIndex).icon = emptyIcon
		if reactorProgress < 9:
			reactorProgress += 1
		else:
			var tween = create_tween()
			tween.tween_property(gameOverBlackScreen, "modulate:a", 1, 3)
			await tween.finished
			get_tree().change_scene_to_packed(gameFinishedScene)
