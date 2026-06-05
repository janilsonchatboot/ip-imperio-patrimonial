extends RefCounted

const MapVisualPalette := preload("res://scripts/map/map_visual_palette.gd")
const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")
const StrategicLandmarkProgressProcessor := preload("res://scripts/map/strategic_landmark_progress_processor.gd")


static func create(map_generator) -> Node3D:
	var layer := Node3D.new()
	layer.name = "StrategicLandmarks"

	var landmarks: Array[Dictionary] = StrategicLandmarkProgressProcessor.get_base_landmarks()
	landmarks.append_array(_get_civic_landmarks_for_map())
	var bounds_by_region: Dictionary = map_generator._collect_region_bounds()

	for landmark: Dictionary in landmarks:
		var region_id := str(landmark.get("region_id", ""))
		var bounds: Dictionary = bounds_by_region.get(region_id, {})
		if bounds.is_empty() or not map_generator._region_has_detailed_lots(bounds):
			continue
		_add_strategic_landmark(
			map_generator,
			layer,
			str(landmark.get("node_name", "")),
			region_id,
			str(landmark.get("kind", "")),
			float(landmark.get("anchor_x", 0.5)),
			float(landmark.get("anchor_z", 0.5)),
			landmark,
			bounds
		)
	return layer


static func _add_strategic_landmark(
	map_generator,
	parent: Node3D,
	node_name: String,
	region_id: String,
	kind: String,
	anchor_x: float = 0.5,
	anchor_z: float = 0.5,
	context_overrides: Dictionary = {},
	bounds: Dictionary = {}
) -> void:
	if node_name.is_empty() or region_id.is_empty():
		return
	if bounds.is_empty():
		return

	var region_center: Vector3 = _get_urban_aligned_landmark_position(map_generator, region_id, anchor_x, anchor_z, bounds)
	var landmark := StaticBody3D.new()
	landmark.name = node_name
	landmark.position = Vector3(region_center.x, 0.28, region_center.z)
	landmark.set_meta("region_id", region_id)
	landmark.set_meta("landmark_kind", kind)
	parent.add_child(landmark)

	var color: Color = _get_landmark_color(kind)
	var base_size: Vector2 = _get_landmark_base_size(map_generator, kind)
	var height: float = _get_landmark_height(kind)
	var project_state: Dictionary = _get_landmark_project_state(node_name)
	var phase: String = str(project_state.get("phase", StrategicLandmarkProgressProcessor.PHASE_COMPLETED))
	var progress: float = clampf(float(project_state.get("progress", 1.0)), 0.0, 1.0)
	landmark.set_meta("landmark_phase", phase)
	landmark.set_meta("landmark_project", project_state.duplicate(true))
	landmark.set_meta("strategic_landmark", true)
	landmark.set_meta("landmark_context", _build_strategic_landmark_context(map_generator, node_name, region_id, kind, context_overrides, project_state, bounds))
	if _is_governance_landmark(kind):
		landmark.set_meta("governance_landmark", true)
		landmark.set_meta("governance_context", _build_governance_landmark_context(map_generator, node_name, region_id, kind, project_state, bounds))
		_add_governance_landmark_collision(landmark, base_size, height)
	else:
		_add_strategic_landmark_collision(landmark, base_size, height)

	_add_landmark_part(landmark, "Base", Vector3(base_size.x, 0.12, base_size.y), Vector3.ZERO, color.lerp(MapVisualPalette.SIDEWALK, 0.35), 0.04)
	if phase == StrategicLandmarkProgressProcessor.PHASE_PLANNED:
		_add_landmark_planned_detail(landmark, base_size)
	elif phase == StrategicLandmarkProgressProcessor.PHASE_UNDER_CONSTRUCTION:
		var build_height: float = maxf(height * 0.18, height * maxf(progress, 0.18))
		_add_landmark_part(landmark, "Volume", Vector3(base_size.x * 0.58, build_height, base_size.y * 0.58), Vector3(0.0, build_height * 0.5 + 0.08, 0.0), color.lerp(MapVisualPalette.ROAD_PROJECT, 0.45), 0.05)
		_add_landmark_construction_detail(landmark, base_size, height, progress)
	else:
		_add_landmark_part(landmark, "Volume", Vector3(base_size.x * 0.58, height, base_size.y * 0.58), Vector3(0.0, height * 0.5 + 0.08, 0.0), color, 0.08)
		_add_landmark_detail(landmark, kind, base_size, height, color)
		_add_landmark_activity_detail(landmark, kind, base_size, height)


