extends Node

var initialCutscenePlayed: bool = false

var currentRiskRank:int = 0
var emptyRank: Texture2D = preload("res://Assets/emptyRank.png")
var cRank: Texture2D = preload("res://Assets/CRank.png")
var bRank: Texture2D = preload("res://Assets/BRank.png")
var aRank: Texture2D = preload("res://Assets/ARank.png")
var sRank: Texture2D = preload("res://Assets/SRank.png")
var ssRank: Texture2D = preload("res://Assets/SSRank.png")
var sssRank: Texture2D = preload("res://Assets/SSSRank.png")
var rankTextures: Array
var riskCoinCount: Array = [
	0, #C Coins
	0, #B Coins
	0, #A Coins
	0, #S Coins
	0, #SS Coins
	0, #SSS Coins
]

var secondarySlotPurchased: bool = false
var gunsUnlocked: Array = [
	true, #smg
	false, #shotgun
	false, #railgun
	false, #blaster
	false #minigun
]

var reactorCorePartSlotsProgress = {
		0 : "empty",
		1 : "empty",
		2 : "empty",
		3 : "empty",
		4 : "empty",
		5 : "empty",
		6 : "empty",
		7 : "empty",
		8 : "empty",
		9 : "empty"
	}

func _ready():
	rankTextures.append(emptyRank)
	rankTextures.append(cRank)
	rankTextures.append(bRank)
	rankTextures.append(aRank)
	rankTextures.append(sRank)
	rankTextures.append(ssRank)
	rankTextures.append(sssRank)

var upgradeModules: Dictionary = {
	#default modules
		"defaultDefense" : {
			"health" : 100,
			"maxHealth" : 10000,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 7,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
		"defaultFlight" : {
			"accelerationRate" : 305,
			"maxSpeed" : 305,
			"fuel" : 200,
			"maxFuel" : 200
		},
		"defaultInventory" : 4,
		"defaultPrimary" : {
			"bulletType" : "light",
			"extraStat" : 1,
			"damage" : 50,
			"speed" : 1000,
			"cooldown" : 0.2,
			"recoil" : 0,
			"spread" : 0.01,
			"canShoot": true
		}, 
		"defaultSecondary" : {
			"bulletType" : "light",
			"extraStat" : 0,
			"damage" : 0,
			"speed" : 0,
			"cooldown" : 0.0,
			"recoil" : 0,
			"spread" : 0.0,
			"canShoot": false
		},
	#defense modules
		"titaniumDefenseModule" : {
			"health" : 200,
			"maxHealth" : 200,
			"shield" : 200,
			"maxShield" : 200,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 15,
			"canRecharge" : false
		},
		"plasmaDefenseModule" : {
			"health" : 300,
			"maxHealth" : 300,
			"shield" : 300,
			"maxShield" : 300,
			"shieldCooldown" : 4.5,
			"shieldRechargeRate" : 25,
			"canRecharge" : false
		},
		"ionicDefenseModule" : {
			"health" : 400,
			"maxHealth" : 400,
			"shield" : 400,
			"maxShield" : 400,
			"shieldCooldown" : 4,
			"shieldRechargeRate" : 30,
			"canRecharge" : false
		},
		"atomicDefenseModule" : {
			"health" : 500,
			"maxHealth" : 500,
			"shield" : 500,
			"maxShield" : 500,
			"shieldCooldown" : 3,
			"shieldRechargeRate" : 45,
			"canRecharge" : false
		},
	#flight modules
		"hydrogenFlightModule" : {
			"accelerationRate" : 500,
			"maxSpeed" : 455,
			"fuel" : 200,
			"maxFuel" : 200
		},
		"pulsarFlightModule" : {
			"accelerationRate" : 700,
			"maxSpeed" : 505,
			"fuel" : 200,
			"maxFuel" : 200
		},
		"warpFlightModule" : {
			"accelerationRate" : 1000,
			"maxSpeed" : 805,
			"fuel" : 200,
			"maxFuel" : 200
		},
	#weapon modules
		"smg" : {
			"bulletType" : "light",
			"extraStat" : 1,
			"damage" : 50,
			"speed" : 1000,
			"cooldown" : 0.2,
			"recoil" : 0.05,
			"spread" : 0,
			"canShoot": true
		}, 
		"shotgun" : {
			"bulletType" : "shell",
			"extraStat" : 7,
			"damage" : 80,
			"speed" : 800,
			"cooldown" : 1.5,
			"recoil" : 0.1,
			"spread" : 0.1,
			"canShoot": true
		}, 
		"blaster" : {
			"bulletType" : "rocket",
			"extraStat" : 250,
			"damage" : 200,
			"speed" : 800,
			"cooldown" : 3,
			"recoil" : 0.8,
			"spread" : 0.1,
			"canShoot": true
		}, 
		"railgun" : {
			"bulletType" : "rail",
			"extraStat" : 3,
			"damage" : 180,
			"speed" : 3000,
			"cooldown" : 1,
			"recoil" : 1,
			"spread" : 0,
			"canShoot": true
		}, 
		"minigun" : {
			"bulletType" : "light",
			"extraStat" : 1,
			"damage" : 10,
			"speed" : 800,
			"cooldown" : 0.01,
			"recoil" : 0.01,
			"spread" : 0.1,
			"canShoot": true
		}

}
