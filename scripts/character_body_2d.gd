extends CharacterBody2D

# ====================
#  CONSTANTES DE JUEGO
# ====================

const PLATFORM_CENTER := Vector2(166.0, 513.0) # Eje de rotación de la plataforma
const SPEED := 950
const JUMP_VELOCITY := -1000
const WALL_JUMP_VELOCITY_H := 800.0
const WALL_JUMP_VELOCITY_V := -1000.0
const SUPER_JUMP_VELOCITY := -2500
const MAX_JUMPS := 2
const ACCELERATION_RATE := 0.2
const GRAVITY_STRENGTH := 2500.0 # Fuerza de gravedad
const WALL_SLIDE_GRAVITY := 500.0
const CONSECUTIVE_JUMP_TIME := 0.2

# Constantes para Físicas Absurdas
const CHAOS_IMPACT_THRESHOLD := 1500.0
const CHAOS_BOUNCE_STRENGTH := 1200.0
const SPRING_BOUNCE_VELOCITY := -300.0
const SLIP_TUMBLE_THRESHOLD := 1500.0
const SLIP_TUMBLE_DURATION := 0.2
const STICKY_WALL_IMPACT := 10.0

# ====================
#  VARIABLES DE ESTADO
# ====================

var current_jumps := MAX_JUMPS
var initial_pos: Vector2
var consecutive_jumps_counter := 0
var time_since_last_jump := 0.0
var wall_direction := 0
var is_chaotic_flying := false
var is_tumbling := false
var rotation_tween: Tween

@onready var sprite_animator: AnimatedSprite2D = $AnimatedSprite2D

# ====================
#  FUNCIÓN CLAVE: GRAVEDAD LOCAL
# ====================

func _process(delta: float) -> void:
	Global.player_X = position.x
	Global.player_Y = position.y

func get_custom_gravity() -> Vector2:
	# Calcula la dirección desde el gato hacia el centro de la plataforma.
	var direction_to_center = PLATFORM_CENTER - global_position
	# Normaliza y multiplica por la fuerza de gravedad constante.
	var gravity_direction = direction_to_center.normalized()
	return gravity_direction * GRAVITY_STRENGTH

# ====================
#  FUNCIONES BÁSICAS DE GODOT
# ====================

func _ready() -> void:
	initial_pos = Vector2(position.x, position.y)

func _physics_process(delta: float) -> void:
	time_since_last_jump += delta

	if is_chaotic_flying or is_tumbling:
		handle_chaotic_flight(delta)
		move_and_slide()
		return

	if not is_on_floor():
		var wall_colliding := is_on_wall() and Input.get_axis("ui_left", "ui_right") != 0.0
		
		if wall_colliding and velocity.y > 0:
			velocity.y = move_toward(velocity.y, 0, WALL_SLIDE_GRAVITY * delta)
			wall_direction = int(get_wall_normal().x)
		else:
			# Aplica la nueva gravedad local
			velocity += get_custom_gravity() * delta
			wall_direction = 0
	else:
		if velocity.y > 0:
			handle_spring_bounce()
		current_jumps = MAX_JUMPS
		# Rota el gato para que esté pegado al piso (usando la normal del piso)
		rotation = get_floor_normal().angle() + PI / 2.0
		wall_direction = 0

	if is_on_floor() or is_on_wall():
		if time_since_last_jump > CONSECUTIVE_JUMP_TIME:
			consecutive_jumps_counter = 0

	# Lógica de Salto (Jump, Wall Jump, Super Jump)
	if Input.is_action_just_pressed("ui_accept"):
		time_since_last_jump = 0.0

		if is_on_wall() and not is_on_floor() and wall_direction != 0:
			velocity.x = -wall_direction * WALL_JUMP_VELOCITY_H
			velocity.y = WALL_JUMP_VELOCITY_V
			current_jumps = MAX_JUMPS - 1
		elif current_jumps > 0:
			consecutive_jumps_counter += 1
			
			if consecutive_jumps_counter >= 5:
				velocity.y = SUPER_JUMP_VELOCITY
				current_jumps = 0
				consecutive_jumps_counter = 0
			else:
				current_jumps -= 1
				velocity.y = JUMP_VELOCITY

	# Si no está en el piso, se asume que no debe tener rotación manual (lo manejará la física)
	if not is_on_floor():
		rotation = 0.0

	# Lógica de Movimiento Horizontal
	var direction := Input.get_axis("ui_left", "ui_right")
	var prev_velocity_x = velocity.x

	if direction:
		velocity.x = lerp(velocity.x, direction * SPEED, ACCELERATION_RATE)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * delta * 5)
		
	if is_on_floor() and direction == 0.0 and abs(prev_velocity_x) > SLIP_TUMBLE_THRESHOLD:
		handle_friction_tumble(prev_velocity_x)

	handle_animations(direction)
	
	var collision = move_and_slide()
	if collision:
		handle_absurd_physics()