static func apply_visibility(map_generator, layer: Node3D) -> void:
	if layer == null:
		return
	var bounds_by_region: Dictionary = map_generator._collect_region_bounds()
	for child in layer.get_children():
		if not child is Node3D:
			continue
		var region_id: String = str(child.get_meta("region_id", ""))
		var bounds: Dictionary = bounds_by_region.get(region_id, {})
		child.visible = not bounds.is_empty() and map_generator._region_has_detailed_lots(bounds)


static func _get_urban_aligned_landmark_position(map_generator, region_id: String, anchor_x: float, anchor_z: float, bounds: Dictionary = {}) -> Vector3:
	if bounds.is_empty():
		return map_generator.get_region_anchor(region_id, anchor_x, anchor_z)

	var min_grid_x: int = int(bounds.get("min_grid_x", 0))
	var max_grid_x: int = int(bounds.get("max_grid_x", 0))
	var min_grid_z: int = int(bounds.get("min_grid_z", 0))
	var max_grid_z: int = int(bounds.get("max_grid_z", 0))
	var block_x: Vector2i = _get_preferred_landmark_grid_span(region_id, min_grid_x, max_grid_x, "x", anchor_x)
	var block_z: Vector2i = _get_preferred_landmark_grid_span(region_id, min_grid_z, max_grid_z, "z", anchor_z)
	var step: float = map_generator.lot_size + map_generator.lot_gap
	var offset_x: float = (map_generator.grid_width - 1) * step / 2.0
	var offset_z: float = (map_generator.grid_depth - 1) * step / 2.0
	var target_grid_x: float = lerpf(float(min_grid_x), float(max_grid_x), clampf(anchor_x, 0.0, 1.0))
	var target_grid_z: float = lerpf(float(min_grid_z), float(max_grid_z), clampf(anchor_z, 0.0, 1.0))
	var lot_grid_x: int = _get_preferred_landmark_lot_grid(block_x, target_grid_x)
	var lot_grid_z: int = _get_preferred_landmark_lot_grid(block_z, target_grid_z)
	return Vector3(float(lot_grid_x) * step - offset_x, 0.0, float(lot_grid_z) * step - offset_z)


static func _get_preferred_landmark_grid_span(region_id: String, min_grid: int, max_grid: int, axis: String, anchor: float) -> Vector2i:
	var boundaries: Array[int] = RoadLayerBuilder._get_local_road_boundaries(region_id, min_grid, max_grid, axis)
	var edges: Array[int] = [min_grid]
	edges.append_array(boundaries)
	edges.append(max_grid + 1)
	var clamped_anchor: float = clampf(anchor, 0.0, 1.0)
	var target_grid: float = lerpf(float(min_grid), float(max_grid), clamped_anchor)
	var best_span := Vector2i(min_grid, max_grid)
	var best_score: float = INF
	for index in range(edges.size() - 1):
		var start_grid: int = int(edges[index])
		var end_grid: int = int(edges[index + 1]) - 1
		if end_grid < start_grid:
			continue
		var center_grid: float = (float(start_grid) + float(end_grid)) * 0.5
		var score: float = absf(center_grid - target_grid)
		if score < best_score:
			best_score = score
			best_span = Vector2i(start_grid, end_grid)
	return best_span


static func _get_preferred_landmark_lot_grid(span: Vector2i, target_grid: float) -> int:
	return clampi(int(roundf(target_grid)), span.x, span.y)


