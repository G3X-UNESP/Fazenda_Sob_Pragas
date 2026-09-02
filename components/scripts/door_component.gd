extends Area2D
class_name DoorComponent

@export_category("Variables")
# 2930 830 (passado via propriedades)
@export var _teleport_position: Vector2

@export_category("Objects")
@export var _animation: AnimationPlayer = null

var _player_ref: Character = null

# ao encostar na área de colisão
func _on_body_entered(_body: Node2D) -> void:
	if _body is Character:
		_player_ref = _body
		_animation.play("open")

# quando terminar a animação
func _on_animation_animation_finished(anim_name: StringName) -> void:
	if anim_name == "open":
		_player_ref.global_position  = _teleport_position
		_animation.play("close")
