extends Area2D

@export var damageAmount: int
@export var speed: float

@onready var ttlTimer: Timer = $TTL
@onready var blastRadius: Area2D = $"Blast Radius"
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sfxPlayer = $SFX

var direction: Vector2 = Vector2.ZERO  # default
var weaponModule
var shooter
var initialSpread: float = 0.1
var type: String = "light"
var extraStat: int = 0
var canMove: bool = true
var origin: String

func _ready():
	if type == "shell":
		var spread = initialSpread
		direction = direction.rotated(-initialSpread * (extraStat / 2))
		while extraStat != 1 :
			weaponModule.bulletType = "light"
			shooter.shoot(weaponModule, direction.rotated(spread), origin)
			spread += initialSpread
			weaponModule.bulletType = "shell"
			extraStat -= 1
		type = "light"
		
func _process(delta):
	if canMove:
		position += direction * speed * delta

func onHitDetection(body) -> void:
	if origin == "player":
		if body.is_in_group("shield"):
			return
		if body.is_in_group("ally"):
			canMove = false
			hitAnim()
			await get_tree().create_timer(0.2).timeout
			queue_free()
			return

	if origin == "alien" and body.is_in_group("alien"):
		return
	
	if body.has_method("damage"):
		if type == "light":
			canMove = false
			body.damage(damageAmount)
			hitAnim()
		elif type == "rail":
			if extraStat > 0:
				extraStat -= 1
				body.damage(damageAmount)
			else:
				canMove = false
				body.damage(damageAmount)
				hitAnim()
		elif type == "rocket":
			sfxPlayer.play()
			canMove = false
			body.damage(damageAmount)
			blastRadius.set_deferred("monitoring", true)
			blastRadius.set_deferred("monitorable", true)
			await get_tree().create_timer(0.1).timeout
			hitAnim()


func hitAnim():
	if type != "rocket":
		sprite.play("bulletHit")
	else:
		sprite.scale = Vector2(11,11)
		sprite.play("explosion")
	await sprite.animation_finished
	queue_free()

func _on_ttl_timeout() -> void:
	queue_free()

func _on_blast_radius_body_entered(body:Node2D) -> void:
	if body.is_in_group("player") and origin == "player":
		return
	else:
		if body.has_method("damage"):
			body.damage(extraStat)
