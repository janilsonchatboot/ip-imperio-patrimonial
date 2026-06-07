extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")

const POPUP_SIZE := Vector2i(1120, 640)
const SECTION_MIN_WIDTH := 335
const TITLE_FONT_SIZE := 14
const SECTION_TITLE_FONT_SIZE := 13
const BODY_FONT_SIZE := 14
const SUMMARY_FONT_SIZE := 14
const PREFERRED_BUILDINGS := [
	"casa_simples",
	"kitnet_1_andar",
	"kitnet_2_andares",
	"kitnet_simples",
	"loja_pequena",
	"casa_media",
	"apartamento_medio",
	"condominio_4_andares",
	"condominio_8_andares",
	"condominio_10_andares"
]

signal auction_action_completed(auction_id: String, result: Dictionary)

var _built := false
var _title_label: Label
var _subtitle_label: Label
var _auction_grid: GridContainer
var _asset_grid: GridContainer
var _financial_grid: GridContainer
var _summary_label: Label
var _action_row: HBoxContainer
var _bid_button: Button
var _finalize_button: Button
var _accept_private_sale_button: Button
var _reject_private_sale_button: Button
var _auction_id: String = ""

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	EventBus.subscribe(EventCatalog.TIME_ADVANCED, _on_auction_timing_event)
	EventBus.subscribe(EventCatalog.AUCTION_DEADLINES_PROCESSED, _on_auction_timing_event)
	EventBus.subscribe(EventCatalog.AUCTION_BID_PLACED, _on_auction_timing_event)
	EventBus.subscribe(EventCatalog.AUCTION_FINALIZED, _on_auction_timing_event)
	hide()

func _exit_tree() -> void:
	EventBus.unsubscribe(EventCatalog.TIME_ADVANCED, _on_auction_timing_event)
	EventBus.unsubscribe(EventCatalog.AUCTION_DEADLINES_PROCESSED, _on_auction_timing_event)
	EventBus.unsubscribe(EventCatalog.AUCTION_BID_PLACED, _on_auction_timing_event)
	EventBus.unsubscribe(EventCatalog.AUCTION_FINALIZED, _on_auction_timing_event)

func show_auction(auction_id: String) -> void:
	var auction: Dictionary = GameState.get_auction_state(auction_id)
	if auction.is_empty():
		return
	show_auction_data(auction)

func show_auction_data(auction: Dictionary) -> void:
	_ensure_ui()
	_auction_id = str(auction.get("id", ""))
	var details := build_detail_data(auction)
	_title_label.text = str(details.get("title", "Detalhes do leilao"))
	_subtitle_label.text = str(details.get("subtitle", ""))
	_summary_label.text = str(details.get("summary", ""))
	_fill_grid(_auction_grid, details.get("auction_rows", []))
	_fill_grid(_asset_grid, details.get("asset_rows", []))
	_fill_grid(_financial_grid, details.get("financial_rows", []))
	_refresh_action_buttons(auction)
	title = _title_label.text
	popup_centered(POPUP_SIZE)

static func build_detail_data(auction: Dictionary) -> Dictionary:
	var auction_type := str(auction.get("type", "public_land"))
	if auction_type == "concession":
		return _build_concession_detail_data(auction)
	if auction_type == "private_sale":
		return _build_private_sale_detail_data(auction)
	return _build_land_detail_data(auction)

