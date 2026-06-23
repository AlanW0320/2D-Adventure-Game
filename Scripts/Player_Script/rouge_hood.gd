#Scripter:  Teh Kuan Yew
#Student ID: 2204999

extends CharacterBody2D
# This script controls the player character's movement, jumping, dashing,
# attacking, taking damage, and respawning.

# --- Nodes and components we reference ---
@onready var animation_player: AnimationPlayer = $AnimationPlayer  # Controls animations
@onready var sprite: Sprite2D = $Sprite2D                          # The player's sprite
@onready var sfx_attack: AudioStreamPlayer2D = $attack              # Attack sound effect
@onready var sfx_jump: AudioStreamPlayer2D = $jump                  # Jump sound effect

# --- Movement settings ---
@export_category("Movement Variables")
@export var move_speed = 125.0     # How fast the player runs left/right
@export var deceleration = 0.15    # How quickly the player slows down when not pressing keys
@export var gravity = 480.0        # Gravity pulling the player downward
var movement = Vector2()           # Stores horizontal input (-1 to 1)

# --- Dash settings ---
@export_category("Dash Variables")
@export var dash_speed = 398.1     # Speed when dashing
@export var face_right = true      # Which direction the player is facing
@export var dash_gravity = 0       # Gravity used while dashing
@export var dash_cooldown_time: float = 1.0  # Wait time before dash can be used again
var dash_key_pressed = 0           # Tracks if dash key was pressed
var is_dashing = false             # True while performing a dash
var can_dash: bool = true          # True if dash is ready to use
var dash_cooldown_timer: float = 0.0 # Timer to handle dash cooldown

# --- Jump settings ---
@export_category("Jumping Variables")
@export var jump_speed = 140.0     # Initial jump strength (higher = jump higher)
@export var acceleration = 300.0   # Extra force for higher jumps or double jumps
@export var jump_amount = 2        # How many jumps (2 = double jump)
@export var double_jump_cooldown_time: float = 0.3 # Delay to re-enable double jump
var can_double_jump: bool = true
var double_jump_cooldown_timer: float = 0.0

# --- Wall jump settings ---
@export_category("Wall Jumping Variables")
@export var wall_slide = 19.81     # Speed when sliding on a wall
@onready var leftRay: RayCast2D = $Raycast/leftRay   # Detects walls on the left
@onready var rightRay: RayCast2D = $Raycast/rightRay # Detects walls on the right
@export var wall_x_force = 200.0   # Horizontal push during wall jump
@export var wall_y_force = -220.0  # Vertical push during wall jump
var is_wall_jumping = false

# --- Attack settings ---
@export_category("Attack Variables")
@export var is_attack = false
@export var attack_duration := 0.8 # How long the attack lasts
var attack_locked = false          # Prevents spamming attacks
@onready var attack_collider: CollisionShape2D = $Attack/attack_collider # Hitbox for attacks
@export var is_alive: bool = true  # Is the player alive?

# --- Damage reaction settings ---
@export_category("Damage Reaction")
@export var knockback_force: float = 120.0 # Strength of knockback when hit
@export var knockback_duration: float = 0.3 # How long knockback lasts
var is_knockback: bool = false
var knockback_direction: Vector2 = Vector2.ZERO

# --- Skill (Disappear/Immune) settings ---
@export_category("Skill Variables")
@export var disappear_duration: float = 2.0  # Time spent invisible/immune
@export var disappear_cooldown: float = 5.0  # Time before skill can be used again
var is_disappearing: bool = false
var disappear_on_cooldown: bool = false
var is_immune: bool = false

# --- Respawn settings ---
@export_category("Respawn System")
@export var respawn_delay: float = 2.0       # Delay before respawning
var respawn_position: Vector2                # Where the player respawns
var is_respawning: bool = false


func _ready() -> void:
	# Runs once when the scene starts
	attack_collider.disabled = true         # Disable attack hitbox until attacking
	respawn_position = global_position      # Save starting position as respawn point
	animation_player.animation_finished.connect(_on_animation_finished) # Listen for animation ends


func _physics_process(delta: float) -> void:
	# Runs every physics frame to handle movement and actions
	if not is_alive or is_respawning:
		return
		
	update_cooldowns(delta)  # Reduce timers for dash/double jump
		
	# Apply gravity unless dashing or being knocked back
	if not is_dashing and not is_knockback:
		velocity.y += gravity * delta
	else:
		velocity.y += dash_gravity * delta

	set_animation()  # Choose which animation to play
	
	if not is_knockback:
		horizontal_movement() # Handle left/right movement and dash
		flip()                # Flip sprite to face moving direction
		jump()                # Handle jumping and double jumping
		wall()                # Handle wall sliding/jumping
		attack()              # Handle attacking
	
	move_and_slide()          # Apply movement to character


func _input(event: InputEvent) -> void:
	# Handles input events like attacks or skills
	if not is_alive or is_respawning or is_knockback:
		return
		
	if Input.is_action_just_pressed("ui_attack"):
		is_attack = true
	if Input.is_action_just_pressed("ui_skill"): 
		use_disappear_skill()


