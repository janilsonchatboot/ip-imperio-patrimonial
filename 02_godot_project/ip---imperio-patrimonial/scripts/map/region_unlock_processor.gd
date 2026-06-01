extends RefCounted
class_name RegionUnlockProcessor

const STATUS_ACTIVE := "active"
const STATUS_COMPLETED := "completed"
const VISUAL_NONE := "none"
const VISUAL_BLOCKED := "blocked"
const VISUAL_PREVIEW := "preview"
const VISUAL_PARTIAL := "partial"
const VISUAL_MATURE := "mature"
const VISUAL_PROJECT_SOURCE := "project_source"
const VISUAL_PROJECT_AVAILABLE := "project_available"
const VISUAL_PROJECT_ACTIVE := "project_active"
const VISUAL_UNLOCKED := "unlocked"

static func get_available_projects(
	rules: Dictionary,
	adjacency_rows: Array[Dictionary],
	region_summaries: Dictionary,
	regional_population: Dictionary,
	participant: Dictionary,
	active_projects: Dictionary
) -> Array[Dictionary]:
	var projects: Array[Dictionary] = []
	for rule_id in rules.keys():
		var rule: Dictionary = rules.get(rule_id, {})
		if _has_active_project_for_rule(active_projects, str(rule_id)):
			continue
		if not _is_rule_available(rule, adjacency_rows, region_summaries, regional_population, participant):
			continue
		projects.append(_build_project_candidate(rule, adjacency_rows, region_summaries, participant))

	projects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var priority_a := int(a.get("priority", 999))
		var priority_b := int(b.get("priority", 999))
		if priority_a != priority_b:
			return priority_a < priority_b
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	return projects

static func get_region_visual_states(
	rules: Dictionary,
	adjacency_rows: Array[Dictionary],
	region_summaries: Dictionary,
	regional_population: Dictionary,
	participant: Dictionary,
	active_projects: Dictionary
) -> Dictionary:
	var states: Dictionary = {}
	for region_id in region_summaries.keys():
		var summary: Dictionary = region_summaries.get(region_id, {})
		states[str(region_id)] = _get_base_region_visual_state(str(region_id), summary, rules)

	for rule_id in rules.keys():
		var rule: Dictionary = rules.get(rule_id, {})
		var source_id := str(rule.get("region_id", ""))
		var target_id := str(rule.get("unlock_target", ""))
		if source_id.is_empty() or target_id.is_empty():
			continue
		if not states.has(source_id):
			states[source_id] = VISUAL_NONE
		if not states.has(target_id):
			states[target_id] = VISUAL_NONE
		if _can_mark_preview(rule, adjacency_rows, region_summaries, target_id):
			if str(states.get(target_id, VISUAL_NONE)) == VISUAL_BLOCKED:
				states[target_id] = VISUAL_PREVIEW

	for project in active_projects.values():
		if typeof(project) != TYPE_DICTIONARY:
			continue
		var project_data: Dictionary = project
		var project_source := str(project_data.get("region_id", ""))
		var project_target := str(project_data.get("unlock_target", ""))
		if project_target.is_empty():
			continue
		if str(project_data.get("status", "")) == STATUS_COMPLETED:
			states[project_target] = VISUAL_UNLOCKED
		elif str(project_data.get("status", "")) == STATUS_ACTIVE:
			states[project_target] = VISUAL_PROJECT_ACTIVE
			if not project_source.is_empty():
				states[project_source] = VISUAL_PROJECT_SOURCE

	var available_projects := get_available_projects(
		rules,
		adjacency_rows,
		region_summaries,
		regional_population,
		participant,
		active_projects
	)
	for project in available_projects:
		var source_id := str(project.get("region_id", ""))
		var target_id := str(project.get("unlock_target", ""))
		if not source_id.is_empty():
			states[source_id] = VISUAL_PROJECT_SOURCE
		if not target_id.is_empty():
			states[target_id] = VISUAL_PROJECT_AVAILABLE

	return states

