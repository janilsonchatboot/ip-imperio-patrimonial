## BillsPanel — Painel de Contas Pendentes
##
## Exibe as contas pendentes do jogador (custo de vida, utilidades, IPTU, IR)
## geradas pelo EconomyProcessor a cada ciclo mensal.
## Permite visualizar o total devido, a divisão por tipo,
## e pagar contas individualmente ou todas de uma vez.
##
## Integra-se ao UIManager/PanelRegistry como painel do RightDock.
## Atualiza automaticamente após pagamento.
##
## Dependências:
##   GameState (autoload) — get_player_pending_bills(),
##                          get_player_pending_bills_total(),
##                          pay_player_pending_bills()
##   EventBus (autoload) — eventos bills_paid, month_processed

extends PanelContainer

# ─── Constantes de Layout ──────────────────────────────────
const PANEL_WIDTH := 430
const PANEL_HEIGHT := 500
const TITLE_HEIGHT := 36
const ITEM_MARGIN := 8

# ─── Ícones por Tipo ───────────────────────────────────────
const TYPE_ICONS := {
	"living_cost": "🏠",
	"utility": "💡",
	"property_tax": "🏛️",
	"income_tax": "💰",
}

const TYPE_LABELS := {
	"living_cost": "Custo de Vida",
	"utility": "Utilidades",
	"property_tax": "IPTU",
	"income_tax": "Imposto de Renda",
}

const TYPE_COLORS := {
	"living_cost": Color(0.8, 0.7, 0.4),
	"utility": Color(0.3, 0.6, 1.0),
	"property_tax": Color(1.0, 0.6, 0.2),
	"income_tax": Color(1.0, 0.3, 0.3),
}

const TYPE_BG_COLORS := {
	"living_cost": Color(0.16, 0.13, 0.06, 0.5),
	"utility": Color(0.08, 0.12, 0.20, 0.5),
	"property_tax": Color(0.20, 0.12, 0.06, 0.5),
	"income_tax": Color(0.20, 0.06, 0.06, 0.5),
}

# ─── Metadados do Painel ───────────────────────────────────
var panel_type: String = "CONTAS"
var panel_title: String = "Pendentes"

# ─── Nós Internos ──────────────────────────────────────────
var _title_label: Label
var _summary_label: Label
var _scroll_container: ScrollContainer
var _bills_container: VBoxContainer
var _pay_all_button: Button
var _empty_label: Label

# ─── Cache ─────────────────────────────────────────────────
var _bill_widgets: Dictionary = {}  # bill_index -> widget Control
var _suppress_next_bills_event: bool = false
var _has_loaded_initial_data: bool = false
var _cached_total_unpaid: float = 0.0
var _cached_by_type: Dictionary = {}

# ─── Inicialização ─────────────────────────────────────────

func _init() -> void:
	custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready() -> void:
	add_theme_constant_override("margin_left", ITEM_MARGIN)
	add_theme_constant_override("margin_top", ITEM_MARGIN)
	add_theme_constant_override("margin_right", ITEM_MARGIN)
	add_theme_constant_override("margin_bottom", ITEM_MARGIN)

	_build_ui()
	_refresh()
	_has_loaded_initial_data = true

	# Atualiza quando contas são pagas ou novo mês começa
	EventBus.subscribe("bills_paid", _on_bills_changed)
	EventBus.subscribe("month_processed", _on_bills_changed)

func _exit_tree() -> void:
	EventBus.unsubscribe("bills_paid", _on_bills_changed)
	EventBus.unsubscribe("month_processed", _on_bills_changed)

# ─── API de Visibilidade ───────────────────────────────────

func show_panel() -> void:
	visible = true
	if _has_loaded_initial_data:
		call_deferred("_refresh")

func close_panel() -> void:
	visible = false

