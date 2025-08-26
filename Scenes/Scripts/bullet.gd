extends Area2D

@export var damageAmount: int
@export var speed: float

@onready var ttlTimer: Timer = $TTL

var direction: Vector2 = Vector2.ZERO  # default

func _process(delta):
	position += direction * speed * delta

func onHitDetection(body) -> void:
	if body.has_method("damage"):
		body.damage(damageAmount)
		queue_free()

func _on_ttl_timeout() -> void:
	queue_free()
