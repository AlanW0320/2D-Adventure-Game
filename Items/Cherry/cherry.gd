#Scripter:  Teh Kuan Yew
#Student ID: 2204999

# This script is for the cherry item, which is a collectible that heals the player.
extends Area2D

# This variable lets you set how much health the cherry will restore.
@export var heal_amount: float = 1.0

# This is an AudioStreamPlayer2D node used to play a sound effect.
@onready var pickup_sound = $pickup  

# This function is used to create and place a "feedback" scene.
func spawn_feedback():
	var scene_to_spawn = preload("res://Items/Feedback/feedback.tscn")
	var new_scene_instance = scene_to_spawn.instantiate()
	get_tree().current_scene.add_child(new_scene_instance)
	new_scene_instance.global_position = global_position


func _on_body_entered(body):
	# Checks if the body that entered the area is in the "Player" group.
	# This ensures only the player can pick up the cherry.
	if body.is_in_group("Player"):
		# Heals the player by adding the heal_amount to the global health variable.
		# min() ensures the health doesn't go above the maximum health.
		Global.health = min(Global.health + heal_amount, Global.max_health)
		
		# Play sound
		# Checks if the pickup sound node exists before trying to play the sound.
		if pickup_sound:
			pickup_sound.play()
		
		# Calls the function to create the visual feedback effect.
		spawn_feedback()
		# Deletes the cherry node from the scene tree, making it disappear.
		queue_free()
