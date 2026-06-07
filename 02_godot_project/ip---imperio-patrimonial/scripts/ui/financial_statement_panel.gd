## FinancialStatementPanel — Extrato Financeiro
##
## Painel que exibe o extrato financeiro completo do jogador:
## resumo mensal (entradas, saídas, saldo), lista de lançamentos
## com data, tipo, descrição e valor, e filtros por categoria.
##
## Integra-se ao UIManager/PanelRegistry como painel do RightDock.
## Conecta-se ao EventBus para atualizar automaticamente.
##
## Dependências:
##   GameState (autoload) — get_player_financial_ledger(),
##                          get_player_financial_summary()
##   EventBus (autoload) — month_processed, bills_paid, etc.

extends PanelContainer

# ─── Constantes de Layout ──────────────────────────────────
const PANEL_WIDTH := 430
const PANEL_HEIGHT := 520
const TITLE_HEIGHT := 36
const SUMMARY_HEIGHT := 150
const ITEM_MARGIN := 8
const BUTTON_HEIGHT := 32

# ─── Ícones e Cores por Categoria ──────────────────────────
const CATEGORY_CONFIG := {
	"monthly_income": {
		"icon": "📅",
		"label": "Receita Mensal",
		"color": Color(0.3, 0.9, 0.3),
		"type": "income",
	},
	"monthly_expense": {
		"icon": "📅",
		"label": "Despesa Mensal",
		"color": Color(0.9, 0.3, 0.3),
		"type": "expense",
	},
	"bill_payment": {
		"icon": "💳",
		"label": "Pagamento de Conta",
		"color": Color(1.0, 0.7, 0.3),
		"type": "expense",
	},
	"land_purchase": {
		"icon": "🏠",
		"label": "Compra de Terreno",
		"color": Color(0.3, 0.6, 1.0),
		"type": "expense",
	},
	"construction": {
		"icon": "🏗️",
		"label": "Construção",
		"color": Color(0.6, 0.4, 1.0),
		"type": "expense",
	},
	"construction_started": {
		"icon": "🚧",
		"label": "Início de Obra",
		"color": Color(0.6, 0.4, 1.0),
		"type": "expense",
	},
	"auction_land_purchase": {
		"icon": "🔨",
		"label": "Arremate em Leilão",
		"color": Color(1.0, 0.4, 0.4),
		"type": "expense",
	},
}

const DEFAULT_CATEGORY := {
	"icon": "📋",
	"label": "Lançamento",
	"color": Color(0.7, 0.7, 0.7),
	"type": "unknown",
}

# ─── Filtros ───────────────────────────────────────────────
enum Filter {
	TODOS,
	RECEITAS,
	DESPESAS,
	MENSALIDADES,
	CONTAS,
	LEILOES,
	CONSTRUCOES,
}

const FILTER_NAMES := {
	Filter.TODOS: "Todos",
	Filter.RECEITAS: "Receitas",
	Filter.DESPESAS: "Despesas",
	Filter.MENSALIDADES: "Mensalidades",
	Filter.CONTAS: "Contas",
	Filter.LEILOES: "Leilões",
	Filter.CONSTRUCOES: "Construções",
}

# ─── Metadados do Painel ───────────────────────────────────
var panel_type: String = "EXTRATO"
var panel_title: String = "Financeiro"

# ─── Nós Internos ──────────────────────────────────────────
var _title_label: Label
var _summary_panel: Panel
var _summary_label: Label
var _summary_grid: GridContainer
var _filter_buttons: GridContainer
var _scroll_container: ScrollContainer
var _entries_container: VBoxContainer
var _empty_label: Label
var _current_filter: int = Filter.TODOS

# ─── Cache ─────────────────────────────────────────────────
var _all_entries: Array = []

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

	EventBus.subscribe("month_processed", _on_financial_event)
	EventBus.subscribe("bills_paid", _on_financial_event)
	EventBus.subscribe("lot_purchased", _on_financial_event)
	EventBus.subscribe("building_constructed", _on_financial_event)
	EventBus.subscribe("auction_finalized", _on_financial_event)

