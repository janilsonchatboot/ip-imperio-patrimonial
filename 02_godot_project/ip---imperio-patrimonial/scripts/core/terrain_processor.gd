extends RefCounted

# TerrainProcessor — dominio de terrenos, propriedade e obras iniciais.
#
# Modulo 4 — concentra compra de lote, construcao instantanea de
# compatibilidade e inicio de obra. GameState permanece como fachada para
# mapa, eventos, recalc de populacao/receita e integracao com UI/NPCs.

const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")
const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")

const LOT_TYPE_RANKS := {
	"lot_micro": 1,
	"lot_small": 2,
	"lot_medium": 3,
	"lot_large": 4,
	"lot_strategic": 5
}
const DEMOLITION_COST_RATE := 0.05
const REFORM_MIN_COST_RATE := 0.35
const REFORM_DAY_FACTOR := 0.65
const KITNET_BUILDING_PREFIX := "kitnet"
const CONDO_BUILDING_PREFIX := "condominio"

static func purchase_lot(
	lot: Dictionary,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var lot_id := str(lot.get("lot_id", ""))
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "available":
		return {"ok": false, "reason": "Lote indisponivel para compra.", "lot_id": lot_id}
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	var price := float(lot.get("price", 0.0))
	if price <= 0.0:
		return {"ok": false, "reason": "Preco invalido.", "lot_id": lot_id}
	if not Participant.can_afford(participant, price):
		return {
			"ok": false,
			"reason": "Saldo insuficiente.",
			"lot_id": lot_id,
			"required_cash": price,
			"current_cash": float(participant.get("cash", 0.0))
		}

	var updated_participant := Participant.spend_cash(participant, price)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id}

	var updated_lot := lot.duplicate(true)
	updated_lot["status"] = "owned"
	updated_lot["owner_id"] = participant_id
	updated_lot["visual_state"] = "terreno_vazio"

	updated_participant = Participant.add_asset(updated_participant, create_land_asset(updated_lot))
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(transaction_date, "land_purchase", -price, "Compra do terreno %s" % lot_id, "expense", "land", lot_id)
	)

	return {
		"ok": true,
		"lot_id": lot_id,
		"participant_id": participant_id,
		"price": price,
		"lot": updated_lot,
		"participant": updated_participant
	}

static func construct_on_lot(
	lot: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var validation := _validate_building_operation(lot, building_data, building_id, participant, participant_id, false)
	if not bool(validation.get("ok", false)):
		return validation

	var lot_id := str(lot.get("lot_id", ""))
	var cost := float(building_data.get("cost", 0.0))
	var updated_participant := Participant.spend_cash(participant, cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id, "building_id": building_id}

	var updated_lot := lot.duplicate(true)
	var land_value := float(updated_lot.get("price", updated_lot.get("market_value", 0.0)))
	var sale_market_value := RealEstateValuationProcessor.calculate_private_sale_market_value(updated_lot, building_data)
	updated_lot["building_type"] = building_id
	updated_lot["visual_state"] = "ativo_concluido"
	updated_lot["building_cost"] = cost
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
	updated_lot["upt_occupied"] = int(building_data.get("upt_cost", 0))

	var asset_id := "%s_%s" % [lot_id, building_id]
	var building_asset := ConstructionProcessor.create_building_asset(asset_id, updated_lot, building_data)
	updated_participant = Participant.add_asset(updated_participant, building_asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(transaction_date, "construction", -cost, "Construcao %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", asset_id)
	)

	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"lot": updated_lot,
		"participant": updated_participant
	}

static func start_construction_on_lot(
	lot: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var validation := _validate_building_operation(lot, building_data, building_id, participant, participant_id, true)
	if not bool(validation.get("ok", false)):
		return validation

	var lot_id := str(lot.get("lot_id", ""))
	var cost := float(building_data.get("cost", 0.0))
	var updated_participant := Participant.spend_cash(participant, cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id, "building_id": building_id}

	var construction_days := ConstructionProcessor.get_building_construction_days(building_data)
	var updated_lot := lot.duplicate(true)
	updated_lot["status"] = "under_construction"
	updated_lot["visual_state"] = "obra_em_andamento"
	updated_lot["planned_building_type"] = building_id
	updated_lot["construction_days_total"] = construction_days
	updated_lot["construction_days_remaining"] = construction_days
	updated_lot["building_cost"] = cost
	updated_lot["upt_occupied"] = int(building_data.get("upt_cost", 0))

	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(transaction_date, "construction_started", -cost, "Inicio da obra %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", "%s_%s" % [lot_id, building_id])
	)

	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"construction_days": construction_days,
		"lot": updated_lot,
		"participant": updated_participant
	}

