extends Control

var home_scene : PackedScene
var level1_scene : PackedScene
var level2_scene : PackedScene
var level3_scene : PackedScene
var level4_scene : PackedScene
var level5_scene : PackedScene


func _ready():
	home_scene = load("res://Scenes/MainMenu/MainMenu.tscn")
	level1_scene = load("res://Scenes/Levels/Level 1/world.tscn")
	level2_scene = load("res://Scenes/Levels/Level 2/world.tscn")
	level3_scene = load("res://Scenes/Levels/Level 3/Level3.tscn")
	level4_scene = load("res://Scenes/Levels/Level 4/Level4.tscn")
	level5_scene = load("res://Scenes/Levels/Level 5/Level5.tscn")

func _on_home_button_up() -> void:
	SceneManager.change_scene(home_scene, "DarkFade")

func _on_home_button_down() -> void:
	SoundManager.play_sfx(SoundManager.button_sound)


func _on_level_5_pressed() -> void:
	SceneManager.change_scene(level5_scene, "DarkFade")


func _on_level_4_pressed() -> void:
	SceneManager.change_scene(level4_scene, "DarkFade")


func _on_level_3_pressed() -> void:
	SceneManager.change_scene(level3_scene, "DarkFade")


func _on_level_2_pressed() -> void:
	SceneManager.change_scene(level2_scene, "DarkFade")


func _on_level_1_pressed() -> void:
	SceneManager.change_scene(level1_scene, "DarkFade")
