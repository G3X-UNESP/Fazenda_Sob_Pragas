extends Area2D

@export var tick_time: float = 0.5
@export var duration: float = 3.0

var active: bool = false
var owner_player: Character = null

@onready var timer = $Timer

func _ready():
	timer.wait_time = tick_time
	timer.timeout.connect(_on_tick)


func start_aura(player: Character):

	owner_player = player
	active = true
	timer.start()

	await get_tree().create_timer(duration).timeout

	active = false
	timer.stop()

	queue_free()


func _on_tick():

	if not active:
		return

	var bodies = get_overlapping_bodies()

	for b in bodies:

		if !is_instance_valid(b):
			continue

		if !b.is_in_group("enemy"):
			continue

		if b.has_method("update_health"):

			var damage = randi_range(2,4) + owner_player.level

			b.update_health(damage)

			# verifica se morreu pela aura
			if b.hp <= 0:

				if owner_player:
					owner_player.total_monsters_killed += 1
