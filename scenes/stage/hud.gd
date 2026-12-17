extends CanvasLayer

@export var player: Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_element_change(color: Color):
	$Control/HUDArea/ProgressBar.modulate = color


func _on_player_update_lives(lives: Variant) -> void:
	$Control/HUDArea/Lives.text = str(lives)


func _on_player_update_health(current_health: Variant) -> void:
	$Control/HUDArea/ProgressBar.value = current_health
