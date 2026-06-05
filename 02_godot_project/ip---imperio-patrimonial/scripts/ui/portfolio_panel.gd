## PortfolioPanel — Carteira de Papéis e Ações
##
## Exibe papéis/ações de investimento do jogador e seus rendimentos.
## Empreendimentos físicos ficam no VentureReturnsPanel.
##
## Dependências:
##   GameState (autoload) — player["assets"], get_stock_types(),
##                          get_stock_data(), calculate_monthly_dividend()
##   EventBus (autoload) — month_processed

extends PanelContainer

const PANEL_WIDTH := 430
const PANEL_HEIGHT := 540
const TITLE_HEIGHT := 36
const SUMMARY_HEIGHT := 92
const ITEM_MARGIN := 8

const _BaseVM = preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")
const _InvestmentMarketDialog = preload("res://scripts/ui/investment_market_dialog.gd")
const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const STOCK_ASSET_TYPES := ["stock", "paper", "share", "equity"]

var panel_type: String = "CARTEIRA"
var panel_title: String = "Papéis"

var _title_label: Label
var _summary_label: Label
var _scroll_container: ScrollContainer
var _content_container: VBoxContainer
var _empty_label: Label
var _market_button: Button
var _market_dialog: Window

func _init() -> void:
	custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready() -> void:
	add_theme_stylebox_override("panel", _UIStyle.make_panel_style())
	_build_ui()
	_refresh()

	EventBus.subscribe("month_processed", _on_portfolio_event)
	EventBus.subscribe("stock_purchased", _on_portfolio_event)
	EventBus.subscribe("stock_sold", _on_portfolio_event)

func _exit_tree() -> void:
	EventBus.unsubscribe("month_processed", _on_portfolio_event)
	EventBus.unsubscribe("stock_purchased", _on_portfolio_event)
	EventBus.unsubscribe("stock_sold", _on_portfolio_event)

func show_panel() -> void:
	visible = true
	_refresh()

func close_panel() -> void:
	visible = false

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
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	_title_label = Label.new()
	_title_label.text = "📋  Carteira de Papéis"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, 14)
	root.add_child(_title_label)

	_market_button = Button.new()
	_market_button.text = "📈  Abrir Bolsa Imperial"
	_market_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_button(_market_button, 14)
	_market_button.pressed.connect(_on_market_button_pressed)
	root.add_child(_market_button)

	var sep1 := HSeparator.new()
	sep1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(sep1)

	var summary_panel := PanelContainer.new()
	summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_panel.custom_minimum_size = Vector2(0, SUMMARY_HEIGHT)
	summary_panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style())
	root.add_child(summary_panel)

	var summary_margin := MarginContainer.new()
	summary_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_margin.add_theme_constant_override("margin_left", 10)
	summary_margin.add_theme_constant_override("margin_top", 8)
	summary_margin.add_theme_constant_override("margin_right", 10)
	summary_margin.add_theme_constant_override("margin_bottom", 8)
	summary_panel.add_child(summary_margin)

	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, 12)
	summary_margin.add_child(_summary_label)

	var sep2 := HSeparator.new()
	sep2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(sep2)

	_scroll_container = ScrollContainer.new()
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_scroll_container)

	_content_container = VBoxContainer.new()
	_content_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_content_container.add_theme_constant_override("separation", 6)
	_scroll_container.add_child(_content_container)

	_empty_label = Label.new()
	_empty_label.text = "Nenhum papel na carteira.\nAbra a Bolsa Imperial para comprar ações e montar renda por dividendos."
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.custom_minimum_size = Vector2(0, 80)
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_empty_label, _UIStyle.PARCHMENT_DIM, 12)
	_content_container.add_child(_empty_label)

	_market_dialog = _InvestmentMarketDialog.new()
	_market_dialog.investment_action_completed.connect(_on_investment_action_completed)
	add_child(_market_dialog)

func _refresh() -> void:
	_clear_content()

	var holdings := _get_stock_holdings()
	var stock_catalog := GameState.get_stock_types()
	var total_market_value: float = 0.0
	var total_monthly_dividend: float = 0.0

	for holding: Dictionary in holdings:
		total_market_value += _get_holding_market_value(holding)
		total_monthly_dividend += _get_holding_monthly_dividend(holding)

	_summary_label.text = (
		"Papéis na carteira: %d\nValor em papéis: %s | Dividendos/mês: %s\nCatálogo disponível: %d papéis"
		% [
			holdings.size(),
			_BaseVM.format_money(total_market_value),
			_BaseVM.format_money(total_monthly_dividend),
			stock_catalog.size(),
		]
	)

	if holdings.is_empty():
		_empty_label.visible = true
		_add_catalog_preview(stock_catalog)
		return

	_empty_label.visible = false
	for holding: Dictionary in holdings:
		_add_holding_item(holding)

	if not stock_catalog.is_empty():
		_add_section_label("Catálogo disponível", stock_catalog.size())
		_add_catalog_preview(stock_catalog, 4)

func _clear_content() -> void:
	if _content_container == null:
		return
	for child: Node in _content_container.get_children():
		if child != _empty_label:
			_content_container.remove_child(child)
			child.queue_free()

func _get_stock_holdings() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var assets: Array = GameState.player.get("assets", [])
	for asset in assets:
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		if STOCK_ASSET_TYPES.has(str(asset.get("type", ""))):
			result.append(asset)
	result.sort_custom(_sort_holdings_by_dividend_desc)
	return result

