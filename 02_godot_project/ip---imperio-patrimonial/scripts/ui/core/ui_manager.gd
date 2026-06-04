## UIManager — Controlador Central da Interface
##
## Autoload que gerencia toda a interface gráfica do IP.
## Nenhum painel deve abrir/fechar sem passar por este manager.

extends Node

signal panel_opened(panel_id: String, dock: String)
signal panel_closed(panel_id: String, dock: String)
signal panel_context_updated(panel_id: String, context: Dictionary)
signal modal_opened(modal_id: String)
signal modal_closed(modal_id: String, result: Dictionary)
signal toast_pushed(message: String, toast_type: String)
signal auction_detail_action_completed(auction_id: String, result: Dictionary)

const DEFAULT_TOAST_DURATION: float = 3.0

const _PanelRegistryScript = preload("res://scripts/ui/core/panel_registry.gd")
const _PanelStateScript = preload("res://scripts/ui/core/panel_state.gd")
const _DockManagerScript = preload("res://scripts/ui/core/dock_manager.gd")
const ManagementCenterDialog := preload("res://scripts/ui/management_center_dialog.gd")
const AuctionDetailDialog := preload("res://scripts/ui/auction_detail_dialog.gd")

## Gerenciador de painéis por dock.
var _dock_manager = null

## Cache de cenas instanciadas (evita recarregar).
var _scene_cache: Dictionary = {}

## Cache de instâncias do RightDock (evita recriar painéis pesados ao trocar abas).
var _right_panel_instance_cache: Dictionary = {}

var _top_bar: Control = null
var _left_dock: Control = null
var _right_dock: Control = null
var _bottom_status_bar: Control = null
var _toast_layer: CanvasLayer = null
var _modal_layer: CanvasLayer = null
var _toast_layer_missing_warning_shown: bool = false
var _management_center_dialog: Window = null
var _auction_detail_dialog: Window = null

func _ready() -> void:
	_dock_manager = _DockManagerScript.new()
	EventBus.subscribe("lot_selected", _on_lot_selected)
	EventBus.subscribe("day_advanced", _on_day_advanced)
	EventBus.subscribe("bill_generated", _on_bill_generated)
	EventBus.subscribe("notification_pushed", _on_notification_pushed)

func _exit_tree() -> void:
	EventBus.unsubscribe("lot_selected", _on_lot_selected)
	EventBus.unsubscribe("day_advanced", _on_day_advanced)
	EventBus.unsubscribe("bill_generated", _on_bill_generated)
	EventBus.unsubscribe("notification_pushed", _on_notification_pushed)

# ═══════════════════════════════════════════
# Public API — Layout References
# ═══════════════════════════════════════════

func set_layout_references(
	top_bar: Control,
	left_dock: Control,
	right_dock: Control,
	bottom_bar: Control,
	toast_layer: CanvasLayer,
	modal_layer: CanvasLayer
) -> void:
	_clear_right_panel_instance_cache()
	_top_bar = top_bar
	_left_dock = left_dock
	_right_dock = right_dock
	_bottom_status_bar = bottom_bar
	_toast_layer = toast_layer
	_modal_layer = modal_layer
	_toast_layer_missing_warning_shown = false

# ═══════════════════════════════════════════
# Public API — Panel Management
# ═══════════════════════════════════════════

func open_left_panel(panel_id: String, context: Dictionary = {}) -> void:
	_open_panel(panel_id, "left", context)

func open_right_panel(panel_id: String, context: Dictionary = {}) -> void:
	_open_panel(panel_id, "right", context)

func close_panel(panel_id: String) -> void:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return

	var dock_id: String = str(panel_data.get("dock", ""))
	var state = _dock_manager.get_active(dock_id)

	if state != null and state.panel_id == panel_id:
		state.set_visible(false)
		state.free_node()
		_right_panel_instance_cache.erase(panel_id)
		_dock_manager.clear_dock(dock_id)
		panel_closed.emit(panel_id, dock_id)

func toggle_panel(panel_id: String, context: Dictionary = {}) -> void:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return

	var dock_id: String = str(panel_data.get("dock", ""))
	var state = _dock_manager.get_active(dock_id)

	if state != null and state.panel_id == panel_id:
		if state.is_visible:
			close_panel(panel_id)
		else:
			state.set_visible(true)
			panel_opened.emit(panel_id, dock_id)
	else:
		_open_panel(panel_id, dock_id, context)

func focus_panel(panel_id: String) -> void:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return

	var dock_id: String = str(panel_data.get("dock", ""))
	var state = _dock_manager.get_active(dock_id)

	if state != null and state.panel_id == panel_id and state.has_node():
		state.set_visible(true)
		panel_opened.emit(panel_id, dock_id)

