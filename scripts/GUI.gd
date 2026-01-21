extends CanvasLayer

@onready var label: Label = $Label
@onready var label_2: Label = $Label2

func _process(delta: float) -> void:
	label.text = "Time: " + str(Global.time)
	label_2.text = "Best time: " + str(Global.besttime)

func smc(accion_nombre: String, is_pressed: bool):
	var evento = InputEventAction.new()
	evento.action = accion_nombre
	evento.pressed = is_pressed
	evento.strength = float(is_pressed)
	Input.parse_input_event(evento)


func _on_left_button_pressed() -> void:
	smc("ui_left", true)

func _on_left_button_released() -> void:
	smc("ui_left", false)

func _on_right_button_pressed() -> void:
	smc("ui_right", true)

func _on_right_button_released() -> void:
	smc("ui_right", false)

func _on_jump_button_pressed() -> void:
	smc("ui_accept", true)

func _on_jump_button_released() -> void:
	smc("ui_accept", false)


func _on_jump_released() -> void:
	pass # Replace with function body.
