## DockManager — Gerenciador de Painéis por Dock
##
## Controla qual painel está ativo em cada dock (left, right).

extends RefCounted

const _PanelStateScript = preload("res://scripts/ui/core/panel_state.gd")

var _active_panels: Dictionary = {}

func set_active(dock_id: String, state) -> void:
	_active_panels[dock_id] = state

## Retorna o painel ativo de um dock.
func get_active(dock_id: String):
	var result = _active_panels.get(dock_id, null)
	if result == null:
		return null
	return result

func clear_dock(dock_id: String) -> void:
	_active_panels.erase(dock_id)

func has_active(dock_id: String) -> bool:
	return _active_panels.has(dock_id)

func get_all_active() -> Dictionary:
	return _active_panels.duplicate(true)

func get_active_count() -> int:
	return _active_panels.size()

func clear_all() -> void:
	for dock_id: String in _active_panels.keys():
		var state = _active_panels[dock_id]
		if state != null and state.has_node():
			state.free_node()
	_active_panels.clear()

## Alterna entre dois painéis no mesmo dock.
func switch_active(dock_id: String, new_state):
	var previous = get_active(dock_id)
	if previous != null and previous.panel_id != new_state.panel_id:
		previous.set_visible(false)
	set_active(dock_id, new_state)
	new_state.set_visible(true)
	return previous
