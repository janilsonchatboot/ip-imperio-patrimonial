## MapModeSelector — Controle compacto dos modos visuais do mapa.
##
## Alterna o mapa entre leituras operacionais. Diferente de legenda, este
## controle muda o mapa.

extends Control
class_name MapModeSelector

signal mode_changed(mode: String)

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const MODE_OPTIONS: Array[Dictionary] = [
	{"id": "ownership", "label": "Propriedade"},
	{"id": "region", "label": "Bairro"},
	{"id": "activity", "label": "Obras"},
	{"id": "valuation", "label": "Valor"},
]
const ACTION_OPTIONS: Array[Dictionary] = [
	{"id": "management", "label": "Gestão"},
]
const SUPPORTED_MODES: Array[String] = ["ownership", "region", "vocation", "class", "upt", "activity", "expansion", "valuation"]

var _map: Node = null
var _current_mode: String = "ownership"
var _buttons: Dictionary = {}

func _ready() -> void:
	_configure_layout()
	_build_controls()
	set_mode(_current_mode)

func set_map(map_node: Node) -> void:
	_map = map_node
	if _map != null and _map.has_method("set_visual_mode"):
		_map.call("set_visual_mode", _current_mode)

func set_mode(mode: String) -> void:
	if not _is_supported_mode(mode):
		return
	_current_mode = mode
	_update_buttons()
	if _map != null and _map.has_method("set_visual_mode"):
		_map.call("set_visual_mode", _current_mode)
	mode_changed.emit(_current_mode)

func get_mode() -> String:
	return _current_mode

func _configure_layout() -> void:
	name = "MapModeSelector"
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -227.0
	offset_right = 227.0
	offset_top = 52.0
	offset_bottom = 88.0
	custom_minimum_size = Vector2(454.0, 36.0)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _build_controls() -> void:
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.62))
	add_child(panel)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_bottom", 4)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.name = "ModeButtons"
	row.add_theme_constant_override("separation", 4)
	margin.add_child(row)

	for option: Dictionary in MODE_OPTIONS:
		var mode_id := str(option.get("id", ""))
		var button := Button.new()
		button.name = "%sButton" % mode_id.capitalize()
		button.text = str(option.get("label", mode_id))
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(92.0, 26.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_mode_pressed.bind(mode_id))
		_UIStyle.style_tab_button(button)
		row.add_child(button)
		_buttons[mode_id] = button

	for option: Dictionary in ACTION_OPTIONS:
		var action_id := str(option.get("id", ""))
		var action_button := Button.new()
		action_button.name = "%sButton" % action_id.capitalize()
		action_button.text = str(option.get("label", action_id))
		action_button.focus_mode = Control.FOCUS_NONE
		action_button.custom_minimum_size = Vector2(92.0, 26.0)
		action_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action_button.pressed.connect(_on_action_pressed.bind(action_id))
		_UIStyle.style_tab_button(action_button)
		row.add_child(action_button)

func _on_mode_pressed(mode: String) -> void:
	set_mode(mode)

func _on_action_pressed(action_id: String) -> void:
	match action_id:
		"management":
			if UIManager != null and UIManager.has_method("open_management_center"):
				UIManager.open_management_center("bills")

func _update_buttons() -> void:
	for mode: String in _buttons.keys():
		var button: Button = _buttons[mode] as Button
		if button != null:
			button.button_pressed = mode == _current_mode

func _is_supported_mode(mode: String) -> bool:
	for supported_mode: String in SUPPORTED_MODES:
		if supported_mode == mode:
			return true
	return false
