extends Node2D

@export var idle_texture: Texture2D
@export var aim_texture: Texture2D
@export var fire_texture: Texture2D
@export var fire_pose_time: float = 0.12

var tower: Tower
var damage: float = 0.0
var fire_rate: float = 1.0
var cooldown_remaining: float = 0.0
var target: Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var animation_timer: Timer = $AnimationTimer

func apply_stats(data: Dictionary, is_active: bool) -> void:
	visible = is_active
	set_process(is_active)
	if not is_active:
		target = null
		return

	damage = float(data.get("damage", damage))
	fire_rate = float(data.get("fire_rate", fire_rate))
	cooldown_remaining = minf(cooldown_remaining, 1.0 / maxf(fire_rate, 0.01))

func _ready() -> void:
	animation_timer.timeout.connect(_restore_idle_texture)
	cooldown_remaining = randf_range(0.05, 0.35)
	_restore_idle_texture()

func _process(delta: float) -> void:
	if tower == null:
		return

	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	if not _is_target_valid():
		target = tower.request_target(self)
	_update_facing(target)

	if target != null and cooldown_remaining <= 0.0:
		cooldown_remaining = 1.0 / maxf(fire_rate, 0.01)
		_play_fire_animation()
		tower.spawn_projectile(muzzle.global_position, target, damage)
		target = tower.request_target(self)

func _update_facing(target: Node2D) -> void:
	if target == null:
		rotation = 0.0
		if animation_timer.time_left <= 0.0:
			_restore_idle_texture()
		return

	rotation = (target.global_position - global_position).angle()
	if animation_timer.time_left <= 0.0 and aim_texture != null:
		sprite.texture = aim_texture

func _play_fire_animation() -> void:
	if fire_texture != null:
		sprite.texture = fire_texture
	animation_timer.start(fire_pose_time)

func _restore_idle_texture() -> void:
	if sprite == null:
		return
	if idle_texture != null:
		sprite.texture = idle_texture

func _is_target_valid() -> bool:
	return target != null and is_instance_valid(target) and not target.is_dead and tower.is_target_in_range(target)
