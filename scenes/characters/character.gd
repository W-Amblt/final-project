class_name Character
extends CharacterBody3D

const GRAVITY := 600.0
@export var max_health: int
@export var damage: int
@export var speed: float
@export var jump_intensity: float
@export var knockback_intensity : float
@export_enum ("NONE", "FIRE", "ICE", "WIND", "EARTH") var element: String

@onready var animation_player := $AnimationPlayer
@onready var character_sprite := $CharacterSprite
@onready var damage_emitter := $DamageEmitter
@onready var damage_receiver : DamageReceiver = $DamageReceiver
@onready var knockback_timer: Timer = $KnockbackTimer
enum State {IDLE, WALK, ATTACK, TAKEOFF, JUMP, LAND, HURT}
enum Direction {LEFT, RIGHT, UP, DOWN}

var current_health := 0
var height := 0.0
var height_speed := 0.0
var state = State.IDLE
var player_direction = Direction.DOWN

func _ready() -> void:
	damage_emitter.area_entered.connect(on_emit_damage.bind())
	damage_receiver.damage_received.connect(on_received_damage.bind())
	current_health = max_health

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	
	handle_input()
	handle_movement()
	handle_animations()
	handle_air_time(delta)
	character_sprite.position = Vector3.UP * height
	move_and_slide()

func handle_movement() -> void:
	if can_move():
		if velocity.length() == 0:
			state = State.IDLE
		else:
			state = State.WALK
		
func handle_input() -> void:
	pass

func handle_animations() -> void:
	if state == State.IDLE:
		if player_direction == Direction.LEFT:
			animation_player.play("idle_left")
		elif player_direction == Direction.RIGHT:
			animation_player.play("idle_right")
		elif player_direction == Direction.UP:
			animation_player.play("idle_up")
		elif player_direction == Direction.DOWN:
			animation_player.play("idle")
	elif state == State.WALK:
		if Input.is_action_pressed("ui_left"):
			player_direction = Direction.LEFT
			animation_player.play("walk_left")
		elif Input.is_action_pressed("ui_down"):
			player_direction = Direction.DOWN
			animation_player.play("walk")
		elif Input.is_action_pressed("ui_right"):
			player_direction = Direction.RIGHT
			animation_player.play("walk_right")
		elif Input.is_action_pressed("ui_up"):
			player_direction = Direction.UP
			animation_player.play("walk_up")
	elif state == State.ATTACK:
		if player_direction == Direction.LEFT:
			damage_emitter.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			damage_emitter.position = Vector3(0.025, 0.0, 0.1)
			animation_player.play("sword_attack_left")
		elif player_direction == Direction.RIGHT:
			damage_emitter.position = Vector3(0.291, 0.0, 0.1)
			damage_emitter.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			animation_player.play("sword_right_right")
		elif player_direction == Direction.UP:
			damage_emitter.position = Vector3(0.078, 0.0,-0.15)
			damage_emitter.rotation_degrees = Vector3(0.0, 0.0, 0.0)
			animation_player.play("sword_attack_up")
		elif player_direction == Direction.DOWN:
			damage_emitter.position = Vector3(0.078, 0.0, 0.035)
			damage_emitter.rotation_degrees = Vector3(0.0, 0.0, 0.0)
			animation_player.play("sword_attack")
	elif state == State.TAKEOFF:
		animation_player.play("takeoff")
	elif state == State.JUMP:
		animation_player.play("jump")
	elif state == State.LAND:
		animation_player.play("land")
	elif state == State.HURT:
		animation_player.play("hurt")
		
func handle_air_time(delta: float) -> void:
	if state == State.JUMP:
		height += height_speed * delta
		if height < 0:
			height = 0
			state = State.LAND
		else:
			height_speed -= GRAVITY * delta

func can_move() -> bool:
	return state == State.IDLE or state == State.WALK

func can_attack() -> bool:
	return state == State.IDLE or state == State.WALK
	
func can_jump() -> bool:
	return state == State.IDLE or state == State.WALK
	
func on_action_complete():
	state = State.IDLE
	

func on_takeoff_complete():
	state = State.JUMP
	height_speed = jump_intensity
	
func on_land_complete():
	state = State.IDLE

func on_attack_complete():
	damage_emitter.position = Vector3(0.069, -0.23, -0.0)
	damage_emitter.rotation_degrees = Vector3(0.0, 0.0, 0.0)

func on_received_damage(damage: int, direction: Vector3) -> void:
	current_health = clamp(current_health - damage, 0, max_health)
	if current_health <= 0:
		queue_free()
	else:
		state = State.HURT
		character_sprite.modulate = Color(1, 0.62, 0, 1)
		velocity = direction * knockback_intensity
		knockback_timer.start(0.10 * knockback_intensity)

func change_element():
	pass

func toggle_pause_game(option: bool):
	get_tree().paused = option

func on_emit_damage(damage_receiver: DamageReceiver) -> void:
	var direction 
	if damage_receiver.global_position.x < global_position.x:
		direction = Vector3.LEFT
	if damage_receiver.global_position.z < global_position.z:
		direction = Vector3.FORWARD
	if damage_receiver.global_position.x > global_position.x:
		direction = Vector3.RIGHT
	if damage_receiver.global_position.z > global_position.z:
		direction = Vector3.BACK
	damage_receiver.damage_received.emit(damage, direction)


func _on_knockback_timer_timeout() -> void:
	character_sprite.modulate = Color(1,1,1,1)
	state = State.IDLE