func _exit_tree() -> void:
	EventBus.unsubscribe("month_processed", _on_financial_event)
	EventBus.unsubscribe("bills_paid", _on_financial_event)
	EventBus.unsubscribe("lot_purchased", _on_financial_event)
	EventBus.unsubscribe("building_constructed", _on_financial_event)
	EventBus.unsubscribe("auction_finalized", _on_financial_event)

# ─── API de Visibilidade ───────────────────────────────────

func show_panel() -> void:
	visible = true
	_refresh()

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

	# Título
	_title_label = Label.new()
	_title_label.text = "💰  Extrato Financeiro"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.add_theme_font_size_override("font_size", 14)
	_title_label.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
	root.add_child(_title_label)

	# Separador
	var sep1 = HSeparator.new()
	sep1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep1.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep1)

	# Painel de resumo
	_summary_panel = Panel.new()
	_summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_panel.custom_minimum_size = Vector2(0, SUMMARY_HEIGHT)
	_summary_panel.add_theme_color_override("panel", Color(0.08, 0.10, 0.15, 0.6))
	root.add_child(_summary_panel)

	var summary_margin := MarginContainer.new()
	summary_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	summary_margin.add_theme_constant_override("margin_left", 10)
	summary_margin.add_theme_constant_override("margin_top", 6)
	summary_margin.add_theme_constant_override("margin_right", 10)
	summary_margin.add_theme_constant_override("margin_bottom", 6)
	_summary_panel.add_child(summary_margin)

	var summary_root := VBoxContainer.new()
	summary_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_root.add_theme_constant_override("separation", 4)
	summary_margin.add_child(summary_root)

	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_label.custom_minimum_size = Vector2(0, 34)
	_summary_label.add_theme_font_size_override("font_size", 11)
	_summary_label.add_theme_color_override("font_color", Color(0.64, 0.67, 0.74))
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.clip_text = false
	summary_root.add_child(_summary_label)

	_summary_grid = GridContainer.new()
	_summary_grid.columns = 2
	_summary_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_summary_grid.add_theme_constant_override("h_separation", 8)
	_summary_grid.add_theme_constant_override("v_separation", 4)
	summary_root.add_child(_summary_grid)

	# Botões de filtro
	_filter_buttons = GridContainer.new()
	_filter_buttons.columns = 4
	_filter_buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_filter_buttons.custom_minimum_size = Vector2(0, BUTTON_HEIGHT * 2.0 + 4.0)
	_filter_buttons.add_theme_constant_override("separation", 4)
	_filter_buttons.add_theme_constant_override("h_separation", 4)
	_filter_buttons.add_theme_constant_override("v_separation", 4)
	root.add_child(_filter_buttons)

	_build_filter_buttons()

	# Separador 2
	var sep2 = HSeparator.new()
	sep2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep2.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep2)

	# Scroll container
	_scroll_container = ScrollContainer.new()
	_scroll_container.custom_minimum_size = Vector2(0, 0)
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_container.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_scroll_container)

	_entries_container = VBoxContainer.new()
	_entries_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_entries_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_entries_container.add_theme_constant_override("separation", 3)
	_scroll_container.add_child(_entries_container)

	# Mensagem vazia
	_empty_label = Label.new()
	_empty_label.text = "Nenhum lançamento encontrado."
	_empty_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_empty_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_empty_label.add_theme_font_size_override("font_size", 13)
	_empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_empty_label.visible = false
	_entries_container.add_child(_empty_label)

func _build_filter_buttons() -> void:
	for filter_val in Filter.values():
		var btn = Button.new()
		btn.text = _get_filter_short_name(filter_val)
		btn.flat = true
		btn.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(_on_filter_selected.bind(filter_val, btn))
		_filter_buttons.add_child(btn)

