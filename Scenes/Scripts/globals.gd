extends Node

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
			"maxHealth" : 1000000,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
		"defaultFlight" : {
			"accelerationRate" : 305,
			"maxSpeed" : 305,
			"fuel" : 1,
			"maxFuel" : 1000
		},
		"defaultInventory" : 3,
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
			"health" : 100,
			"maxHealth" : 100,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
		"plasmaDefenseModule" : {
			"health" : 100,
			"maxHealth" : 100,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
		"ionicDefenseModule" : {
			"health" : 100,
			"maxHealth" : 100,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
		"antiMatterDefenseModule" : {
			"health" : 100,
			"maxHealth" : 100,
			"shield" : 100,
			"maxShield" : 100,
			"shieldCooldown" : 5,
			"shieldRechargeRate" : 10,
			"canRecharge" : false
		},
	#flight modules
		"hydrogenFlightModule" : {
			"accelerationRate" : 305,
			"maxSpeed" : 305,
			"fuel" : 100,
			"maxFuel" : 1000
		},
		"pulsarFlightModule" : {
			"accelerationRate" : 305,
			"maxSpeed" : 305,
			"fuel" : 100,
			"maxFuel" : 1000
		},
		"warpFlightModule" : {
			"accelerationRate" : 305,
			"maxSpeed" : 305,
			"fuel" : 100,
			"maxFuel" : 1000
		},
	#inventory modules
		"collector" : 6,
		"hoarder" : 9,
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
			"extraStat" : 5,
			"damage" : 50,
			"speed" : 800,
			"cooldown" : 1.5,
			"recoil" : 0.1,
			"spread" : 0.1,
			"canShoot": true
		}, 
		"blaster" : {
			"bulletType" : "rocket",
			"extraStat" : 500,
			"damage" : 500,
			"speed" : 800,
			"cooldown" : 3,
			"recoil" : 0.8,
			"spread" : 0.1,
			"canShoot": true
		}, 
		"railgun" : {
			"bulletType" : "rail",
			"extraStat" : 3,
			"damage" : 50,
			"speed" : 3000,
			"cooldown" : 1.5,
			"recoil" : 1,
			"spread" : 0,
			"canShoot": true
		}, 
		"minigun" : {
			"bulletType" : "light",
			"extraStat" : 1,
			"damage" : 50,
			"speed" : 800,
			"cooldown" : 0.01,
			"recoil" : 0.01,
			"spread" : 0.1,
			"canShoot": true
		}

}
