extends PanelContainer

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

@onready var cash_label: Label = %CashLabel
@onready var lot_name_label: Label = %LotNameLabel
@onready var price_label: Label = %PriceLabel
@onready var status_label: Label = %StatusLabel
@onready var building_label: Label = %BuildingLabel
@onready var income_label: Label = %IncomeLabel
@onready var action_hint_label: Label = %ActionHintLabel
@onready var buy_button: Button = %BuyButton
@onready var auction_label: Label = %AuctionLabel
@onready var start_auction_button: Button = %StartAuctionButton
@onready var bid_button: Button = %BidButton
@onready var finalize_auction_button: Button = %FinalizeAuctionButton
@onready var fast_track_button: Button = %FastTrackButton
@onready var build_button: Button = %BuildButton
@onready var build_type_option: OptionButton = %BuildTypeOption

var selected_lot: Node = null
var selected_building_type: String = ""

# Metadados de identificação do painel.
var panel_type: String = "IMÓVEL"
var panel_title: String = ""

# Propriedade para o id único do painel
var _panel_id: String = ""

func _ready() -> void:
	_setup_panel_style()
	buy_button.pressed.connect(_on_buy_button_pressed)
	start_auction_button.pressed.connect(_on_start_auction_button_pressed)
	bid_button.pressed.connect(_on_bid_button_pressed)
	finalize_auction_button.pressed.connect(_on_finalize_auction_button_pressed)
	fast_track_button.pressed.connect(_on_fast_track_button_pressed)
	build_button.pressed.connect(_on_build_button_pressed)
	build_type_option.item_selected.connect(_on_build_type_selected)
	EventBus.subscribe("construction_progress_updated", _on_construction_progress_updated)
	_populate_building_types()

func _setup_panel_style() -> void:
	add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.82))

	var labels: Array[Label] = [
		$MarginContainer/VBoxContainer/TitleLabel,
		cash_label,
		lot_name_label,
		price_label,
		status_label,
		building_label,
		income_label,
		auction_label,
		action_hint_label,
		$MarginContainer/VBoxContainer/BuildTypeContainer/BuildTypeLabel
	]
	for label: Label in labels:
		_UIStyle.style_label(label, _UIStyle.PARCHMENT, 13)

	var title_label: Label = $MarginContainer/VBoxContainer/TitleLabel
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, 15)
	var section_labels: Array[Label] = [
		$MarginContainer/VBoxContainer/SectionIdentityLabel,
		$MarginContainer/VBoxContainer/SectionSituationLabel,
		$MarginContainer/VBoxContainer/SectionVocationLabel,
		$MarginContainer/VBoxContainer/SectionActionsLabel
	]
	for section_label: Label in section_labels:
		_UIStyle.style_label(section_label, _UIStyle.GOLD_LIGHT, 12)

	var buttons: Array[Button] = [
		buy_button,
		start_auction_button,
		bid_button,
		finalize_auction_button,
		fast_track_button,
		build_button
	]
	for button: Button in buttons:
		_UIStyle.style_button(button, 12)

	_UIStyle.style_option_button(build_type_option, 12)

func show_lot(lot: Node) -> void:
	selected_lot = lot

	# Atualiza título do painel
	var lot_id: String = str(lot.get("lot_id"))
	var bairro: String = str(lot.get("neighborhood_name"))
	panel_title = "%s [%s]" % [lot_id, bairro]
	_panel_id = "lot_info"

	visible = true
	_refresh()

# Fecha o painel de lote quando o dock/contexto for limpo.
func close_panel() -> void:
	selected_lot = null
	visible = false
	_panel_id = ""
	panel_title = ""

func _populate_building_types() -> void:
	build_type_option.clear()
	var building_ids: PackedStringArray = GameState.get_all_building_ids()

	for building_id in building_ids:
		var building_name: String = GameState.get_building_name(building_id)
		var building_data: Dictionary = GameState.get_building_data(building_id)
		var cost: float = building_data.get("cost", 0.0)
		var display_text: String = "%s (R$ %.2f)" % [building_name, cost]

		build_type_option.add_item(display_text, hash(building_id))

	if build_type_option.item_count > 0:
		selected_building_type = GameState.get_all_building_ids()[0]
		build_type_option.select(0)

