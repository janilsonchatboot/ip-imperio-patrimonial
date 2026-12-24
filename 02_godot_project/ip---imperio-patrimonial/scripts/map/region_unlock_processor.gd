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

static func build_unlock_history_entry(
	project: Dictionary,
	unlocked_lots: Array,
	date_text: String,
	day: int = 0,
	month: int = 0,
	year: int = 0,
	target_released_percent: float = -1.0
) -> Dictionary:
	var project_id := str(project.get("id", ""))
	var completed_at := str(project.get("completed_at", ""))
	if completed_at.is_empty():
		completed_at = date_text
	var parsed := _parse_game_date(completed_at)
	var entry_day := day if day > 0 else int(parsed.get("day", 0))
	var entry_month := month if month > 0 else int(parsed.get("month", 0))
	var entry_year := year if year > 0 else int(parsed.get("year", 0))
	var area_release_percent := float(project.get("area_release_percent", 0.25))
	var released_percent := target_released_percent
	if released_percent < 0.0:
		released_percent = area_release_percent
	return {
		"id": "%s@%s" % [project_id, completed_at],
		"project_id": project_id,
		"region_id": str(project.get("region_id", "")),
		"region_name": str(project.get("region_name", project.get("region_id", ""))),
		"unlock_target": str(project.get("unlock_target", "")),
		"target_name": str(project.get("target_name", project.get("unlock_target", ""))),
		"project_type": str(project.get("project_type", "")),
		"participant_id": str(project.get("participant_id", "player")),
		"status": STATUS_COMPLETED,
		"date": completed_at,
		"completed_at": completed_at,
		"day": entry_day,
		"month": entry_month,
		"year": entry_year,
		"unlocked_lots": unlocked_lots.duplicate(true),
		"unlocked_lot_count": unlocked_lots.size(),
		"area_release_percent": area_release_percent,
		"target_released_percent": clampf(released_percent, 0.0, 1.0)
	}

static func derive_unlock_history(projects: Dictionary) -> Array[Dictionary]:
	var history: Array[Dictionary] = []
	for project_value in projects.values():
		if typeof(project_value) != TYPE_DICTIONARY:
			continue
		var project: Dictionary = project_value
		if str(project.get("status", "")) != STATUS_COMPLETED:
			continue
		var unlocked_lots: Array = []
		if typeof(project.get("unlocked_lots", [])) == TYPE_ARRAY:
			unlocked_lots = (project.get("unlocked_lots", []) as Array).duplicate(true)
		history.append(build_unlock_history_entry(
			project,
			unlocked_lots,
			str(project.get("completed_at", project.get("started_at", "")))
		))
	return _sort_unlock_history(history)

static func merge_unlock_history(history: Array, projects: Dictionary) -> Array[Dictionary]:
	var merged: Array[Dictionary] = []
	var seen: Dictionary = {}
	for entry_value in history:
		if typeof(entry_value) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = (entry_value as Dictionary).duplicate(true)
		var key := _unlock_history_key(entry)
		if seen.has(key):
			continue
		seen[key] = true
		merged.append(entry)
	for derived_entry in derive_unlock_history(projects):
		var derived_key := _unlock_history_key(derived_entry)
		if seen.has(derived_key):
			continue
		seen[derived_key] = true
		merged.append(derived_entry)
	return _sort_unlock_history(merged)

static func _unlock_history_key(entry: Dictionary) -> String:
	var entry_id := str(entry.get("id", ""))
	if not entry_id.is_empty():
		return entry_id
	return "%s@%s" % [str(entry.get("project_id", "")), str(entry.get("completed_at", entry.get("date", "")))]

static func _sort_unlock_history(history: Array[Dictionary]) -> Array[Dictionary]:
	var sorted_history := history.duplicate(true)
	sorted_history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_year := int(a.get("year", 0))
		var b_year := int(b.get("year", 0))
		if a_year != b_year:
			return a_year < b_year
		var a_month := int(a.get("month", 0))
		var b_month := int(b.get("month", 0))
		if a_month != b_month:
			return a_month < b_month
		var a_day := int(a.get("day", 0))
		var b_day := int(b.get("day", 0))
		if a_day != b_day:
			return a_day < b_day
		return str(a.get("project_id", "")) < str(b.get("project_id", ""))
	)
	var result: Array[Dictionary] = []
	for entry in sorted_history:
		if typeof(entry) == TYPE_DICTIONARY:
			result.append(entry)
	return result

static func _parse_game_date(date_text: String) -> Dictionary:
	var parsed := {"day": 0, "month": 0, "year": 0}
	var regex := RegEx.new()
	if regex.compile("Ano (\\d+), Mês (\\d+), Dia (\\d+)") != OK:
		return parsed
	var match_result := regex.search(date_text)
	if match_result == null:
		return parsed
	parsed["year"] = int(match_result.get_string(1))
	parsed["month"] = int(match_result.get_string(2))
	parsed["day"] = int(match_result.get_string(3))
	return parsed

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
