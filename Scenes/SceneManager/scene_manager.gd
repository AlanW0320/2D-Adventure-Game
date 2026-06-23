extends CanvasLayer

# 上一次播放的动画名称
var last_played_anim: StringName = ""

# 正确的颜色写法（0~255）
var color_dark: Color = Color8(35, 25, 70, 255)
var color_light: Color = Color8(255, 255, 255, 255)

# onready 预加载 LogoScreen
@onready var LogoScreen: PackedScene = load("res://Scene/UI/LogoScreen/logo_screen.tscn")

func _ready() -> void:
	# 自动切到 LogoScreen，带淡入
	change_scene(LogoScreen, "DarkFade")


# 切换场景方法
func change_scene(new_scene: PackedScene, anim: StringName = "") -> void:
	if anim != "":
		reset_color_rect(anim)
		$AnimationPlayer.play(anim)
	get_tree().change_scene_to_packed(new_scene)
	last_played_anim = anim


# 获取当前动画时长
func get_anim_duration() -> float:
	if last_played_anim == "":
		return 0.0
	var anim = $AnimationPlayer.get_animation(last_played_anim)
	return anim.length if anim else 0.0


# 设置 ColorRect 的初始颜色
func reset_color_rect(anim: StringName) -> void:
	match anim:
		"DarkFade":
			$ColorRect.color = color_dark
		"LightFade":
			$ColorRect.color = color_light
		"RestartLevelFade":
			$ColorRect.color = color_dark
		_:
			$ColorRect.color = color_light  # 默认白色
