extends Area2D

@export var maxShield: int
@export var regenRate: float
@export var cooldownTime: float

var shield: float
var canRegen: bool = false
var canAbsorb: bool = true

@onready var monarch = get_parent()
@onready var shieldBar = $ShieldBarNode/ShieldBar
@onready var cooldownTimer: Timer = Timer.new()


func _ready():

	# Initializing values based on defense module
	maxShield = monarch.defenseModule.maxShield
	regenRate = monarch.defenseModule.shieldRechargeRate
	cooldownTime = monarch.defenseModule.shieldCooldown

	shield = maxShield
	updateShieldBar()
	
	# Cooldown timer node
	cooldownTimer.one_shot = true
	cooldownTimer.wait_time = cooldownTime
	cooldownTimer.connect("timeout", Callable(self, "_onCooldownTimeout"))
	add_child(cooldownTimer)

func _process(delta):
	# Gradual regen every frame
	if canRegen and shield < maxShield:
		shield += regenRate * delta
		if shield > maxShield:
			shield = maxShield
		updateShieldBar()
	
	# Update canAbsorb every frame
	canAbsorb = shield > 0

	# Disable monitoring if shield is empty
	if shield <= 0:
		monitoring = false
		monitorable = false
	else:
		monitoring = true
		monitorable = true

func damage(damageValue: int):
	shield -= damageValue
	if shield < 0:
		shield = 0
	updateShieldBar()
	
	# Disable sheild regen and start cooldown timer
	canRegen = false
	cooldownTimer.start()

# Update shield bar with new values
func updateShieldBar():
	shieldBar.value = shield

# Callback after timeout signal
func _onCooldownTimeout():
	canRegen = true