static func _get_civic_landmarks_for_map() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not GameState.has_method("get_civic_landmarks_snapshot"):
		return result
	var snapshot: Dictionary = GameState.get_civic_landmarks_snapshot()
	for region_value in snapshot.values():
		if typeof(region_value) != TYPE_DICTIONARY:
			continue
		var region_landmarks: Dictionary = region_value
		for landmark_value in region_landmarks.values():
			if typeof(landmark_value) != TYPE_DICTIONARY:
				continue
			var landmark: Dictionary = landmark_value
			result.append({
				"node_name": str(landmark.get("node_name", landmark.get("id", ""))),
				"region_id": str(landmark.get("region_id", "")),
				"kind": str(landmark.get("kind", "")),
				"anchor_x": float(landmark.get("anchor_x", 0.5)),
				"anchor_z": float(landmark.get("anchor_z", 0.5)),
				"landmark_name": str(landmark.get("name", "")),
				"type_label": str(landmark.get("type_label", "")),
				"population_trigger": int(landmark.get("population_trigger", 0)),
				"population_at_creation": int(landmark.get("population_at_creation", 0)),
				"created_year": int(landmark.get("created_year", 0)),
				"created_reason": str(landmark.get("created_reason", "")),
				"construction_history": str(landmark.get("construction_history", "")),
				"origin_reason": str(landmark.get("origin_reason", "")),
				"city_function": str(landmark.get("city_function", "")),
				"neighborhood_effect": str(landmark.get("neighborhood_effect", "")),
				"event_context": str(landmark.get("event_context", ""))
			})
	return result


static func _is_governance_landmark(kind: String) -> bool:
	return kind.begins_with("governance_")


static func _get_landmark_project_state(node_name: String) -> Dictionary:
	if GameState.has_method("get_strategic_landmark_projects_snapshot"):
		var projects: Dictionary = GameState.get_strategic_landmark_projects_snapshot()
		return StrategicLandmarkProgressProcessor.get_project_for_landmark(projects, node_name)
	return {}


static func _build_governance_landmark_context(
	map_generator,
	node_name: String,
	region_id: String,
	kind: String,
	project_state: Dictionary = {},
	bounds: Dictionary = {}
) -> Dictionary:
	return {
		"node_name": node_name,
		"kind": kind,
		"organ_name": _get_governance_landmark_name(kind),
		"region_id": region_id,
		"region_name": _get_region_display_name(map_generator, region_id, bounds),
		"landmark_phase": str(project_state.get("phase", StrategicLandmarkProgressProcessor.PHASE_COMPLETED)),
		"construction_days_remaining": int(project_state.get("days_remaining", 0)),
		"construction_progress": float(project_state.get("progress", 1.0)),
		"construction_team": str(project_state.get("crew_id", ""))
	}


static func _build_strategic_landmark_context(
	map_generator,
	node_name: String,
	region_id: String,
	kind: String,
	context_overrides: Dictionary = {},
	project_state: Dictionary = {},
	bounds: Dictionary = {}
) -> Dictionary:
	var context := {
		"node_name": node_name,
		"kind": kind,
		"landmark_name": _get_strategic_landmark_name(map_generator, kind, region_id),
		"region_id": region_id,
		"region_name": _get_region_display_name(map_generator, region_id, bounds),
		"landmark_phase": str(project_state.get("phase", StrategicLandmarkProgressProcessor.PHASE_COMPLETED)),
		"construction_days_remaining": int(project_state.get("days_remaining", 0)),
		"construction_progress": float(project_state.get("progress", 1.0)),
		"construction_team": str(project_state.get("crew_id", ""))
	}
	for key in context_overrides.keys():
		context[key] = context_overrides[key]
	if str(context.get("landmark_name", "")).is_empty():
		context["landmark_name"] = _get_strategic_landmark_name(map_generator, kind, region_id)
	return context


static func _get_strategic_landmark_name(map_generator, kind: String, region_id: String) -> String:
	match kind:
		"port":
			return "Porto Azul"
		"center":
			return "Centro Imperial"
		"water":
			return "Lagoa Clara"
		"institutional":
			return "Alto do Farol"
		"nature":
			return "Parque dos Coqueiros"
		"tourism":
			return "Dunas do Sol"
		"transport":
			return "Recanto das Pontes"
		"community_plaza":
			return "Praca de Nova Esperanca"
		"community_service":
			return "Ponto de Servicos de Nova Esperanca"
		"biblical_monument":
			return "Monumento da Biblia Crista"
		"christian_church":
			return "Igreja Crista da Cruz Vazia"
		"imperial_police_station":
			return "Delegacia de Policiamento Imperial"
	if _is_governance_landmark(kind):
		return _get_governance_landmark_name(kind)
	return _get_region_display_name(map_generator, region_id)