static func _get_base_region_visual_state(region_id: String, summary: Dictionary, rules: Dictionary) -> String:
	var released_lots := int(summary.get("available_lots", 0)) + int(summary.get("owned_lots", 0))
	var blocked_lots := int(summary.get("blocked_lots", 0))
	if released_lots <= 0 and blocked_lots <= 0:
		return VISUAL_NONE
	if released_lots <= 0 and blocked_lots > 0:
		return VISUAL_BLOCKED
	if blocked_lots <= 0:
		return VISUAL_UNLOCKED

	var maturity_threshold := _get_region_maturity_threshold(region_id, rules)
	var upt_total := float(summary.get("upt_total", 0.0))
	var occupied_ratio := 0.0
	if upt_total > 0.0:
		occupied_ratio = float(summary.get("upt_occupied", 0.0)) / upt_total
	if occupied_ratio >= maturity_threshold:
		return VISUAL_MATURE
	return VISUAL_PARTIAL

static func _get_region_maturity_threshold(region_id: String, rules: Dictionary) -> float:
	var threshold := 0.25
	for rule in rules.values():
		if typeof(rule) != TYPE_DICTIONARY:
			continue
		var rule_data: Dictionary = rule
		if str(rule_data.get("region_id", "")) != region_id:
			continue
		if str(rule_data.get("requirement_type", "")) != "maturity":
			continue
		if str(rule_data.get("requirement_id", "")) != "upt_occupied_percent":
			continue
		threshold = max(threshold, float(rule_data.get("required_value", threshold)))
	return threshold

static func _can_mark_preview(
	rule: Dictionary,
	adjacency_rows: Array[Dictionary],
	region_summaries: Dictionary,
	target_id: String
) -> bool:
	var source_id := str(rule.get("region_id", ""))
	if source_id.is_empty() or target_id.is_empty():
		return false
	if not _has_adjacency(adjacency_rows, source_id, target_id):
		return false
	var target_summary: Dictionary = region_summaries.get(target_id, {})
	if int(target_summary.get("blocked_lots", 0)) <= 0:
		return false
	if int(target_summary.get("available_lots", 0)) + int(target_summary.get("owned_lots", 0)) > 0:
		return false
	return _source_region_has_presence(region_summaries.get(source_id, {}))

static func start_project(available_projects: Array[Dictionary], project_id: String, date_text: String = "") -> Dictionary:
	for project in available_projects:
		if str(project.get("id", "")) != project_id:
			continue
		var started: Dictionary = project.duplicate(true)
		started["status"] = STATUS_ACTIVE
		started["started_at"] = date_text
		started["days_remaining"] = int(started.get("duration_days", 0))
		if int(started.get("days_remaining", 0)) <= 0:
			started["status"] = STATUS_COMPLETED
			started["completed_at"] = date_text
		return {"ok": true, "project": started}

	return {"ok": false, "reason": "Projeto de desbloqueio indisponivel.", "project_id": project_id}

static func process_projects(active_projects: Dictionary, date_text: String = "") -> Dictionary:
	var updated_projects := active_projects.duplicate(true)
	var completed: Array[Dictionary] = []

	for project_id in active_projects.keys():
		var project: Dictionary = active_projects.get(project_id, {}).duplicate(true)
		if str(project.get("status", "")) != STATUS_ACTIVE:
			continue

		var days_remaining: int = max(0, int(project.get("days_remaining", 0)) - 1)
		project["days_remaining"] = days_remaining
		if days_remaining <= 0:
			project["status"] = STATUS_COMPLETED
			project["completed_at"] = date_text
			completed.append(project.duplicate(true))
		updated_projects[project_id] = project

	return {
		"projects": updated_projects,
		"completed": completed
	}

