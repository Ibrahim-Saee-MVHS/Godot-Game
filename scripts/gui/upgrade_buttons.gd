class_name UpgradeButtons
extends MarginContainer

static var UPGRADES = [
	null,
	null,
	null,
]
@export var ID = 0
var validUpgrades = Global.validUpgrades.duplicate(true)
var upgradeInfo = Global.upgradeInfo
var player: CharacterBody2D
var rarity: String
var shader: Shader = preload("res://assets/shaders/advanced_glint.gdshader")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if ID > 1:
		validUpgrades.erase(UPGRADES[0])
	if ID == 3:
		validUpgrades.erase(UPGRADES[1])
	player = get_tree().current_scene.get_node("Player")
	UPGRADES[ID - 1] = randomizeUpgrade()
	rarity = "common"
	setUpgradeCards()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if OS.has_feature("editor"):
		if Input.is_action_just_pressed("pick_any_card"):
			UPGRADES[ID - 1] = "card_picker"
	setUpgradeCards()

func setUpgradeCards():
	if upgradeInfo.get(UPGRADES[ID - 1]).has("rarity"):
		rarity = upgradeInfo.get(UPGRADES[ID - 1]).get("rarity")
	
	if upgradeInfo.get(UPGRADES[ID - 1]).has("sprite"):
		$Button/Icon.texture = upgradeInfo.get(UPGRADES[ID - 1]).get("sprite")
	elif UPGRADES[ID - 1] == "flamethrower":
		var upgradeVar = player.UPGRADE.bulletUpgrades + 1 if player.bulletType == "flame" else 0
		$Button/Icon.texture = upgradeInfo.get(UPGRADES[ID - 1]).get("sprites")[upgradeVar]
	elif UPGRADES[ID - 1] == "icicle_throw":
		var upgradeVar = player.UPGRADE.bulletUpgrades + 1 if player.bulletType == "frost" else 0
		$Button/Icon.texture = upgradeInfo.get(UPGRADES[ID - 1]).get("sprites")[upgradeVar]
	elif UPGRADES[ID - 1] == "thunder_strike":
		var upgradeVar = player.UPGRADE.abilityPower + 1 if player.ABILITY == "thunder_strike" else 0
		$Button/Icon.texture = upgradeInfo.get(UPGRADES[ID - 1]).get("sprites")[upgradeVar]
	elif UPGRADES[ID - 1] == "thermal_leaf":
		var upgradeVar = player.UPGRADE.abilitySpecial.leaf_upgrade
		$Button/Icon.texture = upgradeInfo.get(UPGRADES[ID - 1]).get("sprites")[upgradeVar]
	else:
		$Button/Icon.texture = upgradeInfo.get(UPGRADES[ID - 1]).get("sprites")[0]
	$Button/Title.text = upgradeInfo.get(UPGRADES[ID - 1]).get("name")
	$Button/Description.text = upgradeInfo.get(UPGRADES[ID - 1]).get("description")
	$Button.material.set_shader_parameter("glintColor", get_tree().current_scene.get_node("UpgradeScreen").UPGRADEGLINTS.get(rarity))

func randomizeUpgrade():
	# the duplicate() part is to make sure both arrays are unique and wont modify the important one
	var totalUpgrades = validUpgrades.duplicate(true)
	var totalWeights: PackedFloat32Array
	var result: String
	totalUpgrades = removeUpgrades(totalUpgrades)
	
	for i in range(totalUpgrades.size()):
		totalWeights.append(upgradeInfo.get(totalUpgrades[i]).get("weight"))
	var rng = RandomNumberGenerator.new()
	
	result = totalUpgrades[rng.rand_weighted(totalWeights)]
	validUpgrades.erase(result)
	return result

