class_name Player
extends Character

signal emit_element_color(color: Color)
signal update_lives(lives)
signal update_health(current_health)

var changing_element: bool = false
@onready var ElementTimer: Timer = $ElementChangeTimer

@export var current_lives := 3

func _ready():
	super._ready()
	update_lives.emit(current_lives)
	update_health.emit(current_health)
	process_mode = Node.PROCESS_MODE_ALWAYS
	ElementTimer.process_mode = Node.PROCESS_MODE_ALWAYS
	ElementTimer.one_shot = true
	
	ElementTimer.timeout.connect(_on_element_timer_timeout)

func _input(event: InputEvent) -> void:
	# Runs even while paused because process_mode is ALWAYS
	if not changing_element:
		return
		
	if event.is_action_pressed("ui_left"):
		select_element("FIRE", Color(1.0, 0.0, 0.0, 0.5))
		emit_element_color.emit(Color(1.0, 0.0, 0.0, 0.5))
	elif event.is_action_pressed("ui_right"):
		select_element("ICE", Color(0.103, 0.739, 0.824, 0.5))
		emit_element_color.emit(Color(0.103, 0.739, 0.824, 0.5))
	elif event.is_action_pressed("ui_down"):
		select_element("EARTH", Color(0.623, 0.298, 0.154, 0.5))
		emit_element_color.emit(Color(0.623, 0.298, 0.154, 0.5))
	elif event.is_action_pressed("ui_up"):
		select_element("WIND", Color(0.74, 0.714, 0.851, 0.5))
		emit_element_color.emit(Color(0.74, 0.714, 0.851, 0.5))
	elif event.is_action_pressed("change_element"):
		select_element("NONE", Color(1,1,1,1))
		emit_element_color.emit(Color(0,.88,.16,1))

func handle_input() -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = Vector3(direction.x, 0.0, direction.y) * speed
	
	if can_attack() and Input.is_action_just_pressed("attack") and !changing_element:
		state = State.ATTACK
	if can_jump() and Input.is_action_just_pressed("jump"):
		state = State.TAKEOFF
	if Input.is_action_just_pressed("change_element"):
		change_element()

func change_element():
	if changing_element:
		return
		
	changing_element = true
	velocity = Vector3.ZERO
	state = State.IDLE
	$ElementChangeWheel.visible = true
	toggle_pause_game(true)
	ElementTimer.start()

func select_element(new_element: String, tint: Color) -> void:
	element = new_element
	character_sprite.modulate = tint
	ElementTimer.stop()
	finish_element_change()

func _on_element_timer_timeout():
	element = element
	finish_element_change()

func finish_element_change() -> void:
	changing_element = false
	$ElementChangeWheel.visible = false
	toggle_pause_game(false)
