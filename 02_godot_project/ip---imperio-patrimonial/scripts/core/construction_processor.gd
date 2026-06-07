extends RefCounted

# ConstructionProcessor — Processador de construções
#
# Módulo 4 — gerencia progresso de obras, finalização de construções
# e regras associadas (dias de construção, verificação de obra ativa).
#
# Padrão RefCounted estático (Módulo 6):
# recebe dados, processa regras, retorna resultados para o GameState aplicar.
#
# GameState.chama:
#   process_construction_progress() — no advance_day()
#   complete_construction_project() — ao finalizar obra
#   get_building_construction_days() — ao iniciar obra
#   get_fast_track_quote() — ao avaliar aceleracao de obra
#   participant_has_active_construction() — para NPCs

const Participant := preload("res://scripts/participants/participant.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")

# ═══════════════════════════════════════════════════════════
# API Pública
# ═══════════════════════════════════════════════════════════

## Processa progresso de todas as construções no mapa.
## Decrementa construction_days_remaining e retorna as concluídas.
##
## Parâmetros:
##   lots: Dictionary — snapshot de map_lots (lot_id -> lot_state)
##   building_types: Dictionary — catálogo de tipos de construção
##
## Retorna:
##   {
##     "updated_lots": {lot_id: lot_dict, ...},  # lotes com dias decrementados
##     "completed": [result_dict, ...]            # construções que finalizaram
##   }
static func process_construction_progress(
	lots: Dictionary,
	building_types: Dictionary
) -> Dictionary:
	var updated_lots: Dictionary = {}
	var completed: Array = []

	for lot_id in lots.keys():
		var lot: Dictionary = lots.get(lot_id, {})
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("status", "")) != "under_construction":
			continue

		var remaining := int(lot.get("construction_days_remaining", 0))
		remaining = max(0, remaining - 1)

		var updated_lot := lot.duplicate(true)
		updated_lot["construction_days_remaining"] = remaining

		if remaining <= 0:
			var building_id := str(updated_lot.get("planned_building_type", ""))
			var building_data: Dictionary = building_types.get(building_id, {})
			var complete_result := _finalize_construction(updated_lot, building_data)
			if bool(complete_result.get("ok", false)):
				completed.append(complete_result)
				# Usa o lote finalizado retornado pelo _finalize
				updated_lot = complete_result.get("lot", updated_lot)

		updated_lots[lot_id] = updated_lot

	return {
		"updated_lots": updated_lots,
		"completed": completed
	}

## Finaliza uma obra individual.
## Prepara o lote e o ativo, sem aplicar no estado global.
## Retorna o que GameState precisa para aplicar.
##
## Retorna:
##   {
##     "ok": bool,
##     "lot_id": String,
##     "building_id": String,
##     "participant_id": String,
##     "lot": Dictionary,        # lote atualizado (status=owned, building_type preenchido)
##     "asset": Dictionary,      # building asset criado
##     "cost": float
##   }
static func complete_construction_project(
	lot: Dictionary,
	building_data: Dictionary,
	participant: Dictionary
) -> Dictionary:
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": ""}

	var lot_id := str(lot.get("lot_id", ""))
	var building_id := str(building_data.get("id", lot.get("planned_building_type", "")))

	if building_id.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": lot_id}

	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id}

	var participant_id := str(participant.get("id", ""))
	var cost := float(lot.get("building_cost", building_data.get("cost", 0.0)))

	# Atualiza o lote
	var updated_lot := lot.duplicate(true)
	var land_value := float(updated_lot.get("price", updated_lot.get("market_value", 0.0)))
	var sale_market_value := RealEstateValuationProcessor.calculate_private_sale_market_value(updated_lot, building_data)
	updated_lot["status"] = "owned"
	updated_lot["building_type"] = building_id
	updated_lot["planned_building_type"] = ""
	updated_lot["construction_days_remaining"] = 0
	updated_lot["visual_state"] = "ativo_concluido"
	updated_lot["building_market_value"] = maxf(sale_market_value - land_value, 0.0)
	updated_lot["taxable_market_value"] = sale_market_value
	updated_lot["sale_market_value"] = sale_market_value
	var monthly_property_tax := RealEstateValuationProcessor.calculate_monthly_property_tax(updated_lot, building_data, sale_market_value, {})
	updated_lot["monthly_revenue"] = float(building_data.get("monthly_revenue", 0.0))
	updated_lot["monthly_cost"] = float(building_data.get("monthly_cost", 0.0))
	updated_lot["monthly_property_tax"] = monthly_property_tax
	updated_lot["pass_through_cap_rate"] = float(building_data.get("pass_through_cap_rate", 0.55))
	updated_lot["cost_model"] = str(building_data.get("cost_model", "residential_pass_through"))
	updated_lot["monthly_income"] = float(building_data.get("monthly_income", 0.0))
	updated_lot["building_upt_occupied"] = int(building_data.get("upt_cost", 0))
	updated_lot["upt_occupied"] = min(int(updated_lot.get("upt_capacity", 0)), int(building_data.get("upt_cost", 0)))

	# Cria o building asset
	var asset_id := "%s_%s" % [lot_id, building_id]
	var asset := _create_building_asset(asset_id, updated_lot, building_data)

	# Adiciona asset ao participante e registra transação
	var updated_participant := Participant.add_asset(participant, asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("construction", -cost, "Construcao %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", asset_id)
	)

	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"lot": updated_lot,
		"asset": asset,
		"participant": updated_participant,
		"cost": cost
	}

