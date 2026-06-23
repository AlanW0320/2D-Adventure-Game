#Scripter:  Teh Kuan Yew
#Student ID: 2204999
# star.gd
extends Area2D

@export var success_label: Label
var popup_scene = preload("res://Items/Star/LevelCompletePopup.tscn")

func spawn_feedback():
	var scene_to_spawn = preload("res://Items/Feedback/feedback.tscn")
	var new_scene_instance = scene_to_spawn.instantiate()
	get_tree().current_scene.add_child(new_scene_instance)
	new_scene_instance.global_position = global_position

func _on_body_entered(body):
	if body.is_in_group("Player"):
		# Find the pop-up node in the scene tree
		var popup = get_tree().current_scene.get_node("UI/LevelCompletePopup")
		
		if popup:
			# Make the pop-up visible
			popup.visible = true
		
		spawn_feedback()
		queue_free()
