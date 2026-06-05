extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const _BaseVM = preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")

const POPUP_SIZE := Vector2i(1040, 620)
const TITLE_FONT_SIZE := 14
const BODY_FONT_SIZE := 14
const SECTION_TITLE_FONT_SIZE := 13
const TABLE_FONT_SIZE := 12
const MAX_ORDER_QUANTITY := 1000
const PORTFOLIO_TABLE_HEIGHT := 142
const PORTFOLIO_COLS := {
	"ticker": 72,
	"name": 230,
	"quantity": 78,
	"value": 142,
	"dividend": 152,
	"average": 118
}

signal investment_action_completed(result: Dictionary)

var _built := false
var _title_label: Label
var _subtitle_label: Label
var _summary_label: Label
var _portfolio_scroll: ScrollContainer
var _portfolio_rows: VBoxContainer
var _stock_selector: OptionButton
var _quantity_spin: SpinBox
var _analysis_rows: VBoxContainer
var _holding_rows: VBoxContainer
var _order_summary_label: Label
var _message_label: Label
var _buy_button: Button
var _sell_button: Button
var _last_message: String = ""
var _last_message_color: Color = Color(0, 0, 0, 0)

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	hide()

func show_market() -> void:
	_ensure_ui()
	_clear_last_message()
	_refresh_stock_selector()
	_refresh()
	popup_centered(POPUP_SIZE)