static func _is_rule_available(
	rule: Dictionary,
	adjacency_rows: Array[Dictionary],
	region_summaries: Dictionary,
	regional_population: Dictionary,
	participant: Dictionary
) -> bool:
	var region_id := str(rule.get("region_id", ""))
	var unlock_target := str(rule.get("unlock_target", ""))
	if region_id.is_empty() or unlock_target.is_empty():
		return false
	if not _has_adjacency(adjacency_rows, region_id, unlock_target):
		return false
	if not region_summaries.has(region_id) or not region_summaries.has(unlock_target):
		return false

	var target_summary: Dictionary = region_summaries.get(unlock_target, {})
	if int(target_summary.get("blocked_lots", 0)) <= 0:
		return false

	var required_value := float(rule.get("required_value", 0.0))
	var cost := float(rule.get("cost", 0.0))
	if float(participant.get("cash", 0.0)) < cost:
		return false

	match str(rule.get("requirement_type", "")):
		"maturity":
			return _get_maturity_value(rule, region_summaries, regional_population) >= required_value
		"reputation":
			return float(participant.get("reputation", {}).get("institutional", 0.0)) >= required_value
		_:
			return _source_region_has_presence(region_summaries.get(region_id, {}))

static func _build_project_candidate(
	rule: Dictionary,
	adjacency_rows: Array[Dictionary],
	region_summaries: Dictionary,
	participant: Dictionary
) -> Dictionary:
	var region_id := str(rule.get("region_id", ""))
	var unlock_target := str(rule.get("unlock_target", ""))
	var adjacency := _get_adjacency(adjacency_rows, region_id, unlock_target)
	var source_summary: Dictionary = region_summaries.get(region_id, {})
	var target_summary: Dictionary = region_summaries.get(unlock_target, {})
	return {
		"id": str(rule.get("id", "")),
		"region_id": region_id,
		"region_name": str(source_summary.get("neighborhood_name", region_id)),
		"unlock_target": unlock_target,
		"target_name": str(target_summary.get("neighborhood_name", unlock_target)),
		"requirement_type": str(rule.get("requirement_type", "")),
		"requirement_id": str(rule.get("requirement_id", "")),
		"required_value": float(rule.get("required_value", 0.0)),
		"cost": float(rule.get("cost", 0.0)),
		"duration_days": int(rule.get("duration_days", 0)),
		"days_remaining": int(rule.get("duration_days", 0)),
		"project_type": str(rule.get("project_type", "")),
		"area_release_percent": float(rule.get("area_release_percent", 0.25)),
		"access_type": str(adjacency.get("access_type", "")),
		"blocked_by": str(adjacency.get("blocked_by", "")),
		"priority": int(adjacency.get("priority", 999)),
		"participant_id": str(participant.get("id", "player")),
		"status": "available"
	}

static func _get_maturity_value(rule: Dictionary, region_summaries: Dictionary, regional_population: Dictionary) -> float:
	var region_id := str(rule.get("region_id", ""))
	var requirement_id := str(rule.get("requirement_id", ""))
	var summary: Dictionary = region_summaries.get(region_id, {})
	var population_summary: Dictionary = regional_population.get(region_id, {})
	match requirement_id:
		"upt_occupied_percent":
			var upt_total := float(summary.get("upt_total", 0.0))
			if upt_total <= 0.0:
				return 0.0
			return float(summary.get("upt_occupied", 0.0)) / upt_total
		"population":
			return float(population_summary.get("population", 0.0))
		"commercial_demand_index":
			return float(population_summary.get("commercial_demand_index", 0.0))
	return 0.0

static func _source_region_has_presence(summary: Dictionary) -> bool:
	return int(summary.get("available_lots", 0)) > 0 or int(summary.get("owned_lots", 0)) > 0

static func _has_active_project_for_rule(active_projects: Dictionary, rule_id: String) -> bool:
	for project in active_projects.values():
		if typeof(project) != TYPE_DICTIONARY:
			continue
		if str(project.get("id", "")) == rule_id and str(project.get("status", "")) == STATUS_ACTIVE:
			return true
	return false

static func _has_adjacency(adjacency_rows: Array[Dictionary], from_region: String, to_region: String) -> bool:
	return not _get_adjacency(adjacency_rows, from_region, to_region).is_empty()

static func _get_adjacency(adjacency_rows: Array[Dictionary], from_region: String, to_region: String) -> Dictionary:
	for row in adjacency_rows:
		if str(row.get("from_region", "")) == from_region and str(row.get("to_region", "")) == to_region:
			return row.duplicate(true)
	return {}
