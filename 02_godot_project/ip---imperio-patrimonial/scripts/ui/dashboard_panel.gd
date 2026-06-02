## DashboardPanel — Resumo operacional do jogador.
##
## Primeira tela do 22A. Consolida o que o backend ja sabe em uma leitura unica:
## financas, contas, carteira, leiloes, NPCs, regioes, credito, profissionais,
## governanca, Gazeta e eventos.

extends PanelContainer
class_name DashboardPanel

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const _BaseVM = preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")

const PANEL_WIDTH: int = 580
const PANEL_HEIGHT: int = 620

var panel_type: String = "DASHBOARD"
var panel_title: String = "Resumo"

var _content: GridContainer = null
var _scroll_container: ScrollContainer = null
var _summary_label: Label = null
var _updated_label: Label = null
var _metric_labels: Dictionary = {}

func _ready() -> void:
	custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.76))
	_build_ui()
	_subscribe_events()
	refresh()
	resized.connect(_update_dashboard_grid_columns)

func _exit_tree() -> void:
	_unsubscribe_events()

func refresh() -> void:
	if _content == null:
		return
	_metric_labels.clear()
	for child: Node in _content.get_children():
		child.queue_free()

	var data: Dictionary = _collect_dashboard_data()
	_summary_label.text = "%s | Nivel %s | %d ativos | %d NPCs ativos" % [
		str(data.get("date", "-")),
		str(data.get("level_name", "-")),
		int(data.get("asset_count", 0)),
		int(data.get("active_npc_count", 0)),
	]
	_updated_label.text = "Dados lidos do GameState, EventBus, Gazeta, bancos, profissionais, leiloes e mapa."

	_add_section_finance(data)
	_add_section_operations(data)
	_add_section_city(data)
	_add_section_competition(data)
	_add_section_backend_coverage(data)

func set_context(_context: Dictionary) -> void:
	refresh()

func apply_context(_context: Dictionary) -> void:
	refresh()

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var title := Label.new()
	title.text = "Dashboard Patrimonial"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_UIStyle.style_label(title, _UIStyle.GOLD_LIGHT, 18)
	root.add_child(title)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, 12)
	root.add_child(_summary_label)

	_scroll_container = ScrollContainer.new()
	_scroll_container.custom_minimum_size = Vector2(0, 470)
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_scroll_container)

	_content = GridContainer.new()
	_content.columns = 2
	_content.add_theme_constant_override("separation", 8)
	_scroll_container.add_child(_content)

	_updated_label = Label.new()
	_updated_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_updated_label, _UIStyle.PARCHMENT_DIM, 11)
	root.add_child(_updated_label)
	_update_dashboard_grid_columns()

func _add_nav_button(parent: GridContainer, text: String, panel_id: String, dock_id: String) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(68, 28)
	button.pressed.connect(_on_nav_pressed.bind(panel_id, dock_id))
	_UIStyle.style_button(button, 11)
	parent.add_child(button)

func _on_nav_pressed(panel_id: String, dock_id: String) -> void:
	if UIManager == null:
		return
	if dock_id == "left":
		UIManager.open_left_panel(panel_id)
	elif dock_id == "right":
		UIManager.open_right_panel(panel_id)

