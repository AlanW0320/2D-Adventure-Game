extends TextureRect

@export var next_scene: PackedScene
var duration: float = 1.0

func _ready() -> void:
	$Timer.wait_time = SceneManager.get_anim_duration() + duration
	$Timer.start()

func _on_timer_timeout() -> void:
	SceneManager.change_scene(next_scene, "DarkFade")