func removeUpgrades(totalUpgrades):
	player = get_tree().current_scene.get_node("Player")
	if Global.GAMEMODIFIERS.get("no_hit", false) == true:
		totalUpgrades.erase("hearty")
	
	if player.bulletType == "normal":
		totalUpgrades.erase("normalcy")
		
	if player.bulletType == "flame" and player.UPGRADE.bulletUpgrades >= 4 or (player.UPGRADE.special.get("bloodlust") == true):
		totalUpgrades.erase("flamethrower")
		
	if player.bulletType == "plasma" and player.UPGRADE.bulletUpgrades >= 2:
		totalUpgrades.erase("plasma_rounds")
		
	if player.BULLETAMOUNT + 1 > player.MAXBULLETAMOUNT or player.UPGRADE.ricochet > 0:
		totalUpgrades.erase("spread_shot")
		
	if ((player.bulletType != "normal" and player.bulletType != "boomerang") or player.UPGRADE.explosiveness >= 2) and player.MAXHEALTH > 5:
		totalUpgrades.erase("sulfuric_ammo")
		
	if player.MAXFIRERATE - 1 < player.MINFIRERATE:
		totalUpgrades.erase("quick_fingers")
		
	if player.bulletType != "normal" or player.UPGRADE.bulletUpgrades >= 4:
		totalUpgrades.erase("cailber_increase")
		
	if player.ABILITY == "flashtime" and player.ABILITYPOWER >= 3:
		totalUpgrades.erase("flashtime")
		
	if (player.ABILITY == "detonation" and player.ABILITYPOWER >= 3) or (player.ABILITY != "detonation" and player.MAXHEALTH < 40):
		totalUpgrades.erase("detonation")
		
	if player.ABILITYMAXCOOLDOWN <= player.ABILITYMINCOOLDOWN or player.ABILITY == "none":
		totalUpgrades.erase("cooldown_reduction")
	
	if player.ABILITY == "dash" and player.UPGRADE.abilityPower >= 3:
		totalUpgrades.erase("dash")
	
	if player.bulletType != "normal" or player.UPGRADE.ricochet >= 6:
		totalUpgrades.erase("ricochet")
	
	if (player.bulletType != "normal" and player.bulletType != "boomerang") or player.UPGRADE.homing >= 6:
		totalUpgrades.erase("homing_rounds")
	
	if player.ABILITY == "shield" and player.UPGRADE.abilityPower >= 6:
		totalUpgrades.erase("shield")
	
	if player.bulletType == "boomerang" and player.UPGRADE.bulletUpgrades >= 3:
		totalUpgrades.erase("boomerang")
	
	if player.MAXHEALTH <= 20:
		totalUpgrades.erase("card_picker")
	
	if player.bulletType == "water" and player.UPGRADE.bulletUpgrades >= 4 or (player.UPGRADE.special.get("bloodlust") == true):
		totalUpgrades.erase("pressure_washer")
	
	if (player.bulletType == "dark" and (player.UPGRADE.bulletUpgrades >= 1)) or player.bulletType == "light":
		totalUpgrades.erase("dark_pulse")
	
	if (player.bulletType == "light" and player.UPGRADE.bulletUpgrades >= 1) or player.bulletType == "dark" or (player.UPGRADE.special.get("bloodlust") == true):
		totalUpgrades.erase("lightbolt")
	
	if player.ABILITY == "leaf_summon" and player.UPGRADE.abilityPower >= 5:
		totalUpgrades.erase("leaf_summon")
	
	if player.ABILITY == "thunder_strike" and player.UPGRADE.abilityPower >= 3:
		totalUpgrades.erase("thunder_strike")
	
	if (player.bulletType == "air" and player.UPGRADE.bulletUpgrades >= 2):
		totalUpgrades.erase("air_slash")
	
	if (player.bulletType == "frost" and player.UPGRADE.bulletUpgrades >= 4):
		totalUpgrades.erase("icicle_throw")
	
	if player.bulletType == "earth":
		totalUpgrades.erase("rock_pellets")
	
	if player.bulletType != "earth":
		totalUpgrades.erase("polished_earth")
		totalUpgrades.erase("bigger_rocks")
	else:
		if player.UPGRADE.bulletUpgrades > 0 or player.UPGRADE.bulletVariance <= -16:
			totalUpgrades.erase("polished_earth")
		if player.UPGRADE.bulletVariance < 0 or player.UPGRADE.bulletUpgrades >= 2:
			totalUpgrades.erase("bigger_rocks")
	
	if player.ABILITY != "leaf_summon" or player.UPGRADE.abilitySpecial.get("leaf_upgrade") >= 2:
		totalUpgrades.erase("thermal_leaf")
	
	if player.BULLETSPEED <= 150:
		totalUpgrades.erase("slow_steady")
	
	if (player.UPGRADE.special.get("bloodlust") == true) or (player.MAXHEALTH < 25) or (player.bulletType == "flame" or player.bulletType == "water" or player.bulletType == "light"):
		totalUpgrades.erase("bloodlust")
	
	return totalUpgrades
