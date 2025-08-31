extends Control

@onready var reactorCoreSlots = $"CenterContainer/VerticalSpllit/Main Panel/ReactorPage/ReactorCorePartSlots"
@onready var dockPanels = $"CenterContainer/VerticalSpllit/Main Panel"
@onready var gameOverBlackScreen = $Overlay2
@onready var coinCounters = $"CenterContainer/VerticalSpllit/CoinsMargin/Coin View"
@onready var sfxPlayer = $SFX
var currentTab: String = "ReactorPage"
var currentTabNode

var scoutNode: MovingBody
var monarchNode: StaticBody2D
var reactorCoreIcon
var emptyIcon
var gameFinishedScene

var reactorProgress: int = 0

func _ready():
	reactorCoreIcon = load("res://Assets/reactorCoreInventoryIcon.tres")
	emptyIcon = load("res://Assets/emptyInventoryItem.tres")
	gameFinishedScene = load("res://Scenes/endCutscene.tscn")
	currentTabNode = dockPanels.get_node(currentTab)
	currentTabNode.visible = true
	scoutNode = get_tree().root.get_node("Game/Scout")
	monarchNode = get_tree().root.get_node("Game/Monarch")
	for reactorCoreButton in reactorCoreSlots.get_children():
		reactorCoreButton.connect("pressed", Callable(self,"on_reactorCorePartButton_pressed").bind(int(reactorCoreButton.name)))

func _process(_delta):
	var coinCountLabels = get_tree().get_nodes_in_group("coinCountLabels")
	for countLabel in coinCountLabels:
		match countLabel.name:
			"CCoinCount":
				countLabel.text = str(Globals.riskCoinCount[0])
			"BCoinCount":
				countLabel.text = str(Globals.riskCoinCount[1])
			"ACoinCount":
				countLabel.text = str(Globals.riskCoinCount[2])
			"SCoinCount":
				countLabel.text = str(Globals.riskCoinCount[3])
			"SSCoinCount":
				countLabel.text = str(Globals.riskCoinCount[4])
			"SSSCoinCount":
				countLabel.text = str(Globals.riskCoinCount[5])
	


func on_reactorCorePartButton_pressed(slotIndex: int):
	sfxPlayer.play()
	if Globals.reactorCorePartSlotsProgress[slotIndex] == "empty" and "reactorCorePart" in scoutNode.inventoryModule.inventory.values():
		reactorCoreSlots.get_child(slotIndex).icon = reactorCoreIcon
		var itemIndex = scoutNode.inventoryModule.inventory.values().find("reactorCorePart")
		scoutNode.inventoryModule.inventory[itemIndex] = "empty"
		scoutNode.inventoryModule.numberOfItems -= 1
		scoutNode.inventoryDisplay.get_child(itemIndex).icon = emptyIcon
		if reactorProgress < 9:
			reactorProgress += 1
		else:
			var tween = create_tween()
			tween.tween_property(gameOverBlackScreen, "modulate:a", 1, 3)
			await tween.finished
			get_tree().paused = false
			get_tree().change_scene_to_packed(gameFinishedScene)

func _on_tab_pressed() -> void:
	sfxPlayer.play()
	var currentTabArray = get_tree().get_nodes_in_group("dockTabs")
	for panel in dockPanels.get_children():
		panel.visible = false
	for tab in currentTabArray:
		if tab.button_pressed:
			currentTab = tab.name+"Page"
			currentTabNode = dockPanels.get_node(currentTab)
			currentTabNode.visible = true
			updateTab()
			return

func on_primary_equip_pressed() -> void:
	sfxPlayer.play()
	var currentPrimaryArray = get_tree().get_nodes_in_group("primaryEquipButtons")
	for primaryButton in currentPrimaryArray:
		if primaryButton.button_pressed:
			var gunName: String = primaryButton.name.split("Primary")[0]
			scoutNode.inventoryModule.equippedModules["equippedPrimaryWeapon"] = gunName
			scoutNode.primaryWeapon = Globals.upgradeModules[gunName]