func _collect_dashboard_data() -> Dictionary:
	var player: Dictionary = {}
	if GameState != null and GameState.has_method("get_player_participant_snapshot"):
		player = GameState.get_player_participant_snapshot()
	var financial: Dictionary = {}
	if GameState != null and GameState.has_method("get_player_complete_financial_summary"):
		financial = GameState.get_player_complete_financial_summary()
	elif GameState != null and GameState.has_method("get_player_financial_summary"):
		financial = GameState.get_player_financial_summary()

	var assets: Array = player.get("assets", [])
	var pending_total: Dictionary = GameState.get_player_pending_bills_total() if GameState != null else {}
	var loans: Array = GameState.get_player_active_loans() if GameState != null and GameState.has_method("get_player_active_loans") else []
	var professionals: Array = GameState.get_player_professionals() if GameState != null and GameState.has_method("get_player_professionals") else []
	var available_professionals: Array = GameState.get_available_professionals() if GameState != null and GameState.has_method("get_available_professionals") else []
	var npcs: Array = GameState.get_npc_participants_snapshot() if GameState != null else []
	var auctions: Dictionary = GameState.get_auctions_snapshot() if GameState != null else {}
	var region_upt_summaries: Dictionary = GameState.get_all_region_upt_summaries() if GameState != null and GameState.has_method("get_all_region_upt_summaries") else {}
	var map_upt: Dictionary = GameState.get_map_upt_summary() if GameState != null and GameState.has_method("get_map_upt_summary") else {}
	var event_history: Array = EventBus.get_event_history() if EventBus != null and EventBus.has_method("get_event_history") else []
	var news: Array = Gazeta.get_news_snapshot() if has_node("/root/Gazeta") else []
	var limits: Dictionary = GameState.get_player_operational_limits() if GameState != null else {}

	var active_auctions: int = 0
	var player_bids: int = 0
	for auction_key: String in auctions.keys():
		var auction: Dictionary = auctions.get(auction_key, {})
		if str(auction.get("status", "")) == "active":
			active_auctions += 1
		if str(auction.get("highest_bidder_id", "")) == "player":
			player_bids += 1

	var active_npcs: int = 0
	var top_npc_name: String = "-"
	var top_npc_worth: float = -1.0
	for npc_value in npcs:
		if typeof(npc_value) != TYPE_DICTIONARY:
			continue
		var npc: Dictionary = npc_value
		if bool(npc.get("is_active", true)):
			active_npcs += 1
		var worth: float = float(npc.get("net_worth", 0.0))
		if worth > top_npc_worth:
			top_npc_worth = worth
			top_npc_name = str(npc.get("name", npc.get("id", "NPC")))

	var legal_state: String = str(player.get("legal_state", "regular"))
	var reputation: Dictionary = player.get("reputation", {})
	var average_reputation: float = _average_reputation(reputation)

	return {
		"date": GameState.get_game_date_text() if GameState != null else "-",
		"cash": float(financial.get("cash", player.get("cash", 0.0))),
		"net_worth": float(financial.get("net_worth", player.get("net_worth", 0.0))),
		"gross_revenue": float(financial.get("gross_monthly_revenue", 0.0)),
		"monthly_costs": float(financial.get("monthly_costs", 0.0)),
		"monthly_income": float(financial.get("monthly_income", player.get("monthly_income", 0.0))),
		"asset_value": float(financial.get("asset_value", 0.0)),
		"total_debt": float(financial.get("total_debt", 0.0)),
		"credit_score": float(financial.get("credit_score", 0.0)),
		"loan_count": loans.size(),
		"pending_bills": int(pending_total.get("count_unpaid", 0)),
		"pending_bills_total": float(pending_total.get("total_unpaid", 0.0)),
		"asset_count": assets.size(),
		"professional_count": professionals.size(),
		"available_professional_count": available_professionals.size(),
		"legal_state": legal_state,
		"average_reputation": average_reputation,
		"active_auctions": active_auctions,
		"player_bids": player_bids,
		"purchase_auction_limit": int(limits.get("active_purchase_auctions", 0)),
		"sale_auction_limit": int(limits.get("active_sale_auctions", 0)),
		"stock_limit": int(limits.get("stock_quantity", 0)),
		"concession_limit": int(limits.get("concessions", 0)),
		"region_count": _count_released_regions(region_upt_summaries),
		"region_total_count": region_upt_summaries.size(),
		"map_upt_occupied": int(map_upt.get("occupied_upt", map_upt.get("upt_occupied", 0))),
		"map_upt_capacity": int(map_upt.get("total_upt", map_upt.get("upt_capacity", 0))),
		"active_npc_count": active_npcs,
		"npc_count": npcs.size(),
		"top_npc": top_npc_name,
		"top_npc_worth": top_npc_worth,
		"news_count": news.size(),
		"event_count": event_history.size(),
		"level_name": GameState.get_player_level_name() if GameState != null else "-",
		"building_type_count": GameState.get_all_building_ids().size() if GameState != null else 0,
		"stock_type_count": GameState.get_all_stock_tickers().size() if GameState != null else 0,
		"neighborhood_count": GameState.get_all_neighborhood_ids().size() if GameState != null else 0,
	}

func _count_released_regions(region_upt_summaries: Dictionary) -> int:
	var count := 0
	for summary_value in region_upt_summaries.values():
		if typeof(summary_value) != TYPE_DICTIONARY:
			continue
		var summary: Dictionary = summary_value
		if int(summary.get("available_lots", 0)) + int(summary.get("owned_lots", 0)) > 0:
			count += 1
	return count