func _refresh() -> void:
	cash_label.text = "Caixa: %s" % GameState.get_cash_text()

	if selected_lot == null:
		lot_name_label.text = "Lote: -"
		price_label.text = "Preço: -"
		status_label.text = "Status: -"
		building_label.text = "Construção: -"
		income_label.text = "Vocação: -"
		auction_label.text = "Leilão: -"
		action_hint_label.text = "Ação sugerida: selecione um lote"
		buy_button.disabled = true
		start_auction_button.disabled = true
		bid_button.disabled = true
		finalize_auction_button.disabled = true
		fast_track_button.disabled = true
		build_button.disabled = true
		build_type_option.disabled = true
		return

	var lot_id: String = _get_lot_string("lot_id")
	var price: float = _get_lot_float("price")
	var upt_capacity: int = _get_lot_int("upt_capacity")
	var upt_occupied: int = _get_lot_int("upt_occupied")
	var combined_upt_capacity: int = _get_lot_int("combined_upt_capacity")
	var building_upt_occupied: int = _get_lot_int("building_upt_occupied")
	var status: String = _get_lot_string("status")
	var owner_id: String = _get_lot_string("owner_id")
	var neighborhood_name: String = _get_lot_string("neighborhood_name")
	var location_class: String = _get_lot_string("location_class")
	var regional_vocation: String = _get_lot_string("regional_vocation")
	var zone: String = _get_lot_string("zone")
	var lot_type_id: String = _get_lot_string("lot_type_id")
	var building_text: String = "Nenhuma"
	var visual_state_text: String = _translate_visual_state(_get_lot_string("visual_state"))
	var active_construction: bool = status == "under_construction"
	var construction_days_total: int = _get_lot_int("construction_days_total")
	var construction_days_remaining: int = _get_lot_int("construction_days_remaining")

	if selected_lot.has_method("get_building_text"):
		building_text = selected_lot.get_building_text()
	if selected_lot.has_method("get_visual_state_text"):
		visual_state_text = selected_lot.get_visual_state_text()

	var display_upt_capacity: int = combined_upt_capacity if combined_upt_capacity > upt_capacity else upt_capacity
	var display_upt_occupied: int = building_upt_occupied if building_upt_occupied > upt_occupied else upt_occupied
	lot_name_label.text = "Lote: %s\nBairro: %s" % [lot_id, neighborhood_name]
	price_label.text = "Preço: R$ %.2f\nClasse: %s\nUPT: %d/%d" % [price, location_class, display_upt_occupied, display_upt_capacity]
	status_label.text = "Status: %s\nVisual: %s\nDono: %s\nTipo: %s" % [_translate_status(status), visual_state_text, _translate_owner(owner_id), lot_type_id]
	building_label.text = "Construção: %s" % building_text
	if active_construction:
		var construction_progress: int = _get_construction_progress_percent(construction_days_total, construction_days_remaining)
		building_label.text = "Construção: %s\nObra: %d%% | %d dias restantes" % [
			building_text,
			construction_progress,
			maxi(0, construction_days_remaining)
		]

	var can_build_lot: bool = false

	if selected_lot.has_method("can_build"):
		can_build_lot = bool(selected_lot.can_build())

	build_type_option.disabled = not can_build_lot

	var building_data: Dictionary = GameState.get_building_data(selected_building_type)
	var building_cost: float = building_data.get("cost", 0.0)
	var building_upt_cost: int = int(building_data.get("upt_cost", 0))
	var revenue: float = _get_lot_float("monthly_revenue", building_data.get("monthly_revenue", 0.0))
	var monthly_cost: float = _get_lot_float("monthly_cost", building_data.get("monthly_cost", 0.0))
	var monthly_property_tax: float = _get_lot_float("monthly_property_tax", building_data.get("monthly_property_tax", 0.0))
	var total_monthly_cost := monthly_cost + monthly_property_tax
	var income: float = _get_lot_float("monthly_income", building_data.get("monthly_income", 0.0))
	var building_name: String = building_data.get("name", "Desconhecido")
	var lot_group_preview: Dictionary = {}
	if can_build_lot:
		lot_group_preview = GameState.get_building_lot_group_preview(lot_id, selected_building_type)

	income_label.text = "Vocação: %s\nZona: %s\nBruto: R$ %.2f\nCusto: R$ %.2f\nLíquido: R$ %.2f/mês" % [
		regional_vocation,
		zone,
		revenue,
		total_monthly_cost,
		income
	]
	if status == "blocked":
		income_label.text = "Vocação: %s\nZona: %s\nÁrea aguardando liberação do Império" % [regional_vocation, zone]
	elif building_text == "Nenhuma":
		income_label.text = "Vocação: %s\nZona: %s" % [regional_vocation, zone]
	build_button.text = "Construir %s\nR$ %.2f" % [building_name, building_cost]
	if can_build_lot and not bool(lot_group_preview.get("ok", false)):
		build_button.text = "%s exige %d UPT" % [building_name, building_upt_cost]
	var preview_lot_ids: Array = lot_group_preview.get("lot_ids", [])
	if preview_lot_ids.size() > 1:
		build_button.text = "Construir %s\n%d lotes | R$ %.2f" % [
			building_name,
			preview_lot_ids.size(),
			building_cost
		]

	build_button.disabled = not can_build_lot or not GameState.can_afford(building_cost) or not bool(lot_group_preview.get("ok", building_upt_cost <= upt_capacity))
	build_button.visible = not active_construction

	var fast_track_quote: Dictionary = {}
	if active_construction:
		fast_track_quote = GameState.get_construction_fast_track_quote(lot_id)
	if active_construction and bool(fast_track_quote.get("ok", false)):
		var fast_track_cost := float(fast_track_quote.get("cost", 0.0))
		fast_track_button.text = "Acelerar obra\n-%d dias | R$ %.2f" % [
			int(fast_track_quote.get("reduced_days", 0)),
			fast_track_cost
		]
		fast_track_button.disabled = not GameState.can_afford(fast_track_cost)
	else:
		fast_track_button.text = "Acelerar obra"
		fast_track_button.disabled = true
	fast_track_button.visible = active_construction

	buy_button.disabled = status != "available"
	var auction: Dictionary = GameState.get_active_auction_for_lot(lot_id)
	var has_active_auction: bool = not auction.is_empty()
	if has_active_auction:
		var current_bid := float(auction.get("current_bid", 0.0))
		var minimum_bid := float(auction.get("minimum_bid", 0.0))
		var highest_bidder := str(auction.get("highest_bidder_id", ""))
		var days_remaining := int(auction.get("days_remaining", 0))
		auction_label.text = "Leilão: R$ %.2f | Mínimo: R$ %.2f | Líder: %s | %d dias" % [
			current_bid,
			minimum_bid,
			_translate_owner(highest_bidder),
			days_remaining
		]
	else:
		auction_label.text = "Leilão: sem leilão ativo"

	start_auction_button.disabled = status != "available"
	bid_button.disabled = not has_active_auction
	finalize_auction_button.disabled = not has_active_auction
	action_hint_label.text = "Ação sugerida: %s" % _get_action_hint(status, has_active_auction, can_build_lot, building_text)

