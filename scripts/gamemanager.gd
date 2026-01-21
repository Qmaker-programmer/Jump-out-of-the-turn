extends Node2D

func _on_timer_timeout() -> void:
	Global.time += 1

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("exit"):
		get_tree().change_scene_to_file("res://scenes/menu.tscn")
