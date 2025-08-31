extends Control

@onready var blackScreen: ColorRect = $Overlay2
var mainMenuScene = preload("res://Scenes/mainMenu.tscn")
var tween: Tween
@onready var sfxPlayer = $SFX

func _on_resume_pressed() -> void:
    sfxPlayer.play()
    tween = create_tween()
    tween.tween_property(self, "modulate:a", 0, 0.1)
    await tween.finished
    visible = false
    get_tree().paused = false

func _on_quit_pressed() -> void:
    sfxPlayer.play()
    tween = create_tween()
    tween.tween_property(blackScreen, "modulate:a", 1, 1)
    await tween.finished
    get_tree().paused = false
    get_tree().change_scene_to_packed(mainMenuScene)
