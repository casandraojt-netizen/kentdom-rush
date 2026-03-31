extends "res://scripts/towers/tower.gd"

const DEFAULT_UPGRADE_TIERS: Array[Dictionary] = [
	{
		"cost": 110,
		"range": 125.0,
		"soldiers": 2,
		"damage": 7.0,
		"attack_rate": 1.0,
		"move_speed": 140.0,
		"engage_distance": 20.0,
	},
	{
		"cost": 140,
		"range": 145.0,
		"soldiers": 3,
		"damage": 10.0,
		"attack_rate": 1.15,
		"move_speed": 150.0,
		"engage_distance": 22.0,
	},
	{
		"cost": 190,
		"range": 165.0,
		"soldiers": 3,
		"damage": 14.0,
		"attack_rate": 1.35,
		"move_speed": 165.0,
		"engage_distance": 24.0,
	},
]

@export var soldier_scene: PackedScene

var soldiers: Array[Node] = []
var rally_markers: Array[Marker2D] = []

func _init() -> void:
	build_cost = 110

func _ready() -> void:
	if upgrade_tiers.is_empty():
		upgrade_tiers = DEFAULT_UPGRADE_TIERS.duplicate(true)

	for marker in $RallyPoints.get_children():
		rally_markers.append(marker)

	super._ready()

func _on_tier_applied(tier: Dictionary) -> void:
	_sync_soldiers(int(tier.get("soldiers", rally_markers.size())))

	for index in soldiers.size():
		soldiers[index].tower = self
		soldiers[index].home_position = get_rally_position(index)
		soldiers[index].apply_stats(tier)

func _sync_soldiers(target_count: int) -> void:
	while soldiers.size() < target_count:
		var soldier = soldier_scene.instantiate()
		$Soldiers.add_child(soldier)
		soldiers.append(soldier)

	while soldiers.size() > target_count:
		var soldier = soldiers.pop_back()
		soldier.queue_free()

func get_rally_position(index: int) -> Vector2:
	if rally_markers.is_empty():
		return global_position
	return rally_markers[index % rally_markers.size()].global_position

func request_target(requester: Node = null, prefer_unblocked: bool = true) -> Node2D:
	return super.request_target(requester, prefer_unblocked)