static func create_land_asset(lot: Dictionary) -> Dictionary:
	return {
		"id": str(lot.get("lot_id", "")),
		"type": "land",
		"neighborhood_id": str(lot.get("neighborhood_id", "")),
		"location_class": str(lot.get("location_class", "")),
		"regional_vocation": str(lot.get("regional_vocation", "")),
		"lot_type_id": str(lot.get("lot_type_id", "")),
		"upt_capacity": int(lot.get("upt_capacity", 0)),
		"upt_occupied": int(lot.get("upt_occupied", 0)),
		"market_value": float(lot.get("price", 0.0)),
		"taxable_market_value": float(lot.get("price", 0.0)),
		"sale_market_value": float(lot.get("price", 0.0)),
		"monthly_revenue": 0.0,
		"monthly_cost": 0.0,
		"monthly_income": 0.0
	}

static func get_building_lot_group(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	building_data: Dictionary,
	participant_id: String,
	check_planned_building: bool = true
) -> Dictionary:
	var building_upt: int = int(building_data.get("upt_cost", 0))
	var primary_lot_id: String = str(primary_lot.get("lot_id", ""))
	if building_upt <= 0:
		return {"ok": false, "reason": "UPT da construcao invalida.", "lot_ids": [], "total_upt": 0}
	if not _is_lot_available_for_group(primary_lot, participant_id, check_planned_building):
		return {"ok": false, "reason": "Lote principal nao esta livre para anexacao.", "lot_ids": [], "total_upt": 0}

	var primary_meets_min_lot_type: bool = _lot_meets_minimum_type(primary_lot, building_data)
	var allows_annexation: bool = bool(building_data.get("allow_lot_annexation", false))
	if not primary_meets_min_lot_type and not allows_annexation:
		return {
			"ok": false,
			"reason": "%s exige %s ou superior." % [
				str(building_data.get("name", "Construcao")),
				_get_lot_type_label(str(building_data.get("min_lot_type", "")))
			],
			"lot_ids": [],
			"total_upt": 0,
			"required_upt": building_upt
		}

	var selected_lots: Array[Dictionary] = [primary_lot]
	var total_upt: int = int(primary_lot.get("upt_capacity", 0))
	if total_upt >= building_upt and primary_meets_min_lot_type:
		return {
			"ok": true,
			"lot_ids": [primary_lot_id],
			"total_upt": total_upt,
			"required_upt": building_upt
		}
	if not allows_annexation:
		return {
			"ok": false,
			"reason": "%s exige %d UPT em %s ou superior." % [
				str(building_data.get("name", "Construcao")),
				building_upt,
				_get_lot_type_label(str(building_data.get("min_lot_type", "")))
			],
			"lot_ids": [primary_lot_id],
			"total_upt": total_upt,
			"required_upt": building_upt
		}

	var candidates: Array[Dictionary] = _get_group_candidate_lots(primary_lot, map_lots, participant_id, check_planned_building)
	for candidate: Dictionary in candidates:
		selected_lots.append(candidate)
		total_upt += int(candidate.get("upt_capacity", 0))
		if total_upt >= building_upt:
			break

	if total_upt < building_upt:
		return {
			"ok": false,
			"reason": "UPT insuficiente. Compre lotes vizinhos livres para anexar a obra.",
			"lot_ids": _lot_ids_from_lots(selected_lots),
			"total_upt": total_upt,
			"required_upt": building_upt
		}

	return {
		"ok": true,
		"lot_ids": _lot_ids_from_lots(selected_lots),
		"total_upt": total_upt,
		"required_upt": building_upt
	}

static func start_construction_on_lot_group(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var group: Dictionary = get_building_lot_group(primary_lot, map_lots, building_data, participant_id, true)
	if not bool(group.get("ok", false)):
		return group

	var validation_lot := primary_lot.duplicate(true)
	validation_lot["upt_capacity"] = int(group.get("total_upt", primary_lot.get("upt_capacity", 0)))
	var validation: Dictionary = _validate_building_operation(validation_lot, building_data, building_id, participant, participant_id, true)
	if not bool(validation.get("ok", false)):
		return validation

	var lot_id: String = str(primary_lot.get("lot_id", ""))
	var cost: float = float(building_data.get("cost", 0.0))
	var updated_participant: Dictionary = Participant.spend_cash(participant, cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id, "building_id": building_id}

	var construction_days: int = ConstructionProcessor.get_building_construction_days(building_data)
	var lot_ids: Array = group.get("lot_ids", [lot_id])
	var updated_lots: Dictionary = _reserve_lot_group_for_construction(map_lots, lot_ids, building_data, building_id, construction_days)

	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(transaction_date, "construction_started", -cost, "Inicio da obra %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", "%s_%s" % [lot_id, building_id])
	)

	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"construction_days": construction_days,
		"lot": updated_lots.get(lot_id, primary_lot),
		"updated_lots": updated_lots,
		"participant": updated_participant,
		"lot_group": group
	}

