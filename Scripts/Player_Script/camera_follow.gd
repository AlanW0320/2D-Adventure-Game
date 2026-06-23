#Scripter:  Teh Kuan Yew
#Student ID: 2204999

# This script controls the main camera to follow a player and stay within the level boundaries.
extends Camera2D

# Exposes a variable in the Inspector to let you choose which node is the player.
@export var player_node: NodePath
# Exposes a variable to choose the floor or level tilemap, used for camera boundaries.
@export var floor_node: NodePath

# @onready means these variables are assigned when the scene is fully loaded.
# It gets the nodes specified by the NodePaths above.
@onready var player: CharacterBody2D = get_node(player_node)
@onready var floor: TileMapLayer = get_node(floor_node)

# These are the "dead zones" where the player can move without the camera following.
# The camera only starts moving when the player exits this zone.
@export var horizontal_dead_zone = 30.0
@export var vertical_dead_zone = 30.0
# How quickly the camera catches up to the player.
@export var follow_speed = 120.0
# The camera's zoom level. A value of 3.0 means it zooms in 3 times.
@export var camera_zoom = Vector2(3.0, 3.0)

# Variables for camera shake effect.
@export var _shaking := false
@export var _original_offset := Vector2.ZERO
@export var _shake_strength := 0.0
@export var _shake_timer := 0.0

# This function runs when the scene starts.
func _ready() -> void:
	# Makes this camera the active camera for the viewport.
	make_current()

	# Checks if the player node was found successfully.
	if is_instance_valid(player):
		# If it's valid, set up the boundaries for the camera.
		set_camera_limits()
	else:
		# If not, print an error message to the console.
		print("Error: Player node not found for camera_follow script!")
	
	# Applies the zoom level defined in the Inspector.
	zoom = camera_zoom

# This function runs every physics frame (60 times per second by default).
func _physics_process(delta:float) -> void:
	# Ensures the player node is valid before trying to follow it.
	if is_instance_valid(player):
		update_camera_position(delta)

# This function sets the limits for the camera so it doesn't go off the level.
func set_camera_limits():
	# Instantly moves the camera to the player's position.
	global_position = player.global_position
	# Gets the rectangular area of the TileMap that is actually being used.
	var used_rect = floor.get_used_rect()
	# Gets the size of a single tile.
	var cell_size = floor.tile_set.tile_size
	# Calculates the total width and height of the map in pixels.
	var map_width = used_rect.size.x * cell_size.x
	var map_height = used_rect.size.y * cell_size.y
	
	# Sets the camera's top, bottom, left, and right boundaries.
	limit_top = used_rect.position.y * cell_size.y
	limit_bottom = limit_top + map_height
	limit_left = used_rect.position.x * cell_size.x
	limit_right = limit_left + map_width

# This function handles the camera's movement to follow the player.
func update_camera_position(delta):
	var player_position = player.global_position
	var camera_position = global_position
	# Calculates the size of the camera's view, considering the zoom level.
	var viewport_size = get_viewport_rect().size / zoom
	
	var target_position = camera_position
	
	# Checks if the player is outside the horizontal dead zone.
	if abs(player_position.x - camera_position.x) > horizontal_dead_zone:
		# If so, the target horizontal position becomes the player's position.
		target_position.x = player_position.x
	
	# Checks if the player is outside the vertical dead zone.
	if abs(player_position.y - camera_position.y) > vertical_dead_zone:
		# If so, the target vertical position becomes the player's position.
		target_position.y = player_position.y
	
	# Smoothly moves the camera towards the target position using linear interpolation (lerp).
	global_position = global_position.lerp(target_position, follow_speed * delta)
	
# This function runs every frame and handles the camera shake effect.
func _process(delta: float) -> void:
	# Checks if the camera should be shaking.
	if _shaking:
		# Decrements the timer.
		_shake_timer -= delta
		# If the timer is still greater than zero, continue shaking.
		if _shake_timer > 0.0:
			# Generates a random offset to create a jittery effect.
			offset = _original_offset + Vector2(
				randf_range(-_shake_strength, _shake_strength),
				randf_range(-_shake_strength, _shake_strength)
			)
		else:
			# If the timer is up, stop shaking.
			_shaking = false
			# Reset the offset to the original position.
			offset = _original_offset
