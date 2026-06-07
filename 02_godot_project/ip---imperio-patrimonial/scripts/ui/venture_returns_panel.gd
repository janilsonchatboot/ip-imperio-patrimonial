## VentureReturnsPanel — Painel de Empreendimentos
##
## Exibe o resultado mensal de cada empreendimento construído do jogador.
## O Dashboard mostra o agregado; este painel mostra a composição por ativo.
##
## Dependências:
##   GameState (autoload) — player["assets"], get_building_name(),
##                          get_neighborhood_data()
##   EventBus (autoload) — building_constructed, month_processed,
##                         auction_finalized

extends PanelContainer

const PANEL_WIDTH := 430
const PANEL_HEIGHT := 540
const TITLE_HEIGHT := 36
const SUMMARY_HEIGHT := 86
const ITEM_MARGIN := 8

const _BaseVM = preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")
const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const CATEGORY_ICONS := {
	"residential": "🏠",
	"commercial": "🏪",
	"tourism": "🏖",
	"logistics": "🚚",
	"institutional": "🏛",
}

const CATEGORY_LABELS := {
	"residential": "Residencial",
	"commercial": "Comercial",
	"tourism": "Turismo",
	"logistics": "Logística",
	"institutional": "Institucional",
}

var panel_type: String = "EMPREENDIMENTOS"
var panel_title: String = "Imóveis e negócios"

var _title_label: Label
var _summary_label: Label
var _scroll_container: ScrollContainer
var _content_container: VBoxContainer
var _empty_label: Label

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

	EventBus.subscribe("building_constructed", _on_returns_event)
	EventBus.subscribe("month_processed", _on_returns_event)
	EventBus.subscribe("auction_finalized", _on_returns_event)

func _exit_tree() -> void:
	EventBus.unsubscribe("building_constructed", _on_returns_event)
	EventBus.unsubscribe("month_processed", _on_returns_event)
	EventBus.unsubscribe("auction_finalized", _on_returns_event)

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
	_title_label.text = "🏗  Empreendimentos"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, 14)
	root.add_child(_title_label)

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
	_empty_label.text = "Nenhum empreendimento com rendimento mensal."
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.custom_minimum_size = Vector2(0, 72)
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_empty_label, _UIStyle.PARCHMENT_DIM, 13)
	_content_container.add_child(_empty_label)

func _refresh() -> void:
	_clear_content()

	var ventures := _get_player_ventures()
	var total_gross: float = 0.0
	var total_cost: float = 0.0
	var total_net: float = 0.0

	for asset: Dictionary in ventures:
		var values := _get_monthly_values(asset)
		total_gross += float(values.get("gross", 0.0))
		total_cost += float(values.get("cost", 0.0))
		total_net += float(values.get("net", 0.0))

	_summary_label.text = (
		"Empreendimentos: %d\nBruto mensal: %s | Custos: %s\nLíquido mensal: %s"
		% [
			ventures.size(),
			_BaseVM.format_money(total_gross),
			_BaseVM.format_money(total_cost),
			_BaseVM.format_money(total_net),
		]
	)

	if ventures.is_empty():
		_empty_label.visible = true
		return

	_empty_label.visible = false
	for asset: Dictionary in ventures:
		_add_venture_item(asset)

func _clear_content() -> void:
	if _content_container == null:
		return
	for child: Node in _content_container.get_children():
		if child != _empty_label:
			_content_container.remove_child(child)
			child.queue_free()

func _get_player_ventures() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var assets: Array = GameState.player.get("assets", [])
	for asset in assets:
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		if str(asset.get("type", "")) != "building":
			continue
		result.append(asset)
	result.sort_custom(_sort_ventures_by_net_desc)
	return result

func _sort_ventures_by_net_desc(a: Dictionary, b: Dictionary) -> bool:
	var a_net: float = float(_get_monthly_values(a).get("net", 0.0))
	var b_net: float = float(_get_monthly_values(b).get("net", 0.0))
	if is_equal_approx(a_net, b_net):
		return str(a.get("id", "")) < str(b.get("id", ""))
	return a_net > b_net

func _get_monthly_values(asset: Dictionary) -> Dictionary:
	var gross: float = float(asset.get("monthly_revenue", 0.0))
	var base_cost: float = float(asset.get("monthly_cost", 0.0))
	var property_tax: float = float(asset.get("monthly_property_tax", 0.0))
	var total_cost: float = base_cost + property_tax
	var net: float = float(asset.get("monthly_income", gross - total_cost))
	return {
		"gross": gross,
		"cost": total_cost,
		"net": net,
		"base_cost": base_cost,
		"property_tax": property_tax,
	}

