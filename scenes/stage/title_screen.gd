extends Node3D

@export var start_button: Button
@export var initial_scene: StringName = &""

func _ready() -> void:
	start_button.pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	SceneLoader.load_scene(initial_scene)
