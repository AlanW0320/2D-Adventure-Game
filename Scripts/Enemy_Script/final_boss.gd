#Scripter:  Wong Zhen Fung
#Student ID: 2200235
extends CharacterBody2D

# -------------------------
# Phase config
# -------------------------
@export var max_health_phase1: int = 20
@export var max_health_phase2: int = 15
@export var walk_speed: float = 60.0
@export var run_speed: float = 120.0
@export var enraged_speed_mult: float = 1.5

@export var idle_time_after_attack: float = 3.0
@export var attack_cooldown: float = 1.5

@export var ToxicEffectScene: PackedScene

# -------------------------
# Patrol config (distance-based)
# -------------------------
@export var patrol_distance: float = 100.0
@export var patrol_speed: float = 40.0
var patrol_direction: int = 1
var patrol_start_pos: Vector2
var is_patrolling: bool = true
var waiting: bool = false
@export var patrol_wait_time: float = 1.0

# -------------------------
# Detection / facing offsets
# -------------------------
var player_in_range: bool = false
@export var detection_offset: Vector2 = Vector2(20, 0)
@export var attack_offset: Vector2 = Vector2(20, 0)

# -------------------------
# State vars
# -------------------------
var current_health: int
var is_dead: bool = false
var enraged: bool = false
var target: Node2D = null

# -------------------------
# Nodes
# -------------------------
@onready var sprite_phase1: AnimatedSprite2D = $AnimatedSprite2D
@onready var sprite_phase2: AnimatedSprite2D = $"AnimatedSprite2D2"
@onready var detection_area: Area2D = $DetectionArea
@onready var attack_hitbox: Area2D = $AttackHitBox

@onready var ui_layer: CanvasLayer = $UI
@onready var warning_label: Label = $UI/WarningLabel
@onready var victory_label: Label = $UI/VictoryLabel
@onready var restart_btn: Button = $UI/RestartBtn
@onready var menu_btn: Button = $UI/MainMenuBtn

@onready var wall_left_shape: CollisionShape2D = $"../BossZone/WallLeft/CollisionShape2D"
@onready var wall_right_shape: CollisionShape2D = $"../BossZone/WallRight/CollisionShape2D"

@onready var bgm_normal: AudioStreamPlayer2D = $"../BackgroundMusic"
@onready var bgm_boss: AudioStreamPlayer2D = $"../BossMusic"
@onready var bgm_victory: AudioStreamPlayer2D = $"../VictoryMusic"

# -------------------------
# Ready
# -------------------------
func _ready():
	current_health = max_health_phase1
	sprite_phase1.show()
	sprite_phase2.hide()
	attack_hitbox.monitoring = false

	warning_label.visible = false
	victory_label.visible = false
	restart_btn.visible = false
	menu_btn.visible = false

	_disable_walls()
	patrol_start_pos = global_position

# -------------------------
# Physics Process
# -------------------------
func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_update_facing()

	if is_patrolling and target == null:
		_patrol(delta)
	else:
		velocity.x = 0
		move_and_slide()

# -------------------------
# Current active sprite
# -------------------------
func _current_sprite() -> AnimatedSprite2D:
	return sprite_phase2 if enraged else sprite_phase1

# -------------------------
# Update facing direction & area positions
# -------------------------
func _update_facing():
	var facing = 1 if patrol_direction > 0 else -1
	_current_sprite().flip_h = facing < 0

	detection_area.position = Vector2(detection_offset.x * facing, detection_offset.y)
	attack_hitbox.position = Vector2(attack_offset.x * facing, attack_offset.y)

# -------------------------
# Patrol logic
# -------------------------
func _patrol(_delta: float) -> void:
	if waiting:
		velocity.x = 0
		_current_sprite().play("idle")
		move_and_slide()
		return

	velocity.x = patrol_direction * patrol_speed
	move_and_slide()
	_current_sprite().play("walk")

	if global_position.x > patrol_start_pos.x + patrol_distance:
		_start_wait(-1)
	elif global_position.x < patrol_start_pos.x - patrol_distance:
		_start_wait(1)

func _start_wait(new_direction: int) -> void:
	waiting = true
	velocity.x = 0
	_current_sprite().play("idle")
	move_and_slide()
	patrol_direction = new_direction
	await get_tree().create_timer(patrol_wait_time).timeout
	waiting = false

# -------------------------
# Boss Zone Walls
# -------------------------
func _disable_walls():
	wall_left_shape.set_deferred("disabled", true)
	wall_right_shape.set_deferred("disabled", true)

func _enable_walls():
	wall_left_shape.set_deferred("disabled", false)
	wall_right_shape.set_deferred("disabled", false)

# -------------------------
# Player enters boss zone
# -------------------------
func _on_boss_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and not is_dead:
		_enable_walls()
		start_boss_fight()

# -------------------------
# Start Boss Fight
# -------------------------
func start_boss_fight():
	if bgm_normal and bgm_normal.playing:
		bgm_normal.stop()
	if bgm_boss:
		bgm_boss.play()

	warning_label.text = "⚠️ WARNING!!! FINAL BOSS ⚠️"
	warning_label.visible = true
	_camera_shake(10, 1.0)
	await get_tree().create_timer(2.0).timeout
	warning_label.visible = false

	is_patrolling = true
	_current_sprite().play("walk")

# -------------------------
# Detection
# -------------------------
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and not is_dead:
		target = body
		player_in_range = true
		is_patrolling = false
		_attack_cycle()

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_in_range = false

# -------------------------
# Attack cycle
# -------------------------
func _attack_cycle():
	while target and not is_dead:
		var choice = randi() % 3
		match choice:
			0: _attack1()
			1: _attack2()
			2: _attack3()

		await get_tree().create_timer(idle_time_after_attack).timeout

		if not player_in_range:
			target = null
			is_patrolling = true
			break

# -------------------------
# Individual attacks
# -------------------------
func _attack1():
	_current_sprite().play("attack1")
	_enable_hitbox()

func _attack2():
	_current_sprite().play("attack2")
	_enable_hitbox()

func _attack3():
	_current_sprite().play("attack3")
	_enable_hitbox()

func _enable_hitbox():
	attack_hitbox.monitoring = true
	await get_tree().create_timer(0.4).timeout
	attack_hitbox.monitoring = false

# -------------------------
# Take damage
# -------------------------
func take_damage(amount: int):
	if is_dead: return

	current_health -= amount
	_current_sprite().play("hurt")

	if not enraged and current_health <= 10:
		_trigger_enrage()
	elif current_health <= 0:
		_die()

# -------------------------
# Enrage transition
# -------------------------
func _trigger_enrage():
	enraged = true
	current_health = max_health_phase2

	sprite_phase1.hide()
	sprite_phase2.show()
	sprite_phase2.play("enraged_idle")

	walk_speed *= enraged_speed_mult
	run_speed *= enraged_speed_mult

# -------------------------
# Death
# -------------------------
func _die():
	is_dead = true
	_current_sprite().play("dead")
	attack_hitbox.monitoring = false

		# Stop boss music
	if bgm_boss.playing:
		bgm_boss.stop()

	# Play victory music
	if bgm_victory:
		bgm_victory.play()

	victory_label.visible = true
	restart_btn.visible = true
	menu_btn.visible = true

# -------------------------
# Hitbox damage
# -------------------------
func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and not is_dead:
		if body.has_method("take_damage"):
			body.take_damage(1)

# -------------------------
# Camera shake
# -------------------------
func _camera_shake(strength: float, duration: float):
	var cam = get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(strength, duration)