func _add_venture_item(asset: Dictionary) -> void:
	var values := _get_monthly_values(asset)
	var building_type := str(asset.get("building_type", ""))
	var building_name := GameState.get_building_name(building_type)
	if building_name.is_empty():
		building_name = building_type

	var category := str(asset.get("category", ""))
	var icon: String = CATEGORY_ICONS.get(category, "🏗")
	var category_label: String = CATEGORY_LABELS.get(category, "Empreendimento")
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var neighborhood: Dictionary = GameState.get_neighborhood_data(neighborhood_id)
	var neighborhood_name := str(neighborhood.get("name", neighborhood_id))
	var lot_label := _get_asset_lot_label(asset)
	var maturity: float = float(asset.get("business_maturity", 100.0))
	var demand_factor: float = float(asset.get("demand_revenue_factor", 1.0))
	var operational_risk: float = float(asset.get("operational_risk_score", asset.get("failure_risk", 0.0)))
	var operational_status := str(asset.get("operational_status_label", "Estável"))
	var professional_status := str(asset.get("operational_professional_status_label", "sem exigência"))
	var operational_reason := str(asset.get("operational_reason_label", "operação estável"))
	var occupancy_text := _get_asset_occupancy_text(asset)

	var item := PanelContainer.new()
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.custom_minimum_size = Vector2(0, 126)
	item.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.48))
	_content_container.add_child(item)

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

	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 8)
	box.add_child(header)

	var name_label := Label.new()
	name_label.text = "%s %s" % [icon, building_name]
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(name_label, _UIStyle.GOLD_LIGHT, 13)
	header.add_child(name_label)

	var net_label := Label.new()
	net_label.text = _BaseVM.format_money(float(values.get("net", 0.0)))
	net_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	net_label.custom_minimum_size = Vector2(110, 0)
	_UIStyle.style_label(net_label, _color_for_net(float(values.get("net", 0.0))), 13)
	header.add_child(net_label)

	var location_label := Label.new()
	location_label.text = "%s | %s | %s" % [category_label, neighborhood_name, lot_label]
	location_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(location_label, _UIStyle.PARCHMENT_DIM, 11)
	box.add_child(location_label)

	var flow_label := Label.new()
	flow_label.text = "Bruto %s | Custo %s | Líquido %s" % [
		_BaseVM.format_money(float(values.get("gross", 0.0))),
		_BaseVM.format_money(float(values.get("cost", 0.0))),
		_BaseVM.format_money(float(values.get("net", 0.0))),
	]
	flow_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(flow_label, _UIStyle.PARCHMENT, 11)
	box.add_child(flow_label)

	var details_label := Label.new()
	details_label.text = "Utilidades %s | IPTU %s | Maturidade %.0f%% | Demanda %.2fx\nRisco %.0f%% | Operação %s | Prof. %s | %s" % [
		_BaseVM.format_money(float(values.get("base_cost", 0.0))),
		_BaseVM.format_money(float(values.get("property_tax", 0.0))),
		maturity,
		demand_factor,
		operational_risk * 100.0,
		operational_status,
		professional_status,
		operational_reason,
	]
	if not occupancy_text.is_empty():
		details_label.text = "%s\nOcupação: %s" % [details_label.text, occupancy_text]
	details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(details_label, _UIStyle.PARCHMENT_DIM, 11)
	box.add_child(details_label)

func _get_asset_occupancy_text(asset: Dictionary) -> String:
	var building_type := str(asset.get("building_type", ""))
	if building_type.begins_with("kitnet"):
		var kitnet_total := float(asset.get("kitnet_total_units", asset.get("salary_rent_total_units", 0.0)))
		var kitnet_occupied := float(asset.get("kitnet_occupied_units", asset.get("salary_rent_occupied_units", 0.0)))
		var kitnet_people := float(asset.get("kitnet_occupied_people", asset.get("salary_rent_occupied_people", 0.0)))
		if kitnet_total > 0.0:
			return "%s/%s quartos alugados | %s pessoas" % [
				_format_count(kitnet_occupied),
				_format_count(kitnet_total),
				_format_count(kitnet_people)
			]
	if building_type.begins_with("condominio"):
		var condo_total := float(asset.get("condo_total_apartments", asset.get("salary_rent_total_units", 0.0)))
		var condo_occupied := float(asset.get("condo_occupied_apartments", asset.get("salary_rent_occupied_units", 0.0)))
		var condo_people := float(asset.get("condo_occupied_people", asset.get("salary_rent_occupied_people", 0.0)))
		if condo_total > 0.0:
			return "%s/%s apartamentos alugados | %s pessoas" % [
				_format_count(condo_occupied),
				_format_count(condo_total),
				_format_count(condo_people)
			]
	var residential_capacity := float(asset.get("residential_capacity", 0.0))
	var residential_people := float(asset.get("residential_occupied_people", 0.0))
	if residential_capacity > 0.0:
		return "%s/%s pessoas morando" % [
			_format_count(residential_people),
			_format_count(residential_capacity)
		]
	var generic_total := float(asset.get("salary_rent_total_units", 0.0))
	if generic_total > 0.0:
		return "%s/%s unidades ocupadas | %s pessoas" % [
			_format_count(float(asset.get("salary_rent_occupied_units", 0.0))),
			_format_count(generic_total),
			_format_count(float(asset.get("salary_rent_occupied_people", 0.0)))
		]
	return ""

func _format_count(value: float) -> String:
	if is_equal_approx(value, round(value)):
		return "%d" % int(round(value))
	return "%.1f" % value

func _get_asset_lot_label(asset: Dictionary) -> String:
	if asset.has("landplot_ids") and asset.get("landplot_ids") is Array:
		var ids: Array = asset.get("landplot_ids", [])
		if ids.size() > 1:
			return "%d lotes" % ids.size()
	var lot_id := str(asset.get("landplot_id", asset.get("id", "")))
	if lot_id.is_empty():
		return "lote indefinido"
	return lot_id

func _color_for_net(value: float) -> Color:
	if value > 0.0:
		return _UIStyle.GREEN
	if value < 0.0:
		return _UIStyle.RED
	return _UIStyle.PARCHMENT_DIM

func _on_returns_event(_data = null) -> void:
	if is_inside_tree():
		_refresh()