static func _build_land_detail_data(auction: Dictionary) -> Dictionary:
	var lot_id := str(auction.get("lot_id", ""))
	var lot: Dictionary = GameState.get_lot_state(lot_id)
	var required_bid := _get_required_bid(auction)
	var projection := _get_lot_projection(lot)
	var construction_cost := float(projection.get("cost", 0.0))
	var gross_monthly := float(projection.get("monthly_revenue", 0.0))
	var monthly_cost := float(projection.get("monthly_cost", 0.0)) + float(projection.get("monthly_property_tax", 0.0))
	var net_monthly := float(projection.get("monthly_income", gross_monthly - monthly_cost))
	var total_entry := required_bid + construction_cost

	return {
		"title": "Detalhes do leilao de lote",
		"subtitle": "%s | %s | classe %s" % [
			lot_id,
			str(lot.get("neighborhood_name", "Bairro nao carregado")),
			str(lot.get("location_class", "-"))
		],
		"auction_rows": [
			{"label": "Leilao", "value": str(auction.get("id", "-"))},
			{"label": "Tipo", "value": "Lote publico imperial"},
			{"label": "Status", "value": _translate_auction_status(str(auction.get("status", "")))},
			{"label": "Prazo", "value": "%d/%d dias" % [int(auction.get("days_remaining", 0)), int(auction.get("duration_days", 0))]},
			{"label": "Contador", "value": _build_auction_countdown(auction)},
			{"label": "Lance minimo", "value": _money(float(auction.get("minimum_bid", 0.0)))},
			{"label": "Lance atual", "value": _money(float(auction.get("current_bid", 0.0)))},
			{"label": "Proximo lance", "value": _money(required_bid)},
			{"label": "Avaliacao", "value": _money(float(auction.get("appraisal_value", lot.get("price", 0.0))))},
			{"label": "Lider", "value": _participant_label(str(auction.get("highest_bidder_id", "")))},
			{"label": "Lances", "value": str(auction.get("bids", []).size())}
		],
		"asset_rows": [
			{"label": "Lote", "value": lot_id},
			{"label": "Bairro", "value": str(lot.get("neighborhood_name", "-"))},
			{"label": "Vocacao", "value": _humanize(str(lot.get("regional_vocation", "-")))},
			{"label": "Zona", "value": str(lot.get("zone", "-"))},
			{"label": "Tipo de lote", "value": str(lot.get("lot_type_id", "-"))},
			{"label": "UPT", "value": "%d/%d" % [int(lot.get("upt_occupied", 0)), int(lot.get("upt_capacity", 0))]},
			{"label": "Construcao referencia", "value": str(projection.get("name", "Nao definida"))},
			{"label": "UPT da construcao", "value": str(projection.get("upt_cost", 0))}
		],
		"financial_rows": [
			{"label": "Entrada por lance", "value": _money(required_bid)},
			{"label": "Custo da obra", "value": _money(construction_cost)},
			{"label": "Investimento inicial", "value": _money(total_entry)},
			{"label": "Lucro bruto mensal", "value": _money(gross_monthly)},
			{"label": "Custos mensais + IPTU", "value": _money(monthly_cost)},
			{"label": "Lucro liquido mensal", "value": _money(net_monthly)},
			{"label": "ROI mensal estimado", "value": _percent(_safe_ratio(net_monthly, total_entry))}
		],
		"summary": "Projecao usa a primeira construcao compativel com o lote atual. Para obras maiores, avalie anexacao de lotes e UPT antes do lance."
	}

static func _build_concession_detail_data(auction: Dictionary) -> Dictionary:
	var concession_id := str(auction.get("concession_id", ""))
	var concession: Dictionary = GameState.get_concession_state(concession_id)
	var required_bid := _get_required_bid(auction)
	var monthly_revenue := float(concession.get("monthly_revenue", 0.0))
	var monthly_cost := float(concession.get("monthly_cost", 0.0))
	var monthly_net := monthly_revenue - monthly_cost
	var term_years := int(auction.get("term_years", concession.get("term_years", 0)))
	var annual_net := monthly_net * 12.0
	var term_net := annual_net * float(term_years)

	return {
		"title": "Detalhes do leilao de concessao",
		"subtitle": "%s | %s | prazo contratual %d anos" % [
			str(concession.get("name", auction.get("concession_name", concession_id))),
			_humanize(str(concession.get("service_type", auction.get("service_type", "-")))),
			term_years
		],
		"auction_rows": [
			{"label": "Leilao", "value": str(auction.get("id", "-"))},
			{"label": "Tipo", "value": "Concessao publica"},
			{"label": "Status", "value": _translate_auction_status(str(auction.get("status", "")))},
			{"label": "Prazo", "value": "%d/%d dias" % [int(auction.get("days_remaining", 0)), int(auction.get("duration_days", 0))]},
			{"label": "Contador", "value": _build_auction_countdown(auction)},
			{"label": "Lance minimo", "value": _money(float(auction.get("minimum_bid", 0.0)))},
			{"label": "Lance atual", "value": _money(float(auction.get("current_bid", 0.0)))},
			{"label": "Proximo lance", "value": _money(required_bid)},
			{"label": "Valor de mercado", "value": _money(float(auction.get("appraisal_value", concession.get("market_value", 0.0))))},
			{"label": "Lider", "value": _participant_label(str(auction.get("highest_bidder_id", "")))},
			{"label": "Lances", "value": str(auction.get("bids", []).size())}
		],
		"asset_rows": [
			{"label": "Concessao", "value": str(concession.get("name", concession_id))},
			{"label": "Servico", "value": _humanize(str(concession.get("service_type", "-")))},
			{"label": "Contrato", "value": "%d anos" % term_years},
			{"label": "Vendedor", "value": "Imperio / governo"},
			{"label": "Risco", "value": "regulatorio e operacional"},
			{"label": "Ativo", "value": "servico essencial"}
		],
		"financial_rows": [
			{"label": "Entrada por lance", "value": _money(required_bid)},
			{"label": "Receita bruta mensal", "value": _money(monthly_revenue)},
			{"label": "Custo operacional mensal", "value": _money(monthly_cost)},
			{"label": "Lucro liquido mensal", "value": _money(monthly_net)},
			{"label": "Lucro liquido anual", "value": _money(annual_net)},
			{"label": "Lucro no contrato", "value": _money(term_net)},
			{"label": "ROI mensal estimado", "value": _percent(_safe_ratio(monthly_net, required_bid))}
		],
		"summary": "Concessoes exigem leitura de caixa e prazo: o lance compra um contrato, nao um lote. O retorno depende de custo operacional e risco regulatorio."
	}

