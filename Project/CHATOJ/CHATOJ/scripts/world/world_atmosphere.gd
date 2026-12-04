extends Node2D
## Nombres de zonas y controles del mapa de selva.
var overlay: CanvasLayer
var location_label: Label
var help_label: Label

func _ready():
	overlay = CanvasLayer.new()
	overlay.layer = 2
	add_child(overlay)
	location_label = Label.new()
	location_label.position = Vector2(24,126)
	location_label.add_theme_color_override("font_color",Color("efdca6"))
	location_label.add_theme_color_override("font_shadow_color",Color("101e19"))
	location_label.add_theme_constant_override("shadow_offset_x",2)
	location_label.add_theme_constant_override("shadow_offset_y",2)
	location_label.add_theme_font_size_override("font_size",18)
	overlay.add_child(location_label)
	help_label = Label.new()
	update_help_text()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	help_label.position = Vector2(24,620)
	help_label.add_theme_font_size_override("font_size",14)
	help_label.add_theme_color_override("font_color",Color("e8ddbc"))
	help_label.add_theme_color_override("font_shadow_color",Color.BLACK)
	help_label.add_theme_constant_override("shadow_offset_x",2)
	help_label.add_theme_constant_override("shadow_offset_y",2)
	overlay.add_child(help_label)
	RenderingServer.set_default_clear_color(Color("112920"))

func _process(_delta):
	var p = $Player.position
	var area = "ALDEA · Santuario de jade"
	if p.x < -1000: area = "TEMPLO · Dominio de Camazotz"
	elif p.y < -900: area = "SENDERO · Guardián del norte"
	elif p.x > 1400 and p.y < -200: area = "CENOTE · Aguas sagradas"
	elif p.x > 1400 and p.y > 700: area = "CAVERNA · Guarida de Kakasbal"
	elif p.x > 450: area = "SELVA · Territorio de los Wayobs"
	location_label.text = area
	help_label.position.y = get_viewport_rect().size.y - 82

const HELP_TECLADO = "WASD  mover   ·   Shift  correr   ·   Espacio  esquivar\nClic izq.  atacar   ·   Clic der.  escudo   ·   E  daga   ·   R  curar\nEsc  menú"
const HELP_CONTROL = "Stick izq. / Cruceta  mover   ·   RT  correr   ·   A  esquivar\nX  atacar   ·   LT / LB  escudo   ·   Y  daga   ·   B  curar\nView  menú"

func update_help_text():
	if Input.get_connected_joypads().size() > 0:
		help_label.text = HELP_CONTROL
	else:
		help_label.text = HELP_TECLADO

func _on_joy_connection_changed(_device, _connected):
	update_help_text()

# Volver al menú (Esc / View) ahora lo maneja el autoload GameFeedback.
