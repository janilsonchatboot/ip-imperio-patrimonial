## PortfolioPanel — Painel de Carteira de Ativos
##
## Exibe todos os ativos do jogador (terrenos e construcoes),
## com valores de mercado, renda mensal, localizacao e metricas
## de desempenho (retorno, maturidade, demanda).
##
## Integra-se ao UIManager/PanelRegistry como painel do RightDock.
## Conecta-se ao EventBus para atualizar automaticamente.
##
## Dependencias:
##   GameState (autoload) — player["assets"], get_building_data(),
##                          get_building_name(), get_neighborhood_data()
##   EventBus (autoload) — lot_purchased, building_constructed,
##                         month_processed, auction_finalized

extends PanelContainer

# ─── Constantes de Layout ──────────────────────────────────
const PANEL_WIDTH := 430
const PANEL_HEIGHT := 540
const TITLE_HEIGHT := 36
const SUMMARY_HEIGHT := 80
const ITEM_MARGIN := 8
const SECTION_LABEL_HEIGHT := 28

# ─── Cores por Tipo de Ativo ───────────────────────────────
const ASSET_COLORS := {
	"land": Color(0.3, 0.6, 1.0),
	"building": Color(0.6, 0.4, 1.0),
}

const CATEGORY_ICONS := {
	"residential": "🏠",
	"commercial": "🏪",
	"tourism": "🏖️",
}

const CATEGORY_LABELS := {
	"residential": "Residencial",
	"commercial": "Comercial",
	"tourism": "Turismo",
}

const CATEGORY_COLORS := {
	"residential": Color(0.3, 0.8, 0.5),
	"commercial": Color(0.8, 0.6, 0.3),
	"tourism": Color(0.3, 0.6, 1.0),
}

# ─── Metadados do Painel ───────────────────────────────────
var panel_type: String = "CARTEIRA"
var panel_title: String = "Ativos"

# ─── Nós Internos ──────────────────────────────────────────
var _title_label: Label
var _summary_label: Label
var _scroll_container: ScrollContainer
var _content_container: VBoxContainer
var _empty_label: Label

# ─── Inicializacao ─────────────────────────────────────────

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

	EventBus.subscribe("lot_purchased", _on_portfolio_event)
	EventBus.subscribe("building_constructed", _on_portfolio_event)
	EventBus.subscribe("month_processed", _on_portfolio_event)
	EventBus.subscribe("auction_finalized", _on_portfolio_event)

func _exit_tree() -> void:
	EventBus.unsubscribe("lot_purchased", _on_portfolio_event)
	EventBus.unsubscribe("building_constructed", _on_portfolio_event)
	EventBus.unsubscribe("month_processed", _on_portfolio_event)
	EventBus.unsubscribe("auction_finalized", _on_portfolio_event)

# ─── API de Visibilidade ───────────────────────────────────

func show_panel() -> void:
	visible = true
	_refresh()

func close_panel() -> void:
	visible = false

# ─── Construcao da UI ──────────────────────────────────────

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

	# Titulo
	_title_label = Label.new()
	_title_label.text = "📋  Carteira de Ativos"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	root.add_child(_title_label)

	# Separador
	var sep1 = HSeparator.new()
	sep1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep1.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep1)

	# Painel de resumo
	var summary_panel := PanelContainer.new()
	summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_panel.custom_minimum_size = Vector2(0, SUMMARY_HEIGHT)
	summary_panel.add_theme_color_override("panel", Color(0.08, 0.10, 0.15, 0.6))
	root.add_child(summary_panel)

	var summary_margin := MarginContainer.new()
	summary_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_margin.add_theme_constant_override("margin_left", 10)
	summary_margin.add_theme_constant_override("margin_top", 6)
	summary_margin.add_theme_constant_override("margin_right", 10)
	summary_margin.add_theme_constant_override("margin_bottom", 6)
	summary_panel.add_child(summary_margin)

	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_label.add_theme_font_size_override("font_size", 11)
	_summary_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.95))
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_margin.add_child(_summary_label)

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
	root.add_child(_scroll_container)

	_content_container = VBoxContainer.new()
	_content_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_content_container.add_theme_constant_override("separation", 4)
	_scroll_container.add_child(_content_container)

	# Mensagem vazia
	_empty_label = Label.new()
	_empty_label.text = "Nenhum ativo na carteira.\nCompre terrenos e construa para comecar."
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_empty_label.custom_minimum_size = Vector2(0, 56)
	_empty_label.add_theme_font_size_override("font_size", 13)
	_empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	_content_container.add_child(_empty_label)

