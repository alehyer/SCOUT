extends Control

@onready var blackScreen: ColorRect = $Overlay2
var mainMenuScene
var tween: Tween
@onready var sfxPlayer = $SFX

func _ready():
	mainMenuScene = load("res://Scenes/mainMenu.tscn")

func _on_restart_pressed() -> void:
	sfxPlayer.play()
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 1, 1)
	await tween.finished
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	sfxPlayer.play()
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 1, 1)
	await tween.finished
	get_tree().paused = false
	get_tree().change_scene_to_packed(mainMenuScene)

