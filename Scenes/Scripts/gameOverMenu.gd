extends Control

@onready var blackScreen: ColorRect = $Overlay2
var mainMenuScene = preload("res://Scenes/mainMenu.tscn")
var tween: Tween

func _on_restart_pressed() -> void:
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 1, 1)
	await tween.finished
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 1, 1)
	await tween.finished
	get_tree().paused = false
	get_tree().change_scene_to_packed(mainMenuScene)

