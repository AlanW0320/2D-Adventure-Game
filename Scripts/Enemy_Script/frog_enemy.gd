#Scripter:  Wong Yi Siong
#Student ID: 2107164
extends CharacterBody2D

class_name FrogEnemy

@onready var animated_sprite = $AnimatedSprite2D
@onready var detection_area = $DetectionArea
@onready var attack_hit_box = $AttackHitBox
@onready var jump_timer = $JumpTimer

@export var jump_speed_horizontal = 30.0
@export var jump_speed_vertical = -150.0
@export var attack_damage = 2
@export var max_health = 4
@export var jump_interval = 2.0
@export var patrol_range: float = 70.0

enum State { PATROL, CHASE, IDLE, ATTACK, HURT, DEAD }
var current_state = State.PATROL
var current_health = max_health
var player_node: CharacterBody2D
var patrol_direction = 1.0
var initial_position: Vector2

func _ready():
	current_health = max_health
	initial_position = global_position
	
	# Disable the attack hitbox of the frog until it is ready to attack
	attack_hit_box.monitoring = false
	
	# Find the player node
	var players = get_tree().get_nodes_in_group("Player")
	if not players.is_empty():
		player_node = players[0]
	
	animated_sprite.play("idle")
	
	# Connect to the animation finished signal for state changes
	animated_sprite.animation_finished.connect(_on_animated_sprite_2d_animation_finished)

func _physics_process(delta):
	# Handle gravity
	if not is_on_floor():
		velocity.y += 900 * delta
		
	match current_state:
		State.PATROL:
			_state_patrol(delta)
		State.CHASE:
			_state_chase(delta)
		State.IDLE:
			_state_idle(delta)
		State.ATTACK:
			_state_attack(delta)
		State.HURT:
			_state_hurt(delta)
		State.DEAD:
			_state_dead(delta)
			
	move_and_slide()
	
# --- State Functions ---
func _state_patrol(delta):
	if abs(global_position.x - initial_position.x) >= patrol_range:
		patrol_direction *= -1
		initial_position = global_position
		
	velocity.x = patrol_direction * jump_speed_horizontal
	animated_sprite.play("walk")
	animated_sprite.flip_h = patrol_direction < 0

func _state_idle(delta):
	velocity.x = 0
	animated_sprite.play("idle")
	
func _state_chase(delta):
	if player_node:
		var direction_to_player = sign(player_node.global_position.x - global_position.x)
		velocity.x = direction_to_player * jump_speed_horizontal
		animated_sprite.flip_h = direction_to_player < 0

func _state_attack(delta):
	velocity.x = 0
	velocity.y = 0

func _state_hurt(delta):
	velocity.x = 0
	velocity.y = 0
	animated_sprite.play("hurt")

func _state_dead(delta):
	set_physics_process(false)
	animated_sprite.play("death")
	$CollisionShape2D.disabled = true
	await animated_sprite.animation_finished
	queue_free()

# --- Public Functions ---
func take_damage(amount: int):
	if current_state == State.DEAD:
		return
		
	current_health -= amount
	current_state = State.HURT
	
	await animated_sprite.animation_finished
	
	if current_health <= 0:
		current_state = State.DEAD
	else:
		if player_node:
			current_state = State.CHASE
		else:
			current_state = State.IDLE

# --- Signal Functions ---
func _on_detection_area_body_entered(body):
	if body.is_in_group("Player"):
		player_node = body
		current_state = State.CHASE
		jump_timer.start(jump_interval)
		# Enable attack hitbox when player enters the detection area
		attack_hit_box.monitoring = true
		# Immediately change the animation to "walk" to prevent...
		# ...the scence of "walk" and "attack" animations playing at the same time
		animated_sprite.play("walk")
		
func _on_detection_area_body_exited(body):
	if body.is_in_group("Player"):
		current_state = State.PATROL
		jump_timer.stop()
		# Disable attack hitbox when player leaves from the detection area
		attack_hit_box.monitoring = false
	
func _on_attack_hit_box_body_entered(body):
	if body.is_in_group("Player"):
		# Set the state and play the attack animation
		current_state = State.ATTACK
		animated_sprite.play("attack")
		
		# Player deals damage to the frog enemy through the take_damage() function
		if body.has_method("take_damage"):
			body.take_damage(attack_damage)
			
func _on_animated_sprite_2d_animation_finished():
	# Transition out of the attack state when the attack animation is done
	if animated_sprite.animation == "attack":
		current_state = State.CHASE
	# Transition out of the hurt state when the hurt animation is done
	if animated_sprite.animation == "hurt":
		current_state = State.CHASE
	
func _on_jump_timer_timeout():
	if current_state == State.CHASE and is_on_floor():
		velocity.y = jump_speed_vertical
		var direction_to_player = sign(player_node.global_position.x - global_position.x)
		velocity.x = direction_to_player * jump_speed_horizontal
		animated_sprite.play("walk")