func on_secondary_equip_pressed() -> void:
	sfxPlayer.play()
	var currentSecondaryArray = get_tree().get_nodes_in_group("secondaryEquipButtons")
	for secondaryButton in currentSecondaryArray:
		if secondaryButton.button_pressed:
			var gunName: String = secondaryButton.name.split("Secondary")[0]
			scoutNode.inventoryModule.equippedModules["equippedSecondaryWeapon"] = gunName
			scoutNode.secondaryWeapon = Globals.upgradeModules[gunName]

func _on_undock_pressed() -> void:
	sfxPlayer.play()
	currentTabNode.visible = false
	currentTab = "ReactorPage"
	currentTabNode = dockPanels.get_node(currentTab)
	currentTabNode.visible = true
	get_tree().paused = false
	hide()

func on_purchase_pressed(rankPrice: int, purchaseItem: String = ""):
	sfxPlayer.play()
	if rankPrice == 10: #metalScrap purchase handling
		if "metalScrap" in scoutNode.inventoryModule.inventory.values():
			purchase(purchaseItem)
			var deletePos = scoutNode.inventoryModule.inventory.values().find("metalScrap")
			scoutNode.inventoryModule.inventory[scoutNode.inventoryModule.inventory.keys()[deletePos]] = "empty"
			scoutNode.inventoryDisplay.get_child(deletePos).icon = emptyIcon
			scoutNode.inventoryModule.numberOfItems -= 1
			updateTab(rankPrice)
	else:
		if Globals.riskCoinCount[rankPrice] > 0:
			purchase(purchaseItem)
			Globals.riskCoinCount[rankPrice] -= 1
			updateTab(rankPrice)

func updateTab(rankPrice:int = 0):
	match currentTab:
		"ReactorPage":
			pass
		"HealsPage":
			if "metalScrap" in scoutNode.inventoryModule.inventory.values():
				currentTabNode.get_node("HFlowContainer/healMonarch/Purchase").disabled = false
				currentTabNode.get_node("HFlowContainer/healTurrets/Purchase").disabled = false
			else:
				currentTabNode.get_node("HFlowContainer/healMonarch/Purchase").disabled = true
				currentTabNode.get_node("HFlowContainer/healTurrets/Purchase").disabled = true
			if rankPrice != 10:
				if Globals.riskCoinCount[rankPrice] == 0:
					currentTabNode.get_node("HFlowContainer/upgradeMonarch/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/upgradeTurrets/Purchase").disabled = true
				else:
					currentTabNode.get_node("HFlowContainer/upgradeMonarch/Purchase").disabled = false
					currentTabNode.get_node("HFlowContainer/upgradeTurrets/Purchase").disabled = false
		"DefencePage":
			match rankPrice:
				1:
					currentTabNode.get_node("HFlowContainer/titanium/Purchase").disabled = true
				2:
					currentTabNode.get_node("HFlowContainer/titanium/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/plasma/Purchase").disabled = true
				3:
					currentTabNode.get_node("HFlowContainer/titanium/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/plasma/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/ionic/Purchase").disabled = true
				4:
					currentTabNode.get_node("HFlowContainer/titanium/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/plasma/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/ionic/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/atomic/Purchase").disabled = true
		"WeaponsPage":
			var iterator = 0
			for gun in currentTabNode.get_node("HFlowContainer").get_children():
				if Globals.gunsUnlocked[iterator]:
					gun.get_child(2).disabled = false
				iterator += 1
			iterator = 0
			for gun in currentTabNode.get_node("HFlowContainer").get_children():
				if Globals.gunsUnlocked[iterator] and Globals.secondarySlotPurchased:
					gun.get_child(3).disabled = false
				iterator += 1

			match rankPrice:
				1:
					currentTabNode.get_node("SecondaryPurchase").disabled = true
				2:
					currentTabNode.get_node("HFlowContainer/Gun2/Purchase").disabled = true
				3:
					currentTabNode.get_node("HFlowContainer/Gun3/Purchase").disabled = true
				4:
					currentTabNode.get_node("HFlowContainer/Gun4/Purchase").disabled = true
				5:
					currentTabNode.get_node("HFlowContainer/Gun5/Purchase").disabled = true
		"FlightPage":
			match rankPrice:
				3:
					currentTabNode.get_node("HFlowContainer/hydrogen/Purchase").disabled = true
				4:
					currentTabNode.get_node("HFlowContainer/hydrogen/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/pulsar/Purchase").disabled = true
				5:
					currentTabNode.get_node("HFlowContainer/hydrogen/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/pulsar/Purchase").disabled = true
					currentTabNode.get_node("HFlowContainer/warp/Purchase").disabled = true

