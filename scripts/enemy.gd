extends CharacterBody2D

# ====================
#  CONSTANTES DE JUEGO
# ====================

const GRAVITY_STRENGTH := 2500.0 # Misma fuerza de gravedad
const PLATFORM_CENTER := Vector2(166.0, 513.0) # Mismo centro de rotación
const SPEED := 820.0 # Velocidad de movimiento horizontal del bloque/enemigo

#=======================
# DECLARACIONES DE NODOS
#=======================
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
# NOTA: Debes tener un nodo 'Area2D' hijo llamado 'DetectionArea' conectado a este script.
@onready var detection_area: Area2D = $DetectionArea 

# ====================
#  FUNCIÓN CLAVE: GRAVEDAD LOCAL (Copiada del jugador)
# ====================

func get_custom_gravity() -> Vector2:
	# Calcula la dirección desde el bloque hacia el centro de la plataforma.
	var direction_to_center = PLATFORM_CENTER - global_position
	# Normaliza y multiplica por la fuerza de gravedad constante.
	var gravity_direction = direction_to_center.normalized()
	return gravity_direction * GRAVITY_STRENGTH

# ====================
#  PROCESAMIENTO DE FÍSICAS
# ====================

func _physics_process(delta: float) -> void:
	# 1. Aplicar Gravedad Central
	velocity += get_custom_gravity() * delta
	# 2. Lógica de Movimiento Horizontal (Persigue al jugador)
	if Global.player_X < position.x:
		velocity.x = SPEED * -1
	elif Global.player_X > position.x:
		velocity.x = SPEED * 1
	else:
		velocity.x = 0
	# 3. Mover y Colisionar (ESTO SOLO FUNCIONA EN CHARACTERBODY2D)
	move_and_slide()
	# 4. Rotación Visual
	# El giro de 1 grado por frame es muy rápido, lo escalo con delta
	rotation += deg_to_rad(1.0) * delta 
# 5. Si estás en el piso, frena el movimiento horizontal (opcional)
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0, SPEED * delta * 5)
