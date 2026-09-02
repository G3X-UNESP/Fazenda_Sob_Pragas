extends ProgressBar

@onready var timer = $Timer
#@onready var damage_bar = $DamageBar
@onready var label = $Label

var current = 0


func update_bar(value_now,max_val):

	current = value_now

	max_value = max_val
	value = current

	#damage_bar.max_value = max_val

	label.text = str(current) + "/" + str(max_val)

	#if damage_bar.value > current:
		#timer.start()
	#else:
		#damage_bar.value = current


#func _on_timer_timeout():

	#damage_bar.value = current
