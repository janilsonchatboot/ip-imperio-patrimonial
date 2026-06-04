extends RefCounted

const MapVisualPalette := preload("res://scripts/map/map_visual_palette.gd")


static func create(map_generator) -> Node3D:
	var layer := Node3D.new()
	layer.name = "StrategicLandmarks"

	var landmarks: Array[Dictionary] = [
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
	landmarks.append_array(_get_civic_landmarks_for_map())

	for landmark: Dictionary in landmarks:
		_add_strategic_landmark(
			map_generator,
			layer,
			str(landmark.get("node_name", "")),
			str(landmark.get("region_id", "")),
			str(landmark.get("kind", "")),
			float(landmark.get("anchor_x", 0.5)),
			float(landmark.get("anchor_z", 0.5)),
			landmark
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
	context_overrides: Dictionary = {}
) -> void:
	if node_name.is_empty() or region_id.is_empty():
		return
	if not map_generator.has_region(region_id):
		return

	var region_center: Vector3 = map_generator.get_region_anchor(region_id, anchor_x, anchor_z)
	var landmark := StaticBody3D.new()
	landmark.name = node_name
	landmark.position = Vector3(region_center.x, 0.28, region_center.z)
	parent.add_child(landmark)

	var color: Color = _get_landmark_color(kind)
	var base_size: Vector2 = _get_landmark_base_size(map_generator, kind)
	var height: float = _get_landmark_height(kind)
	landmark.set_meta("strategic_landmark", true)
	landmark.set_meta("landmark_context", _build_strategic_landmark_context(map_generator, node_name, region_id, kind, context_overrides))
	if _is_governance_landmark(kind):
		landmark.set_meta("governance_landmark", true)
		landmark.set_meta("governance_context", _build_governance_landmark_context(map_generator, node_name, region_id, kind))
		_add_governance_landmark_collision(landmark, base_size, height)
	else:
		_add_strategic_landmark_collision(landmark, base_size, height)

	_add_landmark_part(landmark, "Base", Vector3(base_size.x, 0.12, base_size.y), Vector3.ZERO, color.lerp(MapVisualPalette.SIDEWALK, 0.35), 0.04)
	_add_landmark_part(landmark, "Volume", Vector3(base_size.x * 0.58, height, base_size.y * 0.58), Vector3(0.0, height * 0.5 + 0.08, 0.0), color, 0.08)
	_add_landmark_detail(landmark, kind, base_size, height, color)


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


static func _build_governance_landmark_context(map_generator, node_name: String, region_id: String, kind: String) -> Dictionary:
	return {
		"node_name": node_name,
		"kind": kind,
		"organ_name": _get_governance_landmark_name(kind),
		"region_id": region_id,
		"region_name": _get_region_display_name(map_generator, region_id)
	}


static func _build_strategic_landmark_context(
	map_generator,
	node_name: String,
	region_id: String,
	kind: String,
	context_overrides: Dictionary = {}
) -> Dictionary:
	var context := {
		"node_name": node_name,
		"kind": kind,
		"landmark_name": _get_strategic_landmark_name(map_generator, kind, region_id),
		"region_id": region_id,
		"region_name": _get_region_display_name(map_generator, region_id)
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


static func _get_region_display_name(map_generator, region_id: String) -> String:
	var bounds_by_region: Dictionary = map_generator._collect_region_bounds()
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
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
	if kind == "governance_district":
		return Vector2(map_generator.lot_size * 0.86, map_generator.lot_size * 0.78)
	if kind.begins_with("governance_"):
		return Vector2(map_generator.lot_size * 1.18, map_generator.lot_size * 1.04)
	match kind:
		"center":
			return Vector2(map_generator.lot_size * 1.15, map_generator.lot_size * 1.15)
		"port", "transport":
			return Vector2(map_generator.lot_size * 1.35, map_generator.lot_size * 0.92)
		"water", "nature", "tourism":
			return Vector2(map_generator.lot_size * 1.25, map_generator.lot_size * 1.00)
		"community_plaza":
			return Vector2(map_generator.lot_size * 0.92, map_generator.lot_size * 0.92)
		"community_service":
			return Vector2(map_generator.lot_size * 0.82, map_generator.lot_size * 0.72)
		"biblical_monument":
			return Vector2(map_generator.lot_size * 0.86, map_generator.lot_size * 0.80)
		"christian_church":
			return Vector2(map_generator.lot_size * 1.02, map_generator.lot_size * 0.90)
		"imperial_police_station":
			return Vector2(map_generator.lot_size * 0.96, map_generator.lot_size * 0.86)
	return Vector2(map_generator.lot_size, map_generator.lot_size)


static func _get_landmark_height(kind: String) -> float:
	if kind == "governance_district":
		return 0.46
	if kind in ["governance_tax", "governance_court", "governance_concessions", "governance_titles"]:
		return 1.05
	if kind.begins_with("governance_"):
		return 0.82
	match kind:
		"center":
			return 1.55
		"institutional":
			return 1.05
		"port", "transport":
			return 0.58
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
