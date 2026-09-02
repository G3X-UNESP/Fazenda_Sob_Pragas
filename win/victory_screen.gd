extends Control

@onready var title = $VBoxContainer/title
@onready var data_label = $VBoxContainer/data

@onready var btn_restart = $VBoxContainer/HBoxContainer/restart
@onready var btn_menu = $VBoxContainer/HBoxContainer/menu
@onready var btn_leave = $VBoxContainer/HBoxContainer/leave


func _ready():

	if bool(GameStats.win):
		title.text = "VITÓRIA!"
	else:
		title.text = "DERROTA!"

	data_label.text = (
		"Level atingido: " + str(GameStats.level) + "\n" +
		"Monstros mortos: " + str(GameStats.monsters) + "\n" +
		"XP total: " + str(GameStats.xp) + "\n" +
		"Vegetais coletados: " + str(GameStats.vegetables)
	)

	btn_restart.pressed.connect(_on_restart)
	btn_menu.pressed.connect(_on_menu)
	btn_leave.pressed.connect(_on_leave)


func _on_restart():

	get_tree().change_scene_to_file(
		"res://levels/scenes/test_level.tscn"
	)


func _on_menu():

	get_tree().change_scene_to_file(
		"res://Menu/MainMenu.tscn"
	)


func _on_leave():

	get_tree().quit()
