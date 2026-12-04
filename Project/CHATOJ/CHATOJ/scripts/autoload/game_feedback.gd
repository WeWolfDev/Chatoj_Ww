extends Node
## Efectos globales del juego (autoload "GameFeedback"):
## - Escape / botón View: volver al menú principal desde cualquier escena.
## - Vibración del control.
## - Partículas: chispas al golpear y polvo al morir.


const MAIN_MENU = "res://scenes/ui/main_menu.tscn"

const COLOR_CHISPA = Color(1.0, 0.86, 0.4)
const COLOR_CHISPA_DAGA = Color(0.55, 1.0, 0.8)
const COLOR_POLVO = Color(0.6, 0.5, 0.36)
const COLOR_POLVO_JADE = Color(0.4, 0.9, 0.65)
const COLOR_ILUSION = Color(0.55, 0.35, 0.75)

## Cambia a false para desactivar la vibración del control.
var vibracion_activada := true


func _ready():
	# Sigue funcionando aunque el juego esté en pausa (diálogos).
	process_mode = Node.PROCESS_MODE_ALWAYS


# =========================
# VOLVER AL MENÚ
# =========================

func _unhandled_input(event):
	if not event.is_action_pressed("back_to_menu") or event.is_echo():
		return

	var escena = get_tree().current_scene

	if escena == null or escena.scene_file_path == MAIN_MENU:
		return

	get_viewport().set_input_as_handled()
	volver_al_menu()


func volver_al_menu():
	detener_vibracion()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU)


# =========================
# VIBRACIÓN
# =========================

## debil y fuerte van de 0.0 a 1.0 (motor ligero y motor pesado).
func vibrar(debil: float, fuerte: float, duracion: float):
	if not vibracion_activada:
		return

	for id in Input.get_connected_joypads():
		Input.start_joy_vibration(id, debil, fuerte, duracion)


func detener_vibracion():
	for id in Input.get_connected_joypads():
		Input.stop_joy_vibration(id)


# =========================
# EVENTOS DEL JUEGO
# =========================

func golpe_espada(pos: Vector2):
	chispas(pos, COLOR_CHISPA, 12)
	vibrar(0.35, 0.0, 0.08)


func golpe_daga(pos: Vector2):
	chispas(pos, COLOR_CHISPA_DAGA, 8)
	vibrar(0.25, 0.0, 0.06)


func muerte_enemigo(pos: Vector2, es_jefe := false):
	if es_jefe:
		polvo(pos, 3.0)
		vibrar(0.8, 1.0, 0.7)
	else:
		polvo(pos, 1.0)
		vibrar(0.4, 0.3, 0.18)


func ilusion_desvanecida(pos: Vector2):
	polvo(pos, 0.7, COLOR_ILUSION)
	vibrar(0.2, 0.0, 0.06)


func jugador_herido(bloqueado: bool):
	if bloqueado:
		vibrar(0.25, 0.15, 0.1)
	else:
		vibrar(0.45, 0.6, 0.22)


func bloqueo_perfecto():
	vibrar(0.5, 0.0, 0.1)


func jugador_muerto():
	vibrar(0.7, 1.0, 0.6)


# =========================
# PARTÍCULAS
# =========================

func chispas(pos: Vector2, color: Color = COLOR_CHISPA, cantidad := 10):
	var p := _crear_particulas(cantidad, 0.35)
	p.spread = 180.0
	p.gravity = Vector2(0, 380)
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 200.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color_ramp = _desvanecer(color.lightened(0.4), color)
	_agregar(p, pos + Vector2(0, -12))


func polvo(pos: Vector2, tamano := 1.0, color: Color = COLOR_POLVO):
	# Nube de polvo
	var p := _crear_particulas(int(18 * tamano), 0.8)
	p.spread = 180.0
	p.gravity = Vector2(0, -25)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 80.0 * sqrt(tamano)
	p.damping_min = 40.0
	p.damping_max = 70.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 8.0 * tamano
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0 * sqrt(tamano)
	p.color_ramp = _desvanecer(color, color.darkened(0.3))
	_agregar(p, pos + Vector2(0, -8))

	# Destellos de jade que suben (toque maya)
	var j := _crear_particulas(int(8 * tamano), 1.0)
	j.spread = 40.0
	j.direction = Vector2.UP
	j.gravity = Vector2(0, -40)
	j.initial_velocity_min = 30.0
	j.initial_velocity_max = 90.0
	j.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	j.emission_sphere_radius = 10.0 * tamano
	j.scale_amount_min = 1.5
	j.scale_amount_max = 2.5
	j.color_ramp = _desvanecer(COLOR_POLVO_JADE.lightened(0.3), COLOR_POLVO_JADE)
	_agregar(j, pos + Vector2(0, -8))


func _crear_particulas(cantidad: int, duracion: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = max(cantidad, 1)
	p.lifetime = duracion
	p.explosiveness = 1.0
	p.randomness = 0.4
	p.z_index = 50
	return p


func _desvanecer(inicio: Color, fin: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, inicio)
	var transparente := fin
	transparente.a = 0.0
	g.set_color(1, transparente)
	return g


func _agregar(p: CPUParticles2D, pos: Vector2):
	var escena = get_tree().current_scene

	if escena == null:
		p.free()
		return

	escena.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)