static func get_demolition_quote(lot: Dictionary) -> Dictionary:
	var validation: Dictionary = _validate_existing_building_lot(lot, str(lot.get("owner_id", "")))
	if not bool(validation.get("ok", false)):
		return validation

	var lot_id: String = str(lot.get("lot_id", ""))
	var building_cost: float = float(lot.get("building_cost", 0.0))
	if building_cost <= 0.0:
		building_cost = float(lot.get("building_market_value", 0.0)) * 0.35
	var demolition_cost: float = _round_to(maxf(0.0, building_cost * DEMOLITION_COST_RATE), 2)
	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": str(lot.get("building_type", "")),
		"cost": demolition_cost
	}

static func demolish_building_group(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var validation: Dictionary = _validate_existing_building_lot(primary_lot, participant_id)
	if not bool(validation.get("ok", false)):
		return validation
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": str(primary_lot.get("lot_id", "")), "participant_id": participant_id}

	var quote: Dictionary = get_demolition_quote(primary_lot)
	if not bool(quote.get("ok", false)):
		return quote

	var cost: float = float(quote.get("cost", 0.0))
	if cost > 0.0 and not Participant.can_afford(participant, cost):
		return {
			"ok": false,
			"reason": "Saldo insuficiente para demolir.",
			"lot_id": str(primary_lot.get("lot_id", "")),
			"required_cash": cost,
			"current_cash": float(participant.get("cash", 0.0))
		}

	var primary_id: String = str(primary_lot.get("lot_id", ""))
	var building_id: String = str(primary_lot.get("building_type", ""))
	var updated_participant: Dictionary = participant.duplicate(true)
	if cost > 0.0:
		updated_participant = Participant.spend_cash(updated_participant, cost)
		if not bool(updated_participant.get("transaction_ok", false)):
			return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": primary_id}

	updated_participant = _remove_building_assets_for_lot(updated_participant, primary_id)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(transaction_date, "demolition", -cost, "Demolicao de %s em %s" % [building_id, primary_id], "expense", "construction", "%s_%s" % [primary_id, building_id])
	)
	updated_participant = _refresh_participant_financials(updated_participant)

	var lot_ids: Array[String] = _get_linked_lot_ids(primary_lot, map_lots)
	var updated_lots: Dictionary = {}
	for lot_id in lot_ids:
		if not map_lots.has(lot_id):
			continue
		var lot: Dictionary = (map_lots[lot_id] as Dictionary).duplicate(true)
		lot = _clear_lot_building_state(lot)
		updated_lots[lot_id] = lot

	return {
		"ok": true,
		"lot_id": primary_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"lot": updated_lots.get(primary_id, primary_lot),
		"updated_lots": updated_lots,
		"participant": updated_participant
	}

static func get_reform_lot_group_preview(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	target_building_data: Dictionary,
	target_building_id: String,
	participant_id: String
) -> Dictionary:
	var validation: Dictionary = _validate_reform_target(primary_lot, target_building_data, target_building_id, participant_id)
	if not bool(validation.get("ok", false)):
		return validation

	var current_building_id: String = str(primary_lot.get("building_type", ""))
	if _is_vertical_same_family_reform(current_building_id, target_building_id):
		var lot_ids := _get_existing_vertical_reform_lot_ids(primary_lot, map_lots)
		return {
			"ok": true,
			"lot_ids": lot_ids,
			"total_upt": _sum_lot_upt_capacity(map_lots, lot_ids),
			"required_upt": int(target_building_data.get("upt_cost", 1)),
			"vertical_reform": true
		}

	var simulated_primary_lot: Dictionary = primary_lot.duplicate(true)
	simulated_primary_lot["building_type"] = ""
	simulated_primary_lot["planned_building_type"] = ""
	simulated_primary_lot["reserved_by_lot_id"] = ""
	simulated_primary_lot["upt_capacity"] = int(primary_lot.get("upt_capacity", 0))
	return get_building_lot_group(simulated_primary_lot, map_lots, target_building_data, participant_id, true)

