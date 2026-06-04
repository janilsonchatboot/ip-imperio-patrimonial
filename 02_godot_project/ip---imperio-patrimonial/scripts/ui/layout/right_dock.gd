## RightDock — Dock Lateral Direito
##
## Gerencia o dock direito com abas para os painéis:
##   Conteúdo dos botões do Dashboard e dos painéis estratégicos.
##
## Recebe nós já instanciados do UIManager e os exibe no container.
## Nunca instancia cenas diretamente.
##
## Estilo mockup: borda dourada, texto parchment.

extends Control
class_name RightDock

# ═══════════════════════════════════════════
# Signals
# ═══════════════════════════════════════════

## Emitido quando a aba ativa muda.
signal tab_changed(panel_id: String)

# ═══════════════════════════════════════════
# Constants — Mockup Style
# ═══════════════════════════════════════════

## IDs dos painéis suportados neste dock.
const SUPPORTED_PANELS: Array[String] = [
	"lot_info",
	"bills",
	"management_center",
	"financial_stmt",
	"portfolio",
	"venture_returns",
	"region_info",
	"gazeta",
	"npc_panel",
	"auctions",
	"bank",
	"professionals",
	"governance",
]
const OPEN_WIDTH: float = 560.0
const COLLAPSED_WIDTH: float = 36.0
const TOGGLE_SIZE := Vector2(28.0, 28.0)
const TAB_WIDTH: float = 112.0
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

## Painel atualmente visível.
var _current_panel_id: String = ""

## Mapa de abas: panel_id -> Button.
var _tab_buttons: Dictionary = {}

## Mapa de painéis: panel_id -> Control (nó instanciado).
var _panel_nodes: Dictionary = {}
var is_right_drawer_collapsed: bool = false
var _toggle_button: Button = null

# ═══════════════════════════════════════════
# Lifecycle
# ═══════════════════════════════════════════

func _ready() -> void:
	_setup_dock_style()
	_build_toggle_button()
	_build_tabs()
	_update_drawer_layout()
	resized.connect(_update_drawer_layout)

## Aplica estilo mockup: borda dourada, texto claro.
func _setup_dock_style() -> void:
	if _background != null:
		_background.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(_UIStyle.DOCK_BG_ALPHA))
	
	# Estilo do container interno de painéis
	if _panel_container != null and _panel_container is PanelContainer:
		(_panel_container as PanelContainer).add_theme_stylebox_override(
			"panel",
			_UIStyle.make_inner_panel_style()
		)

## Constrói as abas do dock baseado no PanelRegistry.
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
		tab_button.custom_minimum_size = Vector2(TAB_WIDTH, 30)
		tab_button.pressed.connect(_on_tab_pressed.bind(panel_id))
		
		_UIStyle.style_tab_button(tab_button)
		
		_tab_container.add_child(tab_button)
		_tab_buttons[panel_id] = tab_button

func _build_toggle_button() -> void:
	_toggle_button = Button.new()
	_toggle_button.name = "DrawerToggleButton"
	_toggle_button.custom_minimum_size = TOGGLE_SIZE
	_toggle_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_toggle_button.focus_mode = Control.FOCUS_NONE
	_toggle_button.pressed.connect(_toggle_right_drawer)
	_UIStyle.style_button(_toggle_button, 13)
	add_child(_toggle_button)

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Exibe um painel no dock.
## [param panel_id] Identificador do painel.
## [param panel_node] Nó Control instanciado.
func show_panel(panel_id: String, panel_node: Control) -> void:
	if not SUPPORTED_PANELS.has(panel_id):
		push_warning("RightDock: painel '%s' não suportado." % panel_id)
		return
	expand_drawer()
	
	_detach_panel_container()
	
	# Adiciona novo nó
	if panel_node.get_parent() != _panel_container:
		_panel_container.add_child(panel_node)
	_fit_panel_to_content(panel_node)
	call_deferred("_fit_active_panel_to_content")
	_panel_nodes[panel_id] = panel_node
	panel_node.visible = true
	
	_current_panel_id = panel_id
	_set_active_tab(panel_id)
	tab_changed.emit(panel_id)

## Esconde o painel atualmente visível.
func hide_current() -> void:
	if not _current_panel_id.is_empty() and _panel_nodes.has(_current_panel_id):
		_panel_nodes[_current_panel_id].visible = false