func update_cooldowns(delta: float) -> void:
	# Update timers for dash and double jump
	if not can_dash:
		dash_cooldown_timer -= delta
		if dash_cooldown_timer <= 0:
			can_dash = true
			dash_cooldown_timer = 0
			print("[Player] Dash cooldown finished")
	
	if not can_double_jump:
		double_jump_cooldown_timer -= delta
		if double_jump_cooldown_timer <= 0:
			can_double_jump = true
			double_jump_cooldown_timer = 0
			print("[Player] Double jump cooldown finished")


func set_animation():
	# Decides which animation to play based on state
	if not is_alive:
		if animation_player.has_animation("death") and animation_player.current_animation != "death":
			animation_player.play("death")
		return

	if is_knockback and animation_player.has_animation("attacked"):
		if animation_player.current_animation != "attacked":
			animation_player.play("attacked")
		return
		
	if attack_locked:
		return
		
	if is_disappearing:
		animation_player.play("dissapear")
		return
		
	if is_on_floor():
		if velocity.x != 0:
			animation_player.play("walk")
		else:
			animation_player.play("idle")
	else:
		if velocity.y < 0:
			animation_player.play("jump")
		elif velocity.y > 10:
			animation_player.play("fall")
	if is_on_wall():
		animation_player.play("fall")
	if is_dashing:
		animation_player.play("dash")


func horizontal_movement():
	# Handles left/right movement and starting a dash
	if not is_wall_jumping and is_alive and not is_knockback:
		movement = Input.get_axis("ui_left", "ui_right")
		if movement:
			velocity.x = movement * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed * deceleration)

	# Dash when pressing the dash key and conditions are met
	if Input.is_action_just_pressed("ui_dash") and dash_key_pressed == 0 and not Input.is_action_pressed("ui_accept") and can_dash and not is_knockback:
		dash_key_pressed = 1
		dash()


func flip():
	# Flips the player sprite depending on movement direction
	if velocity.x > 0.0:
		face_right = true
		scale.x = scale.y * 1
		wall_x_force = 200.0
	elif velocity.x < 0.0:
		face_right = false
		scale.x = scale.y * -1
		wall_x_force = -200.0


func jump():
	# Handles single and double jumping
	if is_dashing or not is_alive or is_knockback:
		return
	if is_on_floor():
		jump_amount = 2  # Reset jumps when landing
		can_double_jump = true
		double_jump_cooldown_timer = 0
		
		if Input.is_action_just_pressed("ui_accept"):
			jump_amount -= 1
			velocity.y -= lerp(jump_speed, acceleration, 0.1)
			sfx_jump.play()
	elif not is_on_floor():
		if jump_amount > 0 and can_double_jump:
			if Input.is_action_just_pressed("ui_accept"):
				jump_amount -= 1
				velocity.y -= lerp(jump_speed, acceleration, 1)
				sfx_jump.play()
				
			if Input.is_action_just_released("ui_accept"):
				velocity.y = lerp(velocity.y, gravity, 0.25)
				velocity.y *= 0.25


func wall():
	# Handles wall sliding and wall jumping
	if is_on_wall_only() and is_alive and not is_knockback:
		if velocity.y > wall_slide:
			velocity.y = wall_slide
		if Input.is_action_just_pressed("ui_accept"):
			if rightRay.is_colliding():
				velocity = Vector2(-wall_x_force, wall_y_force)
			elif leftRay.is_colliding():
				velocity = Vector2(wall_x_force, wall_y_force)
			onWall_logic()


func onWall_logic():
	# Temporary flag for wall jumping
	is_wall_jumping = true
	await get_tree().create_timer(0.15).timeout
	is_wall_jumping = false


func dash():
	# Starts the dash movement
	if not is_alive or is_knockback:
		return
		
	if dash_key_pressed == 1 and can_dash:
		is_dashing = true
	else:
		is_dashing = false

	velocity.x = dash_speed if face_right else -dash_speed
	dash_started()


func dash_started():
	# Handles dash cooldown and stopping dash after a short time
	if is_dashing:
		can_dash = false
		dash_cooldown_timer = dash_cooldown_time
		print("[Player] Dash used, cooldown started: ", dash_cooldown_time, " seconds")
		
		dash_key_pressed = 1
		await get_tree().create_timer(0.5).timeout
		velocity.x = 0
		is_dashing = false
		dash_key_pressed = 0


func attack():
	# Plays attack animation, enables hitbox, then disables after duration
	if Input.is_action_just_pressed("ui_attack") and not attack_locked and is_alive and not is_knockback:
		attack_locked = true
		is_attack = true
		attack_collider.disabled = false
		animation_player.play("attack")
		sfx_attack.play()

		await get_tree().create_timer(attack_duration).timeout

		attack_collider.disabled = true
		is_attack = false
		attack_locked = false


