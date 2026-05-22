extends CharacterBody3D # O Node3D, dependiendo de qué le pusiste a la raíz del enemigo

# Obtenemos la referencia a la "piel" del enemigo para cambiarle el color
@onready var malla = $MeshInstance3D 

var esta_en_radar = false
var confirmacion_rapida = false

# --- LA CASCADA DE COLISIONES ---

# 1. OUTER SPHERE (Filtro) - Usando body_entered!
func _on_outer_sphere_body_entered(body):
	if body.name == "Player":  # ¡Ahora sí coinciden los nombres!
		esta_en_radar = true
		print("Fase 1: Outer Sphere. Enemigo detectado a lo lejos.")
		cambiar_color_mesh(Color.YELLOW)

# 2. COLLIDER COMPLEX (La zona gris)
func _on_collider_complex_body_entered(body):
	if body.name == "Player":
		print("Fase 3: Tocando Collider Complejo (Calculando SAT en C++).")
		cambiar_color_mesh(Color.ORANGE)

# 3. INNER SPHERE (El Atajo)
func _on_inner_sphere_body_entered(body):
	if body.name == "Player":
		confirmacion_rapida = true
		print("Fase 2: Inner Sphere tocada. ¡COLISIÓN PROFUNDA!")
		cambiar_color_mesh(Color.RED)

# --- REINICIO AL SALIR ---
func _on_outer_sphere_body_exited(body):
	if body.name == "Player":
		esta_en_radar = false
		confirmacion_rapida = false
		print("El jugador salió. Durmiendo cálculos.")
		cambiar_color_mesh(Color.GREEN) #

# --- FUNCIÓN VISUAL O(1) ---
func cambiar_color_mesh(nuevo_color: Color):
	# Creamos un material nuevo y le cambiamos el color albedro
	var material = StandardMaterial3D.new()
	material.albedo_color = nuevo_color
	# Forzamos a la malla a usar este material
	malla.material_override = material
