extends Node2D

@export var mobs:Array[PackedScene]
@export var weights:Array[int]

@onready var timer: Timer = get_node("Timer")

var current_wave = 1

var min_spawn_time = 1.0
var max_spawn_time = 3.0
var enemies_per_spawn = 1

	
func set_wave(wave):

	current_wave = wave

	# mais inimigos
	enemies_per_spawn = min(
		1 + wave/2,
		6
	)

	# spawn mais rápido
	min_spawn_time = max(
		0.3,
		1.0 - wave*0.05
	)

	max_spawn_time = max(
		0.7,
		3.0 - wave*0.15
	)

	start_timer()


func start_timer():

	if timer == null:
		return

	timer.wait_time = randf_range(
		min_spawn_time,
		max_spawn_time
	)

	timer.start()


func _on_timer_timeout():

	for i in range(enemies_per_spawn):

		spawn_mob()

	start_timer()


func spawn_mob():

	var selected_mob = get_random_mob()

	if selected_mob == null:
		return
	
	var mob = selected_mob.instantiate()
	
	add_child(mob)
	
	# aumenta dificuldade
	mob.hp += current_wave*5
	mob.xp += current_wave*2

	# 5% chance de elite + influência da ONDA
	var elite_chance = min(
		0.05 + current_wave * 0.005,
		0.20
	)
	
	if randf() <= elite_chance:
		mob.make_elite()
		mob.healthbar.init_health(mob.hp, Color.YELLOW)
	else:
		mob.healthbar.init_health(mob.hp, Color.GREEN)
	
	mob.damage_bonus = current_wave

	mob.global_position = Vector2(
		randf_range(-90,700),
		randf_range(-95,390)
	)


func get_random_mob():

	var total = 0

	for w in weights:
		total += w

	var random_num = randi_range(
		1,
		total
	)

	var accumulated = 0

	for i in range(mobs.size()):

		accumulated += weights[i]

		if random_num <= accumulated:
			return mobs[i]

	return mobs[0]
