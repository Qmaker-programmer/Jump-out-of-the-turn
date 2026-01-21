extends Node2D

@export var spawn_scene: PackedScene
@onready var marker_2d: Marker2D = $Marker2D

func _on_timer_timeout() -> void:
	spawn_scene_()

func spawn_scene_():
	if not spawn_scene or not marker_2d:
		return
		
	var new_instance = spawn_scene.instantiate()
	new_instance.global_position = marker_2d.global_position
	
	get_tree().get_root().get_child(0).add_child(new_instance)
