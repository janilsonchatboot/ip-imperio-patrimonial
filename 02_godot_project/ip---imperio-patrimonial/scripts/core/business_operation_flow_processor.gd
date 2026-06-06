extends RefCounted

## BusinessOperationFlowProcessor — orquestra operação mensal de negócios.
##
## Mantém o GameState como fachada fina: este fluxo processa jogador/NPCs,
## consolida atualizações de lotes e devolve eventos para emissão pelo GameState.

const BusinessOperationProcessor := preload("res://scripts/core/business_operation_processor.gd")

static func process_monthly_operations(
	player: Dictionary,
	npcs: Array[Dictionary],
	date_text: String,
	month: int,
	year: int
) -> Dictionary:
	var player_result := BusinessOperationProcessor.process_participant_operations(
		player,
		date_text,
		month,
		year
	)
	var lot_updates: Dictionary = {}
	_merge_lot_updates(lot_updates, player_result.get("lot_updates", {}))

	var events: Array = []
	for player_event in player_result.get("events", []):
		events.append(player_event)

	var updated_npcs: Array[Dictionary] = []
	var npc_updated_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := BusinessOperationProcessor.process_participant_operations(
			npc,
			date_text,
			month,
			year
		)
		updated_npcs.append(npc_result.get("participant", npc))
		_merge_lot_updates(lot_updates, npc_result.get("lot_updates", {}))
		npc_updated_assets += int(npc_result.get("updated_assets", 0))
		for event_data in npc_result.get("events", []):
			events.append(event_data)

	return {
		"player": player_result.get("participant", player),
		"npcs": updated_npcs,
		"player_updated_assets": int(player_result.get("updated_assets", 0)),
		"npc_updated_assets": npc_updated_assets,
		"lot_updates": lot_updates,
		"events": events
	}

static func _merge_lot_updates(target: Dictionary, source: Dictionary) -> void:
	for lot_id in source:
		var update: Dictionary = source[lot_id]
		if target.has(lot_id):
			var existing: Dictionary = target[lot_id]
			for key in update:
				existing[key] = update[key]
			target[lot_id] = existing
		else:
			target[lot_id] = update.duplicate(true)
