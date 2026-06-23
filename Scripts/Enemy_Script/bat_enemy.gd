#Scripter:  Wong Yi Siong
#Student ID: 2107164
extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hit_box: Area2D = $AttackHitBox
@onready var detection_area: Area2D = $DetectionArea
@onready var take_damage_area: Area2D = $TakeDamageArea
@onready var attack_timer: Timer = Timer.new()

@export var speed: float = 40.0
@export var patrol_distance: float = 100.0
@export var idle_time: float = 1.5
@export var attack_cooldown: float = 2.0
@export var max_health: int = 3
@export var attack_range: float = 30.0
@export var damage_amount: int = 1 # Damage value for the bat's attack

var direction: int = 1
var start_position: Vector2
var is_patrolling: bool = true
var is_attacking: bool = false
var is_hit: bool = false
var current_target: Node2D = null
var current_health: int
var is_dead: bool = false

# --- Built-in Methods ---
func _ready() -> void:
	current_health = max_health
	start_position = global_position
	anim.play("fly")
	
	# Add and configure the attack timer
	add_child(attack_timer)
	attack_timer.one_shot = true
	attack_timer.wait_time = attack_cooldown
	attack_timer.timeout.connect(_on_attack_cooldown_finished)

	# Connect signals from the Area2D nodes
	detection_area.body_entered.connect(_on_detection_area_body_entered)
	detection_area.body_exited.connect(_on_detection_area_body_exited)
	attack_hit_box.body_entered.connect(_on_attack_hit_box_body_entered)
	take_damage_area.area_entered.connect(_on_take_damage_area_area_entered)
	
	# Connect to the animation finished signal for state changes
	anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	if is_dead or is_attacking or is_hit:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	if current_target:
		# Chasing logic
		var chase_direction = (current_target.global_position - global_position).normalized()
		velocity = chase_direction * speed
		
		# Set sprite flip based on chase direction
		if chase_direction.x > 0:
			anim.flip_h = false
		elif chase_direction.x < 0:
			anim.flip_h = true
		
		# Attack player when player enters detection area
		if global_position.distance_to(current_target.global_position) < attack_range and attack_timer.is_stopped():
			_start_attack()
	
	elif is_patrolling:
		# Patrol logic
		velocity.x = speed * direction
		# Set sprite flip based on patrol direction
		if direction > 0:
			anim.flip_h = false
		else:
			anim.flip_h = true
		
		if abs(global_position.x - start_position.x) >= patrol_distance:
			direction *= -1
			start_position = global_position
	
	move_and_slide()

	# Manage animations
	if not is_attacking and not is_hit and not is_dead:
		if velocity.length() > 0:
			anim.play("fly")
		else:
			anim.play("idle")
			
# --- Custom Methods ---
func _start_attack() -> void:
	is_attacking = true
	anim.play("attack")
	
	# Deal damage to the player
	if current_target and current_target.has_method("take_damage"):
		current_target.take_damage(damage_amount)
	
func _end_attack() -> void:
	is_attacking = false
	is_hit = false

# --- Damage, Death, and Hit Feedback ---
func take_damage(amount: int) -> void:
	if is_dead:
		return
	
	current_health -= amount
	is_hit = true
	anim.play("hurt")
	show_hit_feedback()
	
	if current_health <= 0:
		die()

func die() -> void:
	is_dead = true
	# Disable all functionality and collision when dead
	set_physics_process(false)
	$CollisionShape2D.disabled = true
	take_damage_area.monitoring = false
	detection_area.monitoring = false
	attack_hit_box.monitoring = false
	
	print("Enemy is dead")
	if anim.sprite_frames.has_animation("dead"):
		anim.play("dead")
	
	await anim.animation_finished
	
	queue_free()

func show_hit_feedback() -> void:
	anim.modulate = Color(1, 0.3, 0.3)
	var tween := create_tween()
	tween.tween_property(anim, "modulate", Color(1,1,1), 0.2)

# --- Signals ---
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		current_target = body
		is_patrolling = false

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		current_target = null
		is_patrolling = true
		_end_attack()
		
func _on_attack_hit_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		_start_attack()
		
func _on_take_damage_area_area_entered(area: Area2D):
	if area.get_parent().is_in_group("PlayerAttack"):
		take_damage(1)
		
func _on_attack_cooldown_finished():
	if current_target:
		_start_attack()

func _on_animation_finished():
	if anim.animation == "attack":
		_end_attack()
		attack_timer.start()
	if anim.animation == "hurt":
		is_hit = false
