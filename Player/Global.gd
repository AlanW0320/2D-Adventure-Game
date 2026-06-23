#Scripter:  Teh Kuan Yew
#Student ID: 2204999
extends Node2D

var health: float = 10.0
var max_health: int = 10.0

@onready var pause_menu = $CanvasLayer_UI/PauseMenu 

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		pause_menu.toggle_pause()
