## TopBar — Barra Superior do HUD
##
## Exibe informações essenciais do jogador: caixa, patrimônio, renda,
## ativos e data do jogo. Atualiza via EventBus.
##
## Layout:
##   [Caixa] [Patrimônio] [Renda] [Ativos] [Data] [Avançar Dia]
##
## Estilo:
##   Texto claro (bege/parchment) sobre fundo escuro semi-transparente.

extends Control
class_name TopBar

# ═══════════════════════════════════════════
# Dependencies
# ═══════════════════════════════════════════

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

# ═══════════════════════════════════════════
# Signals
# ═══════════════════════════════════════════

## Emitido quando um dos valores é clicado (para expandir detalhes).
signal value_clicked(field: String)

# ═══════════════════════════════════════════
# Constants
# ═══════════════════════════════════════════

const TEXT_COLOR_VALUE: Color = _UIStyle.PARCHMENT
const TEXT_COLOR_LABEL: Color = _UIStyle.PARCHMENT_DIM
const TEXT_COLOR_POSITIVE: Color = _UIStyle.GREEN
const TEXT_COLOR_NEGATIVE: Color = _UIStyle.RED
const MAX_QUEUED_DAY_ADVANCES := 90

# ═══════════════════════════════════════════
# @onready
# ═══════════════════════════════════════════

@onready var _cash_label: Label = $CashValue
@onready var _net_worth_label: Label = $NetWorthValue
@onready var _income_label: Label = $IncomeValue
@onready var _assets_label: Label = $ReputationValue
@onready var _date_label: Label = $DateValue
@onready var _advance_day_button: Button = $AdvanceDayButton

var _pending_day_advances := 0
var _advance_loop_active := false
var _advance_button_default_text := "Avançar Dia"

# ═══════════════════════════════════════════
# Lifecycle
# ═══════════════════════════════════════════

func _ready() -> void:
	_setup_label_style()
	_setup_controls()
	_subscribe_events()
	_request_initial_data()

## Aplica estilo de texto claro a todos os labels.
func _setup_label_style() -> void:
	var labels: Array[Label] = [_cash_label, _net_worth_label, _income_label, _assets_label, _date_label]
	for label: Label in labels:
		_UIStyle.style_label(label, TEXT_COLOR_VALUE, 14)

## Aplica estilo e conecta comandos de ciclo do Núcleo.
func _setup_controls() -> void:
	_UIStyle.style_button(_advance_day_button, 13)
	_advance_button_default_text = _advance_day_button.text
	if not _advance_day_button.pressed.is_connected(_on_advance_day_pressed):
		_advance_day_button.pressed.connect(_on_advance_day_pressed)

func _exit_tree() -> void:
	_unsubscribe_events()

# ═══════════════════════════════════════════
# EventBus — Subscrição
# ═══════════════════════════════════════════

## Assina eventos do EventBus para atualizações em tempo real.
## Usa eventos existentes do EventCatalog como gatilho de refresh.
func _subscribe_events() -> void:
	# Eventos de refresh completo (caixa, patrimônio, renda, reputação)
	EventBus.subscribe(EventCatalog.MONTH_PROCESSED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.LOT_PURCHASED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.BUILDING_CONSTRUCTED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.BILLS_PAID, _on_refresh_event)
	EventBus.subscribe(EventCatalog.AUCTION_FINALIZED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.LOAN_GRANTED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.LOAN_INSTALLMENT_PAID, _on_refresh_event)
	EventBus.subscribe(EventCatalog.MONTHLY_COLLECTION_PROCESSED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.GOVERNANCE_FINE_APPLIED, _on_refresh_event)
	EventBus.subscribe(EventCatalog.ASSET_REVENUES_RECALCULATED, _on_refresh_event)

	# Evento de data pós-processamento
	EventBus.subscribe(EventCatalog.DAY_ENDED, _on_day_ended)

## Remove todas as subscrições.
func _unsubscribe_events() -> void:
	EventBus.unsubscribe(EventCatalog.MONTH_PROCESSED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.LOT_PURCHASED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.BUILDING_CONSTRUCTED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.BILLS_PAID, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.AUCTION_FINALIZED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.LOAN_GRANTED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.LOAN_INSTALLMENT_PAID, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.MONTHLY_COLLECTION_PROCESSED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.GOVERNANCE_FINE_APPLIED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.ASSET_REVENUES_RECALCULATED, _on_refresh_event)
	EventBus.unsubscribe(EventCatalog.DAY_ENDED, _on_day_ended)

## Solicita dados iniciais do GameState.
func _request_initial_data() -> void:
	if not GameState:
		return

	_update_cash(float(GameState.player.get("cash", 0.0)))
	_update_net_worth(float(GameState.player.get("net_worth", 0.0)))
	_update_income(float(GameState.player.get("monthly_income", 0.0)))
	_update_assets_count(_get_assets_count())
	_update_date(GameState.current_day, GameState.current_month, GameState.current_year)

