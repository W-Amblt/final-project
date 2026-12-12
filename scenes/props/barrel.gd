extends StaticBody3D

@onready var damage_receiver := $DamageReceiver
@onready var sprite := $Sprite3D
@export var knockback_intensity : float
var velocity := Vector3.ZERO
enum State {IDLE, DESTROYED}
var height := 0.0
var height_speed := 0.0
const GRAVITY := 600
var state := State.IDLE
func _ready() -> void:
	damage_receiver.damage_received.connect(on_receive_damage.bind())

func _process(delta: float) -> void:
	position += velocity * delta
	sprite.position = Vector3.BACK * height
	handle_air_time(delta)

func on_receive_damage(damage: int, direction: Vector3) -> void:
	if state == State.IDLE:
		height_speed = knockback_intensity * 2
		state = State.DESTROYED
		velocity = direction * knockback_intensity
		
func handle_air_time(delta: float) -> void:
	if state == State.DESTROYED:
		height += height_speed * delta
		if height < 0:
			height = 0
			queue_free()
		else:
			height_speed -= GRAVITY * delta
