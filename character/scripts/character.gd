extends CharacterBody2D

class_name Character

# variáveis
var _state_machine 
var _is_attacking: bool = false
var is_dead: bool = false

@export_category("Variables")
@export var original_move_speed: float = 64.0
@export var move_speed: float = original_move_speed
@export var _friction: float = 0.8
@export var _acceleration: float = 0.6

# CONFIGURAÇÕES MANA
# GASTO DE MANA
@export var mana_cost_attack: int = 3
@export var mana_cost_run: int = 1 # gasto por segundo

@export var mana_regen: int = 5
@export var time_mana_regen: int = 3 # tempo em segundos de regen

# CONFIGURAÇÕES VIDA
@export var hp_regen: int = 5
@export var time_hp_regen: int = 3 # tempo em segundos de regen


# carrega o script de mostrar na tela
const show_text = preload("res://components/scenes/ShowText.tscn")

# barras de exibição (GUI - GRAPHICAL USER INTERFACE)
@onready var hp_bar = $CanvasLayer/HUD/HPBar
@onready var mp_bar = $CanvasLayer/HUD/MPBar
@onready var xp_bar = $CanvasLayer/HUD/XPBar
@onready var level_label = $CanvasLayer/HUD/LevelLabel
@onready var milhoGUI = $CanvasLayer/HUD/Count_milho
@onready var cenouraGUI = $CanvasLayer/HUD/Count_cenoura
@onready var batataGUI = $CanvasLayer/HUD/Count_batata

@onready var potato_aura_scene = preload("res://plantações/scenes/PotatoAura.tscn")


# VARIÁVEIS DE PROGRESSO
@export var hp: int = 50
@export var max_hp: int = 50

@export var mana: int = 50
@export var max_mana: int = 50

@export var level: int = 1

@export var xp_atual: int = 0
@export var xp_levelup: int = 0

# fórmula de crescimento
@export var xp_base: int = 50
@export var xp_multiplicador: float = 1.5 # controla a progressão de xp para Level Up

# INVENTÁRIO DE VEGETAIS
var corn_amount:int = 3
var carrot_amount:int = 3
var potato_amount:int = 2

var can_use_item: bool = true
@export var item_cooldown: float = 0.5

# =========================
# ESTATÍSTICAS FINAIS
# =========================
var total_vegetables:int = 0
var total_monsters_killed:int = 0
var total_xp_gained:int = 0


# exporta objetos (como a árvore de animação)
@export_category("Objects")
@export var _animation_tree: AnimationTree = null
@export var _attack_timer: Timer = null
@onready var _mana_timer = $ManaTimer
@onready var _hp_timer = $HPTimer
@onready var _run_mana_timer = $RunManaTimer

@onready var wave_label = $CanvasLayer/HUD/WaveLabel
@onready var time_label = $CanvasLayer/HUD/TimeLabel
var wave_manager = null

@onready var plant_menu=$CanvasLayer/PlantMenu
var current_plant = null

# knockback
var knockback: Vector2 = Vector2.ZERO

@export var knockback_force: float = 150.0
@export var knockback_friction: float = 0.15

# prepara as animações
func _ready() -> void:

	_animation_tree.active = true
	_state_machine = _animation_tree["parameters/playback"]

	plant_menu.selected.connect(_on_plant_menu_selected)

	_mana_timer.wait_time = time_mana_regen
	_mana_timer.start()

	_hp_timer.wait_time = time_hp_regen
	_hp_timer.start()

	calcular_xp_levelup()
	update_hud()
	
	MusicManager.stop_music()

	# espera um frame para garantir que o WaveManager entrou na árvore
	await get_tree().process_frame

	wave_manager = get_tree().get_first_node_in_group("wave_manager")

	if wave_manager:

		wave_manager.wave_changed.connect(
			_on_wave_changed
		)

		wave_manager.game_won.connect(
			_on_game_won
		)
	

# main do Godot
func _physics_process(_delta: float) -> void:
	if is_dead:
		return
	_move()
	_attack()
	_animate()
	
	_handle_item_use()
	
	velocity += knockback
	knockback = knockback.lerp(
		Vector2.ZERO,
		knockback_friction
	)

	move_and_slide()
	
	check_plant_menu()
	
# função de movimentação
func _move() -> void:
	var _direction: Vector2 = Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	
	# se estou pressionando alguma tecla de movimento
	if _direction != Vector2.ZERO:
		# ativa a animação do player
		_animation_tree["parameters/idle/blend_position"] = _direction
		_animation_tree["parameters/walk/blend_position"] = _direction
		_animation_tree["parameters/attack/blend_position"] = _direction
		
		# se estiver correndo
		if Input.is_action_pressed("run"):
			if mana >= mana_cost_run:
				move_speed = 2 * original_move_speed

				# inicia timer apenas uma vez
				if _run_mana_timer.is_stopped():
					_run_mana_timer.start()

			else:
				move_speed = original_move_speed
		else:
			move_speed = original_move_speed
			# para gastar mana
			_run_mana_timer.stop()	
		
		# velocidade normalizada aplicando aceleração
		# ACELERA
		velocity.x = lerp(velocity.x, _direction.normalized().x * move_speed, _acceleration)
		velocity.y = lerp(velocity.y, _direction.normalized().y * move_speed, _acceleration)
		return
		
	# velocidade é zero
	# passa a fricção (DESACELERA)
	velocity.x = lerp(velocity.x, _direction.normalized().x * move_speed, _friction)
	velocity.y = lerp(velocity.y, _direction.normalized().y * move_speed, _friction)
	
