#Scripter:  Teh Kuan Yew
#Student ID: 2204999
extends CanvasLayer

const HEALTH_ROW_SIZE = 5
const HEALTH_OFFSET = 15

@onready var health_container = $health

func _ready() -> void:
	# Clear existing icons
	for child in health_container.get_children():
		child.queue_free()

	# Create icons for max health
	for i in range(Global.max_health):
		var new_hp = Sprite2D.new()
		new_hp.texture = health_container.texture
		new_hp.hframes = health_container.hframes
		health_container.add_child(new_hp)

func _process(delta: float) -> void:
	var children = health_container.get_children()
	var last_health = floor(Global.health)
	var frac = Global.health - last_health

	for i in range(children.size()):
		var hp = children[i]
		var x = (i % HEALTH_ROW_SIZE) * HEALTH_OFFSET
		var y = int(i / HEALTH_ROW_SIZE) * HEALTH_OFFSET
		hp.position = Vector2(x, y)

		# Full hearts
		if i < last_health:
			hp.frame = 4
		# Partial heart
		elif i == last_health:
			hp.frame = int(clamp(round(frac * 4), 0, 4))
		# Empty hearts
		else:
			hp.frame = 0