# ─── Construção da UI ──────────────────────────────────────

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", ITEM_MARGIN)
	margin.add_theme_constant_override("margin_top", ITEM_MARGIN)
	margin.add_theme_constant_override("margin_right", ITEM_MARGIN)
	margin.add_theme_constant_override("margin_bottom", ITEM_MARGIN)
	add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	# Cabeçalho
	_title_label = Label.new()
	_title_label.text = "💰  Contas Pendentes"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
	root.add_child(_title_label)

	# Linha separadora
	var sep1 := HSeparator.new()
	sep1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep1.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep1)

	# Painel de resumo
	var summary_panel := PanelContainer.new()
	summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_panel.custom_minimum_size = Vector2(0, 50)
	summary_panel.add_theme_color_override("panel", Color(0.1, 0.1, 0.12, 0.6))
	root.add_child(summary_panel)

	var summary_margin := MarginContainer.new()
	summary_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_margin.add_theme_constant_override("margin_left", 8)
	summary_margin.add_theme_constant_override("margin_top", 6)
	summary_margin.add_theme_constant_override("margin_right", 8)
	summary_margin.add_theme_constant_override("margin_bottom", 6)
	summary_panel.add_child(summary_margin)

	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_label.add_theme_font_size_override("font_size", 12)
	_summary_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9))
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.clip_text = true
	summary_margin.add_child(_summary_label)

	# Linha separadora 2
	var sep2 := HSeparator.new()
	sep2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep2.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep2)

	# Scroll container (ajustado para caber botão "Pagar Todas" no final)
	_scroll_container = ScrollContainer.new()
	_scroll_container.custom_minimum_size = Vector2(0, 0)
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_scroll_container)

	# Container de contas
	_bills_container = VBoxContainer.new()
	_bills_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bills_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_bills_container.custom_minimum_size = Vector2(PANEL_WIDTH - ITEM_MARGIN * 2, 0)
	_bills_container.add_theme_constant_override("separation", 4)
	_scroll_container.add_child(_bills_container)

	# Mensagem vazia
	_empty_label = Label.new()
	_empty_label.text = "Nenhuma conta pendente.\nTodas as obrigações estão em dia."
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_empty_label.custom_minimum_size = Vector2(PANEL_WIDTH - ITEM_MARGIN * 2, 56)
	_empty_label.add_theme_font_size_override("font_size", 13)
	_empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	_bills_container.add_child(_empty_label)

	# Botão Pagar Todas (fora do scroll, no final)
	_pay_all_button = Button.new()
	_pay_all_button.text = "💳  Pagar Todas as Contas"
	_pay_all_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pay_all_button.custom_minimum_size = Vector2(220, 36)
	_pay_all_button.pressed.connect(_on_pay_all_pressed)
	root.add_child(_pay_all_button)

func _refresh() -> void:
	_clear_bills()

	var bills: Array = GameState.get_player_pending_bills()
	var total_unpaid: float = _reload_summary_and_footer()

	# Lista de contas
	if bills.is_empty() or total_unpaid <= 0.0:
		_empty_label.visible = true
		_pay_all_button.disabled = true
		return
	
	_empty_label.visible = false

	for index in range(bills.size()):
		var bill: Dictionary = bills[index]
		if bool(bill.get("paid", false)):
			continue
		_add_bill_item(index, bill)

func _clear_bills() -> void:
	# Remove todos os widgets de conta, mantendo apenas o empty_label
	for child in _bills_container.get_children():
		if child != _empty_label:
			_bills_container.remove_child(child)
			child.queue_free()
	_bill_widgets = {}

func _add_bill_item(index: int, bill: Dictionary) -> void:
	var widget := _create_bill_widget(index, bill)
	_bills_container.add_child(widget)
	_bill_widgets[index] = widget

func _reload_summary_and_footer() -> float:
	var totals: Dictionary = GameState.get_player_pending_bills_total()
	_cached_total_unpaid = float(totals.get("total_unpaid", 0.0))
	_cached_by_type = (totals.get("by_type", {}) as Dictionary).duplicate(true)
	_update_summary_and_footer_from_cache()
	return _cached_total_unpaid

func _update_summary_and_footer_from_cache() -> void:
	var summary_text := "Total em aberto: "

	if _cached_total_unpaid > 0.0:
		summary_text += "R$ %.2f" % _cached_total_unpaid
		var type_parts := PackedStringArray()
		for bill_type in _cached_by_type.keys():
			var type_label: String = TYPE_LABELS.get(bill_type, str(bill_type).capitalize())
			var type_total: float = float(_cached_by_type[bill_type])
			if type_total > 0.0:
				type_parts.append("%s R$ %.2f" % [type_label, type_total])
		if not type_parts.is_empty():
			summary_text += "\n" + " | ".join(type_parts)
		_pay_all_button.disabled = false
		_pay_all_button.text = "💳  Pagar Todas (R$ %.2f)" % _cached_total_unpaid
	else:
		summary_text += "R$ 0,00"
		_pay_all_button.disabled = true
		_pay_all_button.text = "✅  Nenhuma conta pendente"

	_summary_label.text = summary_text
	_summary_label.visible = true

func _apply_paid_bill_to_cached_summary(paid_bill: Dictionary) -> void:
	var amount := float(paid_bill.get("amount", 0.0))
	if amount <= 0.0:
		_reload_summary_and_footer()
		return
	_cached_total_unpaid = maxf(0.0, _cached_total_unpaid - amount)
	var bill_type := str(paid_bill.get("type", "unknown"))
	if _cached_by_type.has(bill_type):
		var remaining_type_total := maxf(0.0, float(_cached_by_type[bill_type]) - amount)
		if remaining_type_total <= 0.0:
			_cached_by_type.erase(bill_type)
		else:
			_cached_by_type[bill_type] = remaining_type_total
	_update_summary_and_footer_from_cache()

