extends RefCounted

## ConstructionFlowProcessor — fluxos diarios de obra.
##
## ConstructionProcessor calcula progresso/finalizacao do lote; este fluxo aplica
## participantes, lotes anexados e eventos para manter o GameState como fachada.

const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const Participant := preload("res://scripts/participants/participant.gd")

static func process_daily_progress(
	map_lots: Dictionary,
	player: Dictionary,
	npcs: Array[Dictionary],
	building_types: Dictionary,
	date_text: String
) -> Dictionary:
	var construction_result := ConstructionProcessor.process_construction_progress(map_lots, building_types)
	var updated_map_lots := map_lots.duplicate(true)
	var construction_updated_lots: Dictionary = construction_result.get("updated_lots", {})
	for lot_id in construction_updated_lots:
		updated_map_lots[lot_id] = construction_updated_lots[lot_id]

	var updated_player := player
	var updated_npcs := npcs.duplicate(true)
	var events: Array[Dictionary] = []
	var completed_constructions: Array = construction_result.get("completed", [])
	for completed in completed_constructions:
		if typeof(completed) != TYPE_DICTIONARY:
			continue
		var apply_result := _apply_completed_construction(
			completed,
			updated_map_lots,
			updated_player,
			updated_npcs,
			building_types,
			date_text
		)
		updated_map_lots = apply_result.get("map_lots", updated_map_lots)
		updated_player = apply_result.get("player", updated_player)
		updated_npcs = apply_result.get("npcs", updated_npcs)
		events.append_array(apply_result.get("events", []))

	construction_result["completed"] = completed_constructions
	construction_result["updated_lots"] = construction_updated_lots
	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"map_lots": updated_map_lots,
		"construction_result": construction_result,
		"events": events
	}

static func _apply_completed_construction(
	completed: Dictionary,
	map_lots: Dictionary,
	player: Dictionary,
	npcs: Array[Dictionary],
	building_types: Dictionary,
	date_text: String
) -> Dictionary:
	var updated_map_lots := map_lots.duplicate(true)
	var updated_player := player
	var updated_npcs := npcs.duplicate(true)
	var events: Array[Dictionary] = []

	var lot_id := str(completed.get("lot_id", ""))
	if not lot_id.is_empty() and completed.has("lot"):
		updated_map_lots[lot_id] = completed["lot"]
		updated_map_lots = _finalize_linked_lots_for_completed_construction(
			updated_map_lots,
			lot_id,
			completed["lot"]
		)

	var participant_id := str(completed.get("participant_id", ""))
	var building_id := str(completed.get("building_id", ""))
	if participant_id.is_empty() or building_id.is_empty():
		return _result(updated_map_lots, updated_player, updated_npcs, events)

	var participant := _get_participant_by_id(participant_id, updated_player, updated_npcs)
	var building_data: Dictionary = building_types.get(building_id, {})
	if participant.is_empty() or building_data.is_empty():
		return _result(updated_map_lots, updated_player, updated_npcs, events)

	var asset_id := "%s_%s" % [lot_id, building_id]
	var building_asset := ConstructionProcessor.create_building_asset(asset_id, completed.get("lot", {}), building_data)
	var updated_participant := Participant.add_asset(participant, building_asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(
			date_text,
			"construction",
			-float(completed.get("cost", 0.0)),
			"Construcao %s em %s" % [str(building_data.get("name", building_id)), lot_id],
			"expense",
			"construction",
			asset_id
		)
	)
	var participant_result := _set_participant_by_id(participant_id, updated_participant, updated_player, updated_npcs)
	updated_player = participant_result.get("player", updated_player)
	updated_npcs = participant_result.get("npcs", updated_npcs)

	events.append({
		"name": EventCatalog.BUILDING_CONSTRUCTED,
		"data": {
			"lot_id": lot_id,
			"building_id": building_id,
			"participant_id": participant_id,
			"cost": completed.get("cost", 0.0),
			"lot": completed.get("lot", {}),
			"participant": updated_participant
		}
	})
	return _result(updated_map_lots, updated_player, updated_npcs, events)

static func _finalize_linked_lots_for_completed_construction(
	map_lots: Dictionary,
	primary_lot_id: String,
	primary_lot: Dictionary
) -> Dictionary:
	var updated_map_lots := map_lots.duplicate(true)
	var linked_lot_ids: Array = primary_lot.get("linked_lot_ids", [])
	if linked_lot_ids.size() <= 1:
		return updated_map_lots
	var building_id := str(primary_lot.get("building_type", primary_lot.get("planned_building_type", "")))
	for linked_lot_id_data in linked_lot_ids:
		var linked_lot_id := str(linked_lot_id_data)
		if linked_lot_id == primary_lot_id or not updated_map_lots.has(linked_lot_id):
			continue
		var linked_lot: Dictionary = updated_map_lots[linked_lot_id].duplicate(true)
		linked_lot["status"] = "owned"
		linked_lot["reserved_by_lot_id"] = primary_lot_id
		linked_lot["reserved_for_building_type"] = building_id
		linked_lot["visual_state"] = "area_anexada_concluida"
		updated_map_lots[linked_lot_id] = linked_lot
	return updated_map_lots

static func _get_participant_by_id(
	participant_id: String,
	player: Dictionary,
	npcs: Array[Dictionary]
) -> Dictionary:
	if participant_id == "player" or str(player.get("id", "")) == participant_id:
		return player
	for npc in npcs:
		if str(npc.get("id", "")) == participant_id:
			return npc
	return {}

static func _set_participant_by_id(
	participant_id: String,
	participant: Dictionary,
	player: Dictionary,
	npcs: Array[Dictionary]
) -> Dictionary:
	var updated_player := player
	var updated_npcs := npcs.duplicate(true)
	if participant_id == "player" or str(updated_player.get("id", "")) == participant_id:
		updated_player = participant
	else:
		for index in range(updated_npcs.size()):
			if str(updated_npcs[index].get("id", "")) == participant_id:
				updated_npcs[index] = participant
				break
	return {
		"player": updated_player,
		"npcs": updated_npcs
	}

static func _create_transaction(
	date_text: String,
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	source_module: String = "",
	asset_id: String = ""
) -> Dictionary:
	return {
		"date": date_text,
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": source_module,
		"asset_id": asset_id
	}

static func _result(
	map_lots: Dictionary,
	player: Dictionary,
	npcs: Array[Dictionary],
	events: Array[Dictionary]
) -> Dictionary:
	return {
		"map_lots": map_lots,
		"player": player,
		"npcs": npcs,
		"events": events
	}
