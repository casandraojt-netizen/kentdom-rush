extends Area2D

@export var archer_tower_prefab: PackedScene
@export var barracks_tower_prefab: PackedScene

var is_built: bool = false

func _on_input_event(_viewport, event: InputEvent, _shape_idx) -> void:
	if !(event is InputEventMouseButton) or !event.pressed or is_built:
		return

	if event.button_index == MOUSE_BUTTON_LEFT:
		build_tower(archer_tower_prefab)
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		build_tower(barracks_tower_prefab)

func build_tower(tower_scene: PackedScene) -> void:
	if tower_scene == null:
		return

	var tower = tower_scene.instantiate()
	var cost := int(tower.build_cost)
	if GameManager.gold < cost:
		tower.queue_free()
		return

	GameManager.gold -= cost
	add_child(tower)
	is_built = true
	$Sprite2D.modulate = Color(0.5, 0.5, 0.5, 0.5)
