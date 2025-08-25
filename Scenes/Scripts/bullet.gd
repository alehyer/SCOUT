extends Area2D

@export var damageAmount: int = 1000
@export var speed: float = 100.0  # pixels per second
var direction: Vector2 = Vector2.LEFT  # default

func _ready():
	connect("body_entered", Callable(self, "_on_hit"))

func _process(delta):
	position += direction * speed * delta

func _on_hit(body):
	print("Hit:", body.name)
	if body.has_method("damage"):
		body.damage(damageAmount)
	queue_free()