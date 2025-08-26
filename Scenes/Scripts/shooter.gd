extends Node2D

@export var bulletScene: PackedScene = preload("res://Scenes/bullet.tscn")
@export var shootInterval: float = 0.5
@export var bulletSpeed: float = 600.0
@export var shootDirection: Vector2 = Vector2.LEFT

func _ready():
    # start firing loop
    shootLoop()

func shootLoop() -> void:
    while true:
        shoot()
        await get_tree().create_timer(shootInterval).timeout

func shoot():
    if not bulletScene:
        return

    var bullet = bulletScene.instantiate()
    bullet.position = global_position
    bullet.direction = shootDirection.normalized()
    bullet.speed = bulletSpeed

    get_tree().current_scene.add_child.call_deferred(bullet)