## Retorna os dias de construção para um tipo de construção.
## Usa construction_days se definido, senão calcula como upt_cost * 7.
static func get_building_construction_days(building_data: Dictionary) -> int:
	if building_data.has("construction_days"):
		return max(1, int(building_data.get("construction_days", 1)))
	var upt_cost := int(building_data.get("upt_cost", 1))
	return max(1, upt_cost * 7)

## Calcula custo e impacto de aceleracao para uma obra em andamento.
static func get_fast_track_quote(lot: Dictionary, building_data: Dictionary) -> Dictionary:
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente."}
	if str(lot.get("status", "")) != "under_construction":
		return {"ok": false, "reason": "Lote nao possui obra em andamento."}

	var building_id := str(lot.get("planned_building_type", building_data.get("id", "")))
	if building_id.is_empty() or building_data.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido."}

	var remaining_days := int(lot.get("construction_days_remaining", 0))
	if remaining_days <= 1:
		return {"ok": false, "reason": "Obra ja esta no prazo minimo."}

	var max_crews: int = max(1, int(building_data.get("max_construction_crews", 1)))
	var used_crews: int = int(lot.get("construction_fast_tracks_used", 0))
	if used_crews >= max_crews:
		return {"ok": false, "reason": "Limite de equipes extras atingido."}

	var cost_multiplier: float = max(1.0, float(building_data.get("fast_track_cost_multiplier", 1.0)))
	var day_factor: float = clamp(float(building_data.get("fast_track_day_factor", 1.0)), 0.05, 1.0)
	if cost_multiplier <= 1.0 or day_factor >= 1.0:
		return {"ok": false, "reason": "Construcao nao possui aceleracao configurada."}

	var base_cost := float(lot.get("building_cost", building_data.get("cost", 0.0)))
	var acceleration_cost := _round_to(base_cost * (cost_multiplier - 1.0), 2)
	if acceleration_cost <= 0.0:
		return {"ok": false, "reason": "Custo de aceleracao invalido."}

	var new_remaining_days: int = max(1, int(ceil(float(remaining_days) * day_factor)))
	var reduced_days: int = max(0, remaining_days - new_remaining_days)
	if reduced_days <= 0:
		return {"ok": false, "reason": "Aceleracao nao reduz o prazo atual."}

	return {
		"ok": true,
		"building_id": building_id,
		"cost": acceleration_cost,
		"remaining_days": remaining_days,
		"new_remaining_days": new_remaining_days,
		"reduced_days": reduced_days,
		"used_crews": used_crews,
		"max_crews": max_crews,
		"day_factor": day_factor,
		"cost_multiplier": cost_multiplier
	}

