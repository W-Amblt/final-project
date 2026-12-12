class_name BasicEnemy
extends Character

@export var player: Player

func _ready() -> void:
	handle_animations()

func handle_input() -> void:
	if player != null and can_move():
		var direction := (player.position - position).normalized()
		velocity = direction * speed
		
func handle_animations() -> void:
	if player.velocity.x < 0:
		animation_player.play("walk_left")
	elif player.velocity.x > 0:
		animation_player.play("walk_right")
	elif player.velocity.z < 0:
		animation_player.play("walk_up")
	elif player.velocity.z > 0:
		animation_player.play("walk_down")
