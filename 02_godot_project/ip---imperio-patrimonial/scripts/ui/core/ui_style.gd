## UIStyle — Paleta e helpers visuais oficiais do Módulo 22A.
##
## Fonte normativa: 01_documentacao/GUIA_DE_ESTILO_GODOT_4_6_IP_DEFINITIVO.md.

extends RefCounted

const INK: Color = Color(0.051, 0.051, 0.059) # #0D0D0F
const INK_MID: Color = Color(0.086, 0.086, 0.102) # #16161A
const INK_SOFT: Color = Color(0.118, 0.118, 0.141) # #1E1E24
const GOLD: Color = Color(0.788, 0.659, 0.298) # #C9A84C
const GOLD_LIGHT: Color = Color(0.910, 0.788, 0.478) # #E8C97A
const GOLD_DIM: Color = Color(0.478, 0.384, 0.165) # #7A622A
const PARCHMENT: Color = Color(0.949, 0.910, 0.816) # #F2E8D0
const PARCHMENT_DIM: Color = Color(0.769, 0.722, 0.588) # #C4B896
const RED: Color = Color(0.788, 0.298, 0.298) # #C94C4C
const GREEN: Color = Color(0.298, 0.659, 0.478) # #4CA87A
const BLUE: Color = Color(0.298, 0.478, 0.788) # #4C7AC9
const OUTLINE: Color = Color(0.0, 0.0, 0.0, 0.95)

const PANEL_BG_ALPHA: float = 0.78
const DOCK_BG_ALPHA: float = 0.56
const INNER_BG_ALPHA: float = 0.62
const BORDER_ALPHA: float = 0.78
const OUTLINE_SIZE: int = 1
const PANEL_RADIUS: int = 2
const PANEL_BORDER_WIDTH: int = 1
const MIN_READABLE_FONT_SIZE: int = 11
const MAX_READABLE_FONT_SIZE: int = 14

static func make_panel_style(alpha: float = PANEL_BG_ALPHA) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(INK_MID.r, INK_MID.g, INK_MID.b, alpha)
	style.set_border_width_all(PANEL_BORDER_WIDTH)
	style.border_color = Color(GOLD_DIM.r, GOLD_DIM.g, GOLD_DIM.b, BORDER_ALPHA)
	style.border_blend = true
	style.set_corner_radius_all(PANEL_RADIUS)
	return style

static func make_inner_panel_style(alpha: float = INNER_BG_ALPHA) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(INK_SOFT.r, INK_SOFT.g, INK_SOFT.b, alpha)
	style.set_border_width_all(PANEL_BORDER_WIDTH)
	style.border_color = Color(GOLD_DIM.r, GOLD_DIM.g, GOLD_DIM.b, 0.62)
	style.set_corner_radius_all(PANEL_RADIUS)
	return style

static func style_label(label: Label, color: Color = PARCHMENT, font_size: int = 13) -> void:
	if label == null:
		return
	var readable_font_size := clampi(font_size, MIN_READABLE_FONT_SIZE, MAX_READABLE_FONT_SIZE)
	label.self_modulate = Color.WHITE
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", OUTLINE)
	label.add_theme_font_size_override("font_size", readable_font_size)
	label.add_theme_constant_override("outline_size", OUTLINE_SIZE)

static func style_button(button: Button, font_size: int = 12) -> void:
	if button == null:
		return
	var readable_font_size := clampi(font_size, MIN_READABLE_FONT_SIZE, MAX_READABLE_FONT_SIZE)
	button.self_modulate = Color.WHITE
	button.add_theme_color_override("font_color", PARCHMENT)
	button.add_theme_color_override("font_hover_color", GOLD_LIGHT)
	button.add_theme_color_override("font_pressed_color", GOLD_LIGHT)
	button.add_theme_color_override("font_hover_pressed_color", GOLD_LIGHT)
	button.add_theme_color_override("font_disabled_color", PARCHMENT_DIM)
	button.add_theme_color_override("font_outline_color", OUTLINE)
	button.add_theme_font_size_override("font_size", readable_font_size)
	button.add_theme_constant_override("outline_size", OUTLINE_SIZE)
	button.add_theme_stylebox_override("normal", make_button_style(Color(INK_SOFT.r, INK_SOFT.g, INK_SOFT.b, 0.82), Color(GOLD_DIM.r, GOLD_DIM.g, GOLD_DIM.b, 0.50)))
	button.add_theme_stylebox_override("hover", make_button_style(Color(INK_SOFT.r, INK_SOFT.g, INK_SOFT.b, 0.96), Color(GOLD_LIGHT.r, GOLD_LIGHT.g, GOLD_LIGHT.b, 0.82)))
	button.add_theme_stylebox_override("pressed", make_button_style(Color(GOLD_DIM.r, GOLD_DIM.g, GOLD_DIM.b, 0.58), Color(GOLD_LIGHT.r, GOLD_LIGHT.g, GOLD_LIGHT.b, 0.90)))
	button.add_theme_stylebox_override("focus", make_button_style(Color(INK_SOFT.r, INK_SOFT.g, INK_SOFT.b, 0.96), Color(GOLD_LIGHT.r, GOLD_LIGHT.g, GOLD_LIGHT.b, 0.90)))
	button.add_theme_stylebox_override("disabled", make_button_style(Color(INK_SOFT.r, INK_SOFT.g, INK_SOFT.b, 0.40), Color(GOLD_DIM.r, GOLD_DIM.g, GOLD_DIM.b, 0.24)))

static func style_tab_button(button: Button) -> void:
	style_button(button, 12)
	button.add_theme_color_override("font_color", PARCHMENT)
	button.add_theme_color_override("font_pressed_color", GOLD_LIGHT)
	button.add_theme_color_override("font_focus_color", GOLD_LIGHT)

static func style_option_button(option_button: OptionButton, font_size: int = 12) -> void:
	if option_button == null:
		return
	var readable_font_size := clampi(font_size, MIN_READABLE_FONT_SIZE, MAX_READABLE_FONT_SIZE)
	option_button.self_modulate = Color.WHITE
	option_button.add_theme_color_override("font_color", PARCHMENT)
	option_button.add_theme_color_override("font_hover_color", GOLD_LIGHT)
	option_button.add_theme_color_override("font_pressed_color", GOLD_LIGHT)
	option_button.add_theme_color_override("font_disabled_color", PARCHMENT_DIM)
	option_button.add_theme_color_override("font_outline_color", OUTLINE)
	option_button.add_theme_font_size_override("font_size", readable_font_size)
	option_button.add_theme_constant_override("outline_size", OUTLINE_SIZE)

static func make_button_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.set_border_width_all(1)
	style.border_color = border_color
	style.set_corner_radius_all(PANEL_RADIUS)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style
