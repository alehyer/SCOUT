extends Node2D

@export var maxHealth: int = 1000
var health: int
var isDestroyed: bool = false

@onready var healthBar = $healthBarNode/healthBar
@onready var shield = $ShieldHitBox

func _ready():
    health = maxHealth
    updateHealthBar()

func damage(damageValue: int):
    if isDestroyed: return

    # First apply damage to the shield
    if shield.canAbsorb:
        shield.damage(damageValue)
        return

    # If shield can't absorb, apply to health
    health -= damageValue
    if health < 0:
        health = 0
    updateHealthBar()

    if health <= 0:
        destroy()

func repair(repairValue: int):
    if isDestroyed: return
    
    health += repairValue
    if health > maxHealth:
        health = maxHealth
    updateHealthBar()

func updateHealthBar():
    healthBar.value = health

func destroy():
    isDestroyed = true