## Retorna lote com prazo reduzido. Nao mexe em caixa ou transacoes.
static func apply_fast_track(lot: Dictionary, quote: Dictionary) -> Dictionary:
	var updated_lot := lot.duplicate(true)
	updated_lot["construction_days_remaining"] = int(quote.get("new_remaining_days", lot.get("construction_days_remaining", 0)))
	updated_lot["construction_fast_tracks_used"] = int(lot.get("construction_fast_tracks_used", 0)) + 1
	updated_lot["construction_acceleration_cost_total"] = (
		float(lot.get("construction_acceleration_cost_total", 0.0)) +
		float(quote.get("cost", 0.0))
	)
	return updated_lot

## Verifica se um participante possui alguma obra em andamento.
static func participant_has_active_construction(participant_id: String, lots: Dictionary) -> bool:
	if participant_id.is_empty():
		return false

	for lot in lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("owner_id", "")) != participant_id:
			continue
		if str(lot.get("status", "")) == "under_construction":
			return true

	return false

## Cria um dicionário de asset do tipo building.
static func create_building_asset(asset_id: String, lot: Dictionary, building_data: Dictionary) -> Dictionary:
	return _create_building_asset(asset_id, lot, building_data)

# ═══════════════════════════════════════════════════════════
# Métodos Internos
# ═══════════════════════════════════════════════════════════

## Finaliza a construção sem aplicar no GameState (usado internamente
## pelo process_construction_progress).
static func _finalize_construction(lot: Dictionary, building_data: Dictionary) -> Dictionary:
	if lot.is_empty() or building_data.is_empty():
		return {"ok": false, "reason": "Dados insuficientes para finalizar construcao."}

	var lot_id := str(lot.get("lot_id", ""))
	var building_id := str(building_data.get("id", lot.get("planned_building_type", "")))

	if building_id.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": lot_id}

	# Atualiza o lote
	var updated_lot := lot.duplicate(true)
	var land_value := float(updated_lot.get("price", updated_lot.get("market_value", 0.0)))
	var sale_market_value := RealEstateValuationProcessor.calculate_private_sale_market_value(updated_lot, building_data)
	updated_lot["status"] = "owned"
	updated_lot["building_type"] = building_id
	updated_lot["planned_building_type"] = ""
	updated_lot["construction_days_remaining"] = 0
	updated_lot["visual_state"] = "ativo_concluido"
	updated_lot["building_market_value"] = maxf(sale_market_value - land_value, 0.0)
	updated_lot["taxable_market_value"] = sale_market_value
	updated_lot["sale_market_value"] = sale_market_value
	var monthly_property_tax := RealEstateValuationProcessor.calculate_monthly_property_tax(updated_lot, building_data, sale_market_value, {})
	updated_lot["monthly_revenue"] = float(building_data.get("monthly_revenue", 0.0))
	updated_lot["monthly_cost"] = float(building_data.get("monthly_cost", 0.0))
	updated_lot["monthly_property_tax"] = monthly_property_tax
	updated_lot["pass_through_cap_rate"] = float(building_data.get("pass_through_cap_rate", 0.55))
	updated_lot["cost_model"] = str(building_data.get("cost_model", "residential_pass_through"))
	updated_lot["monthly_income"] = float(building_data.get("monthly_income", 0.0))
	updated_lot["building_upt_occupied"] = int(building_data.get("upt_cost", 0))
	updated_lot["upt_occupied"] = min(int(updated_lot.get("upt_capacity", 0)), int(building_data.get("upt_cost", 0)))

	var participant_id := str(updated_lot.get("owner_id", ""))
	var cost := float(updated_lot.get("building_cost", building_data.get("cost", 0.0)))

	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"lot": updated_lot,
		"cost": cost
	}

