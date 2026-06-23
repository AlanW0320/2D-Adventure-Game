extends Area2D

var victory_scene := preload("res://Scenes/Victory/victory1.tscn")

func _on_body_entered(body: Node2D) -> void:
	print("body entered:", body.name)
	if body.name == "RougeHood":
		print("==> Player triggered victory!")
		end_level()

func end_level() -> void:
	var current := get_tree().get_current_scene()
	var ui_layer := current.get_node_or_null("CanvasLayer_UI")
	if ui_layer:
		var v := victory_scene.instantiate()
		ui_layer.add_child(v)
		if v.has_method("victory"):
			v.victory()
