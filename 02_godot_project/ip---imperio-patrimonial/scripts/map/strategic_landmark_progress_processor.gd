extends RefCounted
## StrategicLandmarkProgressProcessor — ciclo institucional dos marcos.
##
## Mantem fora do GameState a regra planejado -> em obra -> concluido.

const PHASE_PLANNED := "planned"
const PHASE_UNDER_CONSTRUCTION := "under_construction"
const PHASE_COMPLETED := "completed"
const DEFAULT_CREW_ID := "imperio_construction_team"

const BASE_LANDMARKS: Array[Dictionary] = [
	{"node_name": "Landmark_Governo_Imperial_Local", "region_id": "nova_esperanca", "kind": "governance_local", "anchor_x": 0.74, "anchor_z": 0.34},
	{"node_name": "Landmark_Praca_Nova_Esperanca", "region_id": "nova_esperanca", "kind": "community_plaza", "anchor_x": 0.30, "anchor_z": 0.58},
	{"node_name": "Landmark_Servicos_Nova_Esperanca", "region_id": "nova_esperanca", "kind": "community_service", "anchor_x": 0.56, "anchor_z": 0.72},
	{"node_name": "Landmark_Cartorio_Registro_Imoveis", "region_id": "jardim_das_palmeiras", "kind": "governance_registry", "anchor_x": 0.62, "anchor_z": 0.44},
	{"node_name": "Landmark_Junta_Regularizacao", "region_id": "vale_verde", "kind": "governance_regularization", "anchor_x": 0.38, "anchor_z": 0.62},
	{"node_name": "Landmark_Fiscalizacao_Empresarial", "region_id": "centro_imperial", "kind": "governance_inspection", "anchor_x": 0.68, "anchor_z": 0.42},
	{"node_name": "Landmark_Agencia_Tributaria", "region_id": "lagoa_clara", "kind": "governance_tax", "anchor_x": 0.42, "anchor_z": 0.56},
	{"node_name": "Landmark_Agencia_Concessoes", "region_id": "porto_azul", "kind": "governance_concessions", "anchor_x": 0.54, "anchor_z": 0.30},
	{"node_name": "Landmark_Tribunal_Patrimonial", "region_id": "alto_do_farol", "kind": "governance_court", "anchor_x": 0.50, "anchor_z": 0.48},
	{"node_name": "Landmark_Centro_Mediacao", "region_id": "rio_claro", "kind": "governance_mediation", "anchor_x": 0.46, "anchor_z": 0.58},
	{"node_name": "Landmark_Camara_Titulos", "region_id": "ponta_dourada", "kind": "governance_titles", "anchor_x": 0.46, "anchor_z": 0.42},
	{"node_name": "Landmark_Execucao_Leiloes_Forcados", "region_id": "recanto_das_pontes", "kind": "governance_execution", "anchor_x": 0.58, "anchor_z": 0.52},
	{"node_name": "Landmark_Unidade_Distrital_Nova_Redinha", "region_id": "nova_redinha", "kind": "governance_district", "anchor_x": 0.34, "anchor_z": 0.66},
	{"node_name": "Landmark_Unidade_Distrital_Dunas_Do_Sol", "region_id": "dunas_do_sol", "kind": "governance_district", "anchor_x": 0.70, "anchor_z": 0.35},
	{"node_name": "Landmark_Unidade_Distrital_Jardim_Potengi", "region_id": "jardim_potengi", "kind": "governance_district", "anchor_x": 0.34, "anchor_z": 0.38},
	{"node_name": "Landmark_Unidade_Distrital_Mar_Serena", "region_id": "mar_serena", "kind": "governance_district", "anchor_x": 0.60, "anchor_z": 0.64},
	{"node_name": "Landmark_Unidade_Distrital_Mirante_Azul", "region_id": "mirante_azul", "kind": "governance_district", "anchor_x": 0.40, "anchor_z": 0.36},
	{"node_name": "Landmark_Unidade_Distrital_Bela_Enseada", "region_id": "bela_enseada", "kind": "governance_district", "anchor_x": 0.58, "anchor_z": 0.36},
	{"node_name": "Landmark_Unidade_Distrital_Costa_Clara", "region_id": "costa_clara", "kind": "governance_district", "anchor_x": 0.34, "anchor_z": 0.62},
	{"node_name": "Landmark_Unidade_Distrital_Praia_Bela", "region_id": "praia_bela", "kind": "governance_district", "anchor_x": 0.62, "anchor_z": 0.42},
	{"node_name": "Landmark_Unidade_Distrital_Vila_Atlantica", "region_id": "vila_atlantica", "kind": "governance_district", "anchor_x": 0.38, "anchor_z": 0.56},
	{"node_name": "Landmark_Unidade_Distrital_Morada_Do_Vento", "region_id": "morada_do_vento", "kind": "governance_district", "anchor_x": 0.64, "anchor_z": 0.58},
	{"node_name": "Landmark_Unidade_Distrital_Parque_Dos_Coqueiros", "region_id": "parque_dos_coqueiros", "kind": "governance_district", "anchor_x": 0.34, "anchor_z": 0.44},
	{"node_name": "Landmark_Unidade_Distrital_Distrito_Das_Dunas", "region_id": "distrito_das_dunas", "kind": "governance_district", "anchor_x": 0.52, "anchor_z": 0.64},
	{"node_name": "Landmark_Porto_Azul", "region_id": "porto_azul", "kind": "port"},
	{"node_name": "Landmark_Centro_Imperial", "region_id": "centro_imperial", "kind": "center"},
	{"node_name": "Landmark_Lagoa_Clara", "region_id": "lagoa_clara", "kind": "water"},
	{"node_name": "Landmark_Alto_Do_Farol", "region_id": "alto_do_farol", "kind": "institutional"},
	{"node_name": "Landmark_Parque_Dos_Coqueiros", "region_id": "parque_dos_coqueiros", "kind": "nature"},
	{"node_name": "Landmark_Dunas_Do_Sol", "region_id": "dunas_do_sol", "kind": "tourism"},
	{"node_name": "Landmark_Recanto_Das_Pontes", "region_id": "recanto_das_pontes", "kind": "transport"}
]

