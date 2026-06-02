## NpcDecisionProcessor — Estratégia e Decisão de NPCs (Módulo 14)
##
## Contém a lógica de tomada de decisão dos NPCs:
##   - Escolha de lote para construção em terrenos próprios vazios
##   - Escolha de lote público para leilão
##   - Decisão de pagamento total ou parcial de contas pendentes
##   - Preferências de construção por personalidade
##   - Score de adequação lote × construção × personalidade
##   - Teto de lance em leilão por personalidade
##
## Segue o padrão RefCounted estático:
##   recebe dados, processa regras, retorna resultado.
##   GameState orquestra a chamada e armazena o resultado.
##
## Separação entre Módulo 2 e Módulo 14:
##   Módulo 2 (Participant.gd) → dados comuns de participante
##   Módulo 14 (este arquivo) → comportamento específico de NPC
##
## Dependências:
##   Nenhuma. Recebe tudo por parâmetro (padrão estático).
##   building_types é usado para lookups de dados de construção.

extends RefCounted

const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

# ─── Fatores de classe de localização ──────────────────────
const LOCATION_CLASS_FACTORS := {
	"S": 1.55,
	"A": 1.25,
	"B": 1.0,
	"C": 0.85,
	"D": 0.65
}

# ─── API Pública ───────────────────────────────────────────

## Planeja ações simples mensais dos NPCs sem alterar estado.
## O GameState executa os planos para manter controle de caixa, mapa e eventos.
static func plan_simple_monthly_actions(
	npcs: Array,
	map_lots: Dictionary,
	building_types: Dictionary,
	professional_types: Dictionary,
	max_economic_actions: int = 2
) -> Dictionary:
	var hire_plans: Array[Dictionary] = []
	var economic_plans: Array[Dictionary] = []

	for npc_data in npcs:
		if typeof(npc_data) != TYPE_DICTIONARY:
			continue
		var npc: Dictionary = npc_data
		var npc_id := str(npc.get("id", ""))
		if npc_id.is_empty():
			continue
		var candidate_type_id := decide_hiring_npc(npc, professional_types)
		if not candidate_type_id.is_empty():
			hire_plans.append({
				"npc_id": npc_id,
				"npc_name": str(npc.get("name", "")),
				"professional_type": candidate_type_id
			})

	if max_economic_actions <= 0:
		return {
			"hire_plans": hire_plans,
			"economic_plans": economic_plans
		}

	for npc_data in npcs:
		if economic_plans.size() >= max_economic_actions:
			break
		if typeof(npc_data) != TYPE_DICTIONARY:
			continue
		var npc: Dictionary = npc_data
		var npc_id := str(npc.get("id", ""))
		if npc_id.is_empty():
			continue
		if participant_has_active_construction(npc_id, map_lots):
			var fast_track_plan := find_active_construction_fast_track_plan(npc, map_lots, building_types)
			if not fast_track_plan.is_empty():
				economic_plans.append({
					"npc_id": npc_id,
					"npc_name": str(npc.get("name", npc_id)),
					"action": "fast_track_construction",
					"plan": fast_track_plan
				})
			continue

		var construction_plan := find_owned_empty_lot_construction_plan(npc, map_lots, building_types)
		if not construction_plan.is_empty():
			economic_plans.append({
				"npc_id": npc_id,
				"npc_name": str(npc.get("name", npc_id)),
				"action": "start_construction",
				"plan": construction_plan
			})
			continue

		var auction_plan := find_simple_auction_plan(npc, map_lots, building_types)
		if auction_plan.is_empty():
			continue
		economic_plans.append({
			"npc_id": npc_id,
			"npc_name": str(npc.get("name", npc_id)),
			"action": "enter_public_land_auction",
			"plan": auction_plan
		})

	return {
		"hire_plans": hire_plans,
		"economic_plans": economic_plans
	}

