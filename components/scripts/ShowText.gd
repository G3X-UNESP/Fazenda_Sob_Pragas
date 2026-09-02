extends Node2D

@onready var label = $Label

func show_text(
	text: String,
	position_text: Vector2,
	text_color: Color
) -> void:

	global_position = position_text

	label.text = text
	#label.modulate = text_color
	label.add_theme_color_override("font_color", text_color)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color.BLACK)

	var tween = create_tween()

	# sobe
	tween.parallel().tween_property(
		self,
		"position:y",
		position.y - 40,
		0.8
	)

	# desaparece
	tween.parallel().tween_property(
		label,
		"modulate:a",
		0,
		0.8
	)

	await tween.finished
	queue_free()
