extends Control

func _ready():

	MusicManager.play_music(
		"res://sounds/main_music.mp3"
	)
	
func _on_iniciar_pressed():
	get_tree().change_scene_to_file("res://levels/scenes/test_level.tscn")

func _on_tutorial_pressed():
	get_tree().change_scene_to_file("res://Menu/Tutorial.tscn")

func _on_sair_pressed():
	get_tree().quit()