func _create_bill_widget(index: int, bill: Dictionary) -> Control:
	var bill_type: String = str(bill.get("type", "unknown"))
	var amount: float = float(bill.get("amount", 0.0))
	var description: String = str(bill.get("description", ""))
	var recipient: String = str(bill.get("recipient_name", ""))
	var month: int = int(bill.get("month", 0))
	var year: int = int(bill.get("year", 0))

	var type_icon: String = TYPE_ICONS.get(bill_type, "📋")
	var type_label: String = TYPE_LABELS.get(bill_type, bill_type.capitalize())
	var type_color: Color = TYPE_COLORS.get(bill_type, Color(0.7, 0.7, 0.7))
	var type_bg: Color = TYPE_BG_COLORS.get(bill_type, Color(0.12, 0.12, 0.12, 0.4))

	# Container principal
	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.custom_minimum_size = Vector2(0, 60)
	bg.add_theme_color_override("panel", type_bg)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 6)
	bg.add_child(margin)

	var inner := HBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 8)
	margin.add_child(inner)

	# Lado esquerdo: informações
	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 2)

	# Linha tipo + período
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var type_badge := Label.new()
	type_badge.text = "%s %s" % [type_icon, type_label]
	type_badge.add_theme_font_size_override("font_size", 11)
	type_badge.add_theme_color_override("font_color", type_color)
	type_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	type_badge.clip_text = true
	header.add_child(type_badge)

	var period_label := Label.new()
	period_label.text = "Mês %d/%d" % [month, year]
	period_label.add_theme_font_size_override("font_size", 11)
	period_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	period_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	header.add_child(period_label)

	info_col.add_child(header)

	# Descrição
	var desc_label := Label.new()
	desc_label.text = description
	desc_label.add_theme_font_size_override("font_size", 11)
	desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.add_child(desc_label)

	# Destinatário
	var recip_label := Label.new()
	recip_label.text = "→ %s" % recipient
	recip_label.add_theme_font_size_override("font_size", 11)
	recip_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	recip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	recip_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	recip_label.clip_text = true
	info_col.add_child(recip_label)

	inner.add_child(info_col)

	# Lado direito: valor + botão pagar
	var action_col := VBoxContainer.new()
	action_col.size_flags_horizontal = Control.SIZE_SHRINK_END
	action_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action_col.add_theme_constant_override("separation", 4)
	action_col.custom_minimum_size = Vector2(118, 0)

	# Valor
	var amount_label := Label.new()
	amount_label.text = "R$ %.2f" % amount
	amount_label.add_theme_font_size_override("font_size", 14)
	amount_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	amount_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	action_col.add_child(amount_label)

	# Botão pagar individual
	var pay_btn := Button.new()
	pay_btn.text = "Pagar"
	pay_btn.custom_minimum_size = Vector2(88, 28)
	pay_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pay_btn.pressed.connect(_on_pay_single_pressed.bind(index, amount))
	action_col.add_child(pay_btn)

	inner.add_child(action_col)

	return bg

# ─── Ações de Pagamento ────────────────────────────────────

func _on_pay_single_pressed(index: int, amount: float) -> void:
	_suppress_next_bills_event = true
	var result: Dictionary = GameState.pay_player_pending_bill(index)
	
	if result.get("total_paid", 0.0) > 0.0:
		print("Conta paga: R$ %.2f" % amount)
		_remove_paid_bill_widget(index)
		var paid_bills: Array = result.get("paid_bills", [])
		if paid_bills.size() > 0 and typeof(paid_bills[0]) == TYPE_DICTIONARY:
			_apply_paid_bill_to_cached_summary(paid_bills[0])
		else:
			_reload_summary_and_footer()
	elif not bool(result.get("ok", false)):
		print("Conta nao paga: %s" % str(result.get("reason", "operacao recusada")))
		_suppress_next_bills_event = false

func _remove_paid_bill_widget(index: int) -> void:
	if not _bill_widgets.has(index):
		_refresh()
		return
	var widget: Control = _bill_widgets[index]
	_bill_widgets.erase(index)
	if is_instance_valid(widget):
		_bills_container.remove_child(widget)
		widget.queue_free()
	if _bill_widgets.is_empty():
		_empty_label.visible = true

func _on_pay_all_pressed() -> void:
	_suppress_next_bills_event = true
	var result: Dictionary = GameState.pay_player_pending_bills()
	
	if result.get("total_paid", 0.0) > 0.0:
		print("Contas pagas: R$ %.2f" % result["total_paid"])
		if result.get("unpaid_bills", []).size() > 0:
			print("Contas nao pagas por falta de caixa: %d" % result["unpaid_bills"].size())
	
	_refresh()

# ─── Callbacks ─────────────────────────────────────────────

func _on_bills_changed(_data: Dictionary = {}) -> void:
	if _suppress_next_bills_event:
		_suppress_next_bills_event = false
		return
	_refresh()
