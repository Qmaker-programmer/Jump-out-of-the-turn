extends Node2D


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/map.tscn")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("exit"):
		get_tree().quit()


func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/credits.tscn")
