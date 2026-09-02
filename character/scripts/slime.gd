extends CharacterBody2D
class_name Slime

var _player_ref = null
var hp: int = 10
var is_dead: bool = false

var damage_bonus:int = 0

# XP dado ao jogador
var xp: int = randi_range(25, 50)

@export_category("Objects")
@export var _texture: Sprite2D = null
@export var _animation: AnimationPlayer = null
@export var pode_atacar: bool = true

# carrega o script de mostrar na tela
const show_text = preload("res://components/scenes/ShowText.tscn")

@onready var healthbar = $HealthBar

var _move_speed: float = 40.0

# knockback
var knockback: Vector2 = Vector2.ZERO

@export var knockback_force: float = 150.0
@export var knockback_friction: float = 0.15

# variáveis de MOBS ELITE
var is_elite: bool = false

@export var elite_hp_multiplier: float = 1.8
@export var elite_damage_multiplier: float = 1.5
@export var elite_xp_multiplier: float = 2.0

# entrou na área de detecção
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("character"):
		_player_ref = body

# saiu da área de detecção
func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("character"):
		_player_ref = null
		
#func _ready() -> void:
	#healthbar.init_health(hp)
				
func _physics_process(delta: float) -> void:
	if is_dead:
		return
		
	_animate()
	
	if _player_ref != null:
		# se o jogador morreu, o mob para
		if _player_ref.is_dead:
			velocity = Vector2.ZERO
			move_and_slide()
			return
			
		var _direction: Vector2 = global_position.direction_to(_player_ref.global_position)
		var _distance: float = global_position.distance_to(_player_ref.get_node("HitPoint").global_position)
		
		# realiza o ataque se estiver próximo
		if _distance < 20 and pode_atacar:
			# dá dano ao jogador
			pode_atacar = false
			
			# dano aleatório entre ÍNICIO e FIM
			var dmg: int = randi_range(1, 5) + damage_bonus
			
			# se for elite, dará mais dano
			if is_elite:
				dmg = int(dmg * elite_damage_multiplier)
			
			_player_ref.update_health(dmg)
			_player_ref.apply_knockback(global_position)
			
			# exibe na tela
			var txt = show_text.instantiate()
			get_tree().current_scene.add_child(txt)
			

			txt.show_text(
				"-" + str(dmg),
				$DamagePoint.global_position + Vector2(-20, -5),
				Color.RED
			)
			
			# espera um tempinho antes do próximo ataque
			await get_tree().create_timer(1.0).timeout
			pode_atacar = true
			
		velocity = _direction * _move_speed

		# adiciona knockback
		velocity += knockback

		# reduz gradualmente a força
		knockback = knockback.lerp(
			Vector2.ZERO,
			knockback_friction
		)

		move_and_slide()
		
		
func _animate() -> void:
	if velocity.x > 0:
		_texture.flip_h = false
	elif velocity.x < 0:
		_texture.flip_h = true
	
	if velocity != Vector2.ZERO:
		_animation.play("walk")
		return
	_animation.play("idle")
		

func update_health(damage: int) -> void:
	if is_dead:
		return
		
	hp -= damage
	healthbar.health = hp
	
	#print("DANO:")
	#print(damage)
	#print("VIDA ATUAL:")
	#print(hp)
	
	if hp <= 0:
		is_dead = true
		_animation.play("death")
		$Death.play()
		if _player_ref != null:
			_player_ref.ganhar_xp(xp)

# ao terminar a animação
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if is_dead:
		# libera o inimigo (apaga-o)
		queue_free()


func apply_knockback(origin: Vector2):
	var direction = origin.direction_to(global_position)

	knockback = direction * knockback_force


func make_elite():

	if is_elite:
		return

	is_elite = true

	# aumenta atributos
	hp = int(hp * elite_hp_multiplier)

	xp = int(xp * elite_xp_multiplier)

	damage_bonus = int(
		damage_bonus * elite_damage_multiplier
	) + 2

	# visual
	scale *= 1.15

	_texture.modulate = Color(
		1.0,
		0.7,
		0.7
	)

	# atualiza barra
	healthbar.init_health(hp)

	# cria texto ELITE
	#var elite_text = Label.new()
#
	#elite_text.text = "ELITE"
	#elite_text.position = Vector2(-20,-35)
#
	#add_child(elite_text)
