extends RefCounted

## TerrainFlowProcessor — fachada de aplicacao para terreno e obras.
##
## TerrainProcessor decide a regra; este fluxo padroniza o retorno para o
## GameState aplicar lotes, participante, eventos e recalculos derivados.

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const TerrainProcessor := preload("res://scripts/core/terrain_processor.gd")

static func purchase_lot(
	lot_id: String,
	lot: Dictionary,
	participant: Dictionary,
	participant_id: String,
	date_text: String
) -> Dictionary:
	var purchase_result := TerrainProcessor.purchase_lot(lot, participant, participant_id, date_text)
	if not bool(purchase_result.get("ok", false)):
		return purchase_result

	var updated_lot: Dictionary = purchase_result.get("lot", lot)
	var updated_participant: Dictionary = purchase_result.get("participant", participant)
	var result := {
		"ok": true,
		"lot_id": lot_id,
		"participant_id": participant_id,
		"price": float(purchase_result.get("price", 0.0)),
		"lot": updated_lot.duplicate(true),
		"participant": updated_participant
	}
	return _flow_result(result, updated_participant, {lot_id: updated_lot}, EventCatalog.LOT_PURCHASED, result)

static func construct_on_lot(
	lot_id: String,
	lot: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	date_text: String
) -> Dictionary:
	var construction_result := TerrainProcessor.construct_on_lot(
		lot, building_data, building_id, participant, participant_id, date_text
	)
	if not bool(construction_result.get("ok", false)):
		return construction_result

	var updated_lot: Dictionary = construction_result.get("lot", lot)
	var updated_participant: Dictionary = construction_result.get("participant", participant)
	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(construction_result.get("cost", 0.0)),
		"lot": updated_lot.duplicate(true),
		"participant": updated_participant
	}
	return _flow_result(result, updated_participant, {lot_id: updated_lot}, EventCatalog.BUILDING_CONSTRUCTED, result, "building_constructed")

static func start_construction_on_lot(
	lot_id: String,
	lot: Dictionary,
	map_lots: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	date_text: String
) -> Dictionary:
	var construction_result := TerrainProcessor.start_construction_on_lot_group(
		lot, map_lots, building_data, building_id, participant, participant_id, date_text
	)
	if not bool(construction_result.get("ok", false)):
		return construction_result

	var updated_lot: Dictionary = construction_result.get("lot", lot)
	var updated_lots: Dictionary = construction_result.get("updated_lots", {})
	if updated_lots.is_empty():
		updated_lots = {lot_id: updated_lot}
	var updated_participant: Dictionary = construction_result.get("participant", participant)
	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(construction_result.get("cost", 0.0)),
		"construction_days": int(construction_result.get("construction_days", 0)),
		"lot": updated_lot.duplicate(true),
		"updated_lots": updated_lots,
		"lot_group": construction_result.get("lot_group", {}),
		"participant": updated_participant
	}
	return _flow_result(result, updated_participant, updated_lots, EventCatalog.CONSTRUCTION_STARTED, result)

static func demolish_building_on_lot(
	primary_lot_id: String,
	lot: Dictionary,
	map_lots: Dictionary,
	participant: Dictionary,
	participant_id: String,
	date_text: String
) -> Dictionary:
	var demolition_result := TerrainProcessor.demolish_building_group(
		lot, map_lots, participant, participant_id, date_text
	)
	if not bool(demolition_result.get("ok", false)):
		return demolition_result

	var updated_lots: Dictionary = demolition_result.get("updated_lots", {})
	var updated_participant: Dictionary = demolition_result.get("participant", participant)
	var result := {
		"ok": true,
		"operation": "demolition",
		"lot_id": primary_lot_id,
		"building_id": str(demolition_result.get("building_id", "")),
		"participant_id": participant_id,
		"cost": float(demolition_result.get("cost", 0.0)),
		"lot": updated_lots.get(primary_lot_id, lot),
		"updated_lots": updated_lots,
		"participant": updated_participant
	}
	return _flow_result(result, updated_participant, updated_lots, EventCatalog.LOT_VISUAL_STATE_CHANGED, result, "building_demolished")

static func reform_building_on_lot(
	primary_lot_id: String,
	lot: Dictionary,
	map_lots: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	date_text: String
) -> Dictionary:
	var reform_result := TerrainProcessor.reform_building_group(
		lot, map_lots, building_data, building_id, participant, participant_id, date_text
	)
	if not bool(reform_result.get("ok", false)):
		return reform_result

	var updated_lots: Dictionary = reform_result.get("updated_lots", {})
	var updated_participant: Dictionary = reform_result.get("participant", participant)
	var result := {
		"ok": true,
		"operation": "reform",
		"lot_id": primary_lot_id,
		"building_id": building_id,
		"previous_building_id": str(reform_result.get("previous_building_id", "")),
		"participant_id": participant_id,
		"cost": float(reform_result.get("cost", 0.0)),
		"construction_days": int(reform_result.get("construction_days", 0)),
		"lot": updated_lots.get(primary_lot_id, lot),
		"updated_lots": updated_lots,
		"lot_group": reform_result.get("lot_group", {}),
		"participant": updated_participant
	}
	return _flow_result(result, updated_participant, updated_lots, EventCatalog.CONSTRUCTION_STARTED, result)

static func fast_track_construction_on_lot(
	lot_id: String,
	lot: Dictionary,
	building_data: Dictionary,
	building_id: String,
	participant: Dictionary,
	participant_id: String,
	date_text: String
) -> Dictionary:
	var fast_track_result := TerrainProcessor.fast_track_construction(
		lot, building_data, participant, participant_id, date_text
	)
	if not bool(fast_track_result.get("ok", false)):
		return fast_track_result

	var updated_lot: Dictionary = fast_track_result.get("lot", lot)
	var updated_participant: Dictionary = fast_track_result.get("participant", participant)
	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(fast_track_result.get("cost", 0.0)),
		"reduced_days": int(fast_track_result.get("reduced_days", 0)),
		"remaining_days": int(fast_track_result.get("remaining_days", 0)),
		"new_remaining_days": int(fast_track_result.get("new_remaining_days", 0)),
		"lot": updated_lot.duplicate(true),
		"updated_lots": {lot_id: updated_lot.duplicate(true)},
		"participant": updated_participant
	}
	return _flow_result(result, updated_participant, {lot_id: updated_lot}, EventCatalog.CONSTRUCTION_PROGRESS_UPDATED, result)

static func _flow_result(
	public_result: Dictionary,
	participant: Dictionary,
	updated_lots: Dictionary,
	event_name: String,
	event_data: Dictionary,
	recalculate_reason: String = ""
) -> Dictionary:
	return {
		"ok": true,
		"result": public_result,
		"participant": participant,
		"updated_lots": updated_lots,
		"events": [{"name": event_name, "data": event_data}],
		"recalculate_reason": recalculate_reason
	}
