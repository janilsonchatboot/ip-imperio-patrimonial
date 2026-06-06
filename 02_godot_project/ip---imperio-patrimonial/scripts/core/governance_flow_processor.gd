extends RefCounted

## GovernanceFlowProcessor — fluxo mensal de governança.
##
## GovernanceProcessor calcula regras; este fluxo consolida participantes e
## eventos para o GameState apenas aplicar estado e publicar no EventBus.

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const GovernanceProcessor := preload("res://scripts/core/governance_processor.gd")

static func process_monthly_governance(
	player: Dictionary,
	npcs: Array[Dictionary],
	rules: Dictionary,
	month: int,
	year: int
) -> Dictionary:
	var governance_result := GovernanceProcessor.process_monthly_governance(
		player,
		npcs,
		rules,
		month,
		year
	)
	var player_gov: Dictionary = governance_result.get("player", {})
	var updated_player: Dictionary = player_gov.get("participant", player) if not player_gov.is_empty() else player
	var events: Array[Dictionary] = []
	events.append_array(_build_participant_events("player", player_gov))

	var updated_npcs_by_id: Dictionary = {}
	for npc_result in governance_result.get("npcs", []):
		if typeof(npc_result) != TYPE_DICTIONARY:
			continue
		var npc_id := str(npc_result.get("participant_id", ""))
		if npc_id.is_empty():
			continue
		var updated_npc: Dictionary = npc_result.get("participant", {})
		if not updated_npc.is_empty():
			updated_npcs_by_id[npc_id] = updated_npc
		events.append_array(_build_participant_events(npc_id, npc_result))

	var updated_npcs: Array[Dictionary] = []
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_id := str(npc.get("id", ""))
		updated_npcs.append(updated_npcs_by_id.get(npc_id, npc))

	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"events": events,
		"governance_result": governance_result
	}

static func _build_participant_events(participant_id: String, governance_data: Dictionary) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if governance_data.is_empty():
		return events

	for fine in governance_data.get("fines", []):
		if typeof(fine) != TYPE_DICTIONARY:
			continue
		events.append({
			"name": EventCatalog.GOVERNANCE_FINE_APPLIED,
			"data": fine
		})

	if bool(governance_data.get("legal_state_changed", false)):
		events.append({
			"name": EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED,
			"data": {
				"participant_id": participant_id,
				"previous_state": governance_data.get("previous_legal_state", "regular"),
				"new_state": governance_data.get("new_legal_state", "regular"),
				"infraction_count": governance_data.get("infractions_detected", 0)
			}
		})

	return events