# ─── Refresh ───────────────────────────────────────────────

func _refresh() -> void:
	_clear_content()

	var summary: Dictionary = GameState.get_player_financial_summary()
	var assets: Array = GameState.player.get("assets", [])

	var total_assets: int = assets.size()
	var total_market_value: float = 0.0
	var total_monthly_revenue: float = 0.0
	var land_count: int = 0
	var building_count: int = 0

	# Contagem e totais
	for asset in assets:
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		var asset_type := str(asset.get("type", ""))
		total_market_value += float(asset.get("market_value", 0.0))
		total_monthly_revenue += float(asset.get("monthly_revenue", 0.0))
		if asset_type == "land":
			land_count += 1
		elif asset_type == "building":
			building_count += 1

	# Texto do resumo
	var summary_text: String = "Ativos: [b]%d[/b] (%d terrenos | %d construcoes)    " % [total_assets, land_count, building_count]
	summary_text += "Valor de Mercado: [b]R$ %.2f[/b]" % total_market_value
	summary_text += "\n"
	summary_text += "Renda Mensal: [b]R$ %.2f[/b]    " % total_monthly_revenue
	summary_text += "Patrimonio: [b]R$ %.2f[/b]    " % float(summary.get("net_worth", 0.0))
	summary_text += "Caixa: R$ %.2f" % float(summary.get("cash", 0.0))

	_summary_label.text = summary_text

	# Se nao ha ativos, mostra vazio
	if assets.is_empty() or total_assets <= 0:
		_empty_label.visible = true
		return

	_empty_label.visible = false

	# Separa ativos por tipo
	var land_assets: Array = []
	var building_assets: Array = []

	for asset in assets:
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		var asset_type := str(asset.get("type", ""))
		if asset_type == "land":
			land_assets.append(asset)
		elif asset_type == "building":
			building_assets.append(asset)

	# Secao: Terrenos
	if not land_assets.is_empty():
		_add_section_header("🏞️  Terrenos", land_assets.size())
		for asset in land_assets:
			_add_land_item(asset)

	# Secao: Construcoes
	if not building_assets.is_empty():
		if not land_assets.is_empty():
			_add_section_spacer()
		_add_section_header("🏗️  Construcoes", building_assets.size())
		for asset in building_assets:
			_add_building_item(asset)

func _add_section_header(label_text: String, count: int) -> void:
	var header := Panel.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.custom_minimum_size = Vector2(0, SECTION_LABEL_HEIGHT)
	header.add_theme_color_override("panel", Color(0.12, 0.12, 0.16, 0.5))

	var inner := HBoxContainer.new()
	inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 8
	inner.offset_top = 4
	inner.offset_right = -8
	inner.offset_bottom = -4
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	header.add_child(inner)

	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.7, 0.8, 1.0))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_child(label)

	var count_label := Label.new()
	count_label.text = "(%d)" % count
	count_label.add_theme_font_size_override("font_size", 11)
	count_label.add_theme_color_override("font_color", Color(0.5, 0.6, 0.8))
	count_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	inner.add_child(count_label)

	_content_container.add_child(header)

func _add_section_spacer() -> void:
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.custom_minimum_size = Vector2(0, 4)
	_content_container.add_child(spacer)

