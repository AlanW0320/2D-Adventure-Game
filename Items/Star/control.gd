#Scripter:  Teh Kuan Yew
#Student ID: 2204999

# This script manages the "level complete" pop-up UI.
extends Control

# @onready variables get the nodes from the scene when the script is ready.
@onready var message_label = $Panel/MessageLabel
@onready var levels_button = $Panel/Home
@onready var next_level_button = $Panel/Next

func _ready():
	# Connects the "pressed" signal of the buttons to their respective functions.
	levels_button.pressed.connect(on_levels_button_pressed)
	next_level_button.pressed.connect(on_next_level_button_pressed)

# This function is called when the "Home" button is pressed.
func on_levels_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/LevelsScene/LevelsScene.tscn")

# This function is called when the "Next" button is pressed.
func on_next_level_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/Levels/Level 5/Level5.tscn")
