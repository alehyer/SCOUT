extends Node2D


@onready var speedLabel = $SpeedLabel
@onready var shieldLabel = $ShieldLabel
@onready var shieldCooldownLabel = $ShieldCooldownLabel
@onready var healthLabel = $HealthLabel
@onready var fuelLabel = $FuelLabel
@onready var scout = $Scout

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	speedLabel.text = "Speed: " + str(roundf(scout.linear_velocity.length()))
	healthLabel.text = "Health: " + str(roundf(scout.defenseModule.health))
	shieldLabel.text = "Shield: " + str(roundf(scout.defenseModule.shield))
	shieldCooldownLabel.text = "Cooldown: " + str(roundf(scout.shieldCooldownTimer.time_left))
	fuelLabel.text = "Fuel: " + str(roundf(scout.flightModule.fuel))
