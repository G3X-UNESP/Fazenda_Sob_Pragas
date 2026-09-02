extends Node2D
class_name Plant

enum PlantType{
	CORN, # mais mana
	CARROT, # mais vida
	POTATO # poder
}

@export var plant_type: PlantType

# segundos entre estágios
@export var grow_time: float = 10.0

@onready var sprite = $Sprite2D
@onready var timer = $Timer

# referências para player e wave
var player = null
var wave_manager = null

# estágio:
# 0 = vazio
# 1,2,3 = crescimento
# 4 = pronto
var growth_stage = 0
var planted = false

var plant_sprites={}
var plant_scales={}


func _ready():

	load_sprites()
	update_sprite()
	
	# espera a árvore carregar
	await get_tree().process_frame

	player = get_tree().get_first_node_in_group("character")
	wave_manager = get_tree().get_first_node_in_group("wave_manager")


func load_sprites():

	match plant_type:

		PlantType.CORN:

			plant_sprites = {
				0: preload("res://plantações/Base_plantação_seca.png"),
				1: preload("res://plantações/Milho/Seca/Plantação_seca_milho1.png"),
				2: preload("res://plantações/Milho/Seca/Plantação_seca_milho2.png"),
				3: preload("res://plantações/Milho/Seca/Plantação_seca_milho3.png"),
				4: preload("res://plantações/Milho/Seca/Plantação_seca_milho4.png")
			}

			plant_scales = {
				0:Vector2.ONE, # 384x384
				1:Vector2(0.8,0.8), # 480x480
				2:Vector2(0.8,0.8),
				3:Vector2.ONE,
				4:Vector2.ONE
			}

		PlantType.CARROT:

			plant_sprites = {
				0: preload("res://plantações/Base_plantação_seca.png"),
				1: preload("res://plantações/Cenoura/Seca/Plantação_seca_cenoura1.png"),
				2: preload("res://plantações/Cenoura/Seca/Plantação_seca_cenoura2.png"),
				3: preload("res://plantações/Cenoura/Seca/Plantação_seca_cenoura3.png"),
				4: preload("res://plantações/Cenoura/Seca/Plantação_seca_cenoura4.png")
			}

			plant_scales = {
				0:Vector2.ONE,
				1:Vector2(0.8,0.8),
				2:Vector2(0.8,0.8),
				3:Vector2(0.8,0.8),
				4:Vector2(0.8,0.8)
			}

		PlantType.POTATO:

			plant_sprites = {
				0: preload("res://plantações/Base_plantação_seca.png"),
				1: preload("res://plantações/Batata/Seca/Plantação_seca_batata1.png"),
				2: preload("res://plantações/Batata/Seca/Plantação_seca_batata2.png"),
				3: preload("res://plantações/Batata/Seca/Plantação_seca_batata3.png"),
				4: preload("res://plantações/Batata/Seca/Plantação_seca_batata4.png")
			}

			plant_scales = {
				0:Vector2.ONE,
				1:Vector2.ONE,
				2:Vector2.ONE,
				3:Vector2.ONE,
				4:Vector2.ONE
			}


func update_sprite():

	sprite.texture = plant_sprites[growth_stage]
	sprite.scale = plant_scales[growth_stage]


func plant(type):

	if planted:
		return

	plant_type = type

	load_sprites()

	planted = true
	growth_stage = 1

	update_sprite()
	
	var grow_time_final: float = grow_time

	# pega valores atuais
	var level = player.level if player else 1
	var wave = wave_manager.current_wave if wave_manager else 1

	# aplica redução
	grow_time_final = (
		grow_time
		- int(level / 3.0)
		- int(wave / 2.0)
	)

	# evita tempo negativo ou muito baixo
	grow_time_final = max(1.0, grow_time_final)

	# batata demora mais
	if type == PlantType.POTATO:
		grow_time_final *= 3

	#print("Level:", level)
	#print("Wave:", wave)
	#print("Tempo final:", grow_time_final)
		
	timer.wait_time = grow_time_final
		
	timer.start()

	#print("Plantado:",type)


func _on_timer_timeout():

	if growth_stage < 4:

		growth_stage += 1

		update_sprite()

		#print("Estágio:",growth_stage)

		if growth_stage < 4:
			timer.start()

		#else:
			#print("Pronto para colher")


func harvest(player):

	if growth_stage < 4:
		return

	player.add_item(plant_type)


	planted = false
	growth_stage = 0

	update_sprite()