## Decide como um NPC deve pagar contas pendentes.
## Retorna {mode: all|partial|none, bill_indexes: Array[int], budget: float, reason: String}.
static func decide_bill_payment(npc: Dictionary) -> Dictionary:
	var bills: Array = npc.get("pending_bills", [])
	var unpaid_indexes: Array[int] = []
	var total_unpaid := 0.0
	for index in range(bills.size()):
		var bill_data = bills[index]
		if typeof(bill_data) != TYPE_DICTIONARY:
			continue
		var bill: Dictionary = bill_data
		if bool(bill.get("paid", false)):
			continue
		var amount := float(bill.get("amount", 0.0))
		if amount <= 0.0:
			continue
		unpaid_indexes.append(index)
		total_unpaid += amount

	var cash := float(npc.get("cash", 0.0))
	if unpaid_indexes.is_empty() or cash <= 0.0:
		return {
			"mode": "none",
			"bill_indexes": [],
			"budget": 0.0,
			"reason": "sem_contas_ou_caixa"
		}

	var reserve := _calculate_bill_payment_reserve(npc, total_unpaid)
	var reputation_average := _calculate_reputation_average(npc)
	var legal_state := str(npc.get("legal_state", "regular"))
	var crisis_pressure := legal_state != "regular" or reputation_average < -20.0

	if cash >= total_unpaid and (cash - total_unpaid >= reserve or crisis_pressure):
		return {
			"mode": "all",
			"bill_indexes": unpaid_indexes,
			"budget": total_unpaid,
			"reason": "caixa_suficiente"
		}

	var budget: float = max(cash - reserve, 0.0)
	if crisis_pressure:
		budget = max(budget, cash * 0.65)
	if budget <= 0.0:
		return {
			"mode": "none",
			"bill_indexes": [],
			"budget": 0.0,
			"reason": "reserva_operacional"
		}

	var selected_indexes := _select_bill_indexes_for_budget(bills, unpaid_indexes, budget)
	return {
		"mode": "partial" if not selected_indexes.is_empty() else "none",
		"bill_indexes": selected_indexes,
		"budget": budget,
		"reason": "pagamento_parcial"
	}

## Avalia se o NPC possui construção em andamento.
## map_lots: dicionário de lotes indexado por lot_id.
static func participant_has_active_construction(participant_id: String, map_lots: Dictionary) -> bool:
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("owner_id", "")) != participant_id:
			continue
		if str(lot.get("status", "")) == "under_construction":
			return true
	return false

## Encontra obra ativa em que vale pagar para reduzir o prazo.
## NPC nao adianta calendario; ele compra reducao de dias conforme caixa e perfil.
static func find_active_construction_fast_track_plan(
	npc: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary
) -> Dictionary:
	var npc_id: String = str(npc.get("id", ""))
	var npc_cash: float = float(npc.get("cash", 0.0))
	if npc_id.is_empty() or npc_cash <= 0.0:
		return {}

	var personality_id: String = str(npc.get("personality_id", ""))
	var max_cash_share: float = _get_fast_track_cash_share(personality_id)
	var best_plan: Dictionary = {}
	var best_score: float = -1.0

	for lot_data in map_lots.values():
		if typeof(lot_data) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_data
		if str(lot.get("owner_id", "")) != npc_id:
			continue
		if str(lot.get("status", "")) != "under_construction":
			continue

		var building_id: String = str(lot.get("planned_building_type", ""))
		var building_data: Dictionary = building_types.get(building_id, {})
		if building_data.is_empty():
			continue

		var quote: Dictionary = ConstructionProcessor.get_fast_track_quote(lot, building_data)
		if not bool(quote.get("ok", false)):
			continue

		var cost: float = float(quote.get("cost", 0.0))
		if cost <= 0.0 or cost > npc_cash * max_cash_share:
			continue

		var remaining_days: int = int(quote.get("remaining_days", 0))
		var total_days: int = max(1, int(lot.get("construction_days_total", remaining_days)))
		var minimum_pressure_days: int = max(15, int(ceil(float(total_days) * 0.25)))
		if remaining_days < minimum_pressure_days:
			continue

		var reduced_days: int = int(quote.get("reduced_days", 0))
		var monthly_income: float = max(1.0, float(building_data.get("monthly_income", 0.0)))
		var score: float = (float(reduced_days) * monthly_income) / cost
		score *= _get_fast_track_strategy_factor(personality_id)
		if score > best_score:
			best_score = score
			best_plan = {
				"lot_id": str(lot.get("lot_id", "")),
				"building_id": building_id,
				"score": score,
				"cost": cost,
				"reduced_days": reduced_days,
				"remaining_days": remaining_days,
				"new_remaining_days": int(quote.get("new_remaining_days", 0))
			}

	return best_plan