func use_disappear_skill() -> void:
	# Makes player invisible and immune for a short time
	if is_disappearing or not is_alive or disappear_on_cooldown or is_knockback:
		return

	print("[Player] Disappear activated: Immune ON")
	is_disappearing = true
	disappear_on_cooldown = true
	is_immune = true

	sprite.modulate = Color(1, 1, 1, 0.2)  # Make sprite semi-transparent
	animation_player.play("dissapear")

	await get_tree().create_timer(disappear_duration).timeout

	is_disappearing = false
	is_immune = false
	sprite.modulate = Color(1, 1, 1, 1)
	print("[Player] Immunity OFF")

	await get_tree().create_timer(disappear_cooldown).timeout
	disappear_on_cooldown = false


func reset_states():
	# Resets attack state if needed
	is_attack = false


func take_damage(amount: int, damage_source_position: Vector2 = Vector2.ZERO) -> void:
	# Called when the player takes damage
	print("[Player] take_damage called. Amount:", amount, "Immune:", is_immune, "Alive:", is_alive, "Global.health:", Global.health)

	if is_immune or not is_alive or is_respawning:
		print("[Player] Damage blocked or already dead/respawning.")
		return

	Global.health = clamp(Global.health - amount, 0, Global.max_health)
	print("[Player] Took damage:", amount, "Current health:", Global.health)
	
	apply_knockback(damage_source_position)

	if Global.health <= 0:
		die()


func apply_knockback(damage_source_position: Vector2) -> void:
	# Pushes the player backward when hit
	if damage_source_position != Vector2.ZERO:
		var horizontal_dir = sign(global_position.x - damage_source_position.x)
		knockback_direction = Vector2(horizontal_dir * 0.8, 0.2).normalized()
	else:
		knockback_direction = Vector2(-0.8 if face_right else 0.8, 0.2).normalized()
	
	is_knockback = true
	is_immune = true
	
	var reduced_knockback_force = knockback_force * 0.7  # Slightly reduce force
	velocity = knockback_direction * reduced_knockback_force
	
	print("[Player] Knockback applied: ", knockback_direction, " with force: ", reduced_knockback_force)
	
	if animation_player.has_animation("attacked"):
		animation_player.play("attacked")
	
	var knockback_timer = 0.0
	while knockback_timer < knockback_duration:
		knockback_timer += get_physics_process_delta_time()
		# Stop knockback faster by increasing dampening factor
		velocity.x = move_toward(velocity.x, 0, reduced_knockback_force * get_physics_process_delta_time() * 3)
		velocity.y += gravity * get_physics_process_delta_time() * 0.5  
		await get_tree().physics_frame
	
	var immunity_after_knockback = 0.8  
	await get_tree().create_timer(immunity_after_knockback).timeout
	
	is_knockback = false
	is_immune = false
	velocity.x = 0 
	print("[Player] Knockback finished, immunity ended")


func die() -> void:
	# Called when player health reaches zero
	if not is_alive:
		return
		
	is_alive = false
	velocity = Vector2.ZERO

	set_physics_process(false)
	set_process_input(false)
	
	print("[Player] Starting death sequence")
	
	if animation_player.has_animation("death"):
		print("[Player] Found death animation, playing it")
		animation_player.play("death")
	else:
		print("[Player] No death animation found!")
		respawn()


func respawn() -> void:
	# Brings the player back to life after a short delay
	if is_respawning:
		return
		
	is_respawning = true
	print("[Player] Respawning...")
	
	await get_tree().create_timer(respawn_delay).timeout
	
	Global.health = Global.max_health
	global_position = respawn_position
	velocity = Vector2.ZERO
	is_attack = false
	attack_locked = false
	is_dashing = false
	dash_key_pressed = 0
	is_wall_jumping = false
	is_disappearing = false
	is_immune = false
	disappear_on_cooldown = false
	is_knockback = false
	can_dash = true
	dash_cooldown_timer = 0
	can_double_jump = true
	double_jump_cooldown_timer = 0
	
	sprite.modulate = Color(1, 1, 1, 1)
	
	if $CollisionShape2D:
		$CollisionShape2D.disabled = false
	
	set_physics_process(true)
	set_process_input(true)
	
	is_alive = true
	is_respawning = false
	print("[Player] Respawn complete. Health restored to:", Global.health)


func set_respawn_position(position: Vector2) -> void:
	# Sets where the player should respawn
	respawn_position = position
	print("[Player] Respawn position set to: ", position)


func _on_animation_finished(anim_name: String):
	# Handles actions after an animation finishes
	if anim_name == "death":
		print("[Player] Death animation finished, starting respawn process")
		respawn()
	elif anim_name == "attacked":
		print("[Player] Attack reaction animation finished")


func _on_attack_body_entered(body: Node2D) -> void:
	if is_attack:
		# Handle enemies
		if body.is_in_group("Enemy"):
			if body.has_method("take_damage"):
				body.take_damage(1)
		# Handle breakable crates
		elif body.is_in_group("breakable_crates"):
			if body.has_method("take_damage"):
				var attack_direction = Vector2.RIGHT if face_right else Vector2.LEFT
				body.take_damage(1, attack_direction)