# ─── Item de Terreno ───────────────────────────────────────

func _add_land_item(asset: Dictionary) -> void:
	var lot_id := str(asset.get("id", ""))
	var market_value := float(asset.get("market_value", 0.0))
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var location_class := str(asset.get("location_class", ""))
	var vocation := str(asset.get("regional_vocation", ""))
	var upt_capacity := int(asset.get("upt_capacity", 0))

	# Busca nome do bairro
	var neighborhood: Dictionary = GameState.get_neighborhood_data(neighborhood_id)
	var neighborhood_name: String = str(neighborhood.get("name", neighborhood_id))

	var widget := _create_asset_widget("land", market_value, "", lot_id)
	var color := ASSET_COLORS["land"]

	# Adiciona info do terreno ao widget
	var info_lines := [
		"Bairro: %s" % neighborhood_name,
		"Classe: %s | Vocacao: %s | UPT: %d" % [location_class, vocation, upt_capacity],
	]
	_add_info_lines(widget, info_lines, color)

	_content_container.add_child(widget)

# ─── Item de Construcao ────────────────────────────────────

func _add_building_item(asset: Dictionary) -> void:
	var building_type_id := str(asset.get("building_type", ""))
	var market_value := float(asset.get("market_value", 0.0))
	var monthly_revenue := float(asset.get("monthly_revenue", 0.0))
	var monthly_cost := float(asset.get("monthly_cost", 0.0))
	var monthly_income := float(asset.get("monthly_income", 0.0))
	var category := str(asset.get("category", ""))
	var landplot_id := str(asset.get("landplot_id", ""))
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var business_maturity := float(asset.get("business_maturity", 100.0))
	var demand_factor := float(asset.get("demand_revenue_factor", 1.0))
	var maturity_factor := float(asset.get("maturity_revenue_factor", 1.0))

	# Busca nome da construcao
	var building_name := GameState.get_building_name(building_type_id)
	if building_name.is_empty():
		building_name = building_type_id

	# Busca nome do bairro
	var neighborhood: Dictionary = GameState.get_neighborhood_data(neighborhood_id)
	var neighborhood_name: String = str(neighborhood.get("name", neighborhood_id))

	# Icone por categoria
	var icon: String = CATEGORY_ICONS.get(category, "🏗️")
	var cat_label: String = CATEGORY_LABELS.get(category, "Construcao")
	var cat_color: Color = CATEGORY_COLORS.get(category, Color(0.7, 0.7, 0.7))

	var widget := _create_asset_widget("building", market_value, str(asset.get("id", "")), building_name)

	# Subtitulo com categoria
	var sub_line := HBoxContainer.new()
	sub_line.size_flags_horizontal = Control.SIZE_EXPAND

	var cat_badge := Label.new()
	cat_badge.text = "%s %s" % [icon, cat_label]
	cat_badge.add_theme_font_size_override("font_size", 9)
	cat_badge.add_theme_color_override("font_color", cat_color)
	sub_line.add_child(cat_badge)

	var loc_label := Label.new()
	loc_label.text = " — %s" % neighborhood_name
	loc_label.add_theme_font_size_override("font_size", 9)
	loc_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	loc_label.size_flags_horizontal = Control.SIZE_EXPAND
	sub_line.add_child(loc_label)

	# Adiciona ao widget - precisamos acessar o info_col
	# O widget eh um Panel, vamos buscar o primeiro HBoxContainer filho
	var widget_inner := _get_hbox_child(widget)
	if widget_inner != null:
		var info_col := _get_vbox_child(widget_inner, 0)
		if info_col != null:
			# Insere depois do primeiro filho (desc_label)
			var desc_label = info_col.get_child(0) if info_col.get_child_count() > 0 else null
			if desc_label != null:
				info_col.add_child(sub_line)
				info_col.move_child(sub_line, info_col.get_children().find(sub_line))
			else:
				info_col.add_child(sub_line)

	# Linhas de info
	var net_income: float = monthly_revenue - monthly_cost
	var info_lines := [
		"Renda: R$ %.2f/mes | Custos: R$ %.2f/mes | Liquido: R$ %.2f/mes" % [monthly_revenue, monthly_cost, net_income],
		"Maturidade: %.0f%% | Demanda: %.2fx" % [business_maturity, demand_factor],
	]
	_add_info_lines(widget, info_lines, cat_color)

	_content_container.add_child(widget)