## Encontra o melhor lote vazio do NPC para iniciar construção.
## Retorna dicionário com {lot_id, building_id, score, construction_cost}
## ou dicionário vazio se não encontrar plano viável.
static func find_owned_empty_lot_construction_plan(
	npc: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary
) -> Dictionary:
	var npc_id: String = str(npc.get("id", ""))
	var npc_cash: float = float(npc.get("cash", 0.0))
	var building_ids: Array[String] = get_preferred_building_ids(str(npc.get("personality_id", "")))
	var best_plan: Dictionary = {}
	var best_score: float = -1.0

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("owner_id", "")) != npc_id:
			continue
		if str(lot.get("status", "")) != "owned":
			continue
		if not str(lot.get("building_type", "")).is_empty():
			continue
		if not str(lot.get("planned_building_type", "")).is_empty():
			continue

		var lot_capacity: int = int(lot.get("upt_capacity", 0))
		for building_id in building_ids:
			var building_data: Dictionary = building_types.get(building_id, {})
			if building_data.is_empty():
				continue
			if int(building_data.get("upt_cost", 0)) > lot_capacity:
				continue

			var construction_cost: float = float(building_data.get("cost", 0.0))
			if construction_cost <= 0.0 or construction_cost > npc_cash * 0.75:
				continue

			var score: float = score_lot_building_fit(npc, lot, building_data)
			if score > best_score:
				best_score = score
				best_plan = {
					"lot_id": str(lot.get("lot_id", "")),
					"building_id": building_id,
					"score": score,
					"construction_cost": construction_cost
				}

	return best_plan

## Encontra o melhor lote público disponível para o NPC entrar em leilão.
## Retorna dicionário com {lot_id, building_id, score, bid_amount, bid_limit, total_commitment}
## ou dicionário vazio se não encontrar plano viável.
static func find_simple_auction_plan(
	npc: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary
) -> Dictionary:
	var npc_cash: float = float(npc.get("cash", 0.0))
	var building_ids: Array[String] = get_preferred_building_ids(str(npc.get("personality_id", "")))
	var best_plan: Dictionary = {}
	var best_score: float = -1.0

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("status", "")) != "available":
			continue

		var lot_price: float = float(lot.get("price", 0.0))
		var lot_capacity: int = int(lot.get("upt_capacity", 0))
		var bid_limit: float = get_auction_bid_limit(npc, lot)
		if bid_limit < lot_price or lot_price > npc_cash * 0.60:
			continue

		for building_id in building_ids:
			var building_data: Dictionary = building_types.get(building_id, {})
			if building_data.is_empty():
				continue
			if int(building_data.get("upt_cost", 0)) > lot_capacity:
				continue

			var construction_cost: float = float(building_data.get("cost", 0.0))
			var total_commitment: float = lot_price + construction_cost
			if total_commitment <= 0.0 or total_commitment > npc_cash * 0.75:
				continue

			var score: float = score_lot_building_fit(npc, lot, building_data)
			if score > best_score:
				best_score = score
				best_plan = {
					"lot_id": str(lot.get("lot_id", "")),
					"building_id": building_id,
					"score": score,
					"bid_amount": lot_price,
					"bid_limit": bid_limit,
					"total_commitment": total_commitment
				}

	return best_plan