# ====================
#  FUNCIONES DE MANEJO
# ====================

func handle_animations(direction: float) -> void:
	if is_chaotic_flying or is_tumbling:
		sprite_animator.play("jump")
		return

	if not is_on_floor():
		if is_on_wall() and velocity.y > 0 and wall_direction != 0:
			sprite_animator.play("jump")
			sprite_animator.flip_h = wall_direction > 0
		else:
			sprite_animator.play("jump")
			if direction != 0.0:
				sprite_animator.flip_h = direction < 0.0
		return

	if direction != 0.0:
		sprite_animator.play("run")
		sprite_animator.flip_h = direction < 0.0
	else:
		sprite_animator.play("idle")

func handle_absurd_physics():
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var impact_speed = collision.get_remainder().length() / get_physics_process_delta_time()
		
		# Choque Caótico Fuerte
		if impact_speed > CHAOS_IMPACT_THRESHOLD:
			is_chaotic_flying = true
			var bounce_direction = collision.get_normal()
			velocity = bounce_direction * CHAOS_BOUNCE_STRENGTH
			
			# SINTAXIS DE TWEEN CORREGIDA PARA GODOT 4.X
			rotation_tween = create_tween().set_parallel(true)
			rotation_tween.tween_property(self, "rotation", rotation + TAU * 10, 2.0).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
			rotation_tween.tween_property(self, "is_chaotic_flying", false, 0.0).set_delay(1.5)
			
			sprite_animator.play("jump")
			
		# Toque Pegajoso de Muro (Solo al correr)
		elif collision.get_normal().x != 0 and not is_on_floor():
			velocity.x = 0
			velocity.y = move_toward(velocity.y, 0, STICKY_WALL_IMPACT)
			
			# SINTAXIS DE TWEEN CORREGIDA PARA GODOT 4.X
			rotation_tween = create_tween()
			rotation_tween.tween_property(self, "rotation", rotation + deg_to_rad(360.0), 0.1).set_trans(Tween.TRANS_LINEAR)

func handle_spring_bounce():
	if velocity.y < 50:
		velocity.y = SPRING_BOUNCE_VELOCITY
		
func handle_friction_tumble(initial_speed: float):
	is_tumbling = true
	
	var tumble_angle = deg_to_rad(360.0 * sign(initial_speed))
	
	# SINTAXIS DE TWEEN CORREGIDA PARA GODOT 4.X
	rotation_tween = create_tween().set_parallel(true)
	rotation_tween.tween_property(self, "rotation", rotation + tumble_angle, SLIP_TUMBLE_DURATION).set_trans(Tween.TRANS_LINEAR)
	rotation_tween.tween_property(self, "is_tumbling", false, 0.0).set_delay(SLIP_TUMBLE_DURATION)

func handle_chaotic_flight(delta: float):
	# Aplica la gravedad local incluso en vuelo caótico
	velocity += get_custom_gravity() * delta
	velocity.x = move_toward(velocity.x, 0, delta * CHAOS_BOUNCE_STRENGTH / 2.0)
	
func init_pos():
	position = initial_pos
