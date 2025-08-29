extends Node2D

@onready var scout: RigidBody2D = $Scout

func _ready():
	scout.set_process(false)
	scout.set_physics_process(false)
