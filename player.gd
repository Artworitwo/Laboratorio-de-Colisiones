extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

# Referencia a la cámara que acabas de crear
@onready var camera = $Camera3D 
@export var straight: String
@export var left: String
@export var right: String
@export var backwards: String
@export var jump: String

# Gravedad del motor (O(1), manejada por C++)
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	# Esto atrapa tu ratón en el centro de la pantalla para jugar tipo Shooter
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	# Rotación de la cámara con el ratón
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * 0.005) # Gira el cuerpo a los lados
		camera.rotate_x(-event.relative.y * 0.005) # Gira la cabeza arriba/abajo
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2) # Evita que te rompas el cuello

	# Si presionas ESC, liberas el ratón para poder cerrar el juego
	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
	# Gravedad
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Salto (con la barra espaciadora)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movimiento con WASD o Flechitas
	var input_dir = Input.get_vector("left", "right", "straight", "backwards")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	# Función interna de Godot que maneja colisiones y movimiento usando BVH (O(log n))
	move_and_slide()
