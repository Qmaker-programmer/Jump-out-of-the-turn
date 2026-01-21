extends Area2D

@onready var audio: AudioStreamPlayer = $AudioStreamPlayer

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		audio.play()
		Global.registrar_y_resetear_puntuacion()

func _on_audio_stream_player_finished() -> void:
		get_tree().change_scene_to_file("res://menu.tscn")