## Escolhe o melhor NPC para cobrir um lance de leilão ativo.
## GameState informa contagem operacional atual e executa o lance retornado.
static func select_auction_bid_candidate(
	npcs: Array,
	auction: Dictionary,
	lot: Dictionary,
	active_purchase_auction_counts: Dictionary
) -> Dictionary:
	if auction.is_empty() or lot.is_empty():
		return {}

	var highest_bidder_id := str(auction.get("highest_bidder_id", ""))
	var required_bid := float(auction.get("minimum_bid", 0.0))
	var current_bid := float(auction.get("current_bid", 0.0))
	var minimum_increment := float(auction.get("minimum_increment", 1.0))
	required_bid = max(required_bid, current_bid + minimum_increment)

	var best_npc: Dictionary = {}
	var best_bid := 0.0

	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_id := str(npc.get("id", ""))
		if npc_id.is_empty() or npc_id == highest_bidder_id:
			continue

		var operation_check := Participant.can_start_operation(
			npc,
			Participant.OPERATION_PURCHASE_AUCTION,
			int(active_purchase_auction_counts.get(npc_id, 0))
		)
		if not bool(operation_check.get("allowed", false)):
			continue

		var bid_limit := get_auction_bid_limit(npc, lot)
		if bid_limit < required_bid or not Participant.can_afford(npc, required_bid):
			continue

		var proposed_bid: float = min(bid_limit, required_bid)
		if proposed_bid > best_bid:
			best_bid = proposed_bid
			best_npc = npc

	if best_npc.is_empty():
		return {}

	return {
		"participant_id": str(best_npc.get("id", "")),
		"name": str(best_npc.get("name", "")),
		"amount": best_bid,
		"bid_limit": get_auction_bid_limit(best_npc, lot)
	}

## Retorna os IDs de construção preferidos para uma personalidade de NPC.
## Ordenados do mais preferido ao menos preferido.
static func get_preferred_building_ids(personality_id: String) -> Array[String]:
	match personality_id:
		"turistico_hoteleiro":
			return ["pousada_simples", "hotel_pequeno", "loja_pequena", "casa_simples"]
		"empresarial", "gestor_organizado":
			return ["loja_pequena", "mercado_bairro", "sala_comercial", "casa_simples"]
		"imobiliario_patrimonialista", "conservador", "especulador":
			return ["casa_simples", "casa_media", "apartamento_medio", "kitnet_simples"]
		"agressivo_leiloes", "problematico_legal":
			return ["loja_pequena", "casa_simples", "sala_comercial"]
		_:
			return ["casa_simples", "loja_pequena", "kitnet_simples"]

## Calcula o score de adequação entre NPC, lote e construção.
## Quanto maior o score, melhor a escolha para o perfil do NPC.
static func score_lot_building_fit(npc: Dictionary, lot: Dictionary, building_data: Dictionary) -> float:
	var score: float = float(lot.get("market_demand", 1.0))
	score += get_location_class_factor(str(lot.get("location_class", "C"))) * 0.5

	var personality_id: String = str(npc.get("personality_id", ""))
	var category: String = str(building_data.get("category", ""))
	var vocation: String = str(lot.get("regional_vocation", ""))

	if personality_id == "turistico_hoteleiro" and category == "tourism":
		score += float(lot.get("tourism_factor", 1.0))
	if personality_id == "imobiliario_patrimonialista" and category == "residential":
		score += 0.6
	if personality_id in ["empresarial", "gestor_organizado"] and category == "commercial":
		score += 0.6
	if category == "tourism" and vocation.contains("tur"):
		score += 0.5
	if category == "commercial" and vocation.contains("comercial"):
		score += 0.3
	if category == "residential" and vocation.contains("residencial"):
		score += 0.3

	return score

