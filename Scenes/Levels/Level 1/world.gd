extends Node2D

@onready var pause_menu = $CanvasLayer_UI/PauseMenu 

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		pause_menu.toggle_pause()