## Lê do GameState e atualiza todos os valores.
func _refresh_from_game_state() -> void:
	if not GameState:
		return
	_update_cash(float(GameState.player.get("cash", 0.0)))
	_update_net_worth(float(GameState.player.get("net_worth", 0.0)))
	_update_income(float(GameState.player.get("monthly_income", 0.0)))
	_update_assets_count(_get_assets_count())
	_update_date(GameState.current_day, GameState.current_month, GameState.current_year)

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Atualiza manualmente todos os valores (força refresh).
func refresh_all() -> void:
	_request_initial_data()

# ═══════════════════════════════════════════
# Private — Updates
# ═══════════════════════════════════════════

## Atualiza o label de caixa.
func _update_cash(value: float) -> void:
	if _cash_label != null:
		_cash_label.text = "💰 %s" % _format_currency_compact(value)

## Atualiza o label de patrimônio.
func _update_net_worth(value: float) -> void:
	if _net_worth_label != null:
		_net_worth_label.text = "🏛 %s" % _format_currency_compact(value)

## Atualiza o label de renda mensal.
func _update_income(value: float) -> void:
	if _income_label != null:
		_income_label.text = "📈 %s" % _format_currency_compact(value)

## Atualiza o label de ativos.
func _update_assets_count(value: int) -> void:
	if _assets_label != null:
		_assets_label.text = "📦 %d ativos" % value

## Atualiza o label de data.
func _update_date(day: int, month: int, year: int) -> void:
	if _date_label != null:
		_date_label.text = "📅 Ano %d, Mês %d, Dia %d" % [year, month, day]

## Calcula total de ativos do jogador.
func _get_assets_count() -> int:
	if not GameState:
		return 0
	var assets: Array = GameState.player.get("assets", [])
	return assets.size()

## Formata valor monetário no padrão brasileiro.
func _format_currency(value: float) -> String:
	var abs_value: float = absf(value)
	var sign: String = "-" if value < 0.0 else ""

	var int_part: int = int(floor(abs_value))
	var dec_part: int = int(round((abs_value - float(int_part)) * 100.0))

	# Formata parte inteira com separadores de milhar
	var int_str: String = str(int_part)
	var formatted_int: String = ""
	var len: int = int_str.length()
	for i: int in range(len):
		if i > 0 and (len - i) % 3 == 0:
			formatted_int += "."
		formatted_int += int_str[i]

	return "%sR$ %s,%02d" % [sign, formatted_int, dec_part]

## Formata moeda compacta para barras de HUD, sem centavos.
func _format_currency_compact(value: float) -> String:
	var abs_value: float = absf(value)
	var sign: String = "-" if value < 0.0 else ""
	var int_part: int = int(round(abs_value))
	var int_str: String = str(int_part)
	var formatted_int: String = ""
	var len: int = int_str.length()
	for i: int in range(len):
		if i > 0 and (len - i) % 3 == 0:
			formatted_int += "."
		formatted_int += int_str[i]
	return "%sR$ %s" % [sign, formatted_int]

# ═══════════════════════════════════════════
# Private — EventBus Callbacks
# ═══════════════════════════════════════════

## Handler genérico para eventos que exigem refresh completo do GameState.
func _on_refresh_event(_data: Variant) -> void:
	_refresh_from_game_state()

## Atualiza a data quando o dia termina e o estado global já foi processado.
func _on_day_ended(data: Variant) -> void:
	var data_dict: Dictionary = data if data is Dictionary else {}
	var day: int = int(data_dict.get("day", GameState.current_day if GameState else 1))
	var month: int = int(data_dict.get("month", GameState.current_month if GameState else 1))
	var year: int = int(data_dict.get("year", GameState.current_year if GameState else 1))
	_update_date(day, month, year)

## Comando explícito do HUD para acionar o ciclo diário do Núcleo.
func _on_advance_day_pressed() -> void:
	if not GameState:
		return
	_pending_day_advances = mini(_pending_day_advances + 1, MAX_QUEUED_DAY_ADVANCES)
	_update_advance_button_state()
	if not _advance_loop_active:
		call_deferred("_process_pending_day_advances")

func _process_pending_day_advances() -> void:
	if _advance_loop_active:
		return
	_advance_loop_active = true
	while _pending_day_advances > 0:
		_pending_day_advances -= 1
		_update_advance_button_state()
		GameState.advance_day()
		_refresh_from_game_state()
		await get_tree().process_frame
	_advance_loop_active = false
	_update_advance_button_state()

func _update_advance_button_state() -> void:
	if _advance_day_button == null:
		return
	if _pending_day_advances > 0:
		_advance_day_button.text = "Avançando %d" % _pending_day_advances
	else:
		_advance_day_button.text = _advance_button_default_text