# função de ataque

func _attack() -> void:
	if Input.is_action_just_pressed("attack") and not _is_attacking:
		# sem mana suficiente
		if mana < mana_cost_attack:

			print("Mana insuficiente!")

			var txt = show_text.instantiate()
			get_tree().current_scene.add_child(txt)

			txt.show_text(
				"SEM MANA",
				$DamagePoint.global_position + Vector2(-20,-5),
				Color.BLUE
			)
			return
		# gasta mana
		mana -= mana_cost_attack
		
		update_hud()

		set_physics_process(false)

		_attack_timer.start()

		_is_attacking = true

# função de animação	
func _animate() -> void:	
	# se estiver atacando
	if _is_attacking:
		_state_machine.travel("attack")
		await get_tree().create_timer(0.2).timeout
		$attack.play()
		return
	
	# se estiver se movendo, então está ANDANDO (walk)
	if velocity.length() > 2:
		_state_machine.travel("walk")
		return
		
	# está PARADO (idle)
	_state_machine.travel("idle")

# quando acabar o tempo do timer de ataque (fim da animação de ataque - 0.4s)
func _on_attack_timer_timeout() -> void:
	# reativa a física (volta a se mover)
	set_physics_process(true)
	_is_attacking = false

# quando um objeto entrar na área de ataque
func _on_attack_area_body_entered(_body: Node2D) -> void:
	# se o objeto for inimigo
	if _body.is_in_group("enemy"):
		var dmg: int = randi_range(1, 5) + level
		# subtrai a vida do inimigo com dano aleatório
		_body.update_health(dmg)
		if _body.hp <= 0:
			total_monsters_killed += 1
		
		_body.apply_knockback(global_position)
		
		# exibe na tela
		var txt = show_text.instantiate()
		get_tree().current_scene.add_child(txt)

		txt.show_text(
			"-" + str(dmg),
			$DamagePoint.global_position + Vector2(-20, -5),
			Color.RED
		)

func update_health(damage: int) -> void:
	hp -= damage
	
	update_hud()
	
	if hp <= 0:
		die()

func die() -> void:
	# morreu
	is_dead = true
	_state_machine.travel("death")
	$gameover.play()
	# espera um tempo para renascer
	await get_tree().create_timer(3.5).timeout
	#get_tree().reload_current_scene() # recarrega a cena
	
	GameStats.level = level
	GameStats.monsters = total_monsters_killed
	GameStats.xp = total_xp_gained
	GameStats.vegetables = total_vegetables
	GameStats.win = false

	get_tree().change_scene_to_file(
		"res://win/VictoryScreen.tscn"
	)
	
	
func apply_knockback(origin: Vector2):
	var direction = origin.direction_to(global_position)

	knockback = direction * knockback_force


func calcular_xp_levelup():

	xp_levelup = int(
		xp_base * pow(level, xp_multiplicador)
	)


func ganhar_xp(valor: int):

	xp_atual += valor
	total_xp_gained += valor
	
	update_hud()

	verificar_levelup()


func verificar_levelup():

	while xp_atual >= xp_levelup:

		xp_atual -= xp_levelup

		subir_level()


func subir_level():

	level += 1

	# aumenta atributos
	max_hp += 10
	max_mana += 5
	move_speed += 3

	# recupera tudo ao subir
	hp = max_hp
	mana = max_mana
	
	# atualiza na tela
	calcular_xp_levelup()
	
	update_hud()
	
	# exibe na tela
	var txt = show_text.instantiate()
	get_tree().current_scene.add_child(txt)

	txt.show_text(
		"LEVEL UP!",
		$DamagePoint.global_position + Vector2(-20, -5),
		Color.WHITE
	)

# atualiza a GUI
func update_hud():
	hp_bar.update_bar(hp, max_hp)
	mp_bar.update_bar(mana, max_mana)
	xp_bar.update_bar(xp_atual, xp_levelup)

	level_label.text = "LV " + str(level)
	
	milhoGUI.text = str(corn_amount)
	cenouraGUI.text = str(carrot_amount)
	batataGUI.text = str(potato_amount)

# REGEN DE HP
func _on_hp_timer_timeout() -> void:
	if is_dead:
		return

	# evita passar do máximo
	if hp < max_hp:

		hp += hp_regen + level

		hp = min(hp, max_hp)

		update_hud()


# REGEN DE MANA
func _on_mana_timer_timeout() -> void:
	if is_dead:
		return

	# evita passar do máximo
	if mana < max_mana:

		mana += mana_regen + level

		mana = min(mana, max_mana)

		update_hud()

