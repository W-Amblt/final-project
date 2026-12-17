extends StaticBody3D

@export var EnemyPoints: int = 2
@export var camera: Camera3D

signal checkpoint_cleared

func _process(delta: float) -> void:
	if EnemyPoints == 0:
		$Area3D/CollisionShape3D.disabled = true
		checkpoint_cleared.emit()
		queue_free()

func on_enemy_is_dead():
	EnemyPoints -= 1
