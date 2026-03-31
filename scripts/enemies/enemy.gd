extends PathFollow2D

@export var speed: float = 100.0
@export var health: float = 50.0
@export var gold_reward: int = 15

var is_dead: bool = false
var blocker: Node = null
var _max_health: float = health

@onready var health_bar: ProgressBar = $HealthBar

func _ready() -> void:
	add_to_group("enemies")
	_max_health = health
	health_bar.max_value = _max_health
	health_bar.value = health

func _process(delta: float) -> void:
	if is_dead:
		return

	if blocker != null and not is_instance_valid(blocker):
		blocker = null

	if blocker == null:
		progress += speed * delta

	if progress_ratio >= 1.0:
		GameManager.take_damage(1)
		die(false)

func take_damage(amount: float) -> void:
	health -= amount
	health_bar.value = maxf(health, 0.0)
	if health <= 0.0 and not is_dead:
		die(true)

func can_be_blocked_by(unit: Node) -> bool:
	return blocker == null or blocker == unit

func claim_blocker(unit: Node) -> bool:
	if is_dead:
		return false
	if blocker == null or blocker == unit:
		blocker = unit
		return true
	return false

func release_blocker(unit: Node) -> void:
	if blocker == unit:
		blocker = null

func die(give_gold: bool) -> void:
	is_dead = true
	if blocker != null and is_instance_valid(blocker) and blocker.has_method("_release_target"):
		blocker._release_target()
	blocker = null
	if give_gold:
		GameManager.add_gold(gold_reward)
	queue_free()