static func _build_private_sale_detail_data(auction: Dictionary) -> Dictionary:
	var lot_id := str(auction.get("lot_id", ""))
	var lot: Dictionary = GameState.get_lot_state(lot_id)
	var required_bid := _get_required_bid(auction)
	var monthly_revenue := float(lot.get("monthly_revenue", 0.0))
	var monthly_cost := float(lot.get("monthly_cost", 0.0)) + float(lot.get("monthly_property_tax", 0.0))
	var monthly_net := float(lot.get("monthly_income", monthly_revenue - monthly_cost))
	var entry_value: float = max(required_bid, float(auction.get("current_bid", 0.0)))
	var decision_countdown := _build_private_sale_countdown(auction)

	return {
		"title": "Detalhes da venda privada",
		"subtitle": "%s | %s | classe %s" % [
			lot_id,
			str(lot.get("neighborhood_name", "Bairro nao carregado")),
			str(lot.get("location_class", "-"))
		],
		"auction_rows": [
			{"label": "Venda", "value": str(auction.get("id", "-"))},
			{"label": "Tipo", "value": "Mercado secundario"},
			{"label": "Status", "value": _translate_auction_status(str(auction.get("status", "")))},
			{"label": "Vendedor", "value": _participant_label(str(auction.get("seller_id", "")))},
			{"label": "Prazo", "value": "%d/%d dias" % [int(auction.get("days_remaining", 0)), int(auction.get("duration_days", 0))]},
			{"label": "Contador", "value": decision_countdown},
			{"label": "Preco pedido", "value": _money(float(auction.get("asking_price", 0.0)))},
			{"label": "Lance minimo", "value": _money(float(auction.get("minimum_bid", 0.0)))},
			{"label": "Lance atual", "value": _money(float(auction.get("current_bid", 0.0)))},
			{"label": "Proximo lance", "value": _money(required_bid)},
			{"label": "Lider", "value": _participant_label(str(auction.get("highest_bidder_id", "")))}
		],
		"asset_rows": [
			{"label": "Lote", "value": lot_id},
			{"label": "Bairro", "value": str(lot.get("neighborhood_name", "-"))},
			{"label": "Dono atual", "value": _participant_label(str(lot.get("owner_id", "")))},
			{"label": "Construção", "value": _humanize(str(lot.get("building_type", "terreno_vazio")))},
			{"label": "Vocacao", "value": _humanize(str(lot.get("regional_vocation", "-")))},
			{"label": "Zona", "value": str(lot.get("zone", "-"))},
			{"label": "UPT", "value": "%d/%d" % [int(lot.get("building_upt_occupied", lot.get("upt_occupied", 0))), int(lot.get("combined_upt_capacity", lot.get("upt_capacity", 0)))]}
		],
		"financial_rows": [
			{"label": "Entrada por lance", "value": _money(entry_value)},
			{"label": "Valor avaliado", "value": _money(float(auction.get("appraisal_value", 0.0)))},
			{"label": "Receita bruta mensal", "value": _money(monthly_revenue)},
			{"label": "Custos mensais + IPTU", "value": _money(monthly_cost)},
			{"label": "Lucro liquido mensal", "value": _money(monthly_net)},
			{"label": "ROI mensal estimado", "value": _percent(_safe_ratio(monthly_net, entry_value))}
		],
		"summary": _build_private_sale_summary(auction)
	}

