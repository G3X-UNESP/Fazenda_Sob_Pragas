extends Control

func _ready():

	MusicManager.play_music(
		"res://sounds/main_music.mp3"
	)
	
func _on_voltar_pressed():
	get_tree().change_scene_to_file("res://Menu/MainMenu.tscn")