func _get_filter_short_name(filter_val: int) -> String:
	match filter_val:
		Filter.TODOS:
			return "Todos"
		Filter.RECEITAS:
			return "Receitas"
		Filter.DESPESAS:
			return "Desp."
		Filter.MENSALIDADES:
			return "Mensal"
		Filter.CONTAS:
			return "Contas"
		Filter.LEILOES:
			return "Leilões"
		Filter.CONSTRUCOES:
			return "Obras"
		_:
			return str(FILTER_NAMES.get(filter_val, "?"))

# ─── Refresh ───────────────────────────────────────────────

func _refresh() -> void:
	_clear_entries()

	var summary = GameState.get_player_financial_summary()
	var ledger = GameState.get_player_financial_ledger()

	# Atualiza resumo
	var cash = float(summary.get("cash", 0.0))
	var gross_revenue = float(summary.get("gross_monthly_revenue", 0.0))
	var monthly_costs = float(summary.get("monthly_costs", 0.0))
	var monthly_income = float(summary.get("monthly_income", 0.0))
	var asset_value = float(summary.get("asset_value", 0.0))
	var net_worth = float(summary.get("net_worth", 0.0))

	_summary_label.text = (
		"Caixa R$ %.2f | Receita R$ %.2f\nCustos R$ %.2f | Patrimônio R$ %.2f"
		% [cash, gross_revenue, monthly_costs, net_worth]
	)
	_refresh_summary_metrics(cash, gross_revenue, monthly_costs, monthly_income, asset_value, net_worth)

	# Carrega e filtra entradas
	_all_entries = ledger.duplicate(true)
	var filtered = _filter_entries(_all_entries)

	if filtered.is_empty():
		_empty_label.visible = true
		return

	_empty_label.visible = false

	for entry in filtered:
		_add_entry_item(entry)

	# Atualiza visual dos botões de filtro
	_update_filter_visual()

func _refresh_summary_metrics(
	cash: float,
	gross_revenue: float,
	monthly_costs: float,
	monthly_income: float,
	asset_value: float,
	net_worth: float
) -> void:
	for child in _summary_grid.get_children():
		_summary_grid.remove_child(child)
		child.queue_free()

	_add_summary_metric("Caixa", cash, Color(0.74, 0.79, 0.88))
	_add_summary_metric("Receita", gross_revenue, Color(0.25, 0.78, 0.55))
	_add_summary_metric("Custos", monthly_costs, Color(0.86, 0.28, 0.33))
	_add_summary_metric("Renda", monthly_income, Color(0.32, 0.80, 0.62))
	_add_summary_metric("Ativos", asset_value, Color(0.62, 0.70, 0.90))
	_add_summary_metric("Patrim.", net_worth, Color(0.86, 0.73, 0.36))

func _add_summary_metric(label_text: String, value: float, value_color: Color) -> void:
	var metric := VBoxContainer.new()
	metric.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	metric.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	metric.add_theme_constant_override("separation", 1)
	_summary_grid.add_child(metric)

	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.52, 0.55, 0.62))
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.clip_text = true
	metric.add_child(label)

	var value_label := Label.new()
	value_label.text = "R$ %.2f" % value
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_label.add_theme_font_size_override("font_size", 11)
	value_label.add_theme_color_override("font_color", value_color)
	value_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	value_label.clip_text = true
	metric.add_child(value_label)

func _filter_entries(entries: Array) -> Array:
	match _current_filter:
		Filter.RECEITAS:
			return _filter_by_flow(entries, "income")
		Filter.DESPESAS:
			return _filter_by_flow(entries, "expense")
		Filter.MENSALIDADES:
			return _filter_by_category_prefix(entries, "monthly")
		Filter.CONTAS:
			return _filter_by_category(entries, "bill_payment")
		Filter.LEILOES:
			return _filter_by_source(entries, "auction")
		Filter.CONSTRUCOES:
			return _filter_by_source(entries, "construction")
		_:  # TODOS
			return entries.duplicate()

func _filter_by_flow(entries: Array, flow: String) -> Array:
	var result = []
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		if str(entry.get("flow_type", "")) == flow:
			result.append(entry)
	return result

