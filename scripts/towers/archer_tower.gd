extends "res://scripts/towers/tower.gd"

const DEFAULT_UPGRADE_TIERS: Array[Dictionary] = [
	{
		"cost": 100,
		"range": 200.0,
		"damage": 10.0,
		"fire_rate": 1.1,
		"archers": 2,
	},
	{
		"cost": 125,
		"range": 225.0,
		"damage": 14.0,
		"fire_rate": 1.35,
		"archers": 2,
	},
	{
		"cost": 175,
		"range": 250.0,
		"damage": 18.0,
		"fire_rate": 1.7,
		"archers": 2,
	},
]

var archers: Array[Node] = []

func _init() -> void:
	build_cost = 100

func _ready() -> void:
	if upgrade_tiers.is_empty():
		upgrade_tiers = DEFAULT_UPGRADE_TIERS.duplicate(true)

	for archer in $Archers.get_children():
		archer.tower = self
		archers.append(archer)

	super._ready()

func _on_tier_applied(tier: Dictionary) -> void:
	var active_archers := int(tier.get("archers", archers.size()))

	for index in archers.size():
		archers[index].apply_stats(tier, index < active_archers)
