extends CharacterBody2D

var player_chase := false
var player_in_attack_zone := false
var enemy_alive := true
var can_move := true
var attacking := false

const SPEED = 1000.0

@export var gravity := 2000.0

var player: CharacterBody2D = null

@onready var anim = $AnimatedSprite2D
@onready var attacking_cd = $attacking_cooldown
func _ready() -> void:
	print("enemy ready", name)
func _physics_process(delta: float) -> void:
	if Global.enemy1_health <= 0 and enemy_alive:
		enemy_alive = false
		Global.enemy1_health = 0
		can_move = false
		player_chase = false
		player_in_attack_zone = false
		attacking = false
		velocity = Vector2.ZERO
		
		anim.play("death")
		print("enemy dead")
		move_and_slide()
		queue_free()
		return

	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	if attacking:
		velocity.x = 0.0
		move_and_slide()
		return

	if not can_move:
		velocity.x = 0.0
		anim.play("idle")
		move_and_slide()
		return

	if player_chase and is_instance_valid(player):
		var dx := player.global_position.x - global_position.x
		var direction := signf(dx)
		if direction != 0.0:
			anim.flip_h = direction < 0.0
		if abs(dx) > 10.0:
			velocity.x = direction * SPEED
			anim.play("movement")
		else:
			velocity.x = 0.0
			anim.play("idle")
	else:
		velocity.x = 0.0
		anim.play("idle")

	move_and_slide()
	update_health()
	



func _on_detection_radius_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_chase = true
		print("player detected")

func _on_detection_radius_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		player_chase = false
		print("player left detection area")

func enemy1() -> void:
	pass

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("player") and enemy_alive:
		if Global.player_health > 0:
			player_in_attack_zone = true
			if attacking_cd.is_stopped():
				attacking_cd.start()
		elif Global.player_health < 0:
			attacking_cd.stop()

func _on_attack_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_attack_zone = false
		attacking = false
		can_move = true

func _on_attacking_cooldown_timeout() -> void:
	if not enemy_alive or not player_in_attack_zone:
		attacking = false
		can_move = true
		print("hello world")
		return

	attacking = true
	can_move = false
	anim.play("attack")
	Global.player_health -= 10
	print("player health:", Global.player_health)

	await get_tree().create_timer(0.35).timeout
	attacking = false
	can_move = true
	if player_in_attack_zone and enemy_alive:
		attacking_cd.start()
		
func update_health():
	var health_bar = $health_bar
	
	health_bar.value = Global.enemy1_health
	
	if Global.enemy1_health >= 100:
		health_bar.hide()
	else:
		health_bar.show()
