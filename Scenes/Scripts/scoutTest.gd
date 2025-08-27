extends Node2D


@onready var speedLabel: Label = $CanvasLayer/SpeedLabel
@onready var shieldLabel: Label = $CanvasLayer/ShieldLabel
@onready var shieldCooldownLabel: Label = $CanvasLayer/ShieldCooldownLabel
@onready var healthLabel: Label = $CanvasLayer/HealthLabel
@onready var fuelLabel: Label = $CanvasLayer/FuelLabel
@onready var scout: MovingBody = $Scout
@onready var monarch: StaticBody2D = $"Fake Monarch"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#assigning scout as scoutNode for each alien (used in chase AI)
	for nodes in get_children():
		if nodes.is_in_group("alien"):
			nodes.scoutNode = scout
			nodes.monarchPosition = monarch.global_position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	speedLabel.text = "Speed: " + str(roundf(scout.linear_velocity.length()))
	healthLabel.text = "Health: " + str(roundf(scout.defenseModule.health))
	shieldLabel.text = "Shield: " + str(roundf(scout.defenseModule.shield))
	shieldCooldownLabel.text = "Cooldown: " + str(roundf(scout.shieldCooldownTimer.time_left))
	fuelLabel.text = "Fuel: " + str(roundf(scout.flightModule.fuel))
