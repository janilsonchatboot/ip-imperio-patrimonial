## BottomStatusBar — Barra Inferior de Status
##
## Exibe informações persistentes: estado legal, alertas,
## contagem de NPCs em negociação e resumo do dia.
## Atualiza via EventBus.

extends Control
class_name BottomStatusBar

# ═══════════════════════════════════════════
# Dependencies
# ═══════════════════════════════════════════

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

# ═══════════════════════════════════════════
# Constants
# ═══════════════════════════════════════════

const TEXT_COLOR: Color = _UIStyle.PARCHMENT_DIM

## Cores para estado legal.
const COLOR_REGULAR: Color = _UIStyle.GREEN
const COLOR_INADIMPLENTE: Color = _UIStyle.RED
const COLOR_EM_ANALISE: Color = _UIStyle.BLUE
const COLOR_DEFAULT: Color = _UIStyle.PARCHMENT_DIM

# ═══════════════════════════════════════════
# @onready
# ═══════════════════════════════════════════

@onready var _legal_status_label: Label = $LegalStatusValue
@onready var _alerts_label: Label = $AlertsValue
@onready var _npcs_label: Label = $NPCsValue
@onready var _day_summary_label: Label = $DaySummaryValue

# ═══════════════════════════════════════════
# Lifecycle
# ═══════════════════════════════════════════

func _ready() -> void:
	_setup_label_style()
	_subscribe_events()
	_request_initial_data()

## Aplica estilo de texto claro a todos os labels.
func _setup_label_style() -> void:
	var labels: Array[Label] = [_legal_status_label, _alerts_label, _npcs_label, _day_summary_label]
	for label: Label in labels:
		_UIStyle.style_label(label, TEXT_COLOR, 13)

func _exit_tree() -> void:
	_unsubscribe_events()

# ═══════════════════════════════════════════
# EventBus — Subscrição
# ═══════════════════════════════════════════

## Assina eventos do EventBus para atualizações em tempo real.
func _subscribe_events() -> void:
	# Estado legal via catálogo oficial
	EventBus.subscribe(EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED, _on_legal_status_changed)
	
	# Refresh geral para alertas e contagem de NPCs
	EventBus.subscribe(EventCatalog.MONTH_PROCESSED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.LOT_PURCHASED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.BUILDING_CONSTRUCTED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.BILLS_PAID, _on_refresh_event)
	EventBus.subscribe(EventCatalog.AUCTION_FINALIZED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.GOVERNANCE_VIOLATION_DETECTED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.GOVERNANCE_FINE_APPLIED, _on_refresh_event)
	
	# Data pós-processamento
	EventBus.subscribe(EventCatalog.DAY_ENDED, _on_day_ended)

## Remove todas as subscrições.
func _unsubscribe_events() -> void:
	EventBus.unsubscribe(EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED, _on_legal_status_changed)
	EventBus.unsubscribe(EventCatalog.MONTH_PROCESSED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.LOT_PURCHASED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.BUILDING_CONSTRUCTED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.BILLS_PAID, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.AUCTION_FINALIZED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.GOVERNANCE_VIOLATION_DETECTED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.GOVERNANCE_FINE_APPLIED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.DAY_ENDED, _on_day_ended)

## Solicita dados iniciais do GameState.
func _request_initial_data() -> void:
	if not GameState:
		return
	
	var legal_state: String = str(GameState.player.get("legal_state", "regular"))
	_update_legal_status(legal_state)
	
	var restrictions: Array = GameState.player.get("restrictions", [])
	_update_alerts(restrictions.size())
	
	_update_npcs(_get_npc_count())
	_update_day_summary(0, "Dia iniciado")

## Lê do GameState e atualiza alertas.
func _refresh_from_game_state() -> void:
	if not GameState:
		return
	var restrictions: Array = GameState.player.get("restrictions", [])
	_update_alerts(restrictions.size())
	_update_npcs(_get_npc_count())

# ═══════════════════════════════════════════
# Private — Updates
# ═══════════════════════════════════════════

## Atualiza o label de estado legal com cor correspondente.
func _update_legal_status(status: String) -> void:
	if _legal_status_label == null:
		return
	
	var display_name: String = status
	var color: Color = COLOR_DEFAULT
	
	match status.to_lower():
		"regular":
			display_name = "Regular"
			color = COLOR_REGULAR
		"notificado":
			display_name = "Notificado"
			color = COLOR_EM_ANALISE
		"restrito":
			display_name = "Restrito"
			color = COLOR_INADIMPLENTE
		"bloqueado":
			display_name = "Bloqueado"
			color = COLOR_INADIMPLENTE
		"inadimplente":
			display_name = "Inadimplente"
			color = COLOR_INADIMPLENTE
		_:
			display_name = status.capitalize()
	
	_legal_status_label.text = "⚖ %s" % display_name
	_legal_status_label.add_theme_color_override("font_color", color)
	_legal_status_label.add_theme_color_override("font_outline_color", _UIStyle.OUTLINE)
	_legal_status_label.add_theme_constant_override("outline_size", _UIStyle.OUTLINE_SIZE)

## Atualiza o contador de alertas.
func _update_alerts(count: int) -> void:
	if _alerts_label != null:
		_alerts_label.text = "⚠ Alertas: %d" % count

## Atualiza o contador de NPCs em negociação.
func _update_npcs(count: int) -> void:
	if _npcs_label != null:
		_npcs_label.text = "🤝 NPCs: %d" % count

## Atualiza o resumo do dia.
func _update_day_summary(day: int, summary: String) -> void:
	if _day_summary_label != null:
		_day_summary_label.text = "📌 Dia %d: %s" % [day, summary]

func _get_npc_count() -> int:
	if not GameState:
		return 0
	return GameState.npcs.size()

# ═══════════════════════════════════════════
# Private — EventBus Callbacks
# ═══════════════════════════════════════════

## Handler genérico para eventos que exigem refresh do GameState.
func _on_refresh_event(_data: Variant) -> void:
	_refresh_from_game_state()

## Atualiza estado legal via evento oficial do catálogo.
func _on_legal_status_changed(data: Variant) -> void:
	var data_dict: Dictionary = data if data is Dictionary else {}
	var new_status: String = str(data_dict.get("new_state", data_dict.get("legal_status", "regular")))
	_update_legal_status(new_status)

## Atualiza a data/resumo quando o dia termina.
func _on_day_ended(data: Variant) -> void:
	var data_dict: Dictionary = data if data is Dictionary else {}
	var day: int = int(data_dict.get("day", 1))
	var month_changed: bool = bool(data_dict.get("month_changed", false))
	var year_changed: bool = bool(data_dict.get("year_changed", false))
	var summary: String = "Dia concluido"
	if year_changed:
		summary = "Novo ano iniciado"
	elif month_changed:
		summary = "Novo mes iniciado"
	_update_day_summary(day, summary)