static func get_base_landmarks() -> Array[Dictionary]:
	return BASE_LANDMARKS.duplicate(true)

static func sync_projects(
	map_lots: Dictionary,
	existing_projects: Dictionary,
	landmarks: Array[Dictionary],
	date_text: String,
	current_day: int,
	current_month: int,
	current_year: int,
	reason: String = "sync"
) -> Dictionary:
	var updated_projects: Dictionary = existing_projects.duplicate(true)
	var started: Array[Dictionary] = []
	var active_regions: Dictionary = _collect_active_regions(map_lots)
	for landmark in landmarks:
		var node_name := str(landmark.get("node_name", ""))
		var region_id := str(landmark.get("region_id", ""))
		if node_name.is_empty() or region_id.is_empty():
			continue
		if not bool(active_regions.get(region_id, false)):
			if not updated_projects.has(node_name):
				updated_projects[node_name] = _build_planned_project(landmark)
			continue
		if updated_projects.has(node_name):
			var existing_value = updated_projects.get(node_name, {})
			if typeof(existing_value) == TYPE_DICTIONARY and str((existing_value as Dictionary).get("phase", "")) != PHASE_PLANNED:
				continue
		var project: Dictionary = _start_project(landmark, date_text, current_day, current_month, current_year, reason)
		updated_projects[node_name] = project
		started.append(project.duplicate(true))
	return {
		"projects": updated_projects,
		"started": started
	}

static func process_daily(projects: Dictionary, date_text: String) -> Dictionary:
	var updated_projects: Dictionary = projects.duplicate(true)
	var updated: Array[Dictionary] = []
	var completed: Array[Dictionary] = []
	for key in updated_projects.keys():
		var project_value = updated_projects.get(key, {})
		if typeof(project_value) != TYPE_DICTIONARY:
			continue
		var project: Dictionary = (project_value as Dictionary).duplicate(true)
		if str(project.get("phase", "")) != PHASE_UNDER_CONSTRUCTION:
			continue
		var remaining_days: int = max(0, int(project.get("days_remaining", 0)) - 1)
		var total_days: int = max(1, int(project.get("duration_days", 1)))
		project["days_remaining"] = remaining_days
		project["progress"] = clampf(float(total_days - remaining_days) / float(total_days), 0.0, 1.0)
		project["updated_date"] = date_text
		if remaining_days <= 0:
			project["phase"] = PHASE_COMPLETED
			project["status"] = PHASE_COMPLETED
			project["completed_date"] = date_text
			project["progress"] = 1.0
			completed.append(project.duplicate(true))
		else:
			updated.append(project.duplicate(true))
		updated_projects[key] = project
	return {
		"projects": updated_projects,
		"updated": updated,
		"completed": completed
	}

static func get_project_for_landmark(projects: Dictionary, node_name: String) -> Dictionary:
	if not projects.has(node_name):
		return {}
	var project_value = projects.get(node_name, {})
	if typeof(project_value) != TYPE_DICTIONARY:
		return {}
	return (project_value as Dictionary).duplicate(true)

static func _collect_active_regions(map_lots: Dictionary) -> Dictionary:
	var regions: Dictionary = {}
	for lot_value in map_lots.values():
		if typeof(lot_value) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_value
		var region_id := str(lot.get("neighborhood_id", ""))
		if region_id.is_empty():
			continue
		var status := str(lot.get("status", "blocked"))
		if status == "available" or status == "owned" or status == "in_auction" or status == "under_construction":
			regions[region_id] = true
	return regions

static func _build_planned_project(landmark: Dictionary) -> Dictionary:
	var node_name := str(landmark.get("node_name", ""))
	return {
		"id": node_name,
		"node_name": node_name,
		"region_id": str(landmark.get("region_id", "")),
		"kind": str(landmark.get("kind", "")),
		"phase": PHASE_PLANNED,
		"status": PHASE_PLANNED,
		"progress": 0.0,
		"duration_days": _get_duration_days(str(landmark.get("kind", ""))),
		"days_remaining": _get_duration_days(str(landmark.get("kind", ""))),
		"crew_id": DEFAULT_CREW_ID
	}

static func _start_project(
	landmark: Dictionary,
	date_text: String,
	current_day: int,
	current_month: int,
	current_year: int,
	reason: String
) -> Dictionary:
	var project: Dictionary = _build_planned_project(landmark)
	project["phase"] = PHASE_UNDER_CONSTRUCTION
	project["status"] = PHASE_UNDER_CONSTRUCTION
	project["started_date"] = date_text
	project["started_day"] = current_day
	project["started_month"] = current_month
	project["started_year"] = current_year
	project["started_reason"] = reason
	project["construction_label"] = "Obra institucional do Imperio"
	return project

static func _get_duration_days(kind: String) -> int:
	if kind == "community_plaza" or kind == "community_service":
		return 60
	if kind == "governance_local" or kind == "governance_district":
		return 75
	if kind.begins_with("governance_"):
		return 90
	if kind in ["biblical_monument", "christian_church", "imperial_police_station"]:
		return 60
	return 75