func _translate_status(status: String) -> String:
	match status:
		"available":
			return "Disponível"
		"owned":
			return "Comprado"
		"blocked":
			return "Bloqueado"
		"in_auction":
			return "Em leilão"
		"under_construction":
			return "Obra em andamento"
		_:
			return status

func _get_lot_string(key: String, fallback: String = "") -> String:
	if selected_lot == null:
		return fallback
	var value: Variant = selected_lot.get(key)
	if value == null:
		return fallback
	return str(value)

func _get_lot_int(key: String, fallback: int = 0) -> int:
	if selected_lot == null:
		return fallback
	var value: Variant = selected_lot.get(key)
	if value == null:
		return fallback
	return int(value)

func _get_lot_float(key: String, fallback: float = 0.0) -> float:
	if selected_lot == null:
		return fallback
	var value: Variant = selected_lot.get(key)
	if value == null:
		return fallback
	return float(value)

func _get_construction_progress_percent(total_days: int, remaining_days: int) -> int:
	if total_days <= 0:
		return 0
	var elapsed_days: int = clamp(total_days - remaining_days, 0, total_days)
	return int(round(float(elapsed_days) / float(total_days) * 100.0))

func _translate_visual_state(visual_state: String) -> String:
	match visual_state:
		"terreno_vazio":
			return "Terreno vazio"
		"obra_em_andamento":
			return "Obra em andamento"
		"ativo_concluido":
			return "Ativo concluído"
		"premium_reformado":
			return "Premium/reformado"
		"degradado_abandonado":
			return "Degradado/abandonado"
		"em_leilao_publico", "em_leilao_privado", "em_leilao_forcado", "em_leilao_concessao":
			return "Em leilão"
		"em_leilao_privado_aguardando_vendedor":
			return "Aguardando vendedor"
		"interditado":
			return "Interditado"
		"em_recuperacao":
			return "Em recuperação"
		"bloqueado":
			return "Bloqueado"
		_:
			return visual_state

