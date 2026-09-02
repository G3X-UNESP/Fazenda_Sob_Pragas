extends Node

signal wave_changed(wave,time_left)
signal game_won

@export var max_waves:int = 10
@export var wave_duration:float = 30.0

var current_wave:int = 1
var time_left:float = 0

@onready var timer = $WaveTimer
@onready var spawner = $"../MobSpawner"


func _ready():
	
	add_to_group("wave_manager")

	time_left = wave_duration

	timer.wait_time = 1
	timer.start()

	await get_tree().process_frame

	start_wave()

func start_wave():

	emit_signal(
		"wave_changed",
		current_wave,
		time_left
	)

	spawner.set_wave(current_wave)


func _on_wave_timer_timeout():

	time_left -= 1

	if time_left < 0:
		time_left = 0

	emit_signal(
		"wave_changed",
		current_wave,
		int(time_left)
	)

	if time_left <= 0:

		current_wave += 1

		if current_wave > max_waves:

			timer.stop()
			emit_signal("game_won")
			return

		time_left = wave_duration

		start_wave()
