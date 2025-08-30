extends Node2D

@onready var monarch: Node2D = $monarch
@onready var scout: RigidBody2D = $Scout

var alien_scene: PackedScene = preload("res://Scenes/baseAlien.tscn")  # Replace with your alien path
var gameScene: PackedScene = preload("res://Scenes/game.tscn")

func _ready():
	# Start the cutscene timer
	await get_tree().create_timer(17.0).timeout
	spawn_aliens_around_monarch(30, 500)
	scout.set_process(false)
	scout.set_physics_process(false)

func spawn_aliens_around_monarch(count: int, radius: float) -> void:
	for i in count:
		var angle = TAU * i / count  # evenly spaced around the circle
		var alien_instance = alien_scene.instantiate()
		add_child(alien_instance)
		# position in a circle around monarch
		alien_instance.global_position = monarch.global_position + Vector2(cos(angle), sin(angle)) * radius
		alien_instance.healthBar.visible = false
		alien_instance.shieldBar.visible = false
		alien_instance.look_at(monarch.global_position)
		alien_instance.rotation += deg_to_rad(90)
		alien_instance.primaryWeapon = alien_instance.primaryWeapon.duplicate(true)
		alien_instance.primaryWeapon.damage = 0

func _on_animation_player_animation_finished(anim_name:StringName) -> void:
	get_tree().change_scene_to_packed(gameScene)
