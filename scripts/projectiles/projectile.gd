extends Area2D

var target: Node2D = null
var speed: float = 400.0
var damage: float = 0.0

func _ready() -> void:
	collision_mask = 2

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return

	var direction = (target.global_position - global_position).normalized()
	global_position += direction * speed * delta
	rotation = direction.angle()

func _on_area_entered(area: Area2D) -> void:
	var enemy := area.get_parent()
	if enemy == target and enemy.has_method("take_damage"):
		enemy.take_damage(damage)
		queue_free()
