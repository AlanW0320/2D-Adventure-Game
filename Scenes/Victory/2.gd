extends Control

var next_scene: String = "res://Scenes/MainMenu/MainMenu.tscn"


func _ready() -> void:
	visible = false
	
func victory() -> void:
	get_tree().paused = true
	visible = true
func _on_home_button_up() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(next_scene)
func _on_home_button_down() -> void:
	SoundManager.play_sfx(SoundManager.button_sound)
func _on_next_level_button_up() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/Levels/Level 3/Level3.tscn")
func _on_next_level_button_down() -> void:
	SoundManager.play_sfx(SoundManager.button_sound)