static func build_stock_analysis(stock_data: Dictionary, holding: Dictionary, quantity: int) -> Dictionary:
	if stock_data.is_empty():
		return {
			"title": "Papel nao selecionado",
			"rows": [],
			"holding_rows": [],
			"order": "Selecione um papel listado para analisar compra e venda."
		}

	var ticker := str(stock_data.get("ticker", "")).to_upper()
	var price := float(stock_data.get("current_price", stock_data.get("initial_price", 0.0)))
	var annual_yield := float(stock_data.get("annual_dividend_yield", 0.0))
	var quantity_safe := clampi(quantity, 0, MAX_ORDER_QUANTITY)
	var order_value := price * float(quantity_safe)
	var monthly_dividend := GameState.calculate_monthly_dividend(order_value, annual_yield)
	var held_quantity := int(holding.get("quantity", 0))
	var average_price := float(holding.get("average_price", 0.0))
	var held_value := float(holding.get("market_value", held_quantity * price))
	var held_monthly_dividend := float(holding.get("monthly_dividend", GameState.calculate_monthly_dividend(held_value, annual_yield)))
	var analysis_rows: Array[Dictionary] = [
		{"label": "Setor", "value": _humanize(str(stock_data.get("sector", "-")))},
		{"label": "Preco atual", "value": _money(price)}
	]
	if held_quantity > 0:
		analysis_rows.append({"label": "Preco medio compra", "value": _money(average_price)})
	analysis_rows.append_array([
		{"label": "Yield anual", "value": "%.2f%%" % (annual_yield * 100.0)},
		{"label": "Dividendo por 100 papeis", "value": _money(GameState.calculate_monthly_dividend(price * 100.0, annual_yield)) + "/mes"},
		{"label": "Risco", "value": _humanize(str(stock_data.get("risk", "-")))},
		{"label": "Volatilidade", "value": "%.1f%%" % (float(stock_data.get("volatility", 0.0)) * 100.0)}
	])
	var holding_rows: Array[Dictionary] = [
		{"label": "Quantidade atual", "value": "%d papeis" % held_quantity},
		{"label": "Valor atual", "value": _money(held_value)},
		{"label": "Dividendos atuais", "value": _money(held_monthly_dividend) + "/mes"}
	]
	if held_quantity > 0:
		holding_rows.insert(1, {"label": "Preco medio compra", "value": _money(average_price)})

	return {
		"title": "%s — %s" % [ticker, str(stock_data.get("name", ticker))],
		"rows": analysis_rows,
		"holding_rows": holding_rows,
		"order": "Ordem simulada: %d papeis por %s. Dividendos estimados: %s/mes." % [
			quantity_safe,
			_money(order_value),
			_money(monthly_dividend)
		]
	}

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(900, 560)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Bolsa Imperial"

	var root_panel := PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.custom_minimum_size = Vector2.ZERO
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.96))
	add_child(root_panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	root_panel.add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	_title_label = Label.new()
	_title_label.text = "Bolsa Imperial"
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, TITLE_FONT_SIZE)
	root.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.text = "Compra, venda e leitura de papeis listados"
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_subtitle_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	root.add_child(_subtitle_label)

	var summary_panel := _make_section_panel("Resumo da carteira")
	summary_panel.custom_minimum_size = Vector2(0, 230)
	summary_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	root.add_child(summary_panel)
	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	(summary_panel.get_child(0) as VBoxContainer).add_child(_summary_label)

	var table_header := _make_portfolio_table_row(
		["Papel", "Empresa", "Qtd.", "Valor atual", "Dividendos/mês", "Preço médio"],
		true
	)
	(summary_panel.get_child(0) as VBoxContainer).add_child(table_header)

	_portfolio_scroll = ScrollContainer.new()
	_portfolio_scroll.custom_minimum_size = Vector2(0, PORTFOLIO_TABLE_HEIGHT)
	_portfolio_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_portfolio_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_portfolio_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_portfolio_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	(summary_panel.get_child(0) as VBoxContainer).add_child(_portfolio_scroll)

	_portfolio_rows = VBoxContainer.new()
	_portfolio_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_portfolio_rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_portfolio_rows.add_theme_constant_override("separation", 2)
	_portfolio_scroll.add_child(_portfolio_rows)

	var content := HBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	root.add_child(content)

	var analysis_panel := _make_section_panel("Analise do papel")
	analysis_panel.custom_minimum_size = Vector2(315, 0)
	content.add_child(analysis_panel)
	_analysis_rows = VBoxContainer.new()
	_analysis_rows.add_theme_constant_override("separation", 6)
	(analysis_panel.get_child(0) as VBoxContainer).add_child(_analysis_rows)

	var holding_panel := _make_section_panel("Posicao atual")
	holding_panel.custom_minimum_size = Vector2(270, 0)
	content.add_child(holding_panel)
	_holding_rows = VBoxContainer.new()
	_holding_rows.add_theme_constant_override("separation", 6)
	(holding_panel.get_child(0) as VBoxContainer).add_child(_holding_rows)

	var order_panel := _make_section_panel("Ordem")
	order_panel.custom_minimum_size = Vector2(320, 0)
	content.add_child(order_panel)
	var order_box := order_panel.get_child(0) as VBoxContainer

	_add_form_label(order_box, "Papel")
	_stock_selector = OptionButton.new()
	_stock_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_option_button(_stock_selector, BODY_FONT_SIZE)
	_stock_selector.item_selected.connect(_on_order_input_changed)
	order_box.add_child(_stock_selector)

	_add_form_label(order_box, "Quantidade")
	_quantity_spin = SpinBox.new()
	_quantity_spin.min_value = 0
	_quantity_spin.max_value = MAX_ORDER_QUANTITY
	_quantity_spin.step = 1
	_quantity_spin.value = 10
	_quantity_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quantity_spin.value_changed.connect(_on_quantity_changed)
	order_box.add_child(_quantity_spin)

	_order_summary_label = Label.new()
	_order_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_order_summary_label, _UIStyle.BLUE, BODY_FONT_SIZE)
	order_box.add_child(_order_summary_label)

	var action_row := HBoxContainer.new()
	action_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_row.add_theme_constant_override("separation", 8)
	order_box.add_child(action_row)

	_buy_button = Button.new()
	_buy_button.text = "Comprar"
	_buy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_button(_buy_button, BODY_FONT_SIZE)
	_buy_button.pressed.connect(_on_buy_pressed)
	action_row.add_child(_buy_button)

	_sell_button = Button.new()
	_sell_button.text = "Vender"
	_sell_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_button(_sell_button, BODY_FONT_SIZE)
	_sell_button.pressed.connect(_on_sell_pressed)
	action_row.add_child(_sell_button)

	_message_label = Label.new()
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_message_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	order_box.add_child(_message_label)

func _make_section_panel(section_title: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.74))

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title_label := Label.new()
	title_label.text = section_title
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, SECTION_TITLE_FONT_SIZE)
	box.add_child(title_label)
	return panel

func _refresh_stock_selector() -> void:
	if _stock_selector == null:
		return
	var previous := _get_selected_ticker()
	_stock_selector.clear()
	var tickers: Array = GameState.get_stock_types().keys()
	tickers.sort()
	for ticker in tickers:
		var stock: Dictionary = GameState.get_stock_data(str(ticker))
		_stock_selector.add_item("%s — %s" % [str(ticker), str(stock.get("name", ticker))])
		_stock_selector.set_item_metadata(_stock_selector.item_count - 1, str(ticker))
	if not previous.is_empty():
		for index in range(_stock_selector.item_count):
			if str(_stock_selector.get_item_metadata(index)) == previous:
				_stock_selector.select(index)
				break