## Cria um dicionário de asset do tipo building.
static func _create_building_asset(asset_id: String, lot: Dictionary, building_data: Dictionary) -> Dictionary:
	var sale_market_value := RealEstateValuationProcessor.calculate_private_sale_market_value(lot, building_data)
	var land_market_value := float(lot.get("price", lot.get("market_value", 0.0)))
	var building_market_value := maxf(sale_market_value - land_market_value, 0.0)
	return {
		"id": asset_id,
		"type": "building",
		"building_type": str(building_data.get("id", lot.get("building_type", ""))),
		"category": str(building_data.get("category", "")),
		"business_size": str(building_data.get("business_size", "pequeno")),
		"asset_level": int(building_data.get("asset_level", 1)),
		"requires_accountant": bool(building_data.get("requires_accountant", false)),
		"requires_manager": str(building_data.get("required_professional", "")) in ["gerente_n1", "gerente_n2", "gerente_n3"],
		"required_professional": str(building_data.get("required_professional", "")),
		"maturity_months": int(building_data.get("maturity_months", 0)),
		"business_maturity": float(building_data.get("initial_maturity", 100.0)),
		"base_failure_risk": float(building_data.get("base_failure_risk", 0.0)),
		"landplot_id": str(lot.get("lot_id", "")),
		"neighborhood_id": str(lot.get("neighborhood_id", "")),
		"location_class": str(lot.get("location_class", "")),
		"regional_vocation": str(lot.get("regional_vocation", "")),
		"upt_capacity": int(lot.get("combined_upt_capacity", lot.get("upt_capacity", 0))),
		"upt_occupied": int(lot.get("building_upt_occupied", lot.get("upt_occupied", 0))),
		"market_value": building_market_value,
		"base_market_value": building_market_value,
		"taxable_market_value": sale_market_value,
		"sale_market_value": sale_market_value,
		"land_market_value": land_market_value,
		"building_cost": float(lot.get("building_cost", building_data.get("cost", 0.0))),
		"visual_state": str(lot.get("visual_state", "ativo_concluido")),
		"landplot_ids": lot.get("linked_lot_ids", [str(lot.get("lot_id", ""))]),
		"catalog_base_monthly_cash_rent": float(building_data.get("base_monthly_cash_rent", building_data.get("monthly_income", 0.0))),
		"original_base_monthly_cash_rent": float(building_data.get("base_monthly_cash_rent", building_data.get("monthly_income", 0.0))),
		"annual_base_monthly_cash_rent": float(building_data.get("base_monthly_cash_rent", building_data.get("monthly_income", 0.0))),
		"base_monthly_cash_rent": float(building_data.get("base_monthly_cash_rent", building_data.get("monthly_income", 0.0))),
		"base_monthly_revenue": float(building_data.get("base_monthly_cash_rent", building_data.get("monthly_income", 0.0))),
		"base_monthly_cost": float(building_data.get("monthly_cost", 0.0)),
		"base_monthly_property_tax": RealEstateValuationProcessor.calculate_monthly_property_tax(lot, building_data, sale_market_value, {}),
		"pass_through_cap_rate": float(building_data.get("pass_through_cap_rate", 0.55)),
		"cost_model": str(building_data.get("cost_model", "residential_pass_through")),
		"demand_revenue_factor": 1.0,
		"maturity_revenue_factor": _calc_initial_maturity_factor(building_data),
		"monthly_revenue": float(building_data.get("monthly_revenue", 0.0)),
		"monthly_cost": float(building_data.get("monthly_cost", 0.0)),
		"monthly_property_tax": RealEstateValuationProcessor.calculate_monthly_property_tax(lot, building_data, sale_market_value, {}),
		"monthly_income": float(building_data.get("monthly_income", 0.0))
	}

## Calcula o fator de maturidade inicial para um building_data.
static func _calc_initial_maturity_factor(building_data: Dictionary) -> float:
	var maturity_months := int(building_data.get("maturity_months", 0))
	var initial_maturity := float(building_data.get("initial_maturity", 100.0))

	if maturity_months <= 0:
		return 1.0

	var maturity: float = clamp(initial_maturity, 0.0, 100.0)
	return _round_to(0.30 + (maturity / 100.0) * 0.85, 3)

## Cria um dicionário de transação padronizado.
static func _create_transaction(
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	source_module: String = "",
	asset_id: String = ""
) -> Dictionary:
	return {
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": source_module,
		"asset_id": asset_id
	}

## Arredonda para casas decimais.
static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