static func _get_fast_track_cash_share(personality_id: String) -> float:
	match personality_id:
		"agressivo_leiloes", "especulador":
			return 0.25
		"empresarial", "gestor_organizado", "turistico_hoteleiro":
			return 0.20
		"imobiliario_patrimonialista", "investidor":
			return 0.16
		"conservador":
			return 0.10
		_:
			return 0.14

static func _get_fast_track_strategy_factor(personality_id: String) -> float:
	match personality_id:
		"empresarial", "gestor_organizado":
			return 1.25
		"agressivo_leiloes", "especulador":
			return 1.20
		"turistico_hoteleiro":
			return 1.15
		"conservador":
			return 0.75
		_:
			return 1.0

## Calcula o limite máximo de lance para um NPC em um determinado lote.
## Leva em conta personalidade, classe do lote e vocação regional.
static func get_auction_bid_limit(npc: Dictionary, lot: Dictionary) -> float:
	var lot_price := float(lot.get("price", 0.0))
	var cash := float(npc.get("cash", 0.0))
	var personality_id := str(npc.get("personality_id", ""))
	var multiplier := 1.0

	match personality_id:
		"agressivo_leiloes":
			multiplier = 1.35
		"imobiliario_patrimonialista":
			multiplier = 1.25
		"especulador":
			multiplier = 1.18
		"concessionario_infraestrutura":
			multiplier = 1.12
		"gestor_organizado", "empresarial":
			multiplier = 1.10
		"turistico_hoteleiro":
			multiplier = 1.08
		"investidor", "institucional":
			multiplier = 1.05
		"conservador", "filantropo":
			multiplier = 0.95
		"problematico_legal":
			multiplier = 1.15

	var location_class := str(lot.get("location_class", "C"))
	match location_class:
		"S":
			multiplier += 0.18
		"A":
			multiplier += 0.12
		"B":
			multiplier += 0.06
		"D":
			multiplier -= 0.08

	var vocation := str(lot.get("regional_vocation", ""))
	if personality_id == "turistico_hoteleiro" and vocation.contains("tur"):
		multiplier += 0.18
	if personality_id == "imobiliario_patrimonialista" and vocation.contains("residencial"):
		multiplier += 0.12
	if personality_id == "concessionario_infraestrutura" and vocation.contains("logistica"):
		multiplier += 0.10

	var max_cash_commitment := cash * 0.65
	return min(max_cash_commitment, lot_price * multiplier)

# ─── Profissionais (Módulo 17) ──────────────────────────────