static func _get_lot_projection(lot: Dictionary) -> Dictionary:
	var lot_upt := int(lot.get("upt_capacity", 0))
	for building_id in PREFERRED_BUILDINGS:
		var building_data: Dictionary = GameState.get_building_data(str(building_id))
		if _building_fits_lot(building_data, lot_upt):
			var projection := building_data.duplicate(true)
			projection["id"] = str(building_id)
			return projection

	for building_id in GameState.get_all_building_ids():
		var building_data: Dictionary = GameState.get_building_data(str(building_id))
		if _building_fits_lot(building_data, lot_upt):
			var projection := building_data.duplicate(true)
			projection["id"] = str(building_id)
			return projection

	return {
		"name": "Nenhuma construcao compativel",
		"cost": 0.0,
		"monthly_revenue": 0.0,
		"monthly_cost": 0.0,
		"monthly_property_tax": 0.0,
		"monthly_income": 0.0,
		"upt_cost": 0
	}

static func _building_fits_lot(building_data: Dictionary, lot_upt: int) -> bool:
	if building_data.is_empty():
		return false
	return int(building_data.get("upt_cost", 0)) <= lot_upt

static func _get_required_bid(auction: Dictionary) -> float:
	var minimum_bid := float(auction.get("minimum_bid", 0.0))
	var current_bid := float(auction.get("current_bid", 0.0))
	var minimum_increment := float(auction.get("minimum_increment", 1.0))
	return max(minimum_bid, current_bid + minimum_increment)

static func _money(value: float) -> String:
	return "R$ %.2f" % value

static func _percent(value: float) -> String:
	return "%.2f%%" % (value * 100.0)

static func _safe_ratio(numerator: float, denominator: float) -> float:
	if denominator <= 0.0:
		return 0.0
	return numerator / denominator

static func _build_auction_countdown(auction: Dictionary) -> String:
	var status := str(auction.get("status", ""))
	var days_remaining: int = max(0, int(auction.get("days_remaining", 0)))
	var auction_type := str(auction.get("type", "public_land"))
	if auction_type == "private_sale":
		return _build_private_sale_countdown(auction)
	if status == "active":
		if days_remaining > 0:
			return "Encerra em %s" % _format_remaining_clock(days_remaining)
		return "Prazo encerrado; finalizar leilao"
	if status == "closed":
		return "Leilao concluido"
	if status == "closed_no_bids":
		return "Encerrado sem lances"
	if status == "rejected":
		return "Venda recusada"
	return "-"

static func _build_private_sale_countdown(auction: Dictionary) -> String:
	var status := str(auction.get("status", ""))
	var days_remaining := int(auction.get("days_remaining", 0))
	if status == "active":
		if days_remaining > 0:
			return "%s para aceitar ou recusar" % _format_remaining_clock(days_remaining)
		return "Prazo encerrado; venda expira sem aceite"
	if status == "closed":
		return "Venda concluida"
	if status == "rejected":
		return "Venda recusada"
	if status == "expired":
		return "Prazo encerrado sem venda"
	if status == "closed_no_bids":
		return "Encerrada sem lances"
	return "-"

static func _format_remaining_clock(days_remaining: int) -> String:
	var remaining_seconds := _get_remaining_seconds_until_deadline(days_remaining)
	var hours: int = int(remaining_seconds / 3600)
	var minutes: int = int((remaining_seconds % 3600) / 60)
	var seconds: int = remaining_seconds % 60
	if hours >= 24:
		var days: int = int(hours / 24)
		var rest_hours: int = hours % 24
		if rest_hours == 0 and minutes == 0 and seconds == 0:
			return "%d dia(s)" % days
		return "%d dia(s) %02dh %02dmin %02ds" % [days, rest_hours, minutes, seconds]
	return "%02dh %02dmin %02ds" % [hours, minutes, seconds]

static func _get_remaining_seconds_until_deadline(days_remaining: int) -> int:
	var safe_days := maxi(0, days_remaining)
	if safe_days <= 0:
		return 0
	var hour := 0
	var minute := 0
	var second := 0
	if GameState:
		hour = clampi(int(GameState.current_hour), 0, 23)
		minute = clampi(int(GameState.current_minute), 0, 59)
		second = clampi(int(GameState.current_second), 0, 59)
	var seconds_until_day_close := (24 * 3600) - ((hour * 3600) + (minute * 60) + second)
	if seconds_until_day_close <= 0:
		seconds_until_day_close = 24 * 3600
	return ((safe_days - 1) * 24 * 3600) + seconds_until_day_close

