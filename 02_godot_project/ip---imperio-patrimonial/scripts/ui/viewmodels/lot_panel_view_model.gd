## LotPanelViewModel — ViewModel do Painel de Lote
##
## Transforma dados crus do lote + GameState em um Dictionary
## pronto para o LotInfoPanel renderizar.
##
## Uso:
##   var vm := LotPanelViewModel.build(lot_data, building_types)
##   %LotNameLabel.text = vm.title
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name LotPanelViewModel

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói os dados prontos para o LotInfoPanel.
##
## [param lot_data] Dictionary com dados crus do lote.
##   Ex: { "lot_id": "Lot_00_00", "price": 68422.0, "status": "available", ... }
## [param building_data] Dictionary com dados do tipo de construção selecionado.
##   Ex: { "name": "Casa Simples", "cost": 30000.0, "monthly_revenue": 500.0, ... }
## [param lot_node_data] Dictionary com dados obtidos via métodos do nó lote.
##   Ex: { "building_text": "...", "visual_state_text": "...", "can_build": true, ... }
## [param player_data] Dictionary com dados financeiros do jogador.
##   Ex: { "cash_text": "R$ 250.000,00", "can_afford": true, "cash": 250000.0, ... }
## [param auction_data] Dictionary com dados do leilão ativo (se houver).
##
## [return] Dictionary formatado para o painel:
##   {
##     "title": String,
##     "lot_label": String,
##     "price_label": String,
##     "status_label": String,
##     "visual_label": String,
##     "owner_label": String,
##     "building_label": String,
##     "income_label": String,
##     "auction_label": String,
##     "can_buy": bool,
##     "can_construct": bool,
##     "can_build": bool,
##     "can_auction": bool,
##     "can_bid": bool,
##     "can_finalize_auction": bool,
##     "build_button_text": String,
##     "build_button_disabled": bool,
##     "build_type_disabled": bool,
##     "warnings": Array[String]
##   }
static func build(
	lot_data: Dictionary,
	building_data: Dictionary = {},
	lot_node_data: Dictionary = {},
	player_data: Dictionary = {},
	auction_data: Dictionary = {}
) -> Dictionary:
	# ─── Extração segura dos dados crus ───────────────
	var lot_id: String = BasePanelViewModel.safe_string(lot_data, "lot_id", "---")
	var price: float = BasePanelViewModel.safe_float(lot_data, "price", 0.0)
	var status: String = BasePanelViewModel.safe_string(lot_data, "status", "available")
	var owner_id: String = BasePanelViewModel.safe_string(lot_data, "owner_id", "")
	var neighborhood: String = BasePanelViewModel.safe_string(lot_data, "neighborhood_name", "---")
	var location_class: String = BasePanelViewModel.safe_string(lot_data, "location_class", "---")
	var vocation: String = BasePanelViewModel.safe_string(lot_data, "regional_vocation", "---")
	var zone: String = BasePanelViewModel.safe_string(lot_data, "zone", "---")
	var lot_type_id: String = BasePanelViewModel.safe_string(lot_data, "lot_type_id", "---")
	var upt_capacity: int = BasePanelViewModel.safe_int(lot_data, "upt_capacity", 0)
	var upt_occupied: int = BasePanelViewModel.safe_int(lot_data, "upt_occupied", 0)
	var visual_state: String = BasePanelViewModel.safe_string(lot_data, "visual_state", "terreno_vazio")

	# Dados do nó lote (métodos específicos)
	var building_text: String = BasePanelViewModel.safe_string(lot_node_data, "building_text", "Nenhuma")
	var visual_state_text: String = BasePanelViewModel.safe_string(lot_node_data, "visual_state_text",
		BasePanelViewModel.translate_visual_state(visual_state))
	var can_build_lot: bool = BasePanelViewModel.safe_bool(lot_node_data, "can_build", false)

	# Dados do jogador
	var cash_text: String = BasePanelViewModel.safe_string(player_data, "cash_text", "---")
	var player_cash: float = BasePanelViewModel.safe_float(player_data, "cash", 0.0)

	# Dados da construção selecionada
	var building_name: String = BasePanelViewModel.safe_string(building_data, "name", "Desconhecido")
	var building_cost: float = BasePanelViewModel.safe_float(building_data, "cost", 0.0)
	var building_upt_cost: int = BasePanelViewModel.safe_int(building_data, "upt_cost", 0)
	var revenue: float = BasePanelViewModel.safe_float(lot_data, "monthly_revenue", BasePanelViewModel.safe_float(building_data, "monthly_revenue", 0.0))
	var monthly_cost: float = BasePanelViewModel.safe_float(lot_data, "monthly_cost", BasePanelViewModel.safe_float(building_data, "monthly_cost", 0.0))
	var monthly_property_tax: float = BasePanelViewModel.safe_float(lot_data, "monthly_property_tax", BasePanelViewModel.safe_float(building_data, "monthly_property_tax", 0.0))
	var total_monthly_cost: float = monthly_cost + monthly_property_tax
	var income: float = BasePanelViewModel.safe_float(lot_data, "monthly_income", BasePanelViewModel.safe_float(building_data, "monthly_income", 0.0))
	var current_building_type: String = BasePanelViewModel.safe_string(lot_data, "building_type", "")
	var occupancy_text := _get_occupancy_text(lot_data, current_building_type)

	# ─── Montagem dos labels ─────────────────────────────
	var title: String = "%s [%s]" % [lot_id, neighborhood]

	var lot_label: String = "Lote: %s | Bairro: %s" % [lot_id, neighborhood]

	var price_label: String = "Preço: %s | Classe: %s | UPT: %d/%d" % [
		BasePanelViewModel.format_money(price),
		location_class,
		upt_occupied,
		upt_capacity
	]

	var status_pt: String = BasePanelViewModel.translate_lot_status(status)
	var owner_display: String = BasePanelViewModel.translate_owner(owner_id)
	var status_label: String = "Status: %s | Visual: %s | Dono: %s | Tipo: %s" % [
		status_pt,
		visual_state_text,
		owner_display,
		lot_type_id
	]

	var visual_label: String = "Visual: %s" % visual_state_text

	var owner_label: String = "Proprietário: %s" % owner_display

	var building_label: String = "Construção: %s" % building_text

	# Label de renda/informação
	var income_label: String = ""
	if status == "blocked":
		income_label = "Vocação: %s | Zona: %s | Área aguardando liberação do Império" % [vocation, zone]
	elif building_text == "Nenhua" or building_text == "Nenhuma":
		income_label = "Vocação: %s | Zona: %s" % [vocation, zone]
	else:
		income_label = "Bruto: %s | Custo: %s (Util. %s + IPTU %s) | Líquido: %s/mês" % [
			BasePanelViewModel.format_money(revenue),
			BasePanelViewModel.format_money(total_monthly_cost),
			BasePanelViewModel.format_money(monthly_cost),
			BasePanelViewModel.format_money(monthly_property_tax),
			BasePanelViewModel.format_money(income)
		]
		if not occupancy_text.is_empty():
			income_label = "%s | Ocupação: %s" % [income_label, occupancy_text]

	# Label de leilão
	var auction_label: String = "Leilão: sem leilão ativo"
	var has_active_auction: bool = not auction_data.is_empty()
	if has_active_auction:
		var current_bid: float = BasePanelViewModel.safe_float(auction_data, "current_bid", 0.0)
		var minimum_bid: float = BasePanelViewModel.safe_float(auction_data, "minimum_bid", 0.0)
		var highest_bidder: String = BasePanelViewModel.safe_string(auction_data, "highest_bidder_id", "")
		var days_remaining: int = BasePanelViewModel.safe_int(auction_data, "days_remaining", 0)
		auction_label = "Leilão: %s | Mínimo: %s | Líder: %s | %d dias" % [
			BasePanelViewModel.format_money(current_bid),
			BasePanelViewModel.format_money(minimum_bid),
			BasePanelViewModel.translate_owner(highest_bidder),
			days_remaining
		]

	# ─── Estados dos botões ────────────────────────────
	var can_buy: bool = (status == "available" or status == "in_auction")
	# Para compra direta, só se estiver disponível (não em leilão)
	var can_buy_direct: bool = (status == "available")

	var can_construct: bool = (status == "owned" and can_build_lot)
	var can_auction: bool = (status == "available")
	var can_bid: bool = has_active_auction
	var can_finalize_auction: bool = has_active_auction

	# Botão de construir
	var build_button_text: String = ""
	var build_button_disabled: bool = true
	var build_type_disabled: bool = not can_build_lot

	if can_build_lot:
		build_button_text = "Construir %s\n%s" % [building_name, BasePanelViewModel.format_money(building_cost)]
		if building_upt_cost > upt_capacity:
			build_button_text = "%s exige %d UPT" % [building_name, building_upt_cost]
			build_button_disabled = true
		else:
			build_button_disabled = (not can_build_lot or not BasePanelViewModel.safe_bool(player_data, "can_afford", false) or building_upt_cost > upt_capacity)
	else:
		build_button_text = "Construir %s\n%s" % [building_name, BasePanelViewModel.format_money(building_cost)]

	# ─── Avisos ────────────────────────────────────────
	var warnings: Array[String] = []
	if building_upt_cost > upt_capacity and can_build_lot:
		warnings.append("%s exige %d UPT, lote tem %d disponíveis." % [building_name, building_upt_cost, upt_capacity])

	# ─── Retorno ───────────────────────────────────────
	return {
		"title": title,
		"cash_label": "Caixa: %s" % cash_text,
		"lot_label": lot_label,
		"price_label": price_label,
		"status_label": status_label,
		"visual_label": visual_label,
		"owner_label": owner_label,
		"building_label": building_label,
		"income_label": income_label,
		"auction_label": auction_label,
		"can_buy": can_buy_direct,
		"can_construct": can_construct,
		"can_build": can_build_lot,
		"can_auction": can_auction,
		"can_bid": can_bid,
		"can_finalize_auction": can_finalize_auction,
		"build_button_text": build_button_text,
		"build_button_disabled": build_button_disabled,
		"build_type_disabled": build_type_disabled,
		"warnings": warnings
	}

