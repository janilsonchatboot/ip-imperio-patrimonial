## LeftDock — Dock Lateral Esquerdo
##
## Gerencia o dock esquerdo fixo:
##   Dashboard Patrimonial
##
## O Dashboard centraliza a navegação; o conteúdo dos atalhos abre no RightDock.

extends Control
class_name LeftDock

# ═══════════════════════════════════════════
# Signals
# ═══════════════════════════════════════════

signal tab_changed(panel_id: String)

# ═══════════════════════════════════════════
# Constants — Mockup Style
# ═══════════════════════════════════════════

const SUPPORTED_PANELS: Array[String] = ["dashboard"]
const OPEN_WIDTH: float = 620.0
const COLLAPSED_WIDTH: float = 36.0
const TOGGLE_SIZE := Vector2(28.0, 28.0)
const _PanelRegistry = preload("res://scripts/ui/core/panel_registry.gd")
const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

# ═══════════════════════════════════════════
# @onready
# ═══════════════════════════════════════════

@onready var _tab_container: Container = $TabContainer
@onready var _panel_container: Container = $PanelContainer
@onready var _background: Panel = $Background

# ═══════════════════════════════════════════
# Private
# ═══════════════════════════════════════════

var _current_panel_id: String = ""
var _tab_buttons: Dictionary = {}
var _panel_nodes: Dictionary = {}
var is_left_drawer_collapsed: bool = false
var _toggle_button: Button = null

# ═══════════════════════════════════════════
# Lifecycle
# ═══════════════════════════════════════════

func _ready() -> void:
	_setup_dock_style()
	_build_tabs()
	_build_toggle_button()
	_update_drawer_layout()
	resized.connect(_update_drawer_layout)

## Aplica estilo mockup: borda dourada, texto claro.
func _setup_dock_style() -> void:
	if _background != null:
		_background.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(_UIStyle.DOCK_BG_ALPHA))

	if _panel_container != null and _panel_container is PanelContainer:
		(_panel_container as PanelContainer).add_theme_stylebox_override(
			"panel",
			_UIStyle.make_inner_panel_style()
		)

func _build_tabs() -> void:
	if _tab_container == null:
		return
	
	for panel_id: String in SUPPORTED_PANELS:
		var panel_data: Dictionary = _PanelRegistry.get_panel(panel_id)
		if panel_data.is_empty():
			continue
		
		var tab_button: Button = Button.new()
		tab_button.text = _format_tab_title(panel_data, panel_id)
		tab_button.flat = true
		tab_button.toggle_mode = true
		tab_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tab_button.custom_minimum_size = Vector2(92, 30)
		tab_button.pressed.connect(_on_tab_pressed.bind(panel_id))
		
		_UIStyle.style_tab_button(tab_button)
		
		_tab_container.add_child(tab_button)
		_tab_buttons[panel_id] = tab_button

func _build_toggle_button() -> void:
	_toggle_button = Button.new()
	_toggle_button.name = "DrawerToggleButton"
	_toggle_button.custom_minimum_size = TOGGLE_SIZE
	_toggle_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_toggle_button.focus_mode = Control.FOCUS_NONE
	_toggle_button.pressed.connect(_toggle_left_drawer)
	_UIStyle.style_button(_toggle_button, 13)
	add_child(_toggle_button)

func show_panel(panel_id: String, panel_node: Control) -> void:
	if not SUPPORTED_PANELS.has(panel_id):
		push_warning("LeftDock: painel '%s' não suportado." % panel_id)
		return
	_clear_panel_container()
	_panel_container.add_child(panel_node)
	_panel_nodes.clear()
	_panel_nodes[panel_id] = panel_node
	panel_node.visible = true
	_current_panel_id = panel_id
	_set_active_tab(panel_id)
	tab_changed.emit(panel_id)

func hide_current() -> void:
	if not _current_panel_id.is_empty() and _panel_nodes.has(_current_panel_id):
		_panel_nodes[_current_panel_id].visible = false

func get_current_panel_id() -> String:
	return _current_panel_id

func set_active_tab(panel_id: String) -> void:
	_current_panel_id = panel_id
	_set_active_tab(panel_id)

func expand_drawer() -> void:
	if is_left_drawer_collapsed:
		is_left_drawer_collapsed = false
		_update_drawer_layout()

func collapse_drawer() -> void:
	if not is_left_drawer_collapsed:
		is_left_drawer_collapsed = true
		_update_drawer_layout()

func _set_active_tab(panel_id: String) -> void:
	for pid: String in _tab_buttons.keys():
		var btn: Button = _tab_buttons[pid] as Button
		if btn != null:
			btn.button_pressed = (pid == panel_id)

func _clear_panel_container() -> void:
	if _panel_container == null:
		return
	for child: Node in _panel_container.get_children():
		_panel_container.remove_child(child)
		child.queue_free()

func _on_tab_pressed(panel_id: String) -> void:
	if UIManager:
		UIManager.open_left_panel(panel_id)

func _toggle_left_drawer() -> void:
	is_left_drawer_collapsed = not is_left_drawer_collapsed
	_update_drawer_layout()

func _format_tab_title(panel_data: Dictionary, panel_id: String) -> String:
	var title: String = str(panel_data.get("title", panel_id))
	var icon: String = str(panel_data.get("icon", ""))
	if icon.is_empty():
		return title
	return "%s  %s" % [icon, title]

func _update_drawer_layout() -> void:
	var drawer_width: float = COLLAPSED_WIDTH if is_left_drawer_collapsed else OPEN_WIDTH
	offset_right = offset_left + drawer_width
	custom_minimum_size.x = drawer_width

	if _tab_container != null:
		_tab_container.visible = true
		_tab_container.offset_left = 8.0
		_tab_container.offset_right = -42.0 if not is_left_drawer_collapsed else -8.0
		for pid: String in _tab_buttons.keys():
			var btn: Button = _tab_buttons[pid] as Button
			if btn != null:
				btn.visible = not is_left_drawer_collapsed
	if _panel_container != null:
		_panel_container.visible = not is_left_drawer_collapsed
	if _background != null:
		_background.visible = not is_left_drawer_collapsed
	if _toggle_button != null:
		_toggle_button.text = ">" if is_left_drawer_collapsed else "<"
		_toggle_button.size = TOGGLE_SIZE
		_toggle_button.position = Vector2(
			maxf(4.0, drawer_width - TOGGLE_SIZE.x - 4.0),
			maxf(8.0, (size.y - TOGGLE_SIZE.y) * 0.5)
		)
		_toggle_button.visible = true
		_toggle_button.move_to_front()