## Decide se o NPC deve contratar um profissional e qual.
## Retorna o type_id do profissional a contratar, ou string vazia se nenhum.
##
## Critérios:
##   - NPC nível Bronze+ e sem contador → contrata contador_n1
##   - NPC nível Prata+ e sem gerente → contrata gerente_n1
##   - NPC com personalidade agressiva/empresarial e sem consultor → contrata consultor_leiloes
##   - NPC com muitos ativos (3+) e sem gestor → contrata gestor_patrimonial
static func decide_hiring_npc(
	npc: Dictionary,
	professional_types: Dictionary
) -> String:
	var npc_level: int = int(npc.get("level", 1))
	var npc_cash: float = float(npc.get("cash", 0.0))
	var personality_id: String = str(npc.get("personality_id", ""))
	var assets_array: Array = npc.get("assets", [])
	var assets_count: int = assets_array.size()
	var professionals: Array = npc.get("professionals", [])

	# Verifica se NPC já tem profissional de uma determinada categoria
	var has_contador: bool = false
	var has_gerente: bool = false
	var has_consultor: bool = false
	for prof in professionals:
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var prof_cat: String = str(prof.get("category", ""))
		match prof_cat:
			"contador":
				has_contador = true
			"gerente":
				has_gerente = true
			"consultor":
				has_consultor = true

	# Helper para verificar custo (3 meses de reserva)
	var can_afford := func(monthly_cost: float) -> bool:
		return npc_cash >= monthly_cost * 3.0

	# Nível Bronze (2) e sem contador → contrata contador_n1
	if npc_level >= 2 and not has_contador:
		var ptype: Dictionary = professional_types.get("contador_n1", {})
		if not ptype.is_empty() and can_afford.call(float(ptype.get("monthly_cost", 3000))):
			return "contador_n1"

	# Nível Prata (3) e sem gerente → contrata gerente_n1
	if npc_level >= 3 and not has_gerente:
		var ptype: Dictionary = professional_types.get("gerente_n1", {})
		if not ptype.is_empty() and can_afford.call(float(ptype.get("monthly_cost", 5000))):
			return "gerente_n1"

	# Personalidades agressivas/empresariais e sem consultor → contrata consultor_leiloes
	if personality_id in ["agressivo_leiloes", "empresarial", "especulador", "gestor_organizado"]:
		if not has_consultor:
			var ptype: Dictionary = professional_types.get("consultor_leiloes", {})
			if not ptype.is_empty() and can_afford.call(float(ptype.get("monthly_cost", 4000))):
				return "consultor_leiloes"

	# Muitos ativos (3+) e sem gestor patrimonial
	if assets_count >= 3 and not has_consultor:
		var ptype: Dictionary = professional_types.get("gestor_patrimonial", {})
		if not ptype.is_empty() and can_afford.call(float(ptype.get("monthly_cost", 6000))):
			if has_contador:
				return "gestor_patrimonial"

	return ""

# ─── Helpers ───────────────────────────────────────────────

static func _calculate_bill_payment_reserve(npc: Dictionary, total_unpaid: float) -> float:
	var monthly_costs := float(npc.get("monthly_costs", 0.0))
	var gross_revenue := float(npc.get("gross_monthly_revenue", npc.get("monthly_income", 0.0)))
	var operational_base: float = max(monthly_costs, abs(gross_revenue) * 0.25)
	var cash := float(npc.get("cash", 0.0))
	var reserve: float = max(operational_base, total_unpaid * 0.25)
	return min(reserve, cash * 0.45)

static func _select_bill_indexes_for_budget(bills: Array, unpaid_indexes: Array[int], budget: float) -> Array[int]:
	var selected: Array[int] = []
	var remaining := budget
	var available: Array[int] = unpaid_indexes.duplicate()

	while not available.is_empty():
		var best_position := -1
		var best_score := -1.0
		for position in range(available.size()):
			var index := int(available[position])
			var bill: Dictionary = bills[index]
			var amount := float(bill.get("amount", 0.0))
			if amount <= 0.0 or amount > remaining:
				continue
			var score := _bill_payment_priority_score(bill)
			if score > best_score:
				best_score = score
				best_position = position
		if best_position < 0:
			break
		var selected_index := int(available[best_position])
		selected.append(selected_index)
		remaining -= float((bills[selected_index] as Dictionary).get("amount", 0.0))
		available.remove_at(best_position)

	return selected

static func _bill_payment_priority_score(bill: Dictionary) -> float:
	var amount := float(bill.get("amount", 0.0))
	var type_priority := {
		"property_tax": 4000.0,
		"income_tax": 3500.0,
		"utility": 2500.0,
		"living_cost": 1000.0
	}
	return float(type_priority.get(str(bill.get("type", "")), 500.0)) + amount

static func _calculate_reputation_average(npc: Dictionary) -> float:
	var reputation: Dictionary = npc.get("reputation", {})
	if reputation.is_empty():
		return 0.0
	var total := 0.0
	for value in reputation.values():
		total += float(value)
	return total / float(reputation.size())

## Retorna o fator de classe de localização (S/A/B/C/D).
## Função pura, sem dependência de estado.
static func get_location_class_factor(location_class: String) -> float:
	return LOCATION_CLASS_FACTORS.get(location_class, 1.0)