var menu_opened: bool = false
# interação
func _input(event):
	
	if event.is_action_pressed("interact"):

		var areas = $InteractArea.get_overlapping_areas()

		for area in areas:

			var obj = area.get_parent()

			if obj is Plant:

				current_plant = obj

				# colher
				if obj.planted:

					obj.harvest(self)

				# abrir menu
				else:
					if not menu_opened:
						plant_menu.show()
					else:
						plant_menu.hide()
						
					menu_opened = not menu_opened
					
					
func _on_run_mana_timer_timeout():

	if is_dead:
		return

	# só gasta se continuar correndo
	if Input.is_action_pressed("run"):

		mana -= mana_cost_run

		mana = max(0, mana)

		update_hud()

		# acabou a mana
		if mana <= 0:

			_run_mana_timer.stop()

	else:

		_run_mana_timer.stop()


func add_item(item_type):
	var multiplier: int = 3
	match item_type:

		Plant.PlantType.CORN:
			corn_amount += 1 * multiplier

		Plant.PlantType.CARROT:
			carrot_amount += 1 * multiplier

		Plant.PlantType.POTATO:
			potato_amount += 1 * multiplier
	
	total_vegetables += 1 * multiplier
	
	update_hud()

func remove_item(item_type):

	match item_type:

		Plant.PlantType.CORN:

			if corn_amount <= 0:
				return false

			corn_amount -= 1


		Plant.PlantType.CARROT:

			if carrot_amount <= 0:
				return false

			carrot_amount -= 1


		Plant.PlantType.POTATO:

			if potato_amount <= 0:
				return false

			potato_amount -= 1


	update_hud()

	return true

func _on_plant_menu_selected(type):

	if current_plant:

		# tenta gastar item
		if remove_item(type):

			current_plant.plant(type)

		else:

			var txt = show_text.instantiate()

			get_tree().current_scene.add_child(txt)

			txt.show_text(
				"SEM VEGETAIS",
				$DamagePoint.global_position + Vector2(-30,-5),
				Color.YELLOW
			)

		current_plant = null

		plant_menu.hide()


func check_plant_menu():

	if not menu_opened:
		return

	var areas = $InteractArea.get_overlapping_areas()

	var found_plant = false

	for area in areas:

		var obj = area.get_parent()

		if obj is Plant:
			found_plant = true
			break

	# saiu da área
	if not found_plant:

		plant_menu.hide()

		menu_opened = false

		current_plant = null


func _handle_item_use():

	if not can_use_item:
		return

	if Input.is_action_just_pressed("item_1"):
		use_item(Plant.PlantType.CORN)

	elif Input.is_action_just_pressed("item_2"):
		use_item(Plant.PlantType.CARROT)

	elif Input.is_action_just_pressed("item_3"):
		use_item(Plant.PlantType.POTATO)
		

func use_item(type):

	if not can_use_item:
		return

	match type:

		Plant.PlantType.CORN:
			if corn_amount <= 1:
				var txt = show_text.instantiate()

				get_tree().current_scene.add_child(txt)

				txt.show_text(
					"ECONOMIZE MILHOS!",
					$DamagePoint.global_position + Vector2(-30,-5),
					Color.YELLOW
				)
				return

			corn_amount -= 1
			mana = min(max_mana, mana + randi_range(10, 25) + level)

		Plant.PlantType.CARROT:
			if carrot_amount <= 1:
				var txt = show_text.instantiate()

				get_tree().current_scene.add_child(txt)

				txt.show_text(
					"ECONOMIZE CENOURAS!",
					$DamagePoint.global_position + Vector2(-30,-5),
					Color.YELLOW
				)
				return

			carrot_amount -= 1
			hp = min(max_hp, hp + randi_range(10, 20) + level)

		Plant.PlantType.POTATO:
			if potato_amount <= 1:
				var txt = show_text.instantiate()

				get_tree().current_scene.add_child(txt)

				txt.show_text(
					"ECONOMIZE BATATAS!",
					$DamagePoint.global_position + Vector2(-30,-5),
					Color.YELLOW
				)
				return

			potato_amount -= 1
			activate_potato_skill()

	update_hud()

	_start_item_cooldown()
	
func activate_potato_skill():

	var aura = potato_aura_scene.instantiate()

	get_tree().current_scene.add_child(aura)

	aura.global_position = global_position

	aura.start_aura(self)
	
	
func _start_item_cooldown():

	can_use_item = false

	await get_tree().create_timer(item_cooldown).timeout

	can_use_item = true


func _on_wave_changed(wave, time_left):

	wave_label.text = "ONDA " + str(wave)

	time_label.text = str(int(time_left)) + "s"


func _on_game_won():

	GameStats.level = level
	GameStats.monsters = total_monsters_killed
	GameStats.xp = total_xp_gained
	GameStats.vegetables = total_vegetables
	GameStats.win = true

	get_tree().change_scene_to_file(
		"res://win/VictoryScreen.tscn"
	)