static func _build_private_sale_summary(auction: Dictionary) -> String:
	var status := str(auction.get("status", ""))
	if status == "active":
		return "Venda privada nao transfere automaticamente. O vendedor tem %s para aceitar ou recusar; se o prazo vencer sem aceite, a venda expira sem transferir o ativo." % _format_remaining_clock(int(auction.get("days_remaining", 0)))
	if status == "expired":
		return "Prazo encerrado sem aceite do vendedor. A venda privada expirou e o ativo permaneceu com o dono original."
	return "Venda privada nao transfere automaticamente ao fim do prazo."

static func _humanize(value: String) -> String:
	if value.is_empty():
		return "-"
	return value.replace("_", " ").capitalize()

static func _translate_auction_status(status: String) -> String:
	match status:
		"active":
			return "Ativo"
		"closed":
			return "Fechado"
		"closed_no_bids":
			return "Fechado sem lances"
		"rejected":
			return "Recusado"
		"expired":
			return "Expirado"
		_:
			return status

static func _participant_label(participant_id: String) -> String:
	if participant_id.is_empty():
		return "-"
	if participant_id == "player":
		return "Jogador"
	return participant_id

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	exclusive = true
	unresizable = false
	size = POPUP_SIZE
	min_size = POPUP_SIZE
	title = "Detalhes do leilao"

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.custom_minimum_size = Vector2.ZERO
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("margin_left", 22)
	root.add_theme_constant_override("margin_top", 18)
	root.add_theme_constant_override("margin_right", 22)
	root.add_theme_constant_override("margin_bottom", 18)
	add_child(root)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	root.add_child(column)

	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(header_row)

	var header_col := VBoxContainer.new()
	header_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_col.add_theme_constant_override("separation", 2)
	header_row.add_child(header_col)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, TITLE_FONT_SIZE)
	header_col.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_subtitle_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	header_col.add_child(_subtitle_label)

	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.custom_minimum_size = Vector2(108, 34)
	_UIStyle.style_button(close_button, BODY_FONT_SIZE)
	close_button.pressed.connect(hide)
	header_row.add_child(close_button)

	var separator := HSeparator.new()
	column.add_child(separator)

	var sections := HBoxContainer.new()
	sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sections.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sections.add_theme_constant_override("separation", 12)
	column.add_child(sections)

	_auction_grid = _create_section(sections, "Leilao")
	_asset_grid = _create_section(sections, "Ativo")
	_financial_grid = _create_section(sections, "Previsao financeira")

	_action_row = HBoxContainer.new()
	_action_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action_row.add_theme_constant_override("separation", 8)
	column.add_child(_action_row)

	_bid_button = _create_action_button("Dar lance")
	_bid_button.pressed.connect(_on_bid_pressed)
	_action_row.add_child(_bid_button)

	_finalize_button = _create_action_button("Finalizar leilao")
	_finalize_button.pressed.connect(_on_finalize_pressed)
	_action_row.add_child(_finalize_button)

	_accept_private_sale_button = _create_action_button("Aceitar proposta")
	_accept_private_sale_button.pressed.connect(_on_accept_private_sale_pressed)
	_action_row.add_child(_accept_private_sale_button)

	_reject_private_sale_button = _create_action_button("Recusar proposta")
	_reject_private_sale_button.pressed.connect(_on_reject_private_sale_pressed)
	_action_row.add_child(_reject_private_sale_button)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.custom_minimum_size = Vector2(0, 56)
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT_DIM, SUMMARY_FONT_SIZE)
	column.add_child(_summary_label)

func _create_action_button(button_text: String) -> Button:
	var button := Button.new()
	button.text = button_text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(168, 38)
	_UIStyle.style_button(button, BODY_FONT_SIZE)
	return button

func _create_section(parent: HBoxContainer, title_text: String) -> GridContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(SECTION_MIN_WIDTH, 0)
	panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.92))
	parent.add_child(panel)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var title_label := Label.new()
	title_label.text = title_text
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, SECTION_TITLE_FONT_SIZE)
	column.add_child(title_label)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	return grid