func _translate_owner(owner_id: String) -> String:
	if owner_id.is_empty():
		return "Império"
	if owner_id == "player":
		return "Jogador"
	return owner_id

func _get_action_hint(status: String, has_active_auction: bool, can_build_lot: bool, building_text: String) -> String:
	if has_active_auction:
		return "avaliar lance ou finalizar leilão"
	if status == "available":
		return "comparar preço e comprar ou abrir leilão"
	if can_build_lot and building_text == "Nenhuma":
		return "escolher construção compatível"
	if status == "owned":
		return "acompanhar renda e ocupação"
	if status == "blocked":
		return "aguardar liberação"
	return "acompanhar situação do lote"

func _on_buy_button_pressed() -> void:
	if selected_lot == null:
		return

	if not selected_lot.has_method("is_available") or not selected_lot.is_available():
		print("Compra bloqueada: terreno não está disponível.")
		_refresh()
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var result: Dictionary = GameState.purchase_lot(lot_id)
	if not bool(result.get("ok", false)):
		print("Compra recusada: %s" % str(result.get("reason", "erro desconhecido")))
		_refresh()
		return

	if selected_lot.has_method("apply_lot_state"):
		selected_lot.apply_lot_state(result.get("lot", {}))
	if selected_lot.has_method("refresh_visual_from_state"):
		selected_lot.refresh_visual_from_state(true)

	print("Terreno comprado: " + selected_lot.get_summary())
	print("Caixa restante: %s" % GameState.get_cash_text())
	print("Patrimônio líquido: %s" % GameState.get_net_worth_text())

	_refresh()

func _on_start_auction_button_pressed() -> void:
	if selected_lot == null:
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var result: Dictionary = GameState.start_public_land_auction(lot_id)
	if not bool(result.get("ok", false)):
		print("Leilão não iniciado: %s" % str(result.get("reason", "erro desconhecido")))
		_refresh()
		return

	if selected_lot.has_method("apply_lot_state"):
		selected_lot.apply_lot_state(result.get("lot", {}))
	if selected_lot.has_method("refresh_visual_from_state"):
		selected_lot.refresh_visual_from_state(true)

	var auction: Dictionary = result.get("auction", {})
	print("Leilão público aberto para %s: %s" % [lot_id, str(auction.get("id", ""))])
	_process_npc_bids(str(auction.get("id", "")))
	_refresh()

func _on_bid_button_pressed() -> void:
	if selected_lot == null:
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var auction: Dictionary = GameState.get_active_auction_for_lot(lot_id)
	if auction.is_empty():
		print("Lance bloqueado: não há leilão ativo.")
		_refresh()
		return

	var current_bid := float(auction.get("current_bid", 0.0))
	var minimum_bid := float(auction.get("minimum_bid", 0.0))
	var bid_amount: float = max(minimum_bid, current_bid + 1.0)
	var result: Dictionary = GameState.place_auction_bid(str(auction.get("id", "")), "player", bid_amount)
	if not bool(result.get("ok", false)):
		print("Lance recusado: %s" % str(result.get("reason", "erro desconhecido")))
		_refresh()
		return

	print("Lance registrado em %s: R$ %.2f" % [lot_id, bid_amount])
	_process_npc_bids(str(auction.get("id", "")))
	_refresh()