func _refresh() -> void:
	var summary: Dictionary = GameState.get_player_stock_market_summary()
	_summary_label.text = (
		"Caixa: %s | Valor em papeis: %s | Dividendos/mês: %s\n"
		+ "Papeis: %d/%d | Empresas na carteira: %d | Catalogo: %d"
	) % [
		_BaseVM.format_money(float(summary.get("cash", 0.0))),
		_BaseVM.format_money(float(summary.get("total_market_value", 0.0))),
		_BaseVM.format_money(float(summary.get("total_monthly_dividend", 0.0))),
		int(summary.get("total_quantity", 0)),
		int(summary.get("stock_limit", 0)),
		int(summary.get("holding_count", 0)),
		GameState.get_stock_types().size()
	]
	_refresh_portfolio_rows()

	var ticker := _get_selected_ticker()
	var stock_data := GameState.get_stock_data(ticker)
	var holding := _get_player_holding(ticker)
	var analysis := build_stock_analysis(stock_data, holding, int(_quantity_spin.value))
	_fill_rows(_analysis_rows, analysis.get("rows", []))
	_fill_rows(_holding_rows, analysis.get("holding_rows", []))
	_order_summary_label.text = str(analysis.get("order", ""))
	_refresh_order_hint(stock_data, holding)
	_refresh_buttons(stock_data, holding)

func _refresh_buttons(stock_data: Dictionary, holding: Dictionary) -> void:
	var quantity := int(_quantity_spin.value)
	_buy_button.disabled = stock_data.is_empty() or quantity <= 0
	_sell_button.disabled = stock_data.is_empty() or quantity <= 0 or int(holding.get("quantity", 0)) < quantity