# ─── Widget Base de Ativo ──────────────────────────────────

func _create_asset_widget(asset_type: String, market_value: float, asset_id: String, display_name: String) -> PanelContainer:
	var color = ASSET_COLORS.get(asset_type, Color(0.7, 0.7, 0.7))

	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.custom_minimum_size = Vector2(0, 70)
	bg.add_theme_color_override("panel", Color(0.10, 0.10, 0.12, 0.4))
	bg.set_meta("asset_id", asset_id)
	bg.set_meta("asset_type", asset_type)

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

	# Icone
	var icon_map = {
		"land": "🏞️",
		"building": "🏗️",
	}
	var icon_label := Label.new()
	icon_label.text = icon_map.get(asset_type, "📋")
	icon_label.add_theme_font_size_override("font_size", 16)
	icon_label.custom_minimum_size = Vector2(28, 0)
	icon_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	inner.add_child(icon_label)

	# Coluna info
	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 1)

	# Nome / ID
	var name_label := Label.new()
	name_label.text = display_name if not display_name.is_empty() else asset_id
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	info_col.add_child(name_label)

	inner.add_child(info_col)

	# Coluna valor
	var val_col := VBoxContainer.new()
	val_col.size_flags_horizontal = Control.SIZE_SHRINK_END
	val_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	val_col.add_theme_constant_override("separation", 2)
	val_col.custom_minimum_size = Vector2(110, 0)

	var value_label := Label.new()
	value_label.text = "R$ %.2f" % market_value
	value_label.add_theme_font_size_override("font_size", 14)
	value_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	value_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_col.add_child(value_label)

	var val_sub := Label.new()
	val_sub.text = "valor de mercado"
	val_sub.add_theme_font_size_override("font_size", 8)
	val_sub.add_theme_color_override("font_color", Color(0.4, 0.4, 0.5))
	val_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	val_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_col.add_child(val_sub)

	inner.add_child(val_col)

	return bg

func _get_hbox_child(node: Node) -> HBoxContainer:
	for child in node.get_children():
		if child is HBoxContainer:
			return child
		if child is MarginContainer:
			var nested := _get_hbox_child(child)
			if nested != null:
				return nested
	return null

func _get_vbox_child(node: Node, prefer_index: int = -1) -> VBoxContainer:
	var candidates = []
	for child in node.get_children():
		if child is VBoxContainer:
			candidates.append(child)
	if candidates.is_empty():
		return null
	if prefer_index >= 0 and prefer_index < candidates.size():
		return candidates[prefer_index]
	return candidates[0]

func _add_info_lines(widget: Control, lines: Array, accent_color: Color) -> void:
	var inner := _get_hbox_child(widget)
	if inner == null:
		return

	var info_col := _get_vbox_child(inner, 0)
	if info_col == null:
		return

	for line_text in lines:
		var line := Label.new()
		line.text = line_text
		line.add_theme_font_size_override("font_size", 9)
		line.add_theme_color_override("font_color", accent_color)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(line)

# ─── Gerenciamento de Conteudo ─────────────────────────────

func _clear_content() -> void:
	for child in _content_container.get_children():
		if child != _empty_label:
			_content_container.remove_child(child)
			child.queue_free()

# ─── Callbacks ─────────────────────────────────────────────

func _on_portfolio_event(_data = null) -> void:
	_refresh()
