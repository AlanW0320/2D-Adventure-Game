#Scripter:  Teh Kuan Yew
#Student ID: 2204999

extends PathFollow2D

@export var speed: float = 0.1

func _process(delta: float) -> void:
	progress_ratio += speed * delta
