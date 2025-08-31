extends Node2D

@onready var scout = $Scout
@onready var blackScreen = $UI/ColorRect
@onready var sfxPlayer = $SFX

var initialCutscene = preload("res://Scenes/startCutscene.tscn")
var gameSceneFile 
var tween: Tween

func _ready() -> void:
	gameSceneFile = load("res://Scenes/game.tscn")
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 0, 1)

func _process(delta: float) -> void:
	scout.position += Vector2(400*delta, 0)

func _on_start_pressed() -> void:
	sfxPlayer.play()
	tween = create_tween()
	tween.tween_property(blackScreen, "modulate:a", 1, 1)
	await tween.finished
	if !Globals.initialCutscenePlayed:
		get_tree().change_scene_to_packed(initialCutscene)
	else:
		get_tree().change_scene_to_packed(gameSceneFile)
