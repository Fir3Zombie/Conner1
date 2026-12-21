extends CharacterBody2D

@export var gravity := 2000.0
const SPEED = 1600.0
const JUMP_VELOCITY = -1500.0

var current_dir := "right"
var can_move := true
var can_attack := true
var moving := false
var attacking := false
var jumps_remaining := 1
var _hit_this_swing := []

@onready var health_bar = $CanvasLayer/Control/health_bar
@onready var attack_area = $attack_area
@onready var anim = $AnimatedSprite2D
@onready var AC = $attack_cooldown
@onready var LA = $attack_area/left_attack
@onready var RA = $attack_area/right_attack

func _ready():
	$CanvasLayer/Control/Label.hide()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		can_attack = false

	if can_move and Input.is_action_just_pressed("ui_up") and jumps_remaining > 0:
		jumps_remaining -= 1
		velocity.y = JUMP_VELOCITY

	if is_on_floor():
		jumps_remaining = 1
		can_attack = true

	if can_move:
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction != 0.0:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0.0, SPEED)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	moving = abs(velocity.x) > 1.0 or not is_on_floor()

	attack()
	player_movement()
	move_and_slide()
	animation()
	update_health()
	
	if Global.player_health <= 0:
		$CanvasLayer/Control/Label.show()
		anim.play("dead")

func player_movement() -> void:
	if attacking:
		return

	if Input.is_action_pressed("ui_right"):
		current_dir = "right"
	elif Input.is_action_pressed("ui_left"):
		current_dir = "left"

	if not is_on_floor():
		anim.play("jump")
	elif Input.is_action_pressed("ui_right") or Input.is_action_pressed("ui_left"):
		anim.play("movement")
	else:
		anim.play("idle")

func animation() -> void:
	if current_dir == "right":
		anim.flip_h = true
		
		RA.set_deferred("disabled", false)
		LA.set_deferred("disabled", true)
		

	elif current_dir == "left":
		anim.flip_h = false
		
		RA.set_deferred("disabled", true)
		LA.set_deferred("disabled", false)

func attack() -> void:
	if can_attack and not attacking and Input.is_action_just_pressed("ui_attack"):
		velocity.x = 0.0
		attacking = true
		can_move = false
		_hit_this_swing.clear()
		anim.play("attack")
		print("PLAYER ATTACKS")
		AC.start()
		_check_current_overlaps()

func _check_current_overlaps() -> void:
	for body in attack_area.get_overlapping_bodies():
		_try_damage(body)
	for area in attack_area.get_overlapping_areas():
		_try_damage(area)

func _try_damage(target: Node) -> void:
	if not attacking or target in _hit_this_swing:
		return
	
	var enemy_node: Node = target
	if not (enemy_node.has_method("enemy1") or enemy_node.is_in_group("enemy")):
		if enemy_node.get_parent() and (enemy_node.get_parent().has_method("enemy1") or enemy_node.get_parent().is_in_group("enemy")):
			enemy_node.get_parent()
		else:
			print("touches non-enemy", target.name)
			return
			
		_hit_this_swing.append(target)
		Global.enemy1_health -= 10
		print("Enemy health: ", Global.enemy1_health)

func player() -> void:
	pass

func _on_attack_cooldown_timeout() -> void:
	can_move = true
	attacking = false

func _on_attack_area_area_entered(area: Area2D) -> void:
	_try_damage(area)

func _on_attack_area_body_entered(body: Node2D) -> void:
	_try_damage(body)
	
func update_health():
	
	health_bar.value = Global.player_health
	
		