func _refresh_order_hint(stock_data: Dictionary, holding: Dictionary) -> void:
	if _message_label == null:
		return
	if not _last_message.is_empty():
		_message_label.text = _last_message
		_UIStyle.style_label(_message_label, _last_message_color, BODY_FONT_SIZE)
		return

	var quantity := int(_quantity_spin.value)
	if stock_data.is_empty() or quantity <= 0:
		_message_label.text = "Escolha uma quantidade de 1 a %d papeis para comprar ou vender." % MAX_ORDER_QUANTITY
		_UIStyle.style_label(_message_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
		return

	var price := float(stock_data.get("current_price", stock_data.get("initial_price", 0.0)))
	var total_cost := price * float(quantity)
	var cash := float(GameState.player.get("cash", 0.0))
	var holding_quantity := int(holding.get("quantity", 0))
	if total_cost > cash:
		var max_quantity := int(floor(cash / max(price, 0.01)))
		_message_label.text = "Caixa insuficiente para esta compra. Maximo pelo caixa atual: %d papeis." % max_quantity
		_UIStyle.style_label(_message_label, _UIStyle.RED, BODY_FONT_SIZE)
	elif holding_quantity < quantity:
		_message_label.text = "Compra dentro do caixa. Venda disponivel ate %d papeis deste ticker." % holding_quantity
		_UIStyle.style_label(_message_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	else:
		_message_label.text = "Ordem dentro do caixa e da posicao atual."
		_UIStyle.style_label(_message_label, _UIStyle.GREEN, BODY_FONT_SIZE)

func _fill_rows(container: VBoxContainer, rows: Array) -> void:
	for child in container.get_children():
		child.queue_free()
	for row_data in rows:
		var row: Dictionary = row_data
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = "%s: %s" % [str(row.get("label", "")), str(row.get("value", ""))]
		_UIStyle.style_label(label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
		container.add_child(label)

func _refresh_portfolio_rows() -> void:
	if _portfolio_rows == null:
		return
	for child in _portfolio_rows.get_children():
		child.queue_free()

	var holdings := _get_player_stock_holdings()
	if holdings.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Nenhum papel na carteira."
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_UIStyle.style_label(empty_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
		_portfolio_rows.add_child(empty_label)
		return

	for holding in holdings:
		_add_portfolio_holding_row(holding)

func _add_portfolio_holding_row(holding: Dictionary) -> void:
	var ticker := str(holding.get("ticker", "")).to_upper()
	var stock_data := GameState.get_stock_data(ticker)
	var display_name := str(holding.get("name", stock_data.get("name", ticker)))
	var quantity := int(holding.get("quantity", 0))
	var price := float(holding.get("current_price", stock_data.get("current_price", stock_data.get("initial_price", 0.0))))
	var market_value := float(holding.get("market_value", price * float(quantity)))
	var annual_yield := float(holding.get("annual_dividend_yield", stock_data.get("annual_dividend_yield", 0.0)))
	var monthly_dividend := float(holding.get("monthly_dividend", GameState.calculate_monthly_dividend(market_value, annual_yield)))
	var average_price := float(holding.get("average_price", 0.0))

	var row := _make_portfolio_table_row([
		ticker,
		display_name,
		str(quantity),
		_BaseVM.format_money(market_value),
		_BaseVM.format_money(monthly_dividend),
		_BaseVM.format_money(average_price)
	])
	_portfolio_rows.add_child(row)

func _make_portfolio_table_row(values: Array, is_header: bool = false) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	var color := _UIStyle.GOLD_LIGHT if is_header else _UIStyle.PARCHMENT
	_add_portfolio_table_cell(row, str(values[0]), PORTFOLIO_COLS["ticker"], false, color, HORIZONTAL_ALIGNMENT_LEFT)
	_add_portfolio_table_cell(row, str(values[1]), PORTFOLIO_COLS["name"], true, color, HORIZONTAL_ALIGNMENT_LEFT)
	_add_portfolio_table_cell(row, str(values[2]), PORTFOLIO_COLS["quantity"], false, color, HORIZONTAL_ALIGNMENT_RIGHT)
	_add_portfolio_table_cell(row, str(values[3]), PORTFOLIO_COLS["value"], false, color, HORIZONTAL_ALIGNMENT_RIGHT)
	_add_portfolio_table_cell(row, str(values[4]), PORTFOLIO_COLS["dividend"], false, color, HORIZONTAL_ALIGNMENT_RIGHT)
	_add_portfolio_table_cell(row, str(values[5]), PORTFOLIO_COLS["average"], false, color, HORIZONTAL_ALIGNMENT_RIGHT)
	return row

func _add_portfolio_table_cell(
	parent: HBoxContainer,
	text: String,
	width: int,
	expand: bool,
	color: Color,
	alignment: HorizontalAlignment
) -> void:
	var label := Label.new()
	label.text = text
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.horizontal_alignment = alignment
	label.custom_minimum_size = Vector2(width, 0)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL if expand else Control.SIZE_SHRINK_BEGIN
	_UIStyle.style_label(label, color, TABLE_FONT_SIZE)
	parent.add_child(label)

func _add_form_label(parent: Control, text: String) -> void:
	var label := Label.new()
	label.text = text
	_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	parent.add_child(label)

func _get_selected_ticker() -> String:
	if _stock_selector == null or _stock_selector.item_count == 0:
		return ""
	var selected := _stock_selector.selected
	if selected < 0:
		selected = 0
	return str(_stock_selector.get_item_metadata(selected)).to_upper()

func _get_player_holding(ticker: String) -> Dictionary:
	var ticker_upper := ticker.to_upper()
	for holding in _get_player_stock_holdings():
		if str(holding.get("ticker", "")).to_upper() == ticker_upper:
			return holding
	return {}

func _get_player_stock_holdings() -> Array[Dictionary]:
	var holdings: Array[Dictionary] = []
	for asset in GameState.player.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		var holding: Dictionary = asset
		if str(holding.get("type", "")) != "stock":
			continue
		if int(holding.get("quantity", 0)) <= 0:
			continue
		holdings.append(holding)
	holdings.sort_custom(_sort_holdings_by_ticker)
	return holdings

func _sort_holdings_by_ticker(a: Dictionary, b: Dictionary) -> bool:
	return str(a.get("ticker", "")).to_upper() < str(b.get("ticker", "")).to_upper()

func _on_order_input_changed(_index: int) -> void:
	_clear_last_message()
	_refresh()

func _on_quantity_changed(_value: float) -> void:
	_clear_last_message()
	_refresh()

func _on_buy_pressed() -> void:
	var result := GameState.buy_player_stock(_get_selected_ticker(), int(_quantity_spin.value))
	_show_result(result, _UIStyle.GREEN if bool(result.get("ok", false)) else _UIStyle.RED)

func _on_sell_pressed() -> void:
	var result := GameState.sell_player_stock(_get_selected_ticker(), int(_quantity_spin.value))
	_show_result(result, _UIStyle.GREEN if bool(result.get("ok", false)) else _UIStyle.RED)

func _show_result(result: Dictionary, color: Color) -> void:
	_last_message = str(result.get("reason", ""))
	_last_message_color = color
	_refresh_stock_selector()
	_refresh()
	investment_action_completed.emit(result)

func _clear_last_message() -> void:
	_last_message = ""
	_last_message_color = Color(0, 0, 0, 0)

static func _money(value: float) -> String:
	return "R$ %.2f" % value

static func _humanize(value: String) -> String:
	return value.replace("_", " ").capitalize()