static func reform_building_group(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	target_building_data: Dictionary,
	target_building_id: String,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var validation: Dictionary = _validate_reform_target(primary_lot, target_building_data, target_building_id, participant_id)
	if not bool(validation.get("ok", false)):
		return validation
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": str(primary_lot.get("lot_id", "")), "participant_id": participant_id}

	var group: Dictionary = get_reform_lot_group_preview(primary_lot, map_lots, target_building_data, target_building_id, participant_id)
	if not bool(group.get("ok", false)):
		return group

	var primary_id: String = str(primary_lot.get("lot_id", ""))
	var previous_building_id: String = str(primary_lot.get("building_type", ""))
	var reform_cost: float = get_reform_cost(primary_lot, target_building_data)
	if not Participant.can_afford(participant, reform_cost):
		return {
			"ok": false,
			"reason": "Saldo insuficiente para reformar.",
			"lot_id": primary_id,
			"building_id": target_building_id,
			"required_cash": reform_cost,
			"current_cash": float(participant.get("cash", 0.0))
		}

	var updated_participant: Dictionary = Participant.spend_cash(participant, reform_cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": primary_id, "building_id": target_building_id}

	updated_participant = _remove_building_assets_for_lot(updated_participant, primary_id)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(transaction_date, "building_reform_started", -reform_cost, "Reforma %s para %s em %s" % [previous_building_id, str(target_building_data.get("name", target_building_id)), primary_id], "expense", "construction", "%s_%s" % [primary_id, target_building_id])
	)
	updated_participant = _refresh_participant_financials(updated_participant)

	var construction_days: int = _get_reform_construction_days(target_building_data)
	var updated_lots: Dictionary = _reserve_lot_group_for_construction(map_lots, group.get("lot_ids", [primary_id]), target_building_data, target_building_id, construction_days)
	if updated_lots.has(primary_id):
		var primary_update: Dictionary = updated_lots[primary_id]
		primary_update["previous_building_type"] = previous_building_id
		primary_update["reform_cost"] = reform_cost
		primary_update["building_cost"] = float(target_building_data.get("cost", reform_cost))
		updated_lots[primary_id] = primary_update

	return {
		"ok": true,
		"lot_id": primary_id,
		"building_id": target_building_id,
		"previous_building_id": previous_building_id,
		"participant_id": participant_id,
		"cost": reform_cost,
		"construction_days": construction_days,
		"lot": updated_lots.get(primary_id, primary_lot),
		"updated_lots": updated_lots,
		"participant": updated_participant,
		"lot_group": group
	}

static func get_reform_cost(current_lot: Dictionary, target_building_data: Dictionary) -> float:
	var current_cost: float = float(current_lot.get("building_cost", 0.0))
	var target_cost: float = float(target_building_data.get("cost", 0.0))
	if _is_vertical_same_family_reform(str(current_lot.get("building_type", "")), str(target_building_data.get("id", ""))):
		return _round_to(maxf(target_cost - current_cost, 0.0), 2)
	return _round_to(maxf(target_cost - current_cost, target_cost * REFORM_MIN_COST_RATE), 2)

static func get_construction_fast_track_quote(lot: Dictionary, building_data: Dictionary) -> Dictionary:
	return ConstructionProcessor.get_fast_track_quote(lot, building_data)

static func fast_track_construction(
	lot: Dictionary,
	building_data: Dictionary,
	participant: Dictionary,
	participant_id: String,
	transaction_date: String
) -> Dictionary:
	var quote := ConstructionProcessor.get_fast_track_quote(lot, building_data)
	if not bool(quote.get("ok", false)):
		return quote

	var lot_id: String = str(lot.get("lot_id", ""))
	if str(lot.get("owner_id", "")) != participant_id:
		return {"ok": false, "reason": "Participante nao e dono da obra.", "lot_id": lot_id}
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	var cost: float = float(quote.get("cost", 0.0))
	if not Participant.can_afford(participant, cost):
		return {
			"ok": false,
			"reason": "Saldo insuficiente para acelerar obra.",
			"lot_id": lot_id,
			"required_cash": cost,
			"current_cash": float(participant.get("cash", 0.0))
		}

	var updated_participant := Participant.spend_cash(participant, cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id}

	var building_id: String = str(quote.get("building_id", lot.get("planned_building_type", "")))
	var updated_lot := ConstructionProcessor.apply_fast_track(lot, quote)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(
			transaction_date,
			"construction_fast_track",
			-cost,
			"Aceleracao da obra %s em %s (-%d dias)" % [
				str(building_data.get("name", building_id)),
				lot_id,
				int(quote.get("reduced_days", 0))
			],
			"expense",
			"construction",
			"%s_%s" % [lot_id, building_id]
		)
	)

	return {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"reduced_days": int(quote.get("reduced_days", 0)),
		"remaining_days": int(quote.get("remaining_days", 0)),
		"new_remaining_days": int(quote.get("new_remaining_days", 0)),
		"lot": updated_lot,
		"participant": updated_participant,
		"quote": quote
	}