func _filter_by_category_prefix(entries: Array, prefix: String) -> Array:
	var result = []
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		if str(entry.get("category", "")).begins_with(prefix):
			result.append(entry)
	return result

func _filter_by_category(entries: Array, category: String) -> Array:
	var result = []
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		if str(entry.get("category", "")) == category:
			result.append(entry)
	return result

func _filter_by_source(entries: Array, source: String) -> Array:
	var result = []
	for entry in entries:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		if str(entry.get("source_module", "")) == source:
			result.append(entry)
	return result

# ─── Itens da Lista ────────────────────────────────────────

func _clear_entries() -> void:
	for child in _entries_container.get_children():
		if child != _empty_label:
			_entries_container.remove_child(child)
			child.queue_free()

func _add_entry_item(entry: Dictionary) -> void:
	var category = str(entry.get("category", ""))
	var amount = float(entry.get("amount", 0.0))
	var description = str(entry.get("description", ""))
	var date = str(entry.get("date", ""))
	var flow_type = str(entry.get("flow_type", ""))

	var config = CATEGORY_CONFIG.get(category, DEFAULT_CATEGORY)
	var is_income = (flow_type == "income") or (amount > 0.0)

	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.custom_minimum_size = Vector2(0, 78)
	bg.add_theme_color_override("panel", Color(0.10, 0.10, 0.12, 0.4))

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 5)
	bg.add_child(margin)

	var inner = VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 3)
	margin.add_child(inner)

	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_theme_constant_override("separation", 6)
	inner.add_child(header_row)

	var icon_label = Label.new()
	icon_label.text = config["icon"]
	icon_label.add_theme_font_size_override("font_size", 14)
	icon_label.custom_minimum_size = Vector2(24, 0)
	icon_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header_row.add_child(icon_label)

	var cat_label = Label.new()
	cat_label.text = config["label"]
	cat_label.add_theme_font_size_override("font_size", 12)
	cat_label.add_theme_color_override("font_color", config["color"])
	cat_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cat_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	cat_label.clip_text = true
	header_row.add_child(cat_label)

	var amount_color = Color(0.3, 1.0, 0.3) if is_income else Color(1.0, 0.3, 0.3)
	var prefix = "+" if is_income else ""
	var amount_label = Label.new()
	amount_label.text = "%sR$ %.2f" % [prefix, abs(amount)]
	amount_label.add_theme_font_size_override("font_size", 13)
	amount_label.add_theme_color_override("font_color", amount_color)
	amount_label.custom_minimum_size = Vector2(116, 0)
	amount_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	amount_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header_row.add_child(amount_label)

	var desc_label = Label.new()
	desc_label.text = description
	desc_label.add_theme_font_size_override("font_size", 11)
	desc_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_label.clip_text = false
	inner.add_child(desc_label)

	var date_label = Label.new()
	date_label.text = date
	date_label.add_theme_font_size_override("font_size", 11)
	date_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	date_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	date_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	date_label.clip_text = false
	inner.add_child(date_label)

	_entries_container.add_child(bg)

# ─── Filtro ────────────────────────────────────────────────

func _on_filter_selected(filter_val: int, _btn: Button) -> void:
	_current_filter = filter_val
	_refresh()

func _update_filter_visual() -> void:
	var idx = 0
	for child in _filter_buttons.get_children():
		if child is Button:
			if idx == _current_filter:
				child.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
				child.add_theme_color_override("font_hover_color", Color(0.7, 1.0, 0.7))
			else:
				child.add_theme_color_override("font_color", Color(0.6, 0.6, 0.7))
				child.add_theme_color_override("font_hover_color", Color(0.8, 0.8, 1.0))
			idx += 1

# ─── Callbacks ─────────────────────────────────────────────

func _on_financial_event(data = null) -> void:
	if typeof(data) == TYPE_DICTIONARY and str((data as Dictionary).get("payment_mode", "")) == "single":
		return
	_refresh()