func purchase(purchaseItem: String):
	match purchaseItem:
		"secondarySlot":
			Globals.secondarySlotPurchased = true
		"shotgun":
			Globals.gunsUnlocked[1] = true
		"railgun":
			Globals.gunsUnlocked[2] = true
		"blaster":
			Globals.gunsUnlocked[3] = true
		"minigun":
			Globals.gunsUnlocked[4] = true
		"healMonarch":
			if monarchNode.health < monarchNode.defenseModule.maxHealth:
				monarchNode.repair(monarchNode.defenseModule.maxHealth*0.25)
		"healTurrets":
			for turret in monarchNode.turretArray:
				turret.repair(monarchNode.defenseModule.maxTurretHealth)
				turret.updateHealthBar()
		"upgradeMonarch":
			for defenseStat in monarchNode.defenseModule.keys():
				if defenseStat == "maxTurretHealth":
					return
				elif defenseStat != "shieldCooldown":
					monarchNode.defenseModule[defenseStat] *= 1.1
				else:
					monarchNode.defenseModule[defenseStat] *= 0.9
		"upgradeTurrets":
			for turret in monarchNode.turretArray:
				turret.damageValue *= 1.1
				turret.damageTimer.wait_time *= 0.9
				turret.maxHealth *= 1.1
		"titaniumDefenseModule":
			scoutNode.inventoryModule.equippedModules["equippedDefense"] = "titaniumDefenseModule"
			scoutNode.defenseModule = Globals.upgradeModules["titaniumDefenseModule"]
			scoutNode.defenseModule.shield = scoutNode.defenseModule.maxShield
			scoutNode.defenseModule.health = scoutNode.defenseModule.maxHealth
		"plasmaDefenseModule":
			scoutNode.inventoryModule.equippedModules["equippedDefense"] = "plasmaDefenseModule"
			scoutNode.defenseModule = Globals.upgradeModules["plasmaDefenseModule"]
			scoutNode.defenseModule.shield = scoutNode.defenseModule.maxShield
			scoutNode.defenseModule.health = scoutNode.defenseModule.maxHealth
		"ionicDefenseModule":
			scoutNode.inventoryModule.equippedModules["equippedDefense"] = "ionicDefenseModule"
			scoutNode.defenseModule = Globals.upgradeModules["ionicDefenseModule"]
			scoutNode.defenseModule.shield = scoutNode.defenseModule.maxShield
			scoutNode.defenseModule.health = scoutNode.defenseModule.maxHealth
		"atomicDefenseModule":
			scoutNode.inventoryModule.equippedModules["equippedDefense"] = "atomicDefenseModule"
			scoutNode.defenseModule = Globals.upgradeModules["atomicDefenseModule"]
			scoutNode.defenseModule.shield = scoutNode.defenseModule.maxShield
			scoutNode.defenseModule.health = scoutNode.defenseModule.maxHealth
		"hydrogenFlightModule":
			scoutNode.inventoryModule.equippedModules["equippedFlight"] = "hydrogenFlightModule"
			scoutNode.flightModule = Globals.upgradeModules["hydrogenFlightModule"]
		"pulsarFlightModule":
			scoutNode.inventoryModule.equippedModules["equippedFlight"] = "pulsarFlightModule"
			scoutNode.flightModule = Globals.upgradeModules["pulsarFlightModule"]
		"warpFlightModule":
			scoutNode.inventoryModule.equippedModules["equippedFlight"] = "warpFlightModule"
			scoutNode.flightModule = Globals.upgradeModules["warpFlightModule"]