static func _validate_building_operation(
	lot: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	check_planned_building: bool
) -> Dictionary:
	var lot_id := str(lot.get("lot_id", ""))
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "owned":
		var reason := "Lote nao esta livre para obra." if check_planned_building else "Lote nao pertence a participante."
		return {"ok": false, "reason": reason, "lot_id": lot_id}
	if str(lot.get("owner_id", "")) != participant_id:
		return {"ok": false, "reason": "Participante nao e dono do lote.", "lot_id": lot_id, "participant_id": participant_id}
	if not str(lot.get("building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote ja possui construcao.", "lot_id": lot_id}
	if check_planned_building and not str(lot.get("planned_building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote ja possui obra em andamento.", "lot_id": lot_id}
	if not str(lot.get("reserved_by_lot_id", "")).is_empty():
		return {"ok": false, "reason": "Lote anexado a outra obra.", "lot_id": lot_id}
	if building_data.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": lot_id, "building_id": building_id}
	if int(building_data.get("upt_cost", 0)) > int(lot.get("upt_capacity", 0)):
		return {"ok": false, "reason": "Construcao excede a capacidade UPT do lote.", "lot_id": lot_id, "building_id": building_id}
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	var cost := float(building_data.get("cost", 0.0))
	if cost <= 0.0:
		return {"ok": false, "reason": "Custo invalido.", "lot_id": lot_id, "building_id": building_id}
	if not Participant.can_afford(participant, cost):
		return {
			"ok": false,
			"reason": "Saldo insuficiente.",
			"lot_id": lot_id,
			"building_id": building_id,
			"required_cash": cost,
			"current_cash": float(participant.get("cash", 0.0))
		}

	return {"ok": true}

static func _is_lot_available_for_group(lot: Dictionary, participant_id: String, check_planned_building: bool) -> bool:
	if lot.is_empty():
		return false
	if str(lot.get("status", "")) != "owned":
		return false
	if str(lot.get("owner_id", "")) != participant_id:
		return false
	if not str(lot.get("building_type", "")).is_empty():
		return false
	if check_planned_building and not str(lot.get("planned_building_type", "")).is_empty():
		return false
	if not str(lot.get("reserved_by_lot_id", "")).is_empty():
		return false
	return int(lot.get("upt_capacity", 0)) > 0

static func _get_group_candidate_lots(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	participant_id: String,
	check_planned_building: bool
) -> Array[Dictionary]:
	var primary_id: String = str(primary_lot.get("lot_id", ""))
	var primary_x: int = int(primary_lot.get("grid_x", 0))
	var primary_z: int = int(primary_lot.get("grid_z", 0))
	var neighborhood_id: String = str(primary_lot.get("neighborhood_id", ""))
	var candidates: Array[Dictionary] = []

	for lot_data in map_lots.values():
		if typeof(lot_data) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_data
		if str(lot.get("lot_id", "")) == primary_id:
			continue
		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue
		if not _is_lot_available_for_group(lot, participant_id, check_planned_building):
			continue
		if not _is_lot_in_same_local_block(primary_lot, lot, map_lots):
			continue
		candidates.append(lot)

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var distance_a: int = absi(int(a.get("grid_x", 0)) - primary_x) + absi(int(a.get("grid_z", 0)) - primary_z)
		var distance_b: int = absi(int(b.get("grid_x", 0)) - primary_x) + absi(int(b.get("grid_z", 0)) - primary_z)
		if distance_a == distance_b:
			return float(a.get("price", 0.0)) < float(b.get("price", 0.0))
		return distance_a < distance_b
	)
	return candidates

static func _is_lot_in_same_local_block(primary_lot: Dictionary, candidate_lot: Dictionary, map_lots: Dictionary) -> bool:
	var neighborhood_id := str(primary_lot.get("neighborhood_id", ""))
	if neighborhood_id.is_empty() or str(candidate_lot.get("neighborhood_id", "")) != neighborhood_id:
		return false
	var bounds := _get_neighborhood_grid_bounds(map_lots, neighborhood_id)
	if bounds.is_empty():
		return true

	var primary_x := int(primary_lot.get("grid_x", 0))
	var primary_z := int(primary_lot.get("grid_z", 0))
	var candidate_x := int(candidate_lot.get("grid_x", 0))
	var candidate_z := int(candidate_lot.get("grid_z", 0))
	return (
		not _crosses_local_road_boundary(primary_x, candidate_x, "x", bounds, neighborhood_id)
		and not _crosses_local_road_boundary(primary_z, candidate_z, "z", bounds, neighborhood_id)
	)

static func _crosses_local_road_boundary(from_grid: int, to_grid: int, axis: String, bounds: Dictionary, neighborhood_id: String) -> bool:
	var min_grid := mini(from_grid, to_grid)
	var max_grid := maxi(from_grid, to_grid)
	if min_grid == max_grid:
		return false
	var boundaries := RoadLayerBuilder._get_local_road_boundaries(
		neighborhood_id,
		int(bounds.get("min_grid_%s" % axis, min_grid)),
		int(bounds.get("max_grid_%s" % axis, max_grid)),
		axis
	)
	for boundary_data in boundaries:
		var boundary := int(boundary_data)
		if boundary > min_grid and boundary <= max_grid:
			return true
	return false

static func _get_neighborhood_grid_bounds(map_lots: Dictionary, neighborhood_id: String) -> Dictionary:
	var result := {}
	for lot_data in map_lots.values():
		if typeof(lot_data) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_data
		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue
		var lot_x := int(lot.get("grid_x", 0))
		var lot_z := int(lot.get("grid_z", 0))
		if result.is_empty():
			result = {
				"min_grid_x": lot_x,
				"max_grid_x": lot_x,
				"min_grid_z": lot_z,
				"max_grid_z": lot_z
			}
			continue
		result["min_grid_x"] = mini(int(result.get("min_grid_x", lot_x)), lot_x)
		result["max_grid_x"] = maxi(int(result.get("max_grid_x", lot_x)), lot_x)
		result["min_grid_z"] = mini(int(result.get("min_grid_z", lot_z)), lot_z)
		result["max_grid_z"] = maxi(int(result.get("max_grid_z", lot_z)), lot_z)
	return result

static func _reserve_lot_group_for_construction(
	map_lots: Dictionary,
	lot_ids: Array,
	building_data: Dictionary,
	building_id: String,
	construction_days: int
) -> Dictionary:
	var updated_lots: Dictionary = {}
	var primary_id: String = str(lot_ids[0])
	var remaining_upt: int = int(building_data.get("upt_cost", 0))
	var total_upt: int = 0
	for lot_id_data in lot_ids:
		var lot_id: String = str(lot_id_data)
		total_upt += int(map_lots.get(lot_id, {}).get("upt_capacity", 0))

	for index in range(lot_ids.size()):
		var lot_id: String = str(lot_ids[index])
		var lot: Dictionary = map_lots.get(lot_id, {}).duplicate(true)
		var lot_capacity: int = int(lot.get("upt_capacity", 0))
		var occupied_upt: int = mini(lot_capacity, remaining_upt)
		remaining_upt = maxi(remaining_upt - occupied_upt, 0)

		if index == 0:
			lot["status"] = "under_construction"
			lot["building_type"] = ""
			lot["planned_building_type"] = building_id
			lot["construction_days_total"] = construction_days
			lot["construction_days_remaining"] = construction_days
			lot["building_cost"] = float(building_data.get("cost", 0.0))
			lot["building_market_value"] = 0.0
			lot["monthly_revenue"] = 0.0
			lot["monthly_cost"] = 0.0
			lot["monthly_property_tax"] = 0.0
			lot["monthly_income"] = 0.0
			lot["building_upt_occupied"] = int(building_data.get("upt_cost", 0))
			lot["combined_upt_capacity"] = total_upt
			lot["linked_lot_ids"] = lot_ids.duplicate(true)
		else:
			lot["reserved_by_lot_id"] = primary_id
			lot["reserved_for_building_type"] = building_id
		lot["visual_state"] = "obra_em_andamento" if index == 0 else "area_anexada"
		lot["upt_occupied"] = occupied_upt
		updated_lots[lot_id] = lot

	return updated_lots

static func _lot_ids_from_lots(lots: Array[Dictionary]) -> Array[String]:
	var ids: Array[String] = []
	for lot in lots:
		ids.append(str(lot.get("lot_id", "")))
	return ids

static func _lot_meets_minimum_type(lot: Dictionary, building_data: Dictionary) -> bool:
	var min_lot_type: String = str(building_data.get("min_lot_type", ""))
	if min_lot_type.is_empty():
		return true
	var lot_type: String = str(lot.get("lot_type_id", ""))
	return _lot_type_rank(lot_type) >= _lot_type_rank(min_lot_type)

static func _lot_type_rank(lot_type: String) -> int:
	return int(LOT_TYPE_RANKS.get(lot_type, 0))

static func _get_lot_type_label(lot_type: String) -> String:
	match lot_type:
		"lot_micro":
			return "Lote Micro"
		"lot_small":
			return "Lote Pequeno"
		"lot_medium":
			return "Lote Medio"
		"lot_large":
			return "Lote Grande"
		"lot_strategic":
			return "Lote Estrategico"
		_:
			return "lote compativel"

static func _validate_existing_building_lot(lot: Dictionary, participant_id: String) -> Dictionary:
	var lot_id: String = str(lot.get("lot_id", ""))
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if not str(lot.get("reserved_by_lot_id", "")).is_empty():
		return {"ok": false, "reason": "Use o lote principal do empreendimento.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "owned":
		return {"ok": false, "reason": "Lote precisa estar comprado e sem obra ativa.", "lot_id": lot_id}
	if str(lot.get("owner_id", "")) != participant_id:
		return {"ok": false, "reason": "Participante nao e dono do lote.", "lot_id": lot_id, "participant_id": participant_id}
	if str(lot.get("building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote nao possui empreendimento concluido.", "lot_id": lot_id}
	if not str(lot.get("planned_building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote ja possui obra em andamento.", "lot_id": lot_id}
	return {"ok": true}

static func _validate_reform_target(
	primary_lot: Dictionary,
	target_building_data: Dictionary,
	target_building_id: String,
	participant_id: String
) -> Dictionary:
	var validation: Dictionary = _validate_existing_building_lot(primary_lot, participant_id)
	if not bool(validation.get("ok", false)):
		return validation
	if target_building_data.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": str(primary_lot.get("lot_id", "")), "building_id": target_building_id}
	var current_building_id: String = str(primary_lot.get("building_type", ""))
	if current_building_id == target_building_id:
		return {"ok": false, "reason": "Escolha um empreendimento diferente para reformar.", "lot_id": str(primary_lot.get("lot_id", "")), "building_id": target_building_id}
	if _is_vertical_building_family_id(current_building_id) or _is_vertical_building_family_id(target_building_id):
		if not _is_vertical_same_family_reform(current_building_id, target_building_id):
			return {"ok": false, "reason": "Reforma vertical deve evoluir dentro da mesma familia de empreendimento.", "lot_id": str(primary_lot.get("lot_id", "")), "building_id": target_building_id}
	if float(target_building_data.get("cost", 0.0)) <= float(primary_lot.get("building_cost", 0.0)):
		return {"ok": false, "reason": "Reforma deve evoluir para empreendimento de maior valor.", "lot_id": str(primary_lot.get("lot_id", "")), "building_id": target_building_id}
	return {"ok": true}

static func _is_kitnet_building_id(building_id: String) -> bool:
	return building_id.begins_with(KITNET_BUILDING_PREFIX)

static func _is_condo_building_id(building_id: String) -> bool:
	return building_id.begins_with(CONDO_BUILDING_PREFIX)

static func _is_vertical_building_family_id(building_id: String) -> bool:
	return _is_kitnet_building_id(building_id) or _is_condo_building_id(building_id)

static func _is_vertical_same_family_reform(current_building_id: String, target_building_id: String) -> bool:
	return (
		(
			(
				_is_kitnet_building_id(current_building_id)
				and _is_kitnet_building_id(target_building_id)
			)
			or (
				_is_condo_building_id(current_building_id)
				and _is_condo_building_id(target_building_id)
			)
		)
		and current_building_id != target_building_id
	)

static func _get_existing_vertical_reform_lot_ids(primary_lot: Dictionary, map_lots: Dictionary) -> Array[String]:
	var primary_id := str(primary_lot.get("lot_id", ""))
	var linked_lot_ids: Array = primary_lot.get("linked_lot_ids", [])
	var lot_ids: Array[String] = []
	if linked_lot_ids.is_empty():
		lot_ids.append(primary_id)
	else:
		for lot_id_data in linked_lot_ids:
			var lot_id := str(lot_id_data)
			if not lot_id.is_empty() and map_lots.has(lot_id) and not lot_ids.has(lot_id):
				lot_ids.append(lot_id)
	if lot_ids.is_empty():
		lot_ids.append(primary_id)
	return lot_ids

static func _sum_lot_upt_capacity(map_lots: Dictionary, lot_ids: Array[String]) -> int:
	var total := 0
	for lot_id in lot_ids:
		total += int(map_lots.get(lot_id, {}).get("upt_capacity", 0))
	return total

static func _get_reform_construction_days(target_building_data: Dictionary) -> int:
	return maxi(30, int(ceil(float(ConstructionProcessor.get_building_construction_days(target_building_data)) * REFORM_DAY_FACTOR)))

static func _get_linked_lot_ids(primary_lot: Dictionary, map_lots: Dictionary) -> Array[String]:
	var primary_id: String = str(primary_lot.get("lot_id", ""))
	var lot_ids: Array[String] = [primary_id]
	var linked_lot_ids: Array = primary_lot.get("linked_lot_ids", [])
	for linked_lot_id_data in linked_lot_ids:
		var linked_lot_id: String = str(linked_lot_id_data)
		if not linked_lot_id.is_empty() and not lot_ids.has(linked_lot_id):
			lot_ids.append(linked_lot_id)
	for lot_data in map_lots.values():
		if typeof(lot_data) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_data
		if str(lot.get("reserved_by_lot_id", "")) == primary_id:
			var lot_id: String = str(lot.get("lot_id", ""))
			if not lot_id.is_empty() and not lot_ids.has(lot_id):
				lot_ids.append(lot_id)
	return lot_ids

static func _clear_lot_building_state(lot: Dictionary) -> Dictionary:
	var updated_lot: Dictionary = lot.duplicate(true)
	updated_lot["status"] = "owned"
	updated_lot["visual_state"] = "terreno_vazio"
	updated_lot["building_type"] = ""
	updated_lot["planned_building_type"] = ""
	updated_lot["previous_building_type"] = ""
	updated_lot["reserved_by_lot_id"] = ""
	updated_lot["reserved_for_building_type"] = ""
	updated_lot["linked_lot_ids"] = []
	updated_lot["construction_days_total"] = 0
	updated_lot["construction_days_remaining"] = 0
	updated_lot["construction_fast_tracks_used"] = 0
	updated_lot["construction_acceleration_cost_total"] = 0.0
	updated_lot["building_cost"] = 0.0
	updated_lot["building_market_value"] = 0.0
	updated_lot["monthly_revenue"] = 0.0
	updated_lot["monthly_cost"] = 0.0
	updated_lot["monthly_property_tax"] = 0.0
	updated_lot["pass_through_cap_rate"] = 0.0
	updated_lot["cost_model"] = ""
	updated_lot["monthly_income"] = 0.0
	updated_lot["building_upt_occupied"] = 0
	updated_lot["combined_upt_capacity"] = 0
	updated_lot["upt_occupied"] = 0
	return updated_lot

static func _remove_building_assets_for_lot(participant: Dictionary, lot_id: String) -> Dictionary:
	var updated: Dictionary = participant.duplicate(true)
	var filtered_assets: Array = []
	for asset_data in updated.get("assets", []):
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		var is_target_building: bool = (
			str(asset.get("type", "")) == "building"
			and (
				str(asset.get("landplot_id", "")) == lot_id
				or str(asset.get("id", "")).begins_with("%s_" % lot_id)
			)
		)
		if not is_target_building:
			filtered_assets.append(asset.duplicate(true))
	updated["assets"] = filtered_assets
	return updated

static func _refresh_participant_financials(participant: Dictionary) -> Dictionary:
	var updated: Dictionary = participant.duplicate(true)
	updated["net_worth"] = Participant.calculate_net_worth(updated)
	updated["gross_monthly_revenue"] = Participant.calculate_gross_monthly_revenue(updated)
	updated["monthly_costs"] = Participant.calculate_monthly_costs(updated)
	updated["monthly_income"] = Participant.calculate_monthly_income(updated)
	return Participant.refresh_level(updated)

static func _create_transaction(
	transaction_date: String,
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	source_module: String = "",
	asset_id: String = ""
) -> Dictionary:
	return {
		"date": transaction_date,
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": source_module,
		"asset_id": asset_id
	}

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
