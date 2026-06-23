extends Control

var next_scene: String = "res://Scenes/MainMenu/MainMenu.tscn"

@onready var music_slider: HScrollBar = $"Panel/VBoxContainer/Music Bar"
@onready var sfx_slider: HScrollBar = $"Panel/VBoxContainer/Sound Effects Bar"

const MUSIC_BUS := "BGM"
const SFX_BUS := "SFX"

func _ready() -> void:
	var music_bus_index = AudioServer.get_bus_index(MUSIC_BUS)
	if music_bus_index != -1 and music_slider:
		var db = AudioServer.get_bus_volume_db(music_bus_index)
		var linear: float = 0.0
		if db > -79.9: 
			linear = db_to_linear(db)
		music_slider.value = linear * 100
		music_slider.value_changed.connect(func(value): _on_slider_value_changed(value, music_bus_index))

	var sfx_bus_index = AudioServer.get_bus_index(SFX_BUS)
	if sfx_bus_index != -1 and sfx_slider:
		var db = AudioServer.get_bus_volume_db(sfx_bus_index)
		var linear: float = 0.0
		if db > -79.9:
			linear = db_to_linear(db)
		sfx_slider.value = linear * 100
		sfx_slider.value_changed.connect(func(value): _on_slider_value_changed(value, sfx_bus_index))


func _on_slider_value_changed(value: float, bus_index: int) -> void:
	var linear = value / 100.0
	if linear <= 0.001:
		AudioServer.set_bus_volume_db(bus_index, -80)
	else:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(linear))


# --- 返回主菜单 ---
func _on_home_button_up() -> void:
	get_tree().change_scene_to_file(next_scene)

# --- 按钮音效 ---
func _on_home_button_down() -> void:
	SoundManager.play_sfx(SoundManager.button_sound)