func _fill_grid(grid: GridContainer, rows: Array) -> void:
	for child in grid.get_children():
		child.queue_free()

	for row_value in rows:
		if typeof(row_value) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_value
		var label := Label.new()
		label.text = "%s:" % str(row.get("label", ""))
		label.clip_text = true
		label.custom_minimum_size = Vector2(138, 0)
		_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
		grid.add_child(label)

		var value := Label.new()
		value.text = str(row.get("value", "-"))
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_UIStyle.style_label(value, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
		grid.add_child(value)

func _refresh_action_buttons(auction: Dictionary) -> void:
	if _action_row == null:
		return

	var auction_type: String = str(auction.get("type", "public_land"))
	var auction_status: String = str(auction.get("status", ""))
	var seller_id: String = str(auction.get("seller_id", ""))
	var days_remaining := int(auction.get("days_remaining", 0))
	var is_active := auction_status == "active"
	var is_private_sale := auction_type == "private_sale"
	var seller_is_player := seller_id == "player"
	var has_private_bid := is_private_sale and float(auction.get("current_bid", 0.0)) > 0.0
	var can_player_bid := is_active and not seller_is_player
	var can_finalize := is_active and days_remaining <= 0
	var can_accept_private_sale := is_private_sale and is_active and seller_is_player and has_private_bid and days_remaining > 0
	var can_reject_private_sale := is_private_sale and is_active and seller_is_player and days_remaining > 0

	_bid_button.visible = can_player_bid
	_bid_button.disabled = not can_player_bid
	if can_player_bid:
		_bid_button.text = "Dar lance (%s)" % _money(_get_required_bid(auction))
	else:
		_bid_button.text = "Dar lance"

	_finalize_button.visible = can_finalize
	_finalize_button.disabled = not can_finalize

	_accept_private_sale_button.visible = can_accept_private_sale
	_accept_private_sale_button.disabled = not can_accept_private_sale
	_accept_private_sale_button.text = "Aceitar lance"

	_reject_private_sale_button.visible = can_reject_private_sale
	_reject_private_sale_button.disabled = not can_reject_private_sale
	_reject_private_sale_button.text = "Recusar venda"

	_action_row.visible = (
		_bid_button.visible
		or _finalize_button.visible
		or _accept_private_sale_button.visible
		or _reject_private_sale_button.visible
	)

func _on_auction_timing_event(_data = null) -> void:
	if _auction_id.is_empty() or not visible:
		return
	_refresh_current_auction()

func _on_bid_pressed() -> void:
	if _auction_id.is_empty():
		return
	var auction: Dictionary = GameState.get_auction_state(_auction_id)
	if auction.is_empty():
		hide()
		return
	var bid_amount := _get_required_bid(auction)
	var result: Dictionary = GameState.place_auction_bid(_auction_id, "player", bid_amount)
	if not bool(result.get("ok", false)):
		push_warning("Lance recusado: %s" % str(result.get("reason", "erro desconhecido")))
	else:
		auction_action_completed.emit(_auction_id, result)
	_refresh_current_auction()

func _on_finalize_pressed() -> void:
	if _auction_id.is_empty():
		return
	var result: Dictionary = GameState.finalize_auction(_auction_id)
	if not bool(result.get("ok", false)):
		push_warning("Leilao nao finalizado: %s" % str(result.get("reason", "erro desconhecido")))
	else:
		auction_action_completed.emit(_auction_id, result)
	_refresh_current_auction()

func _on_accept_private_sale_pressed() -> void:
	if _auction_id.is_empty():
		return
	var result: Dictionary = GameState.accept_private_sale_auction(_auction_id)
	if not bool(result.get("ok", false)):
		push_warning("Venda privada nao aceita: %s" % str(result.get("reason", "erro desconhecido")))
	else:
		auction_action_completed.emit(_auction_id, result)
	_refresh_current_auction()

func _on_reject_private_sale_pressed() -> void:
	if _auction_id.is_empty():
		return
	var result: Dictionary = GameState.reject_private_sale_auction(_auction_id)
	if not bool(result.get("ok", false)):
		push_warning("Venda privada nao recusada: %s" % str(result.get("reason", "erro desconhecido")))
	else:
		auction_action_completed.emit(_auction_id, result)
	_refresh_current_auction()

func _refresh_current_auction() -> void:
	var auction: Dictionary = GameState.get_auction_state(_auction_id)
	if auction.is_empty():
		hide()
		return
	show_auction_data(auction)