## Abre o painel de lote pelo fluxo oficial do 22A.
## O UIManager instancia a cena via PanelRegistry, entrega ao RightDock e aplica o lote selecionado.
func open_lot_panel(lot: Node) -> void:
	if lot == null or not is_instance_valid(lot):
		return

	var lot_id: String = str(lot.get("lot_id"))
	open_right_panel("lot_info", {
		"lot": lot,
		"lot_id": lot_id
	})

func set_context_panel(panel_id: String, context: Dictionary = {}) -> void:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return

	var dock_id: String = str(panel_data.get("dock", ""))
	var state = _dock_manager.get_active(dock_id)

	if state != null and state.panel_id == panel_id:
		state.update_context(context)
		_apply_context_to_panel(state)
		panel_context_updated.emit(panel_id, context)
	else:
		_open_panel(panel_id, dock_id, context)

# ═══════════════════════════════════════════
# Public API — Modal
# ═══════════════════════════════════════════

func open_modal(modal_id: String, context: Dictionary = {}) -> void:
	if _modal_layer == null or not is_instance_valid(_modal_layer):
		push_warning("UIManager: ModalLayer não disponível.")
		return

	if _modal_layer.has_method("open"):
		_modal_layer.call("open", modal_id, context)
		modal_opened.emit(modal_id)

func close_modal(result: Dictionary = {}) -> void:
	if _modal_layer == null or not is_instance_valid(_modal_layer):
		return

	if _modal_layer.has_method("close"):
		_modal_layer.call("close", result)
		var modal_id: String = ""
		if _modal_layer.has_method("get_active_modal_id"):
			modal_id = str(_modal_layer.call("get_active_modal_id"))
		modal_closed.emit(modal_id, result)

func open_management_center(page_id: String = "bills") -> void:
	if _management_center_dialog == null or not is_instance_valid(_management_center_dialog):
		_management_center_dialog = ManagementCenterDialog.new()
		add_child(_management_center_dialog)
	_management_center_dialog.call("show_management", page_id)

func open_auction_detail(auction_id: String) -> void:
	if auction_id.is_empty():
		return
	if _auction_detail_dialog == null or not is_instance_valid(_auction_detail_dialog):
		_auction_detail_dialog = AuctionDetailDialog.new()
		add_child(_auction_detail_dialog)
		_auction_detail_dialog.connect("auction_action_completed", _on_auction_detail_action_completed)
	_auction_detail_dialog.call("show_auction", auction_id)

# ═══════════════════════════════════════════
# Public API — Toast
# ═══════════════════════════════════════════

func push_toast(data: Dictionary) -> void:
	if _toast_layer == null or not is_instance_valid(_toast_layer):
		_toast_layer_missing_warning_shown = true
		return

	if _toast_layer.has_method("push_toast"):
		_toast_layer.call("push_toast", data)
		toast_pushed.emit(str(data.get("message", "")), str(data.get("type", "info")))

# ═══════════════════════════════════════════
# Public API — Information
# ═══════════════════════════════════════════

func is_panel_visible(panel_id: String) -> bool:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return false

	var dock_id: String = str(panel_data.get("dock", ""))
	var state = _dock_manager.get_active(dock_id)

	return state != null and state.panel_id == panel_id and state.is_visible

func get_active_panel_in_dock(dock_id: String) -> String:
	var state = _dock_manager.get_active(dock_id)
	if state == null:
		return ""
	return state.panel_id

func get_all_active_panels() -> Dictionary:
	var result: Dictionary = {}
	var all_active: Dictionary = _dock_manager.get_all_active()
	for dock_id: String in all_active.keys():
		var state = all_active[dock_id]
		if state != null:
			result[dock_id] = state.panel_id
	return result

func get_panel_context(panel_id: String) -> Dictionary:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return {}

	var dock_id: String = str(panel_data.get("dock", ""))
	var state = _dock_manager.get_active(dock_id)

	if state != null and state.panel_id == panel_id:
		return state.context
	return {}

# ═══════════════════════════════════════════
# Private — Internal
# ═══════════════════════════════════════════

