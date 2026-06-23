#Scripter:  Teh Kuan Yew
#Student ID: 2204999
extends CharacterBody2D

@export var health: int = 3
@export var damage: int = 1  

func _process(delta: float) -> void:
	if health <= 0:
		queue_free()

# Enemy takes damage from player attacks
func _on_hit_box_area_entered(area: Area2D) -> void:
	print("Slime hit by:", area.name, "Groups:", area.get_groups())
	if area.is_in_group("Attack"):
		health -=1

# Enemy deals damage to player
func _on_hit_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