func _on_finalize_auction_button_pressed() -> void:
	if selected_lot == null:
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var auction: Dictionary = GameState.get_active_auction_for_lot(lot_id)
	if auction.is_empty():
		print("Finalização bloqueada: não há leilão ativo.")
		_refresh()
		return

	var result: Dictionary = GameState.finalize_auction(str(auction.get("id", "")))
	if not bool(result.get("ok", false)):
		print("Leilão não finalizado: %s" % str(result.get("reason", "erro desconhecido")))
		_refresh()
		return

	if selected_lot.has_method("apply_lot_state"):
		selected_lot.apply_lot_state(result.get("lot", {}))
	if selected_lot.has_method("refresh_visual_from_state"):
		selected_lot.refresh_visual_from_state(true)

	print("Leilão finalizado para %s." % lot_id)
	_refresh()

func _process_npc_bids(auction_id: String) -> void:
	var npc_result: Dictionary = GameState.process_npc_auction_bids(auction_id)
	if not bool(npc_result.get("ok", false)):
		return

	var bids: Array = npc_result.get("bids", [])
	for bid in bids:
		if typeof(bid) != TYPE_DICTIONARY:
			continue
		print("NPC cobriu lance: %s por R$ %.2f" % [
			str(bid.get("name", bid.get("participant_id", ""))),
			float(bid.get("amount", 0.0))
		])

func _on_build_button_pressed() -> void:
	if selected_lot == null:
		return

	if not selected_lot.has_method("can_build") or not selected_lot.can_build():
		print("Construção bloqueada: lote indisponível para construir.")
		_refresh()
		return

	var building_data: Dictionary = GameState.get_building_data(selected_building_type)
	var cost: float = building_data.get("cost", 0.0)
	var market_value: float = building_data.get("market_value", cost)
	var building_name: String = building_data.get("name", "Desconhecido")
	var lot_id := str(selected_lot.get("lot_id"))
	var result: Dictionary = GameState.start_construction_on_lot(lot_id, selected_building_type)
	if not bool(result.get("ok", false)):
		print("Construção recusada: %s" % str(result.get("reason", "erro desconhecido")))
		_refresh()
		return

	if selected_lot.has_method("apply_lot_state"):
		selected_lot.apply_lot_state(result.get("lot", {}))
	if selected_lot.has_method("refresh_visual_from_state"):
		selected_lot.refresh_visual_from_state(true)

	print("Obra iniciada em %s: %s" % [selected_lot.get("lot_id"), building_name])
	print("Custo da obra: R$ %.2f" % float(result.get("cost", 0.0)))
	print("Prazo da obra: %d dias" % int(result.get("construction_days", 0)))
	print("Valor de mercado estimado: R$ %.2f" % market_value)

	_refresh()

func _on_fast_track_button_pressed() -> void:
	if selected_lot == null:
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var result: Dictionary = GameState.fast_track_construction_on_lot(lot_id)
	if not bool(result.get("ok", false)):
		print("Aceleração recusada: %s" % str(result.get("reason", "erro desconhecido")))
		_refresh()
		return

	if selected_lot.has_method("apply_lot_state"):
		selected_lot.apply_lot_state(result.get("lot", {}))
	if selected_lot.has_method("refresh_visual_from_state"):
		selected_lot.refresh_visual_from_state(true)

	print("Obra acelerada em %s: -%d dias por R$ %.2f" % [
		lot_id,
		int(result.get("reduced_days", 0)),
		float(result.get("cost", 0.0))
	])
	_refresh()

func _on_build_type_selected(index: int) -> void:
	var building_ids: PackedStringArray = GameState.get_all_building_ids()

	if index >= 0 and index < building_ids.size():
		selected_building_type = building_ids[index]
		_refresh()

func _on_construction_progress_updated(_data: Dictionary) -> void:
	if selected_lot != null:
		_refresh()

# Método de compatibilidade para abertura direta por testes ou containers.
func show_panel() -> void:
	visible = true
	if selected_lot != null:
		_refresh()