func _add_section_finance(data: Dictionary) -> void:
	var box := _add_section("Financeiro e credito")
	var credit_score: float = float(data.get("credit_score", 0.0))
	var monthly_income: float = float(data.get("monthly_income", 0.0))
	_add_metric(box, "Caixa", _BaseVM.format_money(float(data.get("cash", 0.0))), _UIStyle.PARCHMENT)
	_add_metric(box, "Patrimonio", _BaseVM.format_money(float(data.get("net_worth", 0.0))), _UIStyle.PARCHMENT)
	_add_metric(box, "Receita bruta", _BaseVM.format_money(float(data.get("gross_revenue", 0.0))), _UIStyle.GREEN)
	_add_metric(box, "Custos mensais", _BaseVM.format_money(float(data.get("monthly_costs", 0.0))), _UIStyle.RED)
	_add_metric(box, "Resultado mensal", _BaseVM.format_money(monthly_income), _color_for_number(monthly_income))
	_add_metric(box, "Divida ativa", _BaseVM.format_money(float(data.get("total_debt", 0.0))), _UIStyle.RED if float(data.get("total_debt", 0.0)) > 0.0 else _UIStyle.PARCHMENT_DIM)
	_add_metric(box, "Contratos", "%d ativo(s)" % int(data.get("loan_count", 0)), _UIStyle.PARCHMENT)
	_add_metric(box, "Score de credito", "%.0f | %s" % [credit_score, _score_status(credit_score)], _color_for_score(credit_score))
	_add_action_line(box, "Ação sugerida", _finance_action(monthly_income, credit_score))

func _add_section_operations(data: Dictionary) -> void:
	var box := _add_section("Operacao, contas e limites")
	var pending_bills: int = int(data.get("pending_bills", 0))
	var pending_total: float = float(data.get("pending_bills_total", 0.0))
	var legal_state: String = str(data.get("legal_state", "regular"))
	var reputation_average: float = float(data.get("average_reputation", 0.0))
	_add_metric(box, "Contas pendentes", "%d | %s" % [pending_bills, _BaseVM.format_money(pending_total)], _UIStyle.RED if pending_bills > 0 else _UIStyle.GREEN)
	_add_metric(box, "Status contas", "Sem pendencias" if pending_bills == 0 else "Pagar pendencias", _UIStyle.GREEN if pending_bills == 0 else _UIStyle.RED)
	_add_metric(box, "Ativos na carteira", "%d" % int(data.get("asset_count", 0)), _UIStyle.PARCHMENT)
	_add_metric(box, "Profissionais", "%d contratados | %d disponiveis" % [int(data.get("professional_count", 0)), int(data.get("available_professional_count", 0))], _UIStyle.PARCHMENT)
	_add_metric(box, "Estado legal", "%s | %s" % [legal_state.capitalize(), _legal_status_hint(legal_state)], _color_for_legal(legal_state))
	_add_metric(box, "Reputacao media", "%.0f | %s" % [reputation_average, _score_status(reputation_average)], _color_for_score(reputation_average))
	_add_metric(box, "Leiloes compra/venda", "%d / %d" % [int(data.get("purchase_auction_limit", 0)), int(data.get("sale_auction_limit", 0))], _UIStyle.PARCHMENT)
	_add_metric(box, "Papeis e concessoes", "%d papeis | %d concessoes" % [int(data.get("stock_limit", 0)), int(data.get("concession_limit", 0))], _UIStyle.PARCHMENT)
	_add_action_line(box, "Ação sugerida", _operations_action(pending_bills, legal_state, reputation_average))

func _add_section_city(data: Dictionary) -> void:
	var box := _add_section("Cidade, mapa e demanda")
	_add_metric(box, "Regioes monitoradas", "%02d/%02d" % [int(data.get("region_count", 0)), int(data.get("region_total_count", data.get("neighborhood_count", 0)))], _UIStyle.PARCHMENT)
	_add_metric(box, "UPT ocupada", "%d / %d" % [int(data.get("map_upt_occupied", 0)), int(data.get("map_upt_capacity", 0))], _UIStyle.PARCHMENT)
	_add_metric(box, "Catalogo de ativos", "%d tipos" % int(data.get("building_type_count", 0)), _UIStyle.PARCHMENT)
	_add_metric(box, "Bairros liberados", "%02d/%02d" % [int(data.get("region_count", 0)), int(data.get("region_total_count", data.get("neighborhood_count", 0)))], _UIStyle.PARCHMENT)
	_add_metric(box, "Investimentos listados", "%d papeis" % int(data.get("stock_type_count", 0)), _UIStyle.PARCHMENT)