func _open_panel(panel_id: String, dock_id: String, context: Dictionary) -> void:
	var panel_data: Dictionary = _PanelRegistryScript.get_panel(panel_id)
	if panel_data.is_empty():
		return

	var existing = _dock_manager.get_active(dock_id)
	if existing != null and existing.panel_id == panel_id:
		_expand_dock_if_possible(dock_id)
		existing.update_context(context)
		existing.set_visible(true)
		_apply_context_to_panel(existing)
		panel_context_updated.emit(panel_id, context)
		panel_opened.emit(panel_id, dock_id)
		return

	if existing != null:
		existing.set_visible(false)

	var scene_path: String = str(panel_data.get("scene", ""))
	if scene_path.is_empty():
		push_warning("UIManager: painel '%s' não possui cena." % panel_id)
		return

	var panel_node: Control = _get_or_create_panel_instance(panel_id, dock_id, scene_path)
	if panel_node == null:
		return

	var state = _PanelStateScript.create(panel_id, dock_id, context)
	state.set_node(panel_node)
	state.set_visible(true)

	if not _add_panel_to_dock(panel_id, dock_id, panel_node):
		return

	_dock_manager.set_active(dock_id, state)
	_apply_context_to_panel(state)

	panel_opened.emit(panel_id, dock_id)

func _get_or_create_panel_instance(panel_id: String, dock_id: String, scene_path: String) -> Control:
	if dock_id == "right" and _right_panel_instance_cache.has(panel_id):
		var cached: Variant = _right_panel_instance_cache[panel_id]
		if is_instance_valid(cached) and cached is Control:
			return cached
		_right_panel_instance_cache.erase(panel_id)

	var panel_node: Control = _instance_panel_scene(scene_path)
	if panel_node != null and dock_id == "right":
		_right_panel_instance_cache[panel_id] = panel_node
	return panel_node

func _clear_right_panel_instance_cache() -> void:
	for panel_node: Variant in _right_panel_instance_cache.values():
		if is_instance_valid(panel_node) and panel_node is Node:
			var node: Node = panel_node
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_right_panel_instance_cache.clear()

func _instance_panel_scene(scene_path: String) -> Control:
	if not _scene_cache.has(scene_path):
		var packed: PackedScene = load(scene_path) as PackedScene
		if packed == null:
			push_warning("UIManager: falha ao carregar cena '%s'." % scene_path)
			return null
		_scene_cache[scene_path] = packed

	var cached_scene: PackedScene = _scene_cache[scene_path] as PackedScene
	var instance: Node = cached_scene.instantiate()

	if instance == null or not instance is Control:
		if instance != null:
			instance.queue_free()
		return null

	return instance as Control

func _add_panel_to_dock(panel_id: String, dock_id: String, panel_node: Control) -> bool:
	var target: Node = null
	match dock_id:
		"left":
			target = _left_dock
		"right":
			target = _right_dock
		"modal":
			target = _modal_layer
		_:
			push_warning("UIManager: dock desconhecido '%s'." % dock_id)
			return false

	if target == null or not is_instance_valid(target):
		push_warning("UIManager: dock '%s' não disponível." % dock_id)
		panel_node.queue_free()
		return false

	if target.has_method("show_panel"):
		target.call("show_panel", panel_id, panel_node)
	else:
		target.add_child(panel_node)

	return true

func _expand_dock_if_possible(dock_id: String) -> void:
	var target: Node = null
	match dock_id:
		"left":
			target = _left_dock
		"right":
			target = _right_dock
		_:
			target = null
	if target != null and is_instance_valid(target) and target.has_method("expand_drawer"):
		target.call("expand_drawer")

func _apply_context_to_panel(state) -> void:
	if state == null or not state.has_node():
		return

	var panel_node: Control = state.node_ref
	if panel_node == null or not is_instance_valid(panel_node):
		return

	if state.context.has("lot") and panel_node.has_method("show_lot"):
		var lot_node: Variant = state.context.get("lot")
		if lot_node is Node and is_instance_valid(lot_node):
			panel_node.call("show_lot", lot_node)
			return

	if panel_node.has_method("set_context"):
		panel_node.call("set_context", state.context)
	elif panel_node.has_method("apply_context"):
		panel_node.call("apply_context", state.context)

func _on_auction_detail_action_completed(auction_id: String, result: Dictionary) -> void:
	auction_detail_action_completed.emit(auction_id, result)

# ═══════════════════════════════════════════
# Private — EventBus Callbacks
# ═══════════════════════════════════════════

func _on_lot_selected(data: Dictionary) -> void:
	var lot_value = data.get("lot", null)
	if lot_value is Node:
		open_lot_panel(lot_value)
		return

	var lot_id: String = str(data.get("lot_id", ""))
	if not lot_id.is_empty():
		set_context_panel("lot_info", {"lot_id": lot_id})

func _on_day_advanced(_data: Dictionary) -> void:
	pass

func _on_bill_generated(_data: Dictionary) -> void:
	pass

func _on_notification_pushed(data: Dictionary) -> void:
	var message: String = str(data.get("message", ""))
	var notif_type: String = str(data.get("type", "info"))
	if not message.is_empty():
		push_toast({
			"message": message,
			"type": notif_type,
			"duration": DEFAULT_TOAST_DURATION
		})