## Retorna o ID do painel atualmente ativo.
## [return] String com panel_id ou vazio.
func get_current_panel_id() -> String:
	return _current_panel_id

## Ativa visualmente uma aba pelo ID do painel.
## [param panel_id] Identificador do painel.
func set_active_tab(panel_id: String) -> void:
	_set_active_tab(panel_id)

func expand_drawer() -> void:
	if is_right_drawer_collapsed:
		is_right_drawer_collapsed = false
		_update_drawer_layout()

func collapse_drawer() -> void:
	if not is_right_drawer_collapsed:
		is_right_drawer_collapsed = true
		_update_drawer_layout()

# ═══════════════════════════════════════════
# Private
# ═══════════════════════════════════════════

## Marca a aba correspondente como ativa.
func _set_active_tab(panel_id: String) -> void:
	for pid: String in _tab_buttons.keys():
		var btn: Button = _tab_buttons[pid] as Button
		if btn != null:
			btn.button_pressed = (pid == panel_id)

func _detach_panel_container() -> void:
	if _panel_container == null:
		return
	for child: Node in _panel_container.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = false

## Callback quando uma aba é pressionada.
func _on_tab_pressed(panel_id: String) -> void:
	if panel_id == _current_panel_id and _panel_nodes.has(panel_id):
		# Alterna visibilidade
		var node: Control = _panel_nodes[panel_id]
		node.visible = not node.visible
		if node.visible:
			_set_active_tab(panel_id)
		else:
			_set_active_tab("")
	else:
		# Se o painel está registrado no UIManager, pede para abrir
		if UIManager:
			UIManager.open_right_panel(panel_id)

func _toggle_right_drawer() -> void:
	is_right_drawer_collapsed = not is_right_drawer_collapsed
	_update_drawer_layout()

func _format_tab_title(panel_data: Dictionary, panel_id: String) -> String:
	var title: String = str(panel_data.get("title", panel_id))
	var icon: String = str(panel_data.get("icon", ""))
	if icon.is_empty():
		return title
	return "%s  %s" % [icon, title]

func _update_drawer_layout() -> void:
	var drawer_width: float = COLLAPSED_WIDTH if is_right_drawer_collapsed else OPEN_WIDTH
	offset_left = offset_right - drawer_width
	custom_minimum_size.x = drawer_width

	if _tab_container != null:
		_tab_container.visible = true
		if is_right_drawer_collapsed:
			_tab_container.anchor_right = 1.0
			_tab_container.offset_left = 4.0
			_tab_container.offset_right = -4.0
		else:
			_tab_container.anchor_right = 0.0
			_tab_container.offset_left = 42.0
			_tab_container.offset_right = 42.0 + TAB_WIDTH
		for pid: String in _tab_buttons.keys():
			var btn: Button = _tab_buttons[pid] as Button
			if btn != null:
				btn.visible = not is_right_drawer_collapsed
	if _panel_container != null:
		if not is_right_drawer_collapsed:
			_panel_container.offset_left = 42.0 + TAB_WIDTH + 10.0
		_panel_container.visible = not is_right_drawer_collapsed
	if _background != null:
		_background.visible = not is_right_drawer_collapsed
	if _toggle_button != null:
		_toggle_button.text = "<" if is_right_drawer_collapsed else ">"
		_toggle_button.size = TOGGLE_SIZE
		_toggle_button.position = Vector2(
			4.0,
			maxf(8.0, (size.y - TOGGLE_SIZE.y) * 0.5)
		)
		_toggle_button.visible = true
		_toggle_button.move_to_front()
	_fit_active_panel_to_content()

func _fit_panel_to_content(panel_node: Control) -> void:
	if panel_node == null or _panel_container == null:
		return
	var content_width: float = maxf(240.0, _panel_container.size.x - 2.0)
	var content_height: float = maxf(240.0, _panel_container.size.y - 2.0)
	panel_node.custom_minimum_size = Vector2(0.0, 0.0)
	panel_node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_node.size = Vector2(content_width, content_height)

func _fit_active_panel_to_content() -> void:
	if _current_panel_id.is_empty() or not _panel_nodes.has(_current_panel_id):
		return
	var panel_node: Control = _panel_nodes[_current_panel_id] as Control
	if panel_node != null:
		_fit_panel_to_content(panel_node)