func _add_section_competition(data: Dictionary) -> void:
	var box := _add_section("Concorrencia, leiloes e mundo")
	var active_auctions: int = int(data.get("active_auctions", 0))
	var player_bids: int = int(data.get("player_bids", 0))
	_add_metric(box, "Leiloes ativos", "%d | seus lances lideres: %d" % [active_auctions, player_bids], _UIStyle.GOLD_LIGHT if active_auctions > 0 else _UIStyle.PARCHMENT_DIM)
	_add_metric(box, "NPCs ativos", "%d / %d" % [int(data.get("active_npc_count", 0)), int(data.get("npc_count", 0))], _UIStyle.PARCHMENT)
	_add_metric(box, "Lider NPC", "%s | %s" % [str(data.get("top_npc", "-")), _BaseVM.format_money_short(float(data.get("top_npc_worth", 0.0)))], _UIStyle.PARCHMENT)
	_add_metric(box, "Gazeta", "%d noticias" % int(data.get("news_count", 0)), _UIStyle.PARCHMENT)
	_add_metric(box, "Eventos registrados", "%d" % int(data.get("event_count", 0)), _UIStyle.PARCHMENT)
	_add_action_line(box, "Ação sugerida", "Procurar oportunidades" if active_auctions == 0 else "Comparar lances ativos")

func _add_section_backend_coverage(data: Dictionary) -> void:
	var box := _add_section("Cobertura front do backend")
	_add_status_line(box, "Bancos/credito", "Visivel no dashboard; falta painel dedicado", int(data.get("loan_count", 0)) > 0 or float(data.get("credit_score", 0.0)) >= 0.0)
	_add_status_line(box, "Profissionais", "Visivel no dashboard; falta tela de contratar/demitir", int(data.get("available_professional_count", 0)) > 0)
	_add_status_line(box, "Governanca", "Estado legal e reputacao visiveis; falta painel dedicado", true)
	_add_status_line(box, "Investimentos", "Limite e catalogo visiveis; falta carteira de papeis", int(data.get("stock_type_count", 0)) > 0)
	_add_status_line(box, "Utilidades/concessoes", "Limite visivel; operacao ainda parcial", int(data.get("concession_limit", 0)) >= 0)

func _add_section(title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.58))
	panel.custom_minimum_size = Vector2(265, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_content.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 7)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)

	var header := Label.new()
	header.text = title
	_UIStyle.style_label(header, _UIStyle.GOLD_LIGHT, 13)
	box.add_child(header)
	return box

func _add_metric(parent: VBoxContainer, label_text: String, value_text: String, value_color: Color) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(122, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, 12)
	row.add_child(label)

	var value := Label.new()
	value.text = value_text
	value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_label(value, value_color, 12)
	row.add_child(value)
	_metric_labels[label_text] = value

func _add_status_line(parent: VBoxContainer, label_text: String, value_text: String, available: bool) -> void:
	_add_metric(parent, label_text, value_text, _UIStyle.GREEN if available else _UIStyle.RED)

func _add_action_line(parent: VBoxContainer, label_text: String, value_text: String) -> void:
	_add_metric(parent, label_text, value_text, _UIStyle.BLUE)

func _update_dashboard_grid_columns() -> void:
	if _content == null:
		return
	var available_width: float = size.x
	if _scroll_container != null and _scroll_container.size.x > 0.0:
		available_width = _scroll_container.size.x
	if available_width >= 760.0:
		_content.columns = 3
	elif available_width >= 420.0:
		_content.columns = 2
	else:
		_content.columns = 1

func _subscribe_events() -> void:
	var events: Array[String] = [
		EventCatalog.DAY_ENDED,
		EventCatalog.MONTH_PROCESSED,
		EventCatalog.BILLS_PAID,
		EventCatalog.PENDING_BILLS_GENERATED,
		EventCatalog.LOT_PURCHASED,
		EventCatalog.BUILDING_CONSTRUCTED,
		EventCatalog.PUBLIC_LAND_AUCTION_STARTED,
		EventCatalog.AUCTION_BID_PLACED,
		EventCatalog.AUCTION_FINALIZED,
		EventCatalog.REGIONAL_POPULATION_UPDATED,
		EventCatalog.ASSET_REVENUES_RECALCULATED,
		EventCatalog.NPC_SIMPLE_ACTIONS_PROCESSED,
		EventCatalog.GAZETA_NEWS_PUBLISHED,
		EventCatalog.GOVERNANCE_FINE_APPLIED,
		EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED,
		EventCatalog.PROFESSIONAL_HIRED,
		EventCatalog.PROFESSIONAL_FIRED,
		EventCatalog.LOAN_GRANTED,
		EventCatalog.FINANCING_GRANTED,
		EventCatalog.LOAN_INSTALLMENT_PAID,
		EventCatalog.LOAN_INSTALLMENT_MISSED,
		EventCatalog.MONTHLY_COLLECTION_PROCESSED,
	]
	for event_name: String in events:
		EventBus.subscribe(event_name, _on_refresh_event)

