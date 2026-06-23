extends Control

var level_scene : PackedScene
@export var audio_setting: PackedScene

func _ready():
	if not SoundManager.title_screen_music.playing:
		SoundManager.title_screen_music.play()
	level_scene = load("res://Scenes/LevelsScene/LevelsScene.tscn")

func _on_start_button_button_up() -> void:
	SoundManager.stop_all_music()
	SceneManager.change_scene(level_scene,"DarkFade")
func _on_start_button_button_down() -> void:
	SoundManager.button_sound.play()


func _on_audio_setting_button_button_up() -> void:
	SoundManager.stop_all_music()
	SceneManager.change_scene(audio_setting,"DarkFade")
func _on_audio_setting_button_button_down() -> void:
	SoundManager.button_sound.play()

func _on_quit_button_button_up() -> void:
	get_tree().quit()
func _on_quit_button_button_down() -> void:
	SoundManager.button_sound.play()
