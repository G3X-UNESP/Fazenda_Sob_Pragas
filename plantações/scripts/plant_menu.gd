extends Control

signal selected(type)

func _ready():
	hide()


func _on_corn_button_pressed():

	selected.emit(
		Plant.PlantType.CORN
	)

	hide()


func _on_carrot_button_pressed():

	selected.emit(
		Plant.PlantType.CARROT
	)

	hide()


func _on_potato_button_pressed():

	selected.emit(
		Plant.PlantType.POTATO
	)

	hide()
