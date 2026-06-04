## RegionUnlockFlowProcessor — fluxo de projeto territorial.
##
## RegionUnlockProcessor decide disponibilidade/prazo. Este fluxo aplica custo,
## transação e liberação de lotes, retornando dados para o GameState emitir eventos.

extends RefCounted

const MapState := preload("res://scripts/map/map_state.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const RegionUnlockProcessor := preload("res://scripts/map/region_unlock_processor.gd")

static func start_project(
	available_projects: Array[Dictionary],
	project_id: String,
	participant: Dictionary,
	participant_id: String,
	region_unlock_projects: Dictionary,
	date_text: String
) -> Dictionary:
	var start_result: Dictionary = RegionUnlockProcessor.start_project(available_projects, project_id, date_text)
	if not bool(start_result.get("ok", false)):
		return start_result

	var project: Dictionary = start_result.get("project", {})
	var cost: float = float(project.get("cost", 0.0))
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "project_id": project_id, "participant_id": participant_id}
	if not Participant.can_afford(participant, cost):
		return {"ok": false, "reason": "Caixa insuficiente.", "project_id": project_id, "cost": cost}

	var updated_participant: Dictionary = participant
	if cost > 0.0:
		updated_participant = Participant.spend_cash(participant, cost)
		var transaction: Dictionary = {
			"date": date_text,
			"category": "region_unlock_project",
			"amount": -cost,
			"description": "Projeto territorial: %s" % project_id,
			"flow_type": "expense",
			"source_module": "map",
			"asset_id": project_id
		}
		updated_participant = Participant.record_transaction(updated_participant, transaction)
		project["participant_cash_after"] = float(updated_participant.get("cash", 0.0))

	var updated_projects: Dictionary = region_unlock_projects.duplicate(true)
	updated_projects[project_id] = project.duplicate(true)
	return {
		"ok": true,
		"project": project,
		"projects": updated_projects,
		"participant": updated_participant,
		"participant_id": participant_id
	}

static func complete_projects(
	projects: Array,
	map_lots: Dictionary,
	region_unlock_projects: Dictionary,
	date_text: String
) -> Dictionary:
	var completed_results: Array[Dictionary] = []
	var updated_projects: Dictionary = region_unlock_projects.duplicate(true)

	for project in projects:
		if typeof(project) != TYPE_DICTIONARY:
			continue
		var project_data: Dictionary = project
		var target_id: String = str(project_data.get("unlock_target", ""))
		var area_percent: float = float(project_data.get("area_release_percent", MapState.REGION_RELEASE_AREA_PERCENT))
		var unlocked_lots: Array[String] = MapState.unlock_next_area_batch_for_region(map_lots, target_id, area_percent)
		project_data["unlocked_lots"] = unlocked_lots
		updated_projects[str(project_data.get("id", ""))] = project_data.duplicate(true)
		completed_results.append({
			"project": project_data.duplicate(true),
			"region_id": target_id,
			"unlocked_lots": unlocked_lots,
			"area_release_percent": area_percent,
			"date": date_text
		})

	return {
		"ok": true,
		"projects": updated_projects,
		"completed": completed_results
	}
