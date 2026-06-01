## PanelState — Estado de um Painel Aberto
##
## Representa o estado atual de um painel na interface.
## Guarda referência ao nó instanciado, contexto, dock e visibilidade.

extends RefCounted

var panel_id: String = ""
var dock: String = ""
var is_visible: bool = false
var context: Dictionary = {}
var node_ref: Control = null

## Cria uma nova instância de PanelState.
static func create(id: String, dock_id: String, ctx: Dictionary = {}):
	var state := preload("res://scripts/ui/core/panel_state.gd").new()
	state.panel_id = id
	state.dock = dock_id
	state.is_visible = false
	state.context = ctx.duplicate(true)
	state.node_ref = null
	return state

func update_context(new_context: Dictionary) -> void:
	context = new_context.duplicate(true)

func set_visible(value: bool) -> void:
	is_visible = value
	if node_ref != null:
		node_ref.visible = value

func set_node(node: Control) -> void:
	node_ref = node

func has_node() -> bool:
	return node_ref != null

func free_node() -> void:
	if node_ref != null and is_instance_valid(node_ref):
		node_ref.queue_free()
	node_ref = null

## Cria uma cópia do estado (sem o nó, apenas metadados).
func snapshot():
	var copy := preload("res://scripts/ui/core/panel_state.gd").new()
	copy.panel_id = panel_id
	copy.dock = dock
	copy.is_visible = is_visible
	copy.context = context.duplicate(true)
	copy.node_ref = null
	return copy
