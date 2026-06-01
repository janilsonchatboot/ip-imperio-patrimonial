## ModalLayer — Camada de Modais
##
## Gerencia a sobreposição de tela inteira (overlay escuro) e o
## container central onde modais são instanciados.
##
## Invisível por padrão. Aberto via UIManager.open_modal().

extends CanvasLayer
class_name ModalLayer

# ═══════════════════════════════════════════
# @onready
# ═══════════════════════════════════════════

@onready var _overlay: ColorRect = $Overlay
@onready var _modal_container: CenterContainer = $ModalContainer

# ═══════════════════════════════════════════
# Private
# ═══════════════════════════════════════════

var _active_modal_id: String = ""

# ═══════════════════════════════════════════
# Lifecycle
# ═══════════════════════════════════════════

func _ready() -> void:
	# Garante que começa invisível
	_overlay.visible = false
	_modal_container.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Abre um modal com contexto.
func open(modal_id: String, _context: Dictionary = {}) -> void:
	_active_modal_id = modal_id
	_overlay.visible = true
	_modal_container.visible = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

## Fecha o modal ativo.
func close(_result: Dictionary = {}) -> void:
	_active_modal_id = ""
	_overlay.visible = false
	_modal_container.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

## Retorna o ID do modal ativo ou vazio.
func get_active_modal_id() -> String:
	return _active_modal_id
