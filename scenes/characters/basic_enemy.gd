class_name BasicEnemy
extends Character

signal on_enemy_dead

@export var player: Player

func _ready() -> void:
	super._ready()
	
	handle_animations()

func handle_input() -> void:
	if player != null and can_move():
		var direction := (player.position - position).normalized()
		velocity = direction * speed
		
func handle_animations() -> void:
	if player.position.x < self.position.x:
		if player.position.z <= self.position.z:
			animation_player.play("walk_up")
		else:
			animation_player.play("walk_left")
	else:
		if player.position.z >= self.position.z:
			animation_player.play("walk_down")
		else:
			animation_player.play("walk_right")
	if self.state == State.HURT:
		animation_player.play("hurt")

func on_received_damage(damage: int, direction: Vector3) -> void:
	super.on_received_damage(damage, direction)
	if self.current_health == 0:
		on_enemy_dead.emit()
