extends Node2D

@onready var scout = $Scout
@onready var blackScreen = $UI/ColorRect
var initialCutscene = preload("res://Scenes/startCutscene.tscn")
var tween: Tween

func _ready() -> void:
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 0, 1)

func _process(delta: float) -> void:
	scout.position += Vector2(400*delta, 0)

func _on_start_pressed() -> void:
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 1, 1)
	await tween.finished
	get_tree().change_scene_to_packed(initialCutscene)

func _on_how_to_play_pressed() -> void:
	pass # Replace with function body.