static func _get_governance_landmark_name(kind: String) -> String:
	match kind:
		"governance_local":
			return "Posto do Governo Imperial"
		"governance_district":
			return "Unidade Distrital do Imperio"
		"governance_registry":
			return "Cartorio e Registro de Imoveis"
		"governance_regularization":
			return "Junta de Regularizacao Patrimonial"
		"governance_inspection":
			return "Fiscalizacao Empresarial"
		"governance_tax":
			return "Agencia Tributaria Imperial"
		"governance_concessions":
			return "Agencia de Concessoes"
		"governance_court":
			return "Tribunal Patrimonial"
		"governance_mediation":
			return "Centro de Mediacao e Acordos"
		"governance_titles":
			return "Camara de Titulos e Merito Social"
		"governance_execution":
			return "Execucao e Leiloes Forcados"
	return "Orgao do Governo Imperial"


static func _get_region_display_name(map_generator, region_id: String, bounds: Dictionary = {}) -> String:
	if not bounds.is_empty():
		return str(bounds.get("name", region_id))
	return region_id.replace("_", " ").capitalize()


static func _add_governance_landmark_collision(parent: StaticBody3D, base_size: Vector2, height: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(base_size.x * 1.15, maxf(height + 0.50, 0.75), base_size.y * 1.15)

	var collision := CollisionShape3D.new()
	collision.name = "GovernanceClickArea"
	collision.shape = shape
	collision.position = Vector3(0.0, shape.size.y * 0.5, 0.0)
	parent.add_child(collision)


static func _add_strategic_landmark_collision(parent: StaticBody3D, base_size: Vector2, height: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(base_size.x * 1.18, maxf(height + 0.45, 0.70), base_size.y * 1.18)

	var collision := CollisionShape3D.new()
	collision.name = "LandmarkClickArea"
	collision.shape = shape
	collision.position = Vector3(0.0, shape.size.y * 0.5, 0.0)
	parent.add_child(collision)


static func _add_landmark_part(
	parent: Node3D,
	part_name: String,
	size: Vector3,
	position_value: Vector3,
	color: Color,
	emission_energy: float
) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size

	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.position = position_value
	instance.material_override = _make_material(color, emission_energy)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)


static func _add_landmark_planned_detail(parent: Node3D, base_size: Vector2) -> void:
	_add_landmark_part(parent, "PlanningPermit", Vector3(base_size.x * 0.36, 0.04, base_size.y * 0.24), Vector3(0.0, 0.15, 0.0), MapVisualPalette.ROAD_PROJECT, 0.08)
	_add_landmark_part(parent, "PlanningStakeA", Vector3(0.05, 0.18, 0.05), Vector3(-base_size.x * 0.38, 0.22, -base_size.y * 0.34), MapVisualPalette.ROAD_MARKING, 0.05)
	_add_landmark_part(parent, "PlanningStakeB", Vector3(0.05, 0.18, 0.05), Vector3(base_size.x * 0.38, 0.22, base_size.y * 0.34), MapVisualPalette.ROAD_MARKING, 0.05)


static func _add_landmark_construction_detail(parent: Node3D, base_size: Vector2, height: float, progress: float) -> void:
	var scaffold_height: float = maxf(height * 0.38, height * clampf(progress + 0.20, 0.25, 0.90))
	_add_landmark_part(parent, "ScaffoldX", Vector3(base_size.x * 0.72, scaffold_height, 0.035), Vector3(0.0, scaffold_height * 0.5 + 0.08, -base_size.y * 0.34), MapVisualPalette.ROAD_MARKING, 0.05)
	_add_landmark_part(parent, "ScaffoldZ", Vector3(0.035, scaffold_height, base_size.y * 0.72), Vector3(-base_size.x * 0.34, scaffold_height * 0.5 + 0.08, 0.0), MapVisualPalette.ROAD_MARKING, 0.05)
	_add_landmark_part(parent, "ImperialCrew", Vector3(base_size.x * 0.14, 0.13, base_size.y * 0.14), Vector3(base_size.x * 0.30, 0.19, base_size.y * 0.30), MapVisualPalette.SELECTED, 0.11)
	_add_landmark_part(parent, "ConstructionMaterial", Vector3(base_size.x * 0.26, 0.08, base_size.y * 0.18), Vector3(-base_size.x * 0.28, 0.16, base_size.y * 0.30), MapVisualPalette.ROAD_PROJECT, 0.06)


static func _add_landmark_detail(parent: Node3D, kind: String, base_size: Vector2, height: float, color: Color) -> void:
	match kind:
		"port":
			_add_landmark_part(parent, "Pier", Vector3(base_size.x * 1.2, 0.06, 0.10), Vector3(0.0, 0.12, base_size.y * 0.46), MapVisualPalette.ROAD_PORT, 0.03)
		"center":
			_add_landmark_part(parent, "Tower", Vector3(base_size.x * 0.24, height * 1.25, base_size.y * 0.24), Vector3(0.0, height * 0.62 + 0.20, 0.0), color.lerp(MapVisualPalette.SELECTED, 0.35), 0.12)
		"water":
			_add_landmark_part(parent, "WaterMirror", Vector3(base_size.x * 1.05, 0.035, base_size.y * 0.70), Vector3(0.0, 0.13, 0.0), MapVisualPalette.WATER, 0.05)
		"nature":
			_add_landmark_part(parent, "GreenCore", Vector3(base_size.x * 0.82, 0.10, base_size.y * 0.82), Vector3(0.0, 0.15, 0.0), MapVisualPalette.GROUND_PREMIUM, 0.04)
		"transport":
			_add_landmark_part(parent, "Axis", Vector3(base_size.x * 1.25, 0.05, 0.08), Vector3(0.0, 0.14, 0.0), MapVisualPalette.ROAD_BRIDGE, 0.04)
		"tourism":
			_add_landmark_part(parent, "SandCourt", Vector3(base_size.x * 1.0, 0.05, base_size.y * 0.78), Vector3(0.0, 0.13, 0.0), MapVisualPalette.BEACH, 0.04)
		"institutional":
			_add_landmark_part(parent, "Crown", Vector3(base_size.x * 0.74, 0.10, base_size.y * 0.74), Vector3(0.0, height + 0.18, 0.0), MapVisualPalette.SELECTED, 0.12)
		"community_plaza":
			_add_landmark_part(parent, "GardenCore", Vector3(base_size.x * 0.76, 0.06, base_size.y * 0.76), Vector3(0.0, 0.14, 0.0), MapVisualPalette.GROUND_PREMIUM, 0.04)
			_add_landmark_part(parent, "BenchAxis", Vector3(base_size.x * 0.62, 0.04, base_size.y * 0.10), Vector3(0.0, 0.19, 0.0), MapVisualPalette.SIDEWALK, 0.03)
			_add_landmark_part(parent, "TreeMarker", Vector3(base_size.x * 0.18, 0.18, base_size.y * 0.18), Vector3(base_size.x * 0.24, 0.26, base_size.y * 0.18), MapVisualPalette.COMPLETE, 0.04)
		"community_service":
			_add_landmark_part(parent, "FrontDesk", Vector3(base_size.x * 0.62, 0.06, base_size.y * 0.18), Vector3(0.0, 0.13, base_size.y * 0.42), MapVisualPalette.SIDEWALK, 0.03)
			_add_landmark_part(parent, "ServiceSign", Vector3(base_size.x * 0.28, 0.07, base_size.y * 0.24), Vector3(0.0, height + 0.13, 0.0), MapVisualPalette.INFO, 0.10)
		"biblical_monument":
			_add_landmark_part(parent, "OpenBookLeft", Vector3(base_size.x * 0.42, 0.06, base_size.y * 0.50), Vector3(-base_size.x * 0.18, height + 0.13, 0.0), MapVisualPalette.ROAD_MARKING, 0.08)
			_add_landmark_part(parent, "OpenBookRight", Vector3(base_size.x * 0.42, 0.06, base_size.y * 0.50), Vector3(base_size.x * 0.18, height + 0.13, 0.0), MapVisualPalette.ROAD_MARKING, 0.08)
			_add_landmark_part(parent, "BookCenter", Vector3(base_size.x * 0.06, 0.08, base_size.y * 0.56), Vector3(0.0, height + 0.16, 0.0), MapVisualPalette.SELECTED, 0.10)
		"christian_church":
			_add_landmark_part(parent, "EmptyCrossVertical", Vector3(base_size.x * 0.10, height * 0.78, base_size.y * 0.08), Vector3(0.0, height + 0.26, 0.0), MapVisualPalette.ROAD_MARKING, 0.10)
			_add_landmark_part(parent, "EmptyCrossHorizontal", Vector3(base_size.x * 0.38, height * 0.10, base_size.y * 0.08), Vector3(0.0, height + 0.42, 0.0), MapVisualPalette.ROAD_MARKING, 0.10)
			_add_landmark_part(parent, "ChurchSteps", Vector3(base_size.x * 0.80, 0.05, base_size.y * 0.18), Vector3(0.0, 0.13, base_size.y * 0.46), MapVisualPalette.SIDEWALK, 0.03)
		"imperial_police_station":
			_add_landmark_part(parent, "PoliceFront", Vector3(base_size.x * 0.76, 0.06, base_size.y * 0.20), Vector3(0.0, 0.13, base_size.y * 0.46), MapVisualPalette.SIDEWALK, 0.03)
			_add_landmark_part(parent, "ImperialShield", Vector3(base_size.x * 0.32, 0.08, base_size.y * 0.22), Vector3(0.0, height + 0.14, 0.0), MapVisualPalette.INFO, 0.12)
		"governance_local":
			_add_landmark_part(parent, "FrontSteps", Vector3(base_size.x * 0.78, 0.06, base_size.y * 0.20), Vector3(0.0, 0.13, base_size.y * 0.46), MapVisualPalette.SIDEWALK, 0.03)
			_add_landmark_part(parent, "ImperialSeal", Vector3(base_size.x * 0.30, 0.08, base_size.y * 0.30), Vector3(0.0, height + 0.15, 0.0), MapVisualPalette.SELECTED, 0.12)
		"governance_district":
			_add_landmark_part(parent, "FrontSteps", Vector3(base_size.x * 0.66, 0.05, base_size.y * 0.18), Vector3(0.0, 0.13, base_size.y * 0.43), MapVisualPalette.SIDEWALK, 0.02)
			_add_landmark_part(parent, "Signal", Vector3(base_size.x * 0.18, 0.06, base_size.y * 0.18), Vector3(0.0, height + 0.12, 0.0), MapVisualPalette.SELECTED, 0.10)
		"governance_tax", "governance_court", "governance_concessions", "governance_titles":
			_add_landmark_part(parent, "FrontSteps", Vector3(base_size.x * 0.86, 0.07, base_size.y * 0.22), Vector3(0.0, 0.13, base_size.y * 0.48), MapVisualPalette.SIDEWALK, 0.03)
			_add_landmark_part(parent, "ImperialCrown", Vector3(base_size.x * 0.38, 0.10, base_size.y * 0.38), Vector3(0.0, height + 0.18, 0.0), MapVisualPalette.SELECTED, 0.14)
		"governance_registry", "governance_regularization", "governance_inspection", "governance_mediation", "governance_execution":
			_add_landmark_part(parent, "FrontDesk", Vector3(base_size.x * 0.78, 0.06, base_size.y * 0.18), Vector3(0.0, 0.13, base_size.y * 0.44), MapVisualPalette.SIDEWALK, 0.03)
			_add_landmark_part(parent, "OfficeSign", Vector3(base_size.x * 0.28, 0.07, base_size.y * 0.28), Vector3(0.0, height + 0.14, 0.0), MapVisualPalette.SELECTED, 0.12)


static func _add_landmark_activity_detail(parent: Node3D, kind: String, base_size: Vector2, height: float) -> void:
	if kind == "port":
		_add_landmark_part(parent, "CargoActivity", Vector3(base_size.x * 0.20, 0.11, base_size.y * 0.18), Vector3(base_size.x * 0.32, 0.22, base_size.y * 0.24), MapVisualPalette.ROAD_PORT, 0.12)
	elif kind == "transport":
		_add_landmark_part(parent, "TransitPulse", Vector3(base_size.x * 0.18, 0.08, base_size.y * 0.12), Vector3(base_size.x * 0.34, 0.20, 0.0), MapVisualPalette.ROAD_BRIDGE, 0.12)
	elif kind == "community_plaza" or kind == "nature" or kind == "tourism":
		_add_landmark_part(parent, "VisitorActivity", Vector3(base_size.x * 0.12, 0.09, base_size.y * 0.12), Vector3(-base_size.x * 0.30, 0.21, -base_size.y * 0.28), MapVisualPalette.COMPLETE, 0.08)
	elif kind == "water":
		_add_landmark_part(parent, "WaterMovement", Vector3(base_size.x * 0.60, 0.025, base_size.y * 0.12), Vector3(0.0, 0.18, -base_size.y * 0.18), MapVisualPalette.WATER, 0.12)
	elif kind == "community_service" or kind.begins_with("governance_") or kind == "imperial_police_station":
		_add_landmark_part(parent, "PublicServiceQueue", Vector3(base_size.x * 0.44, 0.04, base_size.y * 0.09), Vector3(0.0, 0.18, base_size.y * 0.50), MapVisualPalette.INFO, 0.08)
	elif kind == "biblical_monument" or kind == "christian_church" or kind == "institutional" or kind == "center":
		_add_landmark_part(parent, "CivicMovement", Vector3(base_size.x * 0.22, 0.08, base_size.y * 0.12), Vector3(base_size.x * 0.28, height + 0.12, -base_size.y * 0.26), MapVisualPalette.SELECTED, 0.10)


static func _get_landmark_color(kind: String) -> Color:
	if kind.begins_with("governance_"):
		return MapVisualPalette.LANDMARK_GOVERNANCE
	match kind:
		"port":
			return MapVisualPalette.LANDMARK_PORT
		"transport":
			return MapVisualPalette.LANDMARK_TRANSPORT
		"center":
			return MapVisualPalette.LANDMARK_CENTER
		"tourism":
			return MapVisualPalette.LANDMARK_TOURISM
		"nature":
			return MapVisualPalette.LANDMARK_NATURE
		"institutional":
			return MapVisualPalette.LANDMARK_INSTITUTIONAL
		"water":
			return MapVisualPalette.LANDMARK_WATER
		"community_plaza":
			return MapVisualPalette.LANDMARK_COMMUNITY
		"community_service":
			return MapVisualPalette.LANDMARK_SERVICE
		"biblical_monument", "christian_church":
			return MapVisualPalette.LANDMARK_INSTITUTIONAL
		"imperial_police_station":
			return MapVisualPalette.INFO
	return MapVisualPalette.SELECTED


static func _get_landmark_base_size(map_generator, kind: String) -> Vector2:
	if kind == "governance_local":
		return Vector2(map_generator.lot_size * 0.74, map_generator.lot_size * 0.64)
	if kind == "governance_district":
		return Vector2(map_generator.lot_size * 0.70, map_generator.lot_size * 0.62)
	if kind.begins_with("governance_"):
		return Vector2(map_generator.lot_size * 0.88, map_generator.lot_size * 0.78)
	match kind:
		"center":
			return Vector2(map_generator.lot_size * 0.94, map_generator.lot_size * 0.94)
		"port", "transport":
			return Vector2(map_generator.lot_size * 0.92, map_generator.lot_size * 0.58)
		"water", "nature", "tourism":
			return Vector2(map_generator.lot_size * 0.86, map_generator.lot_size * 0.70)
		"community_plaza":
			return Vector2(map_generator.lot_size * 0.52, map_generator.lot_size * 0.52)
		"community_service":
			return Vector2(map_generator.lot_size * 0.50, map_generator.lot_size * 0.44)
		"biblical_monument":
			return Vector2(map_generator.lot_size * 0.56, map_generator.lot_size * 0.52)
		"christian_church":
			return Vector2(map_generator.lot_size * 0.68, map_generator.lot_size * 0.60)
		"imperial_police_station":
			return Vector2(map_generator.lot_size * 0.64, map_generator.lot_size * 0.56)
	return Vector2(map_generator.lot_size, map_generator.lot_size)


static func _get_landmark_height(kind: String) -> float:
	if kind == "governance_local":
		return 0.56
	if kind == "governance_district":
		return 0.38
	if kind in ["governance_tax", "governance_court", "governance_concessions", "governance_titles"]:
		return 0.74
	if kind.begins_with("governance_"):
		return 0.60
	match kind:
		"center":
			return 1.05
		"institutional":
			return 0.76
		"port", "transport":
			return 0.34
		"water", "nature", "tourism":
			return 0.36
		"community_plaza":
			return 0.18
		"community_service":
			return 0.42
		"biblical_monument":
			return 0.34
		"christian_church":
			return 0.66
		"imperial_police_station":
			return 0.58
	return 0.70


static func _make_material(color: Color, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.62
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy
	return material