func _unsubscribe_events() -> void:
	var events: Array[String] = [
		EventCatalog.DAY_ENDED,
		EventCatalog.MONTH_PROCESSED,
		EventCatalog.BILLS_PAID,
		EventCatalog.PENDING_BILLS_GENERATED,
		EventCatalog.LOT_PURCHASED,
		EventCatalog.BUILDING_CONSTRUCTED,
		EventCatalog.PUBLIC_LAND_AUCTION_STARTED,
		EventCatalog.AUCTION_BID_PLACED,
		EventCatalog.AUCTION_FINALIZED,
		EventCatalog.REGIONAL_POPULATION_UPDATED,
		EventCatalog.ASSET_REVENUES_RECALCULATED,
		EventCatalog.NPC_SIMPLE_ACTIONS_PROCESSED,
		EventCatalog.GAZETA_NEWS_PUBLISHED,
		EventCatalog.GOVERNANCE_FINE_APPLIED,
		EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED,
		EventCatalog.PROFESSIONAL_HIRED,
		EventCatalog.PROFESSIONAL_FIRED,
		EventCatalog.LOAN_GRANTED,
		EventCatalog.FINANCING_GRANTED,
		EventCatalog.LOAN_INSTALLMENT_PAID,
		EventCatalog.LOAN_INSTALLMENT_MISSED,
		EventCatalog.MONTHLY_COLLECTION_PROCESSED,
	]
	for event_name: String in events:
		EventBus.unsubscribe(event_name, _on_refresh_event)

func _on_refresh_event(data: Variant) -> void:
	if _is_single_bill_payment(data):
		return
	refresh()

func _is_single_bill_payment(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	return str((data as Dictionary).get("payment_mode", "")) == "single"

func _average_reputation(reputation: Dictionary) -> float:
	if reputation.is_empty():
		return 0.0
	var total: float = 0.0
	var count: int = 0
	for key: String in reputation.keys():
		total += float(reputation.get(key, 0.0))
		count += 1
	if count == 0:
		return 0.0
	return total / float(count)

func _color_for_number(value: float) -> Color:
	return _UIStyle.GREEN if value >= 0.0 else _UIStyle.RED

func _color_for_score(value: float) -> Color:
	if value >= 70.0:
		return _UIStyle.GREEN
	if value >= 35.0:
		return _UIStyle.GOLD_LIGHT
	return _UIStyle.RED

func _score_status(value: float) -> String:
	if value >= 70.0:
		return "bom"
	if value >= 35.0:
		return "atenção"
	if value <= 0.0:
		return "neutro"
	return "baixo"

func _legal_status_hint(legal_state: String) -> String:
	match legal_state:
		"regular":
			return "ok"
		"notificado":
			return "atenção"
		"restrito", "bloqueado", "inadimplente":
			return "risco"
		_:
			return "verificar"

func _finance_action(monthly_income: float, credit_score: float) -> String:
	if monthly_income < 0.0:
		return "reduzir custos"
	if credit_score < 35.0 and credit_score > 0.0:
		return "preservar caixa"
	return "acompanhar fluxo"

func _operations_action(pending_bills: int, legal_state: String, reputation_average: float) -> String:
	if pending_bills > 0:
		return "abrir Contas"
	if legal_state != "regular":
		return "abrir Gov."
	if reputation_average < 35.0 and reputation_average > 0.0:
		return "melhorar reputação"
	return "sem urgência"

func _color_for_legal(legal_state: String) -> Color:
	match legal_state:
		"regular":
			return _UIStyle.GREEN
		"notificado":
			return _UIStyle.GOLD_LIGHT
		"restrito", "bloqueado", "inadimplente":
			return _UIStyle.RED
		_:
			return _UIStyle.PARCHMENT
