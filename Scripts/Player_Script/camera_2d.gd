#Scripter:  Wong Zhen Fung
#Student ID: 2200235
extends Camera2D

var _shaking := false
var _original_offset := Vector2.ZERO
var _shake_strength := 0.0
var _shake_timer := 0.0

func _ready() -> void:
	_original_offset = offset

func shake(strength: float, duration: float) -> void:
	_shaking = true
	_shake_strength = strength
	_shake_timer = duration
	_original_offset = offset

func _process(delta: float) -> void:
	if _shaking:
		_shake_timer -= delta
		if _shake_timer > 0.0:
			# apply random jitter
			offset = _original_offset + Vector2(
				randf_range(-_shake_strength, _shake_strength),
				randf_range(-_shake_strength, _shake_strength)
			)
		else:
			# stop shaking
			_shaking = false
			offset = _original_offset
