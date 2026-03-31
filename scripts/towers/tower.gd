extends StaticBody2D
class_name Tower

signal tower_upgraded(new_tier: int)
signal tower_destroyed

@export var build_cost: int = 0
@export var max_health: float = 100.0
@export var upgrade_tiers: Array[Dictionary] = []
@export var projectile_scene: PackedScene

var current_tier: int = 0
var health: float = 0.0
var attack_range: float = 0.0
var _target_cursor: int = 0

@onready var range_area: Area2D = $RangeArea
@onready var range_shape: CollisionShape2D = $RangeArea/CollisionShape2D

func _ready() -> void:
	health = max_health
	range_area.collision_mask = 2
	apply_tier(current_tier)

func apply_tier(tier_index: int) -> void:
	if upgrade_tiers.is_empty():
		return

	current_tier = clampi(tier_index, 0, upgrade_tiers.size() - 1)
	var tier := upgrade_tiers[current_tier]
	attack_range = float(tier.get("range", attack_range))
	var circle := CircleShape2D.new()
	circle.radius = attack_range
	range_shape.shape = circle
	_on_tier_applied(tier)

func _on_tier_applied(_tier: Dictionary) -> void:
	pass

func can_upgrade() -> bool:
	return current_tier < upgrade_tiers.size() - 1

func get_upgrade_cost() -> int:
	if not can_upgrade():
		return 0
	return int(upgrade_tiers[current_tier + 1].get("cost", 0))

func try_upgrade() -> bool:
	if not can_upgrade():
		return false

	var cost := get_upgrade_cost()
	if GameManager.gold < cost:
		return false

	GameManager.gold -= cost
	apply_tier(current_tier + 1)
	tower_upgraded.emit(current_tier)
	return true

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		die()

func die() -> void:
	tower_destroyed.emit()
	queue_free()

func get_targets_in_range() -> Array[Node2D]:
	var targets: Array[Node2D] = []

	for area in range_area.get_overlapping_areas():
		var enemy := area.get_parent()
		if enemy is Node2D and enemy.is_in_group("enemies") and not enemy.is_dead:
			targets.append(enemy)

	targets.sort_custom(func(a: Node2D, b: Node2D): return a.progress > b.progress)
	return targets

func request_target(requester: Node = null, prefer_unblocked: bool = false) -> Node2D:
	var targets := get_targets_in_range()
	if targets.is_empty():
		return null

	if prefer_unblocked:
		for enemy in targets:
			if enemy.can_be_blocked_by(requester):
				return enemy

	var start := _target_cursor % targets.size()
	_target_cursor += 1

	for offset in targets.size():
		var enemy: Node2D = targets[(start + offset) % targets.size()]
		if is_instance_valid(enemy):
			return enemy

	return null

func is_target_in_range(target: Node2D) -> bool:
	return target != null and is_instance_valid(target) and global_position.distance_to(target.global_position) <= attack_range

func spawn_projectile(origin: Vector2, target: Node2D, damage: float) -> void:
	if projectile_scene == null or not is_instance_valid(target):
		return

	var projectile = projectile_scene.instantiate()
	projectile.global_position = origin
	projectile.target = target
	projectile.damage = damage
	get_tree().current_scene.add_child(projectile)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		try_upgrade()
