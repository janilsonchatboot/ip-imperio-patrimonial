extends RefCounted

## RegionalDevelopmentFlowProcessor — populacao, vocacao e marcos urbanos.
##
## Consolida processadores de populacao/marcos para reduzir o GameState a uma
## fachada de aplicacao de estado e emissao de eventos.

const CivicLandmarkProcessor := preload("res://scripts/map/civic_landmark_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const PopulationSystem := preload("res://scripts/population/population_system.gd")
const StrategicLandmarkProgressProcessor := preload("res://scripts/map/strategic_landmark_progress_processor.gd")

static func build_strategic_landmark_catalog(civic_landmarks_built: Dictionary) -> Array[Dictionary]:
	var landmarks: Array[Dictionary] = StrategicLandmarkProgressProcessor.get_base_landmarks()
	for region_value in civic_landmarks_built.values():
		if typeof(region_value) != TYPE_DICTIONARY:
			continue
		var region_landmarks: Dictionary = region_value
		for landmark_value in region_landmarks.values():
			if typeof(landmark_value) != TYPE_DICTIONARY:
				continue
			var landmark: Dictionary = landmark_value
			landmarks.append({
				"node_name": str(landmark.get("node_name", landmark.get("id", ""))),
				"region_id": str(landmark.get("region_id", "")),
				"kind": str(landmark.get("kind", "")),
				"anchor_x": float(landmark.get("anchor_x", 0.5)),
				"anchor_z": float(landmark.get("anchor_z", 0.5))
			})
	return landmarks

static func recalculate_population_demand(
	source_lots: Dictionary,
	neighborhoods: Dictionary,
	building_types: Dictionary,
	population_rules: Dictionary,
	demand_rules: Dictionary,
	urban_growth_rules: Dictionary,
	occupancy_rules: Dictionary,
	previous_regional_population: Dictionary,
	jobs_rules: Dictionary,
	decay_rules: Dictionary,
	civic_landmarks_built: Dictionary,
	strategic_landmark_projects: Dictionary,
	date_text: String,
	current_day: int,
	current_month: int,
	current_year: int,
	reason: String
) -> Dictionary:
	var regional_population: Dictionary = PopulationSystem.calculate_regional_summaries(
		source_lots,
		neighborhoods,
		building_types,
		population_rules,
		demand_rules,
		urban_growth_rules,
		occupancy_rules,
		previous_regional_population,
		jobs_rules,
		decay_rules
	)

	var sync_result := sync_civic_landmarks_from_population(
		regional_population,
		civic_landmarks_built,
		strategic_landmark_projects,
		source_lots,
		date_text,
		current_day,
		current_month,
		current_year,
		reason
	)

	var result := {
		"reason": reason,
		"regions": regional_population.duplicate(true)
	}
	var events: Array[Dictionary] = [{
		"name": EventCatalog.REGIONAL_POPULATION_UPDATED,
		"data": result
	}]
	events.append_array(_build_regional_vocation_events(previous_regional_population, regional_population, reason))
	events.append_array(sync_result.get("events", []))

	return {
		"regional_population": regional_population,
		"civic_landmarks_built": sync_result.get("civic_landmarks_built", civic_landmarks_built),
		"strategic_landmark_projects": sync_result.get("strategic_landmark_projects", strategic_landmark_projects),
		"sync_result": sync_result.get("sync_result", {}),
		"result": result,
		"events": events
	}

static func sync_civic_landmarks_from_population(
	regional_population: Dictionary,
	civic_landmarks_built: Dictionary,
	strategic_landmark_projects: Dictionary,
	map_lots: Dictionary,
	date_text: String,
	current_day: int,
	current_month: int,
	current_year: int,
	reason: String
) -> Dictionary:
	var sync_result: Dictionary = CivicLandmarkProcessor.sync_from_population(
		regional_population,
		civic_landmarks_built,
		reason,
		current_year
	)
	var updated_civic_landmarks: Dictionary = sync_result.get("landmarks", civic_landmarks_built)
	var landmark_sync_result := sync_strategic_landmark_projects(
		map_lots,
		strategic_landmark_projects,
		updated_civic_landmarks,
		date_text,
		current_day,
		current_month,
		current_year,
		"%s_civic_landmark" % reason
	)

	var events: Array[Dictionary] = []
	for created_value in sync_result.get("created", []):
		if typeof(created_value) != TYPE_DICTIONARY:
			continue
		events.append({
			"name": EventCatalog.CIVIC_LANDMARK_BUILT,
			"data": (created_value as Dictionary).duplicate(true)
		})
	events.append_array(landmark_sync_result.get("events", []))

	return {
		"civic_landmarks_built": updated_civic_landmarks,
		"strategic_landmark_projects": landmark_sync_result.get("projects", strategic_landmark_projects),
		"sync_result": sync_result,
		"landmark_sync_result": landmark_sync_result,
		"events": events
	}

static func sync_strategic_landmark_projects(
	map_lots: Dictionary,
	strategic_landmark_projects: Dictionary,
	civic_landmarks_built: Dictionary,
	date_text: String,
	current_day: int,
	current_month: int,
	current_year: int,
	reason: String
) -> Dictionary:
	var sync_result: Dictionary = StrategicLandmarkProgressProcessor.sync_projects(
		map_lots,
		strategic_landmark_projects,
		build_strategic_landmark_catalog(civic_landmarks_built),
		date_text,
		current_day,
		current_month,
		current_year,
		reason
	)
	var events: Array[Dictionary] = []
	for started_value in sync_result.get("started", []):
		if typeof(started_value) == TYPE_DICTIONARY:
			events.append({
				"name": EventCatalog.STRATEGIC_LANDMARK_PROJECT_STARTED,
				"data": (started_value as Dictionary).duplicate(true)
			})
	return {
		"projects": sync_result.get("projects", strategic_landmark_projects),
		"sync_result": sync_result,
		"started": sync_result.get("started", []),
		"events": events
	}

static func process_strategic_landmark_progress(
	strategic_landmark_projects: Dictionary,
	date_text: String
) -> Dictionary:
	if strategic_landmark_projects.is_empty():
		return {
			"projects": strategic_landmark_projects,
			"progress_result": {"projects": strategic_landmark_projects, "updated": [], "completed": []}
		}
	var progress_result: Dictionary = StrategicLandmarkProgressProcessor.process_daily(
		strategic_landmark_projects,
		date_text
	)
	return {
		"projects": progress_result.get("projects", strategic_landmark_projects),
		"progress_result": progress_result
	}

static func _build_regional_vocation_events(
	previous_summaries: Dictionary,
	current_summaries: Dictionary,
	reason: String
) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	for region_id in current_summaries.keys():
		var current: Dictionary = current_summaries.get(region_id, {})
		if current.is_empty():
			continue
		var previous: Dictionary = previous_summaries.get(region_id, {})
		var previous_vocation := str(previous.get(
			"dynamic_regional_vocation",
			previous.get("regional_vocation", current.get("base_regional_vocation", ""))
		))
		var new_vocation := str(current.get("dynamic_regional_vocation", current.get("regional_vocation", "")))
		if previous_vocation.is_empty() or new_vocation.is_empty() or previous_vocation == new_vocation:
			continue
		events.append({
			"name": EventCatalog.REGIONAL_VOCATION_CHANGED,
			"data": {
				"region_id": str(region_id),
				"region_name": str(current.get("neighborhood_name", region_id)),
				"previous_vocation": previous_vocation,
				"new_vocation": new_vocation,
				"reason": str(current.get("vocation_reason", "")),
				"trigger": reason
			}
		})
	return events
