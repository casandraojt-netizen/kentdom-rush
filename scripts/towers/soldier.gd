extends Node2D

@export var home_snap_distance: float = 4.0

var tower: Tower
var home_position: Vector2
var damage: float = 0.0
var attack_rate: float = 1.0
var move_speed: float = 120.0
var engage_distance: float = 18.0

var target: Node2D
var attack_cooldown: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	global_position = home_position

func apply_stats(data: Dictionary) -> void:
	damage = float(data.get("damage", damage))
	attack_rate = float(data.get("attack_rate", attack_rate))
	move_speed = float(data.get("move_speed", move_speed))
	engage_distance = float(data.get("engage_distance", engage_distance))
	if global_position == Vector2.ZERO:
		global_position = home_position

func _process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)

	if tower == null:
		return

	if not _is_target_valid(target):
		_release_target()
		target = tower.request_target(self, true)

	if target != null:
		_chase_and_attack(delta)
	else:
		_return_home(delta)

func _chase_and_attack(delta: float) -> void:
	var distance := global_position.distance_to(target.global_position)
	if distance > tower.attack_range + 48.0:
		_release_target()
		return

	if distance > engage_distance:
		global_position = global_position.move_toward(target.global_position, move_speed * delta)
		_face_target(target.global_position)
		target.release_blocker(self)
		return

	if not target.claim_blocker(self):
		_release_target()
		return

	_face_target(target.global_position)
	if attack_cooldown <= 0.0:
		attack_cooldown = 1.0 / maxf(attack_rate, 0.01)
		target.take_damage(damage)

func _return_home(delta: float) -> void:
	_face_target(home_position)
	global_position = global_position.move_toward(home_position, move_speed * delta)
	if global_position.distance_to(home_position) <= home_snap_distance:
		global_position = home_position

func _release_target() -> void:
	if _is_target_valid(target):
		target.release_blocker(self)
	target = null

func _is_target_valid(candidate: Node2D) -> bool:
	return candidate != null and is_instance_valid(candidate) and not candidate.is_dead

func _face_target(target_position: Vector2) -> void:
	var direction := target_position - global_position
	if direction.length_squared() > 0.01:
		rotation = direction.angle()
