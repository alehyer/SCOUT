extends Area2D

@export var damageAmount: int
@export var speed: float

@onready var ttlTimer: Timer = $TTL
@onready var blastRadius: Area2D = $"Blast Radius"

var direction: Vector2 = Vector2.ZERO  # default
var type: String = "light"
var extraStat: int = 0

func _ready():
	if type == "shell":
		print("shotgun stuff")
		type = "light"

func _process(delta):
	position += direction * speed * delta

func onHitDetection(body) -> void:
	if type == "light":
		if body.has_method("damage"):
			body.damage(damageAmount)
			queue_free()
	elif type == "rail":
		if extraStat != 0:
			extraStat -= 1
			if body.has_method("damage"):
				body.damage(damageAmount)
		else:
			queue_free()
	elif type == "rocket":
		if body.has_method("damage"):
			body.damage(damageAmount)
			blastRadius.set_deferred("monitoring", true)
			blastRadius.set_deferred("monitorable", true)


func _on_ttl_timeout() -> void:
	queue_free()

func _on_blast_radius_body_entered(body:Node2D) -> void:
	print(body)
	if body.has_method("damage"):
		body.damage(extraStat)
	
	queue_free()