func _sort_holdings_by_dividend_desc(a: Dictionary, b: Dictionary) -> bool:
	var a_dividend := _get_holding_monthly_dividend(a)
	var b_dividend := _get_holding_monthly_dividend(b)
	if is_equal_approx(a_dividend, b_dividend):
		return _get_holding_ticker(a) < _get_holding_ticker(b)
	return a_dividend > b_dividend

func _get_holding_ticker(holding: Dictionary) -> String:
	return str(holding.get("ticker", holding.get("stock_ticker", holding.get("id", "")))).to_upper()

func _get_holding_market_value(holding: Dictionary) -> float:
	if holding.has("market_value"):
		return float(holding.get("market_value", 0.0))
	var quantity := float(holding.get("quantity", 0.0))
	var ticker := _get_holding_ticker(holding)
	var stock_data := GameState.get_stock_data(ticker)
	var price := float(holding.get("current_price", stock_data.get("initial_price", 0.0)))
	return quantity * price

func _get_holding_monthly_dividend(holding: Dictionary) -> float:
	if holding.has("monthly_dividend"):
		return float(holding.get("monthly_dividend", 0.0))
	if holding.has("monthly_income"):
		return float(holding.get("monthly_income", 0.0))
	var ticker := _get_holding_ticker(holding)
	var stock_data := GameState.get_stock_data(ticker)
	var annual_yield := float(holding.get("annual_dividend_yield", stock_data.get("annual_dividend_yield", 0.0)))
	return GameState.calculate_monthly_dividend(_get_holding_market_value(holding), annual_yield)

func _add_holding_item(holding: Dictionary) -> void:
	var ticker := _get_holding_ticker(holding)
	var stock_data := GameState.get_stock_data(ticker)
	var display_name := str(holding.get("name", stock_data.get("name", ticker)))
	var sector := str(holding.get("sector", stock_data.get("sector", "setor_indefinido")))
	var quantity := int(holding.get("quantity", 0))
	var market_value := _get_holding_market_value(holding)
	var monthly_dividend := _get_holding_monthly_dividend(holding)
	var annual_yield := float(holding.get("annual_dividend_yield", stock_data.get("annual_dividend_yield", 0.0)))
	var risk := str(holding.get("risk", stock_data.get("risk", "")))

	var item := _create_item_panel()
	var box := _create_item_box(item)

	var title := "%s — %s" % [ticker, display_name]
	if quantity > 0:
		title += " | %d papéis" % quantity
	_add_label(box, title, _UIStyle.GOLD_LIGHT, 13)
	_add_label(box, "Setor: %s | Risco: %s" % [sector, risk], _UIStyle.PARCHMENT_DIM, 11)
	_add_label(
		box,
		"Valor: %s | Dividendos/mês: %s | Yield anual %.2f%%" % [
			_BaseVM.format_money(market_value),
			_BaseVM.format_money(monthly_dividend),
			annual_yield * 100.0,
		],
		_color_for_dividend(monthly_dividend),
		11
	)

func _add_catalog_preview(stock_catalog: Dictionary, limit: int = 6) -> void:
	if stock_catalog.is_empty():
		return
	_add_section_label("Papéis disponíveis", stock_catalog.size())
	var tickers: Array = stock_catalog.keys()
	tickers.sort()
	var shown := 0
	for ticker in tickers:
		if shown >= limit:
			break
		var stock: Dictionary = stock_catalog.get(ticker, {})
		_add_catalog_item(stock)
		shown += 1

func _add_catalog_item(stock: Dictionary) -> void:
	var ticker := str(stock.get("ticker", ""))
	var display_name := str(stock.get("name", ticker))
	var sector := str(stock.get("sector", ""))
	var price := float(stock.get("initial_price", 0.0))
	var annual_yield := float(stock.get("annual_dividend_yield", 0.0))
	var monthly_dividend_per_1000 := GameState.calculate_monthly_dividend(1000.0, annual_yield)

	var item := _create_item_panel()
	var box := _create_item_box(item)
	_add_label(box, "%s — %s" % [ticker, display_name], _UIStyle.PARCHMENT, 12)
	_add_label(box, "Setor: %s | Preço ref.: %s" % [sector, _BaseVM.format_money(price)], _UIStyle.PARCHMENT_DIM, 11)
	_add_label(
		box,
		"Yield anual %.2f%% | R$ 1.000 renderia %s/mês" % [
			annual_yield * 100.0,
			_BaseVM.format_money(monthly_dividend_per_1000),
		],
		_UIStyle.BLUE,
		11
	)

func _add_section_label(text: String, count: int) -> void:
	var label := Label.new()
	label.text = "%s (%d)" % [text, count]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_label(label, _UIStyle.GOLD, 12)
	_content_container.add_child(label)

func _create_item_panel() -> PanelContainer:
	var item := PanelContainer.new()
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.custom_minimum_size = Vector2(0, 88)
	item.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.48))
	_content_container.add_child(item)
	return item

func _create_item_box(item: PanelContainer) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	item.add_child(margin)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)
	return box

func _add_label(parent: Control, text: String, color: Color, font_size: int) -> void:
	var label := Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(label, color, font_size)
	parent.add_child(label)

func _color_for_dividend(value: float) -> Color:
	if value > 0.0:
		return _UIStyle.GREEN
	return _UIStyle.PARCHMENT_DIM

func _on_portfolio_event(_data = null) -> void:
	if is_inside_tree():
		_refresh()

func _on_market_button_pressed() -> void:
	if _market_dialog == null:
		return
	_market_dialog.call("show_market")

func _on_investment_action_completed(_result: Dictionary) -> void:
	_refresh()
