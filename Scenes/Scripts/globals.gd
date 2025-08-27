extends Node

var upgradeModules: Dictionary = {
    #default modules
		"defaultDefense" : {
            "health" : 100,
            "maxHealth" : 100,
            "shield" : 100,
            "maxShield" : 100,
            "shieldCooldown" : 5,
            "shieldRechargeRate" : 10,
            "canRecharge" : false
        },
		"defaultFlight" : {
            "accelerationRate" : 305,
            "maxSpeed" : 305,
            "fuel" : 100,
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