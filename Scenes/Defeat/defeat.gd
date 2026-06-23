extends Control

var next_scene: String = "res://Scene/MainMenu/MainMenu.tscn"

@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton

func _ready() -> void:
	visible = false
	
func defeat() -> void:
	
	visible = true
	

func _on_home_button_up() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(next_scene)
	
func _on_home_button_down() -> void:
	SoundManager.play_sfx(SoundManager.button_sound)
	
func _on_restart_button_up() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
func _on_restart_button_down() -> void:
	SoundManager.play_sfx(SoundManager.button_sound)