static func _get_occupancy_text(lot_data: Dictionary, building_type: String) -> String:
	if building_type.begins_with("kitnet"):
		var kitnet_total := BasePanelViewModel.safe_float(lot_data, "kitnet_total_units", BasePanelViewModel.safe_float(lot_data, "salary_rent_total_units", 0.0))
		var kitnet_occupied := BasePanelViewModel.safe_float(lot_data, "kitnet_occupied_units", BasePanelViewModel.safe_float(lot_data, "salary_rent_occupied_units", 0.0))
		var kitnet_people := BasePanelViewModel.safe_float(lot_data, "kitnet_occupied_people", BasePanelViewModel.safe_float(lot_data, "salary_rent_occupied_people", 0.0))
		if kitnet_total > 0.0:
			return "%s/%s quartos alugados | %s pessoas" % [
				_format_count(kitnet_occupied),
				_format_count(kitnet_total),
				_format_count(kitnet_people)
			]
	if building_type.begins_with("condominio"):
		var condo_total := BasePanelViewModel.safe_float(lot_data, "condo_total_apartments", BasePanelViewModel.safe_float(lot_data, "salary_rent_total_units", 0.0))
		var condo_occupied := BasePanelViewModel.safe_float(lot_data, "condo_occupied_apartments", BasePanelViewModel.safe_float(lot_data, "salary_rent_occupied_units", 0.0))
		var condo_people := BasePanelViewModel.safe_float(lot_data, "condo_occupied_people", BasePanelViewModel.safe_float(lot_data, "salary_rent_occupied_people", 0.0))
		if condo_total > 0.0:
			return "%s/%s apartamentos alugados | %s pessoas" % [
				_format_count(condo_occupied),
				_format_count(condo_total),
				_format_count(condo_people)
			]
	var residential_capacity := BasePanelViewModel.safe_float(lot_data, "residential_capacity", 0.0)
	var residential_people := BasePanelViewModel.safe_float(lot_data, "residential_occupied_people", 0.0)
	if residential_capacity > 0.0:
		return "%s/%s pessoas morando" % [
			_format_count(residential_people),
			_format_count(residential_capacity)
		]
	var generic_total := BasePanelViewModel.safe_float(lot_data, "salary_rent_total_units", 0.0)
	if generic_total > 0.0:
		return "%s/%s unidades ocupadas | %s pessoas" % [
			_format_count(BasePanelViewModel.safe_float(lot_data, "salary_rent_occupied_units", 0.0)),
			_format_count(generic_total),
			_format_count(BasePanelViewModel.safe_float(lot_data, "salary_rent_occupied_people", 0.0))
		]
	return ""

static func _format_count(value: float) -> String:
	if is_equal_approx(value, round(value)):
		return "%d" % int(round(value))
	return "%.1f" % value
