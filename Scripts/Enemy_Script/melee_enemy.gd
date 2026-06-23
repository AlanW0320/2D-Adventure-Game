#Scripter:  Wong Zhen Fung
#Student ID: 2200235
extends CharacterBody2D

@export var speed: float = 40.0
@export var patrol_distance: float = 50.0
@export var idle_time: float = 1.5
@export var attack_cooldown: float = 2.0
@export var max_health: int = 3
@export var detection_offset: Vector2 = Vector2(20, 0)
@export var attack_offset: Vector2 = Vector2(16, 0)

var direction: int = 1
var start_position: Vector2
var idle_timer: float = 0.0
var is_idle: bool = false
var is_attacking: bool = false
var current_target: Node2D = null
var can_attack: bool = true
var current_health: int
var is_dead: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hit_box: Area2D = $AttackHitBox
@onready var detection_area: Area2D = $DetectionArea

func _ready() -> void:
	current_health = max_health
	start_position = global_position
	anim.play("walk")
	_update_facing_direction()

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	# During attack → stop patrol
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if is_idle:
		idle_timer -= delta
		if idle_timer <= 0.0:
			is_idle = false
			direction *= -1
			_update_facing_direction()
			anim.play("walk")
		return

	# Patrol movement
	velocity.x = speed * direction
	move_and_slide()

	if anim.animation != "walk":
		anim.play("walk")

	if abs(global_position.x - start_position.x) >= patrol_distance:
		_start_idle()

func _start_idle() -> void:
	is_idle = true
	idle_timer = idle_time
	velocity = Vector2.ZERO
	anim.play("idle")

func _update_facing_direction() -> void:
	anim.flip_h = direction < 0

	# Offset follows direction
	attack_hit_box.position = Vector2(abs(attack_offset.x) * direction, attack_offset.y)
	detection_area.position = Vector2(abs(detection_offset.x) * direction, detection_offset.y)

func _start_attack() -> void:
	if not can_attack or is_dead:
		return

	is_attacking = true
	is_idle = false
	velocity = Vector2.ZERO

	# Attack animation always plays fully
	anim.play("attack")
	can_attack = false

	# Wait for animation to finish fully
	await anim.animation_finished

	# End attack after animation is complete
	_end_attack()

	# Attack cooldown
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

	# If player is still here → start again
	if current_target != null:
		_start_attack()

func _end_attack() -> void:
	is_attacking = false
	# Only return to idle if no target
	if current_target == null and not is_dead:
		anim.play("idle")

###########################################################
# Damage, Death, and Hit Feedback
###########################################################
func take_damage(amount: int) -> void:
	if is_dead:
		return

	current_health -= amount
	if anim.sprite_frames.has_animation("hurt"):
		anim.play("hurt")
		show_hit_feedback()

	if current_health <= 0:
		die()

func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO

	print("Enemy die")

	if anim.sprite_frames.has_animation("dead"):
		anim.play("dead")
	else:
		print("'dead' animation not perform")

	await get_tree().create_timer(2.0).timeout
	
	queue_free()

func show_hit_feedback() -> void:
	anim.modulate = Color(1, 0.3, 0.3)
	var tween := create_tween()
	tween.tween_property(anim, "modulate", Color(1,1,1), 0.2)

###########################################################
# Signals
###########################################################
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		current_target = body
		if can_attack:
			_start_attack()

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		current_target = null

func _on_attack_hit_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		# Example: body.take_damage(10)
		print("Player hit!")
