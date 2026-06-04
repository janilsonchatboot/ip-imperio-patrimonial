extends Node3D

signal lot_selected(lot: Node)

const Lot := preload("res://scripts/map/lot.gd")
const MapVisualPalette := preload("res://scripts/map/map_visual_palette.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")

const MAX_IMMEDIATE_REGION_LABELS := 3

@export var grid_width: int = 50
@export var grid_depth: int = 40
@export var lot_size: float = 1.0
@export var lot_gap: float = 0.08

var ground_material: StandardMaterial3D
var lot_available_material: StandardMaterial3D
var lot_selected_material: StandardMaterial3D
var lot_owned_material: StandardMaterial3D
var building_material: StandardMaterial3D
var road_local_material: StandardMaterial3D
var road_avenue_material: StandardMaterial3D
var road_coastal_material: StandardMaterial3D
var road_bridge_material: StandardMaterial3D
var road_logistics_material: StandardMaterial3D
var road_port_material: StandardMaterial3D
var road_inactive_material: StandardMaterial3D
var road_project_material: StandardMaterial3D
var road_edge_material: StandardMaterial3D
var road_marking_material: StandardMaterial3D
var block_outline_material: StandardMaterial3D
var region_cover_material: StandardMaterial3D
var sector_released_material: StandardMaterial3D
var sector_locked_material: StandardMaterial3D
var sector_next_material: StandardMaterial3D
var block_residential_material: StandardMaterial3D
var block_commercial_material: StandardMaterial3D
var block_tourism_material: StandardMaterial3D
var block_institutional_material: StandardMaterial3D
var block_green_material: StandardMaterial3D
var block_mixed_material: StandardMaterial3D
var block_sidewalk_material: StandardMaterial3D
var block_corner_material: StandardMaterial3D
var block_inner_green_material: StandardMaterial3D
var block_inner_civic_material: StandardMaterial3D
var block_inner_patio_material: StandardMaterial3D
var block_inner_technical_material: StandardMaterial3D
var block_inner_plaza_material: StandardMaterial3D
var callout_line_material: StandardMaterial3D
var callout_accent_material: StandardMaterial3D

var selected_lot: StaticBody3D = null
var current_visual_mode: String = "ownership"
var current_detail_level: String = "near"
var focused_region_id: String = ""
var _region_overlay_root: Node3D = null
var _road_layer_root: Node3D = null
var _block_layer_root: Node3D = null
var _sector_layer_root: Node3D = null
var _neighborhood_context_root: Node3D = null
var _region_cover_root: Node3D = null
var _strategic_landmark_root: Node3D = null
var _region_overlays_dirty: bool = true
var _lot_nodes_by_id: Dictionary = {}
var _linked_selection_ids: Array[String] = []

func _ready() -> void:
	_create_materials()
	_create_ground()
	_create_geography_guides()
	_create_strategic_landmarks()
	_create_lots()
	_create_road_layer()
	_create_neighborhood_sector_layer()
	_create_block_layer()
	_create_neighborhood_context_layer()
	_create_region_covers()
	_create_region_overlays()
	EventBus.subscribe("game_loaded", _on_game_loaded)
	EventBus.subscribe("construction_progress_updated", _on_construction_progress_updated)
	EventBus.subscribe("lot_purchased", _on_map_state_changed)
	EventBus.subscribe("construction_started", _on_map_state_changed)
	EventBus.subscribe("building_constructed", _on_map_state_changed)
	EventBus.subscribe("public_land_auction_started", _on_map_state_changed)
	EventBus.subscribe("auction_bid_placed", _on_map_state_changed)
	EventBus.subscribe("auction_finalized", _on_map_state_changed)
	EventBus.subscribe("lot_visual_state_changed", _on_map_state_changed)
	EventBus.subscribe("region_unlock_project_started", _on_region_map_state_changed)
	EventBus.subscribe("region_unlocked", _on_region_map_state_changed)
	EventBus.subscribe("regional_infrastructure_updated", _on_region_map_state_changed)
	EventBus.subscribe(EventCatalog.CIVIC_LANDMARK_BUILT, _on_civic_landmark_built)
	print("Mapa base criado: %dx%d lotes." % [grid_width, grid_depth])

func _create_materials() -> void:
	ground_material = _make_material(MapVisualPalette.GROUND, 0.00)
	lot_available_material = _make_material(MapVisualPalette.AVAILABLE, 0.00)
	lot_selected_material = _make_material(MapVisualPalette.SELECTED, 0.18)
	lot_owned_material = _make_material(MapVisualPalette.PLAYER, 0.10)
	building_material = _make_material(MapVisualPalette.BUILDING_COMMON, 0.00)
	road_local_material = _make_material(MapVisualPalette.ROAD_LOCAL, 0.00)
	road_avenue_material = _make_material(MapVisualPalette.ROAD_AVENUE, 0.01)
	road_coastal_material = _make_material(MapVisualPalette.ROAD_COASTAL, 0.03)
	road_bridge_material = _make_material(MapVisualPalette.ROAD_BRIDGE, 0.03)
	road_logistics_material = _make_material(MapVisualPalette.ROAD_LOGISTICS, 0.02)
	road_port_material = _make_material(MapVisualPalette.ROAD_PORT, 0.02)
	road_inactive_material = _make_material(MapVisualPalette.ROAD_INACTIVE, 0.00)
	road_project_material = _make_material(MapVisualPalette.ROAD_PROJECT, 0.08)
	road_edge_material = _make_material(MapVisualPalette.ASPHALT_DARK, 0.00)
	road_marking_material = _make_material(MapVisualPalette.ROAD_MARKING, 0.03)
	block_outline_material = _make_material(MapVisualPalette.BLOCK_OUTLINE, 0.01)
	region_cover_material = _make_material(MapVisualPalette.REGION_COVER, 0.00)
	sector_released_material = _make_material(MapVisualPalette.SECTOR_RELEASED, 0.02)
	sector_locked_material = _make_material(MapVisualPalette.SECTOR_LOCKED, 0.00)
	sector_next_material = _make_material(MapVisualPalette.SECTOR_NEXT, 0.04)
	block_residential_material = _make_material(MapVisualPalette.BLOCK_RESIDENTIAL, 0.01)
	block_commercial_material = _make_material(MapVisualPalette.BLOCK_COMMERCIAL, 0.01)
	block_tourism_material = _make_material(MapVisualPalette.BLOCK_TOURISM, 0.01)
	block_institutional_material = _make_material(MapVisualPalette.BLOCK_INSTITUTIONAL, 0.02)
	block_green_material = _make_material(MapVisualPalette.BLOCK_GREEN, 0.01)
	block_mixed_material = _make_material(MapVisualPalette.BLOCK_MIXED, 0.01)
	block_sidewalk_material = _make_material(MapVisualPalette.SIDEWALK, 0.03)
	block_corner_material = _make_material(Color(0.96, 0.78, 0.32, 1.0), 0.10)
	block_inner_green_material = _make_material(Color(0.34, 0.58, 0.40, 1.0), 0.04)
	block_inner_civic_material = _make_material(Color(0.66, 0.56, 0.34, 1.0), 0.05)
	block_inner_patio_material = _make_material(Color(0.45, 0.44, 0.39, 1.0), 0.02)
	block_inner_technical_material = _make_material(Color(0.33, 0.36, 0.39, 1.0), 0.02)
	block_inner_plaza_material = _make_material(Color(0.72, 0.66, 0.46, 1.0), 0.04)
	callout_line_material = _make_material(Color(0.88, 0.74, 0.36, 1.0), 0.12)
	callout_accent_material = _make_material(Color(0.98, 0.86, 0.48, 1.0), 0.20)

func _make_material(color: Color, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.62
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy
	return material

func _create_ground() -> void:
	var total_width := grid_width * (lot_size + lot_gap) + 4.0
	var total_depth := grid_depth * (lot_size + lot_gap) + 4.0

	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(total_width, 0.10, total_depth)

	var ground := MeshInstance3D.new()
	ground.name = "Ground_Base"
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.08, 0)
	ground.material_override = ground_material

	add_child(ground)

func _create_geography_guides() -> void:
	var total_width := grid_width * (lot_size + lot_gap) + 4.0
	var total_depth := grid_depth * (lot_size + lot_gap) + 4.0
	var map_span_x := grid_width * (lot_size + lot_gap)
	var map_span_z := grid_depth * (lot_size + lot_gap)

	_add_flat_band(
		"Coast_Guide",
		Vector3(total_width * 0.18, 0.03, total_depth),
		Vector3(map_span_x * 0.45, 0.01, 0.0),
		Color(MapVisualPalette.WATER.r, MapVisualPalette.WATER.g, MapVisualPalette.WATER.b, 0.58),
		0.02
	)
	_add_flat_band(
		"River_Guide",
		Vector3(total_width * 0.10, 0.035, total_depth * 0.78),
		Vector3(-map_span_x * 0.26, 0.015, -map_span_z * 0.04),
		Color(MapVisualPalette.WATER.r, MapVisualPalette.WATER.g, MapVisualPalette.WATER.b, 0.55),
		0.02,
		-28.0
	)
	_add_flat_band(
		"Port_Marker",
		Vector3(lot_size * 1.5, 0.05, lot_size * 0.55),
		Vector3(map_span_x * 0.36, 0.04, -map_span_z * 0.42),
		Color(MapVisualPalette.ROAD_PORT.r, MapVisualPalette.ROAD_PORT.g, MapVisualPalette.ROAD_PORT.b, 0.80),
		0.03
	)
	_add_flat_band(
		"Airport_Marker",
		Vector3(lot_size * 1.9, 0.045, lot_size * 0.32),
		Vector3(-map_span_x * 0.38, 0.04, map_span_z * 0.42),
		Color(MapVisualPalette.SIDEWALK.r, MapVisualPalette.SIDEWALK.g, MapVisualPalette.SIDEWALK.b, 0.72),
		0.02,
		18.0
	)

func _add_flat_band(
	band_name: String,
	size: Vector3,
	position: Vector3,
	color: Color,
	emission_energy: float,
	rotation_y: float = 0.0
) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size

	var instance := MeshInstance3D.new()
	instance.name = band_name
	instance.mesh = mesh
	instance.position = position
	instance.rotation_degrees.y = rotation_y
	instance.material_override = _make_material(color, emission_energy)
	add_child(instance)

func _create_strategic_landmarks() -> void:
	if _strategic_landmark_root != null and is_instance_valid(_strategic_landmark_root):
		_strategic_landmark_root.free()

	_strategic_landmark_root = Node3D.new()
	_strategic_landmark_root.name = "StrategicLandmarks"
	add_child(_strategic_landmark_root)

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
			str(landmark.get("node_name", "")),
			str(landmark.get("region_id", "")),
			str(landmark.get("kind", "")),
			float(landmark.get("anchor_x", 0.5)),
			float(landmark.get("anchor_z", 0.5)),
			landmark
		)

func _add_strategic_landmark(
	node_name: String,
	region_id: String,
	kind: String,
	anchor_x: float = 0.5,
	anchor_z: float = 0.5,
	context_overrides: Dictionary = {}
) -> void:
	if node_name.is_empty() or region_id.is_empty():
		return
	if not has_region(region_id):
		return

	var region_center := get_region_anchor(region_id, anchor_x, anchor_z)
	var landmark := StaticBody3D.new()
	landmark.name = node_name
	landmark.position = Vector3(region_center.x, 0.28, region_center.z)
	_strategic_landmark_root.add_child(landmark)

	var color := _get_landmark_color(kind)
	var base_size := _get_landmark_base_size(kind)
	var height := _get_landmark_height(kind)
	landmark.set_meta("strategic_landmark", true)
	landmark.set_meta("landmark_context", _build_strategic_landmark_context(node_name, region_id, kind, context_overrides))
	if _is_governance_landmark(kind):
		landmark.set_meta("governance_landmark", true)
		landmark.set_meta("governance_context", _build_governance_landmark_context(node_name, region_id, kind))
		_add_governance_landmark_collision(landmark, base_size, height)
	else:
		_add_strategic_landmark_collision(landmark, base_size, height)

	_add_landmark_part(
		landmark,
		"Base",
		Vector3(base_size.x, 0.12, base_size.y),
		Vector3.ZERO,
		color.lerp(MapVisualPalette.SIDEWALK, 0.35),
		0.04
	)
	_add_landmark_part(
		landmark,
		"Volume",
		Vector3(base_size.x * 0.58, height, base_size.y * 0.58),
		Vector3(0.0, height * 0.5 + 0.08, 0.0),
		color,
		0.08
	)
	_add_landmark_detail(landmark, kind, base_size, height, color)

func _get_civic_landmarks_for_map() -> Array[Dictionary]:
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

func _is_governance_landmark(kind: String) -> bool:
	return kind.begins_with("governance_")

func _build_governance_landmark_context(node_name: String, region_id: String, kind: String) -> Dictionary:
	return {
		"node_name": node_name,
		"kind": kind,
		"organ_name": _get_governance_landmark_name(kind),
		"region_id": region_id,
		"region_name": _get_region_display_name(region_id)
	}

func _build_strategic_landmark_context(
	node_name: String,
	region_id: String,
	kind: String,
	context_overrides: Dictionary = {}
) -> Dictionary:
	var context := {
		"node_name": node_name,
		"kind": kind,
		"landmark_name": _get_strategic_landmark_name(kind, region_id),
		"region_id": region_id,
		"region_name": _get_region_display_name(region_id)
	}
	for key in context_overrides.keys():
		context[key] = context_overrides[key]
	if str(context.get("landmark_name", "")).is_empty():
		context["landmark_name"] = _get_strategic_landmark_name(kind, region_id)
	return context

func _get_strategic_landmark_name(kind: String, region_id: String) -> String:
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
	return _get_region_display_name(region_id)

func _get_governance_landmark_name(kind: String) -> String:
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

func _get_region_display_name(region_id: String) -> String:
	var bounds_by_region := _collect_region_bounds()
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
	if not bounds.is_empty():
		return str(bounds.get("name", region_id))
	return region_id.replace("_", " ").capitalize()

func _add_governance_landmark_collision(parent: StaticBody3D, base_size: Vector2, height: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(base_size.x * 1.15, maxf(height + 0.50, 0.75), base_size.y * 1.15)

	var collision := CollisionShape3D.new()
	collision.name = "GovernanceClickArea"
	collision.shape = shape
	collision.position = Vector3(0.0, shape.size.y * 0.5, 0.0)
	parent.add_child(collision)

func _add_strategic_landmark_collision(parent: StaticBody3D, base_size: Vector2, height: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(base_size.x * 1.18, maxf(height + 0.45, 0.70), base_size.y * 1.18)

	var collision := CollisionShape3D.new()
	collision.name = "LandmarkClickArea"
	collision.shape = shape
	collision.position = Vector3(0.0, shape.size.y * 0.5, 0.0)
	parent.add_child(collision)

func _add_landmark_part(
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

func _add_landmark_detail(
	parent: Node3D,
	kind: String,
	base_size: Vector2,
	height: float,
	color: Color
) -> void:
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

func _get_landmark_color(kind: String) -> Color:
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

func _get_landmark_base_size(kind: String) -> Vector2:
	if kind == "governance_district":
		return Vector2(lot_size * 0.86, lot_size * 0.78)
	if kind.begins_with("governance_"):
		return Vector2(lot_size * 1.18, lot_size * 1.04)
	match kind:
		"center":
			return Vector2(lot_size * 1.15, lot_size * 1.15)
		"port", "transport":
			return Vector2(lot_size * 1.35, lot_size * 0.92)
		"water", "nature", "tourism":
			return Vector2(lot_size * 1.25, lot_size * 1.00)
		"community_plaza":
			return Vector2(lot_size * 0.92, lot_size * 0.92)
		"community_service":
			return Vector2(lot_size * 0.82, lot_size * 0.72)
		"biblical_monument":
			return Vector2(lot_size * 0.86, lot_size * 0.80)
		"christian_church":
			return Vector2(lot_size * 1.02, lot_size * 0.90)
		"imperial_police_station":
			return Vector2(lot_size * 0.96, lot_size * 0.86)
	return Vector2(lot_size, lot_size)

func _get_landmark_height(kind: String) -> float:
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

func _create_lots() -> void:
	_lot_nodes_by_id.clear()
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	var initial_selected_lot: StaticBody3D = null

	for lot_state in lots_snapshot.values():
		if typeof(lot_state) != TYPE_DICTIONARY:
			continue
		var typed_lot_state: Dictionary = lot_state
		if not _should_instantiate_lot(typed_lot_state):
			continue
		var lot := _create_lot_node_from_state(typed_lot_state)
		if initial_selected_lot == null:
			initial_selected_lot = lot

	if initial_selected_lot != null:
		select_lot(initial_selected_lot)

func _create_lot_node_from_state(lot_state: Dictionary) -> StaticBody3D:
	var grid_x_value := int(lot_state.get("grid_x", 0))
	var grid_z_value := int(lot_state.get("grid_z", 0))
	var lot := Lot.new()
	lot.setup(
		grid_x_value,
		grid_z_value,
		lot_size,
		lot_gap,
		lot_available_material,
		lot_selected_material,
		lot_owned_material,
		building_material
	)
	lot.position = _get_lot_position(grid_x_value, grid_z_value)
	add_child(lot)
	_lot_nodes_by_id[str(lot.get("lot_id"))] = lot
	_apply_lot_state_to_node(lot, lot_state)
	lot.visible = _should_show_detailed_lot(lot, lot_state)
	return lot

func _get_lot_position(grid_x_value: int, grid_z_value: int) -> Vector3:
	var offset_x := (grid_width - 1) * (lot_size + lot_gap) / 2.0
	var offset_z := (grid_depth - 1) * (lot_size + lot_gap) / 2.0
	return Vector3(
		grid_x_value * (lot_size + lot_gap) - offset_x,
		0.05,
		grid_z_value * (lot_size + lot_gap) - offset_z
	)

func _should_instantiate_lot(lot_state: Dictionary) -> bool:
	if str(lot_state.get("neighborhood_id", "")) == focused_region_id:
		return true
	return str(lot_state.get("status", "")) != "blocked"

func _create_road_layer() -> void:
	if _road_layer_root != null and is_instance_valid(_road_layer_root):
		_road_layer_root.free()

	_road_layer_root = Node3D.new()
	_road_layer_root.name = "RoadLayer"
	add_child(_road_layer_root)

	_add_local_street_grid(_road_layer_root)
	_add_main_avenues(_road_layer_root)
	_add_special_region_roads(_road_layer_root)
	_apply_detail_level_to_roads()

func _create_neighborhood_sector_layer() -> void:
	if _sector_layer_root != null and is_instance_valid(_sector_layer_root):
		_sector_layer_root.free()

	_sector_layer_root = Node3D.new()
	_sector_layer_root.name = "NeighborhoodSectorLayer"
	add_child(_sector_layer_root)

	var region_id := _get_context_region_id()
	if region_id.is_empty():
		return
	var region_bounds := _collect_region_bounds()
	var bounds: Dictionary = region_bounds.get(region_id, {})
	if bounds.is_empty():
		return

	var min_grid_x := int(bounds.get("min_grid_x", 0))
	var max_grid_x := int(bounds.get("max_grid_x", 0))
	var min_grid_z := int(bounds.get("min_grid_z", 0))
	var max_grid_z := int(bounds.get("max_grid_z", 0))
	var mid_grid_x := int(floor(float(min_grid_x + max_grid_x) * 0.5))
	var mid_grid_z := int(floor(float(min_grid_z + max_grid_z) * 0.5))

	var sectors: Array[Dictionary] = [
		{"name": "Setor_Noroeste", "min_x": min_grid_x, "max_x": mid_grid_x, "min_z": min_grid_z, "max_z": mid_grid_z},
		{"name": "Setor_Nordeste", "min_x": mid_grid_x + 1, "max_x": max_grid_x, "min_z": min_grid_z, "max_z": mid_grid_z},
		{"name": "Setor_Sudoeste", "min_x": min_grid_x, "max_x": mid_grid_x, "min_z": mid_grid_z + 1, "max_z": max_grid_z},
		{"name": "Setor_Sudeste", "min_x": mid_grid_x + 1, "max_x": max_grid_x, "min_z": mid_grid_z + 1, "max_z": max_grid_z}
	]
	var next_sector_index := _find_next_locked_sector_index(region_id, sectors)

	for index in range(sectors.size()):
		var sector: Dictionary = sectors[index]
		if int(sector.get("min_x", 0)) > int(sector.get("max_x", 0)) or int(sector.get("min_z", 0)) > int(sector.get("max_z", 0)):
			continue
		var stats := _collect_sector_stats(region_id, sector)
		if int(stats.get("total", 0)) <= 0:
			continue
		var sector_state := _get_sector_state(stats, index == next_sector_index)
		_add_neighborhood_sector(region_id, sector, stats, sector_state)

	_apply_detail_level_to_sectors()

func _get_context_region_id() -> String:
	if not focused_region_id.is_empty():
		return focused_region_id
	var selected_region := _get_selected_region_id()
	if not selected_region.is_empty():
		return selected_region
	return GameState.get_initial_map_neighborhood_id()

func _find_next_locked_sector_index(region_id: String, sectors: Array[Dictionary]) -> int:
	for index in range(sectors.size()):
		var stats := _collect_sector_stats(region_id, sectors[index])
		if int(stats.get("total", 0)) > 0 and int(stats.get("released", 0)) <= 0:
			return index
	return -1

func _collect_sector_stats(region_id: String, sector: Dictionary) -> Dictionary:
	var stats := {
		"total": 0,
		"released": 0,
		"blocked": 0,
		"owned": 0,
		"available": 0,
		"vocations": {}
	}
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	var min_x := int(sector.get("min_x", 0))
	var max_x := int(sector.get("max_x", 0))
	var min_z := int(sector.get("min_z", 0))
	var max_z := int(sector.get("max_z", 0))
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		if str(lot_state.get("neighborhood_id", "")) != region_id:
			continue
		var grid_x_value := int(lot_state.get("grid_x", 0))
		var grid_z_value := int(lot_state.get("grid_z", 0))
		if grid_x_value < min_x or grid_x_value > max_x or grid_z_value < min_z or grid_z_value > max_z:
			continue
		stats["total"] = int(stats["total"]) + 1
		match str(lot_state.get("status", "")):
			"available":
				stats["available"] = int(stats["available"]) + 1
				stats["released"] = int(stats["released"]) + 1
			"owned", "under_construction", "in_auction":
				stats["owned"] = int(stats["owned"]) + 1
				stats["released"] = int(stats["released"]) + 1
			"blocked":
				stats["blocked"] = int(stats["blocked"]) + 1
		var vocation := str(lot_state.get("regional_vocation", "misto"))
		var vocations: Dictionary = stats["vocations"]
		vocations[vocation] = int(vocations.get(vocation, 0)) + 1
	return stats

func _get_sector_state(stats: Dictionary, is_next: bool) -> String:
	if int(stats.get("released", 0)) > 0:
		return "released"
	if is_next:
		return "next"
	return "locked"

func _add_neighborhood_sector(region_id: String, sector: Dictionary, stats: Dictionary, sector_state: String) -> void:
	var min_grid_x := int(sector.get("min_x", 0))
	var max_grid_x := int(sector.get("max_x", 0))
	var min_grid_z := int(sector.get("min_z", 0))
	var max_grid_z := int(sector.get("max_z", 0))
	var min_pos := _get_lot_position(min_grid_x, min_grid_z)
	var max_pos := _get_lot_position(max_grid_x, max_grid_z)
	var min_x := min_pos.x - lot_size * 0.54
	var max_x := max_pos.x + lot_size * 0.54
	var min_z := min_pos.z - lot_size * 0.54
	var max_z := max_pos.z + lot_size * 0.54
	var center_x := (min_x + max_x) * 0.5
	var center_z := (min_z + max_z) * 0.5
	var width := max_x - min_x
	var depth := max_z - min_z
	var material := _get_sector_material(sector_state)
	var sector_root := Node3D.new()
	sector_root.name = "%s_%s_%s" % [str(sector.get("name", "Setor")), region_id, sector_state]
	_sector_layer_root.add_child(sector_root)

	_add_road_segment(
		sector_root,
		"Base",
		Vector3(width, 0.018, depth),
		Vector3(center_x, 0.085, center_z),
		material
	)
	var frame_material := sector_next_material if sector_state == "next" else block_outline_material
	if sector_state == "released":
		frame_material = road_avenue_material
	_add_sector_frame(sector_root, width, depth, Vector3(center_x, 0.19, center_z), frame_material)
	_add_sector_label(sector_root, sector, stats, sector_state, Vector3(center_x, 1.08, center_z))

func _get_sector_material(sector_state: String) -> StandardMaterial3D:
	match sector_state:
		"released":
			return sector_released_material
		"next":
			return sector_next_material
	return sector_locked_material

func _add_sector_frame(parent: Node3D, width: float, depth: float, center: Vector3, material: StandardMaterial3D) -> void:
	var frame_thickness := 0.075
	_add_road_segment(parent, "Frame_North", Vector3(width, 0.035, frame_thickness), center + Vector3(0.0, 0.0, -depth * 0.5), material)
	_add_road_segment(parent, "Frame_South", Vector3(width, 0.035, frame_thickness), center + Vector3(0.0, 0.0, depth * 0.5), material)
	_add_road_segment(parent, "Frame_West", Vector3(frame_thickness, 0.035, depth), center + Vector3(-width * 0.5, 0.0, 0.0), material)
	_add_road_segment(parent, "Frame_East", Vector3(frame_thickness, 0.035, depth), center + Vector3(width * 0.5, 0.0, 0.0), material)

func _add_sector_label(parent: Node3D, _sector: Dictionary, stats: Dictionary, sector_state: String, position_value: Vector3) -> void:
	var text := ""
	match sector_state:
		"released":
			text = "Lib. %d/%d" % [int(stats.get("released", 0)), int(stats.get("total", 0))]
		"next":
			text = "Prox."
		_:
			text = "Bloq."
	var label := _add_map_callout(
		parent,
		"SectorLabel",
		text,
		position_value + Vector3(0.0, -0.30, 0.0),
		Vector3(position_value.x, 0.20, position_value.z),
		11,
		0.010
	)
	label.modulate = Color(1.0, 0.88, 0.48, 1.0)

func _add_map_callout(
	parent: Node3D,
	label_name: String,
	text: String,
	label_position: Vector3,
	anchor_position: Vector3,
	font_size_value: int,
	pixel_size_value: float
) -> Label3D:
	var line_height := maxf(0.12, label_position.y - anchor_position.y)
	var line := MeshInstance3D.new()
	line.name = "%s_GuideLine" % label_name
	var line_mesh := BoxMesh.new()
	line_mesh.size = Vector3(0.028, line_height, 0.028)
	line.mesh = line_mesh
	line.position = Vector3(anchor_position.x, anchor_position.y + line_height * 0.5, anchor_position.z)
	line.material_override = callout_line_material
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(line)

	var anchor := MeshInstance3D.new()
	anchor.name = "%s_Anchor" % label_name
	var anchor_mesh := BoxMesh.new()
	anchor_mesh.size = Vector3(0.18, 0.030, 0.18)
	anchor.mesh = anchor_mesh
	anchor.position = anchor_position + Vector3(0.0, 0.025, 0.0)
	anchor.material_override = callout_accent_material
	anchor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(anchor)

	var label := Label3D.new()
	label.name = label_name
	label.text = text
	label.position = label_position
	label.pixel_size = pixel_size_value
	label.font_size = font_size_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = Color(0.94, 0.86, 0.62, 1.0)
	label.outline_size = maxi(5, int(round(float(font_size_value) * 0.45)))
	label.outline_modulate = Color(0.02, 0.02, 0.02, 0.95)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
	return label

func _create_block_layer() -> void:
	if _block_layer_root != null and is_instance_valid(_block_layer_root):
		_block_layer_root.free()

	_block_layer_root = Node3D.new()
	_block_layer_root.name = "QuadraLayer"
	add_child(_block_layer_root)

	var block_size := 4
	var step := lot_size + lot_gap
	var offset_x := (grid_width - 1) * step / 2.0
	var offset_z := (grid_depth - 1) * step / 2.0

	for x in range(0, grid_width, block_size):
		for z in range(0, grid_depth, block_size):
			var last_x: int = mini(x + block_size - 1, grid_width - 1)
			var last_z: int = mini(z + block_size - 1, grid_depth - 1)
			var min_x := float(x) * step - offset_x - lot_size * 0.5
			var max_x := float(last_x) * step - offset_x + lot_size * 0.5
			var min_z := float(z) * step - offset_z - lot_size * 0.5
			var max_z := float(last_z) * step - offset_z + lot_size * 0.5
			var center_x := (min_x + max_x) * 0.5
			var center_z := (min_z + max_z) * 0.5
			var width := max_x - min_x
			var depth := max_z - min_z
			var block_name := "Quadra_%02d_%02d" % [int(x / block_size), int(z / block_size)]
			var stats := _collect_block_stats(x, last_x, z, last_z)

			_add_road_segment(
				_block_layer_root,
				block_name,
				Vector3(width, 0.025, depth),
				Vector3(center_x, 0.11, center_z),
				_get_block_material_for_stats(stats)
			)
			_add_block_urban_details(block_name, Vector3(center_x, 0.26, center_z), width, depth, stats)

	_apply_detail_level_to_blocks()

func _get_block_material_for_area(min_grid_x: int, max_grid_x: int, min_grid_z: int, max_grid_z: int) -> StandardMaterial3D:
	var stats := _collect_block_stats(min_grid_x, max_grid_x, min_grid_z, max_grid_z)
	return _get_block_material_for_stats(stats)

func _get_block_material_for_stats(stats: Dictionary) -> StandardMaterial3D:
	if int(stats.get("released", 0)) <= 0 and int(stats.get("focused", 0)) <= 0:
		return block_outline_material
	var vocation := str(stats.get("dominant_vocation", "misto")).to_lower()
	if vocation.contains("institucional"):
		return block_institutional_material
	if vocation.contains("comercial") or vocation.contains("servicos"):
		return block_commercial_material
	if vocation.contains("turismo"):
		return block_tourism_material
	if vocation.contains("verde") or vocation.contains("ambiental"):
		return block_green_material
	if vocation.contains("residencial"):
		return block_residential_material
	return block_mixed_material

func _add_block_urban_details(block_name: String, center: Vector3, width: float, depth: float, stats: Dictionary) -> void:
	if int(stats.get("released", 0)) <= 0 and int(stats.get("focused", 0)) <= 0:
		return
	var sidewalk_width := 0.075
	var corner_size := 0.24
	var inner_width := maxf(0.36, width * 0.38)
	var inner_depth := maxf(0.30, depth * 0.30)

	_add_road_segment(
		_block_layer_root,
		"Calcada_%s_Norte" % block_name,
		Vector3(width * 0.86, 0.026, sidewalk_width),
		center + Vector3(0.0, 0.035, -depth * 0.36),
		block_sidewalk_material
	)
	_add_road_segment(
		_block_layer_root,
		"Calcada_%s_Sul" % block_name,
		Vector3(width * 0.86, 0.026, sidewalk_width),
		center + Vector3(0.0, 0.035, depth * 0.36),
		block_sidewalk_material
	)
	_add_road_segment(
		_block_layer_root,
		"Calcada_%s_Oeste" % block_name,
		Vector3(sidewalk_width, 0.026, depth * 0.72),
		center + Vector3(-width * 0.36, 0.035, 0.0),
		block_sidewalk_material
	)
	_add_road_segment(
		_block_layer_root,
		"Calcada_%s_Leste" % block_name,
		Vector3(sidewalk_width, 0.026, depth * 0.72),
		center + Vector3(width * 0.36, 0.035, 0.0),
		block_sidewalk_material
		)
	_add_block_corner_markers(block_name, center, width, depth, corner_size)
	_add_block_inner_variation(block_name, center, inner_width, inner_depth, stats)

func _add_block_corner_markers(block_name: String, center: Vector3, width: float, depth: float, corner_size: float) -> void:
	var corners: Array[Dictionary] = [
		{"name": "NO", "offset": Vector3(-width * 0.36, 0.060, -depth * 0.36)},
		{"name": "NE", "offset": Vector3(width * 0.36, 0.060, -depth * 0.36)},
		{"name": "SO", "offset": Vector3(-width * 0.36, 0.060, depth * 0.36)},
		{"name": "SE", "offset": Vector3(width * 0.36, 0.060, depth * 0.36)}
	]
	for corner in corners:
		var offset: Vector3 = corner.get("offset", Vector3.ZERO)
		_add_road_segment(
			_block_layer_root,
			"Esquina_%s_%s" % [block_name, str(corner.get("name", ""))],
			Vector3(corner_size, 0.030, corner_size),
			center + offset,
			block_corner_material
		)

func _add_block_inner_variation(
	block_name: String,
	center: Vector3,
	inner_width: float,
	inner_depth: float,
	stats: Dictionary
) -> void:
	var inner_kind := _get_block_inner_kind(block_name, stats)
	match inner_kind:
		"green":
			_add_block_green_core(block_name, center, inner_width, inner_depth)
		"patio":
			_add_block_patio_core(block_name, center, inner_width, inner_depth)
		"technical":
			_add_block_technical_core(block_name, center, inner_width, inner_depth)
		"plaza":
			_add_block_plaza_core(block_name, center, inner_width, inner_depth)
		_:
			_add_block_internal_walk_core(block_name, center, inner_width, inner_depth)

func _get_block_inner_kind(block_name: String, stats: Dictionary) -> String:
	var vocation := str(stats.get("dominant_vocation", "misto")).to_lower()
	var roll := absi(block_name.hash()) % 5
	if vocation.contains("verde") or vocation.contains("ambiental"):
		return "green"
	if vocation.contains("institucional"):
		return "plaza" if roll % 2 == 0 else "technical"
	if vocation.contains("comercial") or vocation.contains("servicos"):
		return "patio" if roll % 2 == 0 else "technical"
	if vocation.contains("residencial"):
		match roll:
			0:
				return "green"
			1:
				return "plaza"
			2:
				return "walk"
			3:
				return "patio"
			_:
				return "green"
	match roll:
		0:
			return "green"
		1:
			return "patio"
		2:
			return "technical"
		3:
			return "plaza"
	return "walk"

func _add_block_green_core(block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	_add_road_segment(
		_block_layer_root,
		"MioloVerde_%s" % block_name,
		Vector3(inner_width, 0.030, inner_depth),
		center + Vector3(0.0, 0.055, 0.0),
		block_inner_green_material
	)
	_add_road_segment(
		_block_layer_root,
		"CaminhoVerde_%s" % block_name,
		Vector3(inner_width * 0.86, 0.034, 0.055),
		center + Vector3(0.0, 0.075, 0.0),
		block_sidewalk_material
	)

func _add_block_patio_core(block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	_add_road_segment(
		_block_layer_root,
		"MioloPatio_%s" % block_name,
		Vector3(inner_width, 0.030, inner_depth),
		center + Vector3(0.0, 0.055, 0.0),
		block_inner_patio_material
	)
	_add_road_segment(
		_block_layer_root,
		"FaixaPatio_%s" % block_name,
		Vector3(inner_width * 0.62, 0.034, 0.060),
		center + Vector3(0.0, 0.075, -inner_depth * 0.20),
		block_sidewalk_material
	)

func _add_block_technical_core(block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	_add_road_segment(
		_block_layer_root,
		"MioloTecnico_%s" % block_name,
		Vector3(inner_width, 0.030, inner_depth),
		center + Vector3(0.0, 0.055, 0.0),
		block_inner_technical_material
	)
	_add_road_segment(
		_block_layer_root,
		"ModuloTecnico_%s_A" % block_name,
		Vector3(inner_width * 0.28, 0.110, inner_depth * 0.22),
		center + Vector3(-inner_width * 0.22, 0.115, 0.0),
		block_mixed_material
	)
	_add_road_segment(
		_block_layer_root,
		"ModuloTecnico_%s_B" % block_name,
		Vector3(inner_width * 0.22, 0.080, inner_depth * 0.18),
		center + Vector3(inner_width * 0.24, 0.100, inner_depth * 0.16),
		block_inner_civic_material
	)

func _add_block_plaza_core(block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	_add_road_segment(
		_block_layer_root,
		"MioloPraca_%s" % block_name,
		Vector3(inner_width, 0.030, inner_depth),
		center + Vector3(0.0, 0.055, 0.0),
		block_inner_plaza_material
	)
	_add_road_segment(
		_block_layer_root,
		"JardimPraca_%s" % block_name,
		Vector3(inner_width * 0.48, 0.038, inner_depth * 0.42),
		center + Vector3(0.0, 0.078, 0.0),
		block_inner_green_material
	)
	_add_road_segment(
		_block_layer_root,
		"EixoPraca_%s" % block_name,
		Vector3(inner_width * 0.90, 0.040, 0.050),
		center + Vector3(0.0, 0.090, 0.0),
		block_sidewalk_material
	)

func _add_block_internal_walk_core(block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	_add_road_segment(
		_block_layer_root,
		"MioloCaminho_%s" % block_name,
		Vector3(inner_width * 0.82, 0.030, inner_depth * 0.22),
		center + Vector3(0.0, 0.055, 0.0),
		block_sidewalk_material
	)
	_add_road_segment(
		_block_layer_root,
		"MioloCaminho_%s_Cruz" % block_name,
		Vector3(inner_width * 0.20, 0.034, inner_depth * 0.82),
		center + Vector3(0.0, 0.075, 0.0),
		block_sidewalk_material
	)

func _collect_block_stats(min_grid_x: int, max_grid_x: int, min_grid_z: int, max_grid_z: int) -> Dictionary:
	var stats := {
		"released": 0,
		"focused": 0,
		"vocations": {},
		"dominant_vocation": "misto"
	}
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		var grid_x_value := int(lot_state.get("grid_x", 0))
		var grid_z_value := int(lot_state.get("grid_z", 0))
		if grid_x_value < min_grid_x or grid_x_value > max_grid_x or grid_z_value < min_grid_z or grid_z_value > max_grid_z:
			continue
		if str(lot_state.get("neighborhood_id", "")) == focused_region_id:
			stats["focused"] = int(stats["focused"]) + 1
		if str(lot_state.get("status", "")) != "blocked":
			stats["released"] = int(stats["released"]) + 1
		var vocation := str(lot_state.get("regional_vocation", "misto"))
		var vocations: Dictionary = stats["vocations"]
		vocations[vocation] = int(vocations.get(vocation, 0)) + 1
	var best_count := -1
	var vocations_result: Dictionary = stats["vocations"]
	for vocation_key in vocations_result.keys():
		var count := int(vocations_result.get(vocation_key, 0))
		if count > best_count:
			best_count = count
			stats["dominant_vocation"] = str(vocation_key)
	return stats

func _create_region_covers() -> void:
	if _region_cover_root != null and is_instance_valid(_region_cover_root):
		_region_cover_root.free()

	_region_cover_root = Node3D.new()
	_region_cover_root.name = "RegionCovers"
	add_child(_region_cover_root)

	var region_bounds := _collect_region_bounds()
	for region_id: String in region_bounds.keys():
		var bounds: Dictionary = region_bounds[region_id]
		if _region_has_detailed_lots(bounds):
			continue
		_add_region_cover(region_id, bounds)

	_apply_region_detail_visibility()

func _create_neighborhood_context_layer() -> void:
	if _neighborhood_context_root != null and is_instance_valid(_neighborhood_context_root):
		_neighborhood_context_root.free()

	_neighborhood_context_root = Node3D.new()
	_neighborhood_context_root.name = "NeighborhoodContextLayer"
	add_child(_neighborhood_context_root)

	var region_id := _get_context_region_id()
	if region_id.is_empty():
		return
	var bounds_by_region := _collect_region_bounds()
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
	if bounds.is_empty():
		return
	var center := get_region_center(region_id)
	var label := _add_map_callout(
		_neighborhood_context_root,
		"CurrentNeighborhoodLabel",
		"%s | %s" % [
			str(bounds.get("name", region_id)),
			_get_context_region_progress_text(bounds)
		],
		Vector3(center.x, 1.42, center.z),
		Vector3(center.x, 0.28, center.z),
		18,
		0.015
	)
	label.modulate = Color(1.0, 0.92, 0.68, 1.0)
	_apply_detail_level_to_context()

func _get_context_region_progress_text(bounds: Dictionary) -> String:
	var released := int(bounds.get("available", 0)) + int(bounds.get("owned", 0))
	var total := int(bounds.get("total", 0))
	if total <= 0:
		return "sem lotes"
	var percent := int(round(float(released) / float(total) * 100.0))
	return "%d%% liberado" % percent

func _add_region_cover(region_id: String, bounds: Dictionary) -> void:
	var min_x := float(bounds.get("min_x", 0.0)) - lot_size * 0.54
	var max_x := float(bounds.get("max_x", 0.0)) + lot_size * 0.54
	var min_z := float(bounds.get("min_z", 0.0)) - lot_size * 0.54
	var max_z := float(bounds.get("max_z", 0.0)) + lot_size * 0.54
	var center_x := (min_x + max_x) * 0.5
	var center_z := (min_z + max_z) * 0.5
	var width := max_x - min_x
	var depth := max_z - min_z

	_add_road_segment(
		_region_cover_root,
		"Cover_%s" % region_id,
		Vector3(width, 0.06, depth),
		Vector3(center_x, 0.23, center_z),
		region_cover_material
	)

func _region_has_detailed_lots(bounds: Dictionary) -> bool:
	if str(bounds.get("region_id", "")) == focused_region_id:
		return true
	return int(bounds.get("available", 0)) + int(bounds.get("owned", 0)) > 0

func _apply_region_detail_visibility() -> void:
	for child in get_children():
		if not child.has_method("get_lot_state"):
			continue
		var lot_state: Dictionary = child.call("get_lot_state")
		child.visible = _should_show_detailed_lot(child, lot_state)

func _should_show_detailed_lot(lot_node: Node, lot_state: Dictionary) -> bool:
	if lot_node == selected_lot:
		return true
	if str(lot_state.get("neighborhood_id", "")) == focused_region_id:
		return true
	return str(lot_state.get("status", "")) != "blocked"

func _add_local_street_grid(parent: Node3D) -> void:
	var step := lot_size + lot_gap
	var offset_x := (grid_width - 1) * step / 2.0
	var offset_z := (grid_depth - 1) * step / 2.0
	var road_width := maxf(0.22, lot_gap * 2.75)
	var local_street_interval := 2
	var region_bounds := _collect_region_bounds()

	for region_id: String in region_bounds.keys():
		var bounds: Dictionary = region_bounds[region_id]
		if not _region_has_detailed_lots(bounds):
			continue
		var min_grid_x := int(bounds.get("min_grid_x", 0))
		var max_grid_x := int(bounds.get("max_grid_x", 0))
		var min_grid_z := int(bounds.get("min_grid_z", 0))
		var max_grid_z := int(bounds.get("max_grid_z", 0))
		var min_x := float(min_grid_x) * step - offset_x - lot_size * 0.5
		var max_x := float(max_grid_x) * step - offset_x + lot_size * 0.5
		var min_z := float(min_grid_z) * step - offset_z - lot_size * 0.5
		var max_z := float(max_grid_z) * step - offset_z + lot_size * 0.5
		var span_x := max_x - min_x
		var span_z := max_z - min_z
		var center_x := (min_x + max_x) * 0.5
		var center_z := (min_z + max_z) * 0.5

		_add_region_perimeter_roads(parent, region_id, min_x, max_x, min_z, max_z, road_width)

		for x in range(min_grid_x + local_street_interval, max_grid_x + 1, local_street_interval):
			var pos_x := (float(x) - 0.5) * step - offset_x
			_add_local_road_with_sidewalks(
				parent,
				"Rua_Local_%s_X_%02d" % [region_id, x],
				Vector3(road_width, 0.050, span_z),
				Vector3(pos_x, 0.24, center_z),
				false
			)

		for z in range(min_grid_z + local_street_interval, max_grid_z + 1, local_street_interval):
			var pos_z := (float(z) - 0.5) * step - offset_z
			_add_local_road_with_sidewalks(
				parent,
				"Rua_Local_%s_Z_%02d" % [region_id, z],
				Vector3(span_x, 0.050, road_width),
				Vector3(center_x, 0.24, pos_z),
				true
			)

func _add_region_perimeter_roads(
	parent: Node3D,
	region_id: String,
	min_x: float,
	max_x: float,
	min_z: float,
	max_z: float,
	road_width: float
) -> void:
	var span_x := max_x - min_x
	var span_z := max_z - min_z
	var center_x := (min_x + max_x) * 0.5
	var center_z := (min_z + max_z) * 0.5
	var perimeter_width := road_width * 1.15
	var outside_offset := perimeter_width * 1.45
	var road_extent_x := span_x + perimeter_width * 2.0
	var road_extent_z := span_z + perimeter_width * 2.0

	_add_local_road_with_sidewalks(
		parent,
		"Rua_Perimetral_%s_Norte" % region_id,
		Vector3(road_extent_x, 0.052, perimeter_width),
		Vector3(center_x, 0.25, min_z - outside_offset),
		true
	)
	_add_local_road_with_sidewalks(
		parent,
		"Rua_Perimetral_%s_Sul" % region_id,
		Vector3(road_extent_x, 0.052, perimeter_width),
		Vector3(center_x, 0.25, max_z + outside_offset),
		true
	)
	_add_local_road_with_sidewalks(
		parent,
		"Rua_Perimetral_%s_Oeste" % region_id,
		Vector3(perimeter_width, 0.052, road_extent_z),
		Vector3(min_x - outside_offset, 0.25, center_z),
		false
	)
	_add_local_road_with_sidewalks(
		parent,
		"Rua_Perimetral_%s_Leste" % region_id,
		Vector3(perimeter_width, 0.052, road_extent_z),
		Vector3(max_x + outside_offset, 0.25, center_z),
		false
	)

func _add_main_avenues(parent: Node3D) -> void:
	var step := lot_size + lot_gap
	var offset_x := (grid_width - 1) * step / 2.0
	var offset_z := (grid_depth - 1) * step / 2.0
	var span_x := grid_width * step
	var span_z := grid_depth * step
	var avenue_width := maxf(0.20, lot_gap * 2.3)
	var center_x := (float(grid_width) * 0.5 - 0.5) * step - offset_x
	var center_z := (float(grid_depth) * 0.5 - 0.5) * step - offset_z

	_add_hierarchical_road_segment(
		parent,
		"Avenida_Central_Norte_Sul",
		Vector3(avenue_width, 0.045, span_z),
		Vector3(center_x, 0.18, 0.0),
		road_avenue_material,
		false
	)
	_add_hierarchical_road_segment(
		parent,
		"Avenida_Imperial_Leste_Oeste",
		Vector3(span_x, 0.045, avenue_width),
		Vector3(0.0, 0.18, center_z),
		road_avenue_material,
		true
	)

func _add_special_region_roads(parent: Node3D) -> void:
	var routes: Array[Dictionary] = [
		{"name": "Via_Portuaria", "from": "porto_azul", "to": "distrito_das_dunas", "type": "via_portuaria"},
		{"name": "Estrada_Costeira_Redinha_Dunas", "from": "nova_redinha", "to": "dunas_do_sol", "type": "estrada_costeira"},
		{"name": "Estrada_Costeira_Enseada_Costa", "from": "bela_enseada", "to": "costa_clara", "type": "estrada_costeira"},
		{"name": "Ponte_Recanto_Rio_Claro", "from": "recanto_das_pontes", "to": "rio_claro", "type": "ponte_acesso"},
		{"name": "Ponte_Rio_Lagoa", "from": "rio_claro", "to": "lagoa_clara", "type": "ponte_acesso"},
		{"name": "Corredor_Logistico_Porto_Dunas", "from": "porto_azul", "to": "distrito_das_dunas", "type": "corredor_logistico"},
		{"name": "Via_Bairro_Inicial", "from": "nova_esperanca", "to": "parque_dos_coqueiros", "type": "rua_simples"},
		{"name": "Avenida_Palmeiras_Vale", "from": "jardim_das_palmeiras", "to": "vale_verde", "type": "avenida"}
	]

	for route in routes:
		var from_region := str(route.get("from", ""))
		var to_region := str(route.get("to", ""))
		if not has_region(from_region) or not has_region(to_region):
			continue
		var start := get_region_center(from_region)
		var end := get_region_center(to_region)
		var road_type := str(route.get("type", "rua_simples"))
		var state := GameState.get_region_expansion_visual_state(to_region)
		var material := _get_road_material(road_type, state)
		var width := _get_road_width(road_type)
		_add_road_connector(parent, str(route.get("name", "Road")), start, end, width, material)

func _add_road_segment(
	parent: Node3D,
	road_name: String,
	size: Vector3,
	position_value: Vector3,
	material: StandardMaterial3D,
	rotation_y: float = 0.0
) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size

	var instance := MeshInstance3D.new()
	instance.name = road_name
	instance.mesh = mesh
	instance.position = position_value
	instance.rotation.y = rotation_y
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

func _add_local_road_with_sidewalks(
	parent: Node3D,
	road_name: String,
	size: Vector3,
	position_value: Vector3,
	horizontal: bool
) -> void:
	_add_road_segment(parent, road_name, size, position_value, road_local_material)

	var sidewalk_size := size
	var sidewalk_offset := 0.0
	if horizontal:
		sidewalk_size.z = 0.075
		sidewalk_size.y = 0.035
		sidewalk_offset = maxf(0.11, size.z * 0.78)
		_add_road_segment(
			parent,
			"%s_Calcada_Norte" % road_name,
			sidewalk_size,
			position_value + Vector3(0.0, 0.018, -sidewalk_offset),
			block_sidewalk_material
		)
		_add_road_segment(
			parent,
			"%s_Calcada_Sul" % road_name,
			sidewalk_size,
			position_value + Vector3(0.0, 0.018, sidewalk_offset),
			block_sidewalk_material
		)
	else:
		sidewalk_size.x = 0.075
		sidewalk_size.y = 0.035
		sidewalk_offset = maxf(0.11, size.x * 0.78)
		_add_road_segment(
			parent,
			"%s_Calcada_Oeste" % road_name,
			sidewalk_size,
			position_value + Vector3(-sidewalk_offset, 0.018, 0.0),
			block_sidewalk_material
		)
		_add_road_segment(
			parent,
			"%s_Calcada_Leste" % road_name,
			sidewalk_size,
			position_value + Vector3(sidewalk_offset, 0.018, 0.0),
			block_sidewalk_material
		)

func _add_road_connector(
	parent: Node3D,
	road_name: String,
	start: Vector3,
	end: Vector3,
	width: float,
	material: StandardMaterial3D
) -> void:
	var delta := end - start
	var length := Vector2(delta.x, delta.z).length()
	if length <= 0.01:
		return
	var center := (start + end) * 0.5
	center.y = 0.20
	var rotation_y := atan2(delta.x, delta.z)
	_add_hierarchical_road_segment(parent, road_name, Vector3(width, 0.055, length), center, material, false, rotation_y)

func _add_hierarchical_road_segment(
	parent: Node3D,
	road_name: String,
	size: Vector3,
	position_value: Vector3,
	material: StandardMaterial3D,
	horizontal: bool = false,
	rotation_y: float = 0.0
) -> void:
	_add_road_segment(parent, road_name, size, position_value, material, rotation_y)

	var edge_size := size
	var marking_size := size
	var edge_offset := maxf(0.015, minf(size.x, size.z) * 0.44)
	var side_axis := Vector3(cos(rotation_y), 0.0, -sin(rotation_y))
	if horizontal:
		side_axis = Vector3(sin(rotation_y), 0.0, cos(rotation_y))
		edge_size.z = maxf(0.020, size.z * 0.10)
		marking_size.z = maxf(0.018, size.z * 0.08)
		_add_road_segment(
			parent,
			"%s_Borda_Norte" % road_name,
			edge_size,
			position_value - side_axis * edge_offset + Vector3(0.0, 0.012, 0.0),
			road_edge_material,
			rotation_y
		)
		_add_road_segment(
			parent,
			"%s_Borda_Sul" % road_name,
			edge_size,
			position_value + side_axis * edge_offset + Vector3(0.0, 0.012, 0.0),
			road_edge_material,
			rotation_y
		)
	else:
		edge_size.x = maxf(0.020, size.x * 0.10)
		marking_size.x = maxf(0.018, size.x * 0.08)
		_add_road_segment(
			parent,
			"%s_Borda_Oeste" % road_name,
			edge_size,
			position_value - side_axis * edge_offset + Vector3(0.0, 0.012, 0.0),
			road_edge_material,
			rotation_y
		)
		_add_road_segment(
			parent,
			"%s_Borda_Leste" % road_name,
			edge_size,
			position_value + side_axis * edge_offset + Vector3(0.0, 0.012, 0.0),
			road_edge_material,
			rotation_y
		)
	_add_road_segment(
		parent,
		"%s_Faixa_Central" % road_name,
		marking_size,
		position_value + Vector3(0.0, 0.018, 0.0),
		road_marking_material,
		rotation_y
	)

func _get_road_material(road_type: String, expansion_state: String) -> StandardMaterial3D:
	if expansion_state == "blocked" or expansion_state == "preview":
		return road_inactive_material
	if expansion_state == "project_active" or expansion_state == "project_available":
		return road_project_material
	match road_type:
		"avenida":
			return road_avenue_material
		"estrada_costeira":
			return road_coastal_material
		"ponte_acesso":
			return road_bridge_material
		"corredor_logistico":
			return road_logistics_material
		"via_portuaria":
			return road_port_material
	return road_local_material

func _get_road_width(road_type: String) -> float:
	match road_type:
		"avenida":
			return 0.34
		"estrada_costeira":
			return 0.30
		"ponte_acesso":
			return 0.26
		"corredor_logistico", "via_portuaria":
			return 0.38
	return 0.18

func set_camera_distance(distance: float) -> void:
	if distance >= 48.0:
		set_detail_level("far")
	elif distance >= 14.0:
		set_detail_level("medium")
	else:
		set_detail_level("near")

func set_detail_level(level: String) -> void:
	if level != "far" and level != "medium" and level != "near":
		return
	if current_detail_level == level:
		return
	current_detail_level = level
	_apply_detail_level()

func get_detail_level() -> String:
	return current_detail_level

func _apply_detail_level() -> void:
	for child in get_children():
		if child.has_method("set_detail_level"):
			child.set_detail_level(current_detail_level)
	_apply_detail_level_to_roads()
	_apply_detail_level_to_sectors()
	_apply_detail_level_to_blocks()
	_apply_detail_level_to_context()
	_update_region_overlay_visibility()

func _apply_detail_level_to_roads() -> void:
	if _road_layer_root == null:
		return
	for child in _road_layer_root.get_children():
		if not child is Node3D:
			continue
		var child_name := str(child.name)
		if child_name.begins_with("Rua_Local_"):
			child.visible = current_detail_level != "far"
		else:
			child.visible = true

func _apply_detail_level_to_blocks() -> void:
	if _block_layer_root == null:
		return
	_block_layer_root.visible = _should_show_block_layer()

func _should_show_block_layer() -> bool:
	return (
		current_detail_level == "far"
		or current_detail_level == "medium"
		or current_visual_mode == "region"
		or current_visual_mode == "expansion"
	)

func _apply_detail_level_to_sectors() -> void:
	if _sector_layer_root == null:
		return
	_sector_layer_root.visible = current_detail_level != "far"
	for child in _sector_layer_root.get_children():
		for callout_part in child.get_children():
			if str(callout_part.name).begins_with("SectorLabel"):
				callout_part.visible = current_detail_level == "medium"

func _apply_detail_level_to_context() -> void:
	if _neighborhood_context_root == null:
		return
	_neighborhood_context_root.visible = current_detail_level != "near"

func select_lot(lot: StaticBody3D) -> void:
	lot = _resolve_primary_lot_node(lot)
	if selected_lot != null and selected_lot.has_method("set_selected"):
		selected_lot.set_selected(false)
		if selected_lot.has_method("get_lot_state"):
			selected_lot.visible = _should_show_detailed_lot(selected_lot, selected_lot.call("get_lot_state"))
	_clear_linked_selection()

	selected_lot = lot

	if selected_lot != null and selected_lot.has_method("set_selected"):
		selected_lot.visible = true
		selected_lot.set_selected(true)
		if selected_lot.has_method("set_detail_level"):
			selected_lot.set_detail_level(current_detail_level)
		_apply_linked_selection(selected_lot)

	if selected_lot != null and selected_lot.has_method("get_summary"):
		print("Lote selecionado: " + selected_lot.get_summary())

	lot_selected.emit(selected_lot)

func _resolve_primary_lot_node(lot: StaticBody3D) -> StaticBody3D:
	if lot == null or not lot.has_method("get_lot_state"):
		return lot
	var lot_state: Dictionary = lot.call("get_lot_state")
	var reserved_by_lot_id := str(lot_state.get("reserved_by_lot_id", ""))
	if reserved_by_lot_id.is_empty():
		return lot
	var primary_lot: StaticBody3D = _lot_nodes_by_id.get(reserved_by_lot_id) as StaticBody3D
	if primary_lot != null and is_instance_valid(primary_lot):
		return primary_lot
	return lot

func _clear_linked_selection() -> void:
	for lot_id in _linked_selection_ids:
		var lot_node: StaticBody3D = _lot_nodes_by_id.get(lot_id) as StaticBody3D
		if lot_node == null or not is_instance_valid(lot_node):
			continue
		if lot_node == selected_lot:
			continue
		if lot_node.has_method("set_selected"):
			lot_node.set_selected(false)
			if lot_node.has_method("get_lot_state"):
				lot_node.visible = _should_show_detailed_lot(lot_node, lot_node.call("get_lot_state"))
	_linked_selection_ids.clear()

func _apply_linked_selection(primary_lot: StaticBody3D) -> void:
	if primary_lot == null or not primary_lot.has_method("get_lot_state"):
		return
	var lot_state: Dictionary = primary_lot.call("get_lot_state")
	var linked_lot_ids: Array = lot_state.get("linked_lot_ids", [])
	for linked_lot_id_value in linked_lot_ids:
		var linked_lot_id := str(linked_lot_id_value)
		if linked_lot_id.is_empty() or linked_lot_id == str(lot_state.get("lot_id", "")):
			continue
		var linked_node: StaticBody3D = _lot_nodes_by_id.get(linked_lot_id) as StaticBody3D
		if linked_node == null or not is_instance_valid(linked_node):
			continue
		_linked_selection_ids.append(linked_lot_id)
		linked_node.visible = true
		if linked_node.has_method("set_selected"):
			linked_node.set_selected(true)
		if linked_node.has_method("set_detail_level"):
			linked_node.set_detail_level(current_detail_level)

func set_visual_mode(mode: String) -> void:
	if current_visual_mode == mode:
		if _uses_region_overlays() and _region_overlays_dirty:
			_create_region_overlays()
		_apply_detail_level_to_blocks()
		_update_region_overlay_visibility()
		return
	current_visual_mode = mode
	for child in get_children():
		if child.has_method("set_visual_mode"):
			child.set_visual_mode(current_visual_mode, child == selected_lot)
	if _uses_region_overlays() and _region_overlays_dirty:
		_create_region_overlays()
	_apply_detail_level_to_blocks()
	_update_region_overlay_visibility()

func get_visual_mode() -> String:
	return current_visual_mode

func set_focused_region(region_id: String) -> void:
	if focused_region_id == region_id:
		return
	focused_region_id = region_id
	_reconcile_detail_lot_nodes()
	_create_neighborhood_sector_layer()
	_create_region_covers()
	_create_neighborhood_context_layer()
	if _uses_region_overlays():
		_create_region_overlays()
	else:
		_region_overlays_dirty = true

func get_region_center(region_id: String) -> Vector3:
	var bounds_by_region := _collect_region_bounds()
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
	if bounds.is_empty():
		return Vector3.ZERO
	var center_x := (float(bounds.get("min_x", 0.0)) + float(bounds.get("max_x", 0.0))) * 0.5
	var center_z := (float(bounds.get("min_z", 0.0)) + float(bounds.get("max_z", 0.0))) * 0.5
	return Vector3(center_x, 0.0, center_z)

func get_region_anchor(region_id: String, anchor_x: float, anchor_z: float) -> Vector3:
	var bounds_by_region := _collect_region_bounds()
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
	if bounds.is_empty():
		return Vector3.ZERO
	var clamped_anchor_x := clampf(anchor_x, 0.0, 1.0)
	var clamped_anchor_z := clampf(anchor_z, 0.0, 1.0)
	var min_x := float(bounds.get("min_x", 0.0))
	var max_x := float(bounds.get("max_x", 0.0))
	var min_z := float(bounds.get("min_z", 0.0))
	var max_z := float(bounds.get("max_z", 0.0))
	return Vector3(lerpf(min_x, max_x, clamped_anchor_x), 0.0, lerpf(min_z, max_z, clamped_anchor_z))

func has_region(region_id: String) -> bool:
	return _collect_region_bounds().has(region_id)

func _on_game_loaded(_state: Dictionary) -> void:
	_refresh_lots_from_state()

func _on_construction_progress_updated(data: Dictionary) -> void:
	_refresh_lots_from_event(data)

func _on_map_state_changed(data = null) -> void:
	_refresh_lots_from_event(data)

func _on_region_map_state_changed(_data = null) -> void:
	_refresh_lots_from_state()

func _on_civic_landmark_built(_data: Dictionary = {}) -> void:
	_create_strategic_landmarks()

func _refresh_lots_from_state() -> void:
	_reconcile_detail_lot_nodes()
	_create_road_layer()
	_create_neighborhood_sector_layer()
	_create_block_layer()
	_create_neighborhood_context_layer()
	_create_region_covers()
	if _uses_region_overlays():
		_create_region_overlays()
	else:
		_region_overlays_dirty = true

func _refresh_lots_from_event(data = null) -> void:
	var lot_ids := _collect_lot_ids_from_event(data)
	if lot_ids.is_empty():
		_refresh_lots_from_state()
		return

	var refreshed_any := false
	for lot_id in lot_ids:
		refreshed_any = _refresh_lot_from_state(lot_id) or refreshed_any

	if not refreshed_any:
		_refresh_lots_from_state()
		return

	_mark_region_overlays_dirty()

func _refresh_lot_from_state(lot_id: String) -> bool:
	if lot_id.is_empty():
		return false
	var lot_state: Dictionary = GameState.get_lot_state(lot_id)
	if lot_state.is_empty():
		return false
	var lot_node: Node = _lot_nodes_by_id.get(lot_id) as Node
	if lot_node == null or not is_instance_valid(lot_node):
		if not _should_instantiate_lot(lot_state):
			return false
		lot_node = _create_lot_node_from_state(lot_state)
	_apply_lot_state_to_node(lot_node, lot_state)
	lot_node.visible = _should_show_detailed_lot(lot_node, lot_state)
	return true

func _reconcile_detail_lot_nodes() -> void:
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	for lot_id in _lot_nodes_by_id.keys():
		var lot_node: Node = _lot_nodes_by_id.get(lot_id) as Node
		var lot_state: Dictionary = lots_snapshot.get(lot_id, {})
		if lot_node == null or not is_instance_valid(lot_node):
			_lot_nodes_by_id.erase(lot_id)
			continue
		if lot_state.is_empty() or not _should_instantiate_lot(lot_state):
			if selected_lot == lot_node:
				selected_lot = null
			_lot_nodes_by_id.erase(lot_id)
			lot_node.queue_free()
			continue
		_apply_lot_state_to_node(lot_node, lot_state)
		lot_node.visible = _should_show_detailed_lot(lot_node, lot_state)

	for lot_state in lots_snapshot.values():
		if typeof(lot_state) != TYPE_DICTIONARY:
			continue
		var typed_lot_state: Dictionary = lot_state
		var lot_id := str(typed_lot_state.get("lot_id", ""))
		if lot_id.is_empty() or _lot_nodes_by_id.has(lot_id):
			continue
		if _should_instantiate_lot(typed_lot_state):
			_create_lot_node_from_state(typed_lot_state)

	if selected_lot == null:
		_select_first_available_lot()

func _select_first_available_lot() -> void:
	for lot_node in _lot_nodes_by_id.values():
		if not is_instance_valid(lot_node):
			continue
		if lot_node is StaticBody3D:
			select_lot(lot_node)
			return

func _apply_lot_state_to_node(lot_node: Node, lot_state: Dictionary) -> void:
	lot_node.apply_lot_state(lot_state)
	var is_selected := lot_node == selected_lot
	if lot_node.has_method("refresh_visual_from_state"):
		lot_node.refresh_visual_from_state(is_selected)
		if lot_node.has_method("set_visual_mode"):
			lot_node.set_visual_mode(current_visual_mode, is_selected)
		if lot_node.has_method("set_detail_level"):
			lot_node.set_detail_level(current_detail_level)
	else:
		lot_node.set_selected(is_selected)

func _collect_lot_ids_from_event(data = null) -> Array[String]:
	var lot_ids: Array[String] = []
	if typeof(data) != TYPE_DICTIONARY:
		return lot_ids

	_append_lot_id(lot_ids, str(data.get("lot_id", "")))

	var lot: Variant = data.get("lot", {})
	if typeof(lot) == TYPE_DICTIONARY:
		_append_lot_id(lot_ids, str(lot.get("id", "")))
		_append_lot_id(lot_ids, str(lot.get("lot_id", "")))

	var auction: Variant = data.get("auction", {})
	if typeof(auction) == TYPE_DICTIONARY:
		_append_lot_id(lot_ids, str(auction.get("lot_id", "")))

	var updated_lots: Variant = data.get("updated_lots", {})
	if typeof(updated_lots) == TYPE_DICTIONARY:
		for lot_id: Variant in updated_lots.keys():
			_append_lot_id(lot_ids, str(lot_id))

	var completed: Variant = data.get("completed", [])
	if typeof(completed) == TYPE_ARRAY:
		for completed_item: Variant in completed:
			if typeof(completed_item) == TYPE_DICTIONARY:
				_append_lot_id(lot_ids, str(completed_item.get("lot_id", "")))

	var finalized_auctions: Variant = data.get("finalized_auctions", [])
	if typeof(finalized_auctions) == TYPE_ARRAY:
		for auction_item: Variant in finalized_auctions:
			if typeof(auction_item) == TYPE_DICTIONARY:
				_append_lot_id(lot_ids, str(auction_item.get("lot_id", "")))

	return lot_ids

func _append_lot_id(lot_ids: Array[String], lot_id: String) -> void:
	if lot_id.is_empty() or lot_ids.has(lot_id):
		return
	lot_ids.append(lot_id)

func _mark_region_overlays_dirty() -> void:
	if _uses_region_overlays():
		_create_region_overlays()
	else:
		_region_overlays_dirty = true

func _create_region_overlays() -> void:
	if _region_overlay_root != null and is_instance_valid(_region_overlay_root):
		_region_overlay_root.free()

	_region_overlay_root = Node3D.new()
	_region_overlay_root.name = "RegionOverlays"
	add_child(_region_overlay_root)

	var region_bounds := _collect_region_bounds()
	for region_id: String in region_bounds.keys():
		var bounds: Dictionary = region_bounds[region_id]
		_add_region_overlay(region_id, bounds)

	_region_overlays_dirty = false
	_update_region_overlay_visibility()

func _collect_region_bounds() -> Dictionary:
	var bounds_by_region: Dictionary = {}
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		var region_id := str(lot_state.get("neighborhood_id", ""))
		if region_id.is_empty():
			continue

		var position_value := _get_lot_position(
			int(lot_state.get("grid_x", 0)),
			int(lot_state.get("grid_z", 0))
		)
		var bounds: Dictionary = bounds_by_region.get(region_id, {
			"region_id": region_id,
			"name": str(lot_state.get("neighborhood_name", region_id)),
			"min_x": position_value.x,
			"max_x": position_value.x,
			"min_z": position_value.z,
			"max_z": position_value.z,
			"min_grid_x": int(lot_state.get("grid_x", 0)),
			"max_grid_x": int(lot_state.get("grid_x", 0)),
			"min_grid_z": int(lot_state.get("grid_z", 0)),
			"max_grid_z": int(lot_state.get("grid_z", 0)),
			"available": 0,
			"blocked": 0,
			"owned": 0,
			"total": 0
		})

		bounds["min_x"] = minf(float(bounds["min_x"]), position_value.x)
		bounds["max_x"] = maxf(float(bounds["max_x"]), position_value.x)
		bounds["min_z"] = minf(float(bounds["min_z"]), position_value.z)
		bounds["max_z"] = maxf(float(bounds["max_z"]), position_value.z)
		bounds["min_grid_x"] = mini(int(bounds["min_grid_x"]), int(lot_state.get("grid_x", 0)))
		bounds["max_grid_x"] = maxi(int(bounds["max_grid_x"]), int(lot_state.get("grid_x", 0)))
		bounds["min_grid_z"] = mini(int(bounds["min_grid_z"]), int(lot_state.get("grid_z", 0)))
		bounds["max_grid_z"] = maxi(int(bounds["max_grid_z"]), int(lot_state.get("grid_z", 0)))
		bounds["total"] = int(bounds["total"]) + 1

		match str(lot_state.get("status", "")):
			"available":
				bounds["available"] = int(bounds["available"]) + 1
			"owned":
				bounds["owned"] = int(bounds["owned"]) + 1
			"blocked":
				bounds["blocked"] = int(bounds["blocked"]) + 1

		bounds_by_region[region_id] = bounds
	return bounds_by_region

func _add_region_overlay(region_id: String, bounds: Dictionary) -> void:
	var min_x := float(bounds.get("min_x", 0.0)) - lot_size * 0.54
	var max_x := float(bounds.get("max_x", 0.0)) + lot_size * 0.54
	var min_z := float(bounds.get("min_z", 0.0)) - lot_size * 0.54
	var max_z := float(bounds.get("max_z", 0.0)) + lot_size * 0.54
	var center_x := (min_x + max_x) * 0.5
	var center_z := (min_z + max_z) * 0.5
	var width := max_x - min_x
	var depth := max_z - min_z
	var color := _get_region_overlay_color(region_id, bounds)

	var overlay := Node3D.new()
	overlay.name = "Region_%s" % region_id
	_region_overlay_root.add_child(overlay)

	_add_overlay_band(overlay, "North", Vector3(width, 0.08, 0.10), Vector3(center_x, 0.25, min_z), color)
	_add_overlay_band(overlay, "South", Vector3(width, 0.08, 0.10), Vector3(center_x, 0.25, max_z), color)
	_add_overlay_band(overlay, "West", Vector3(0.10, 0.08, depth), Vector3(min_x, 0.25, center_z), color)
	_add_overlay_band(overlay, "East", Vector3(0.10, 0.08, depth), Vector3(max_x, 0.25, center_z), color)
	if _should_show_region_label(region_id):
		_add_region_label(overlay, bounds, Vector3(center_x, 0.72, center_z), color)

func _add_overlay_band(parent: Node3D, band_name: String, size: Vector3, position_value: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size

	var instance := MeshInstance3D.new()
	instance.name = band_name
	instance.mesh = mesh
	instance.position = position_value
	instance.material_override = _make_material(color, 0.18)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

func _add_region_label(parent: Node3D, bounds: Dictionary, position_value: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.name = "Label"
	label.text = "%s  %d/%d  %s" % [
		str(bounds.get("name", "")),
		int(bounds.get("available", 0)) + int(bounds.get("owned", 0)),
		int(bounds.get("total", 0)),
		_get_region_stage_text(str(bounds.get("region_id", "")))
	]
	label.position = position_value
	label.pixel_size = 0.021
	label.font_size = 18
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = Color(1.0, 0.92, 0.68, 1.0)
	label.outline_size = 10
	label.outline_modulate = Color(0.02, 0.02, 0.02, 0.95)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)

func _should_show_region_label(region_id: String) -> bool:
	if region_id.is_empty():
		return false
	if _get_selected_region_id() == region_id:
		return true

	match GameState.get_region_expansion_visual_state(region_id):
		"project_active", "project_source":
			return true

	var immediate_regions := _get_immediate_expansion_label_regions()
	return immediate_regions.has(region_id)

func _get_selected_region_id() -> String:
	if selected_lot != null and selected_lot.has_method("get_lot_state"):
		var lot_state: Dictionary = selected_lot.call("get_lot_state")
		return str(lot_state.get("neighborhood_id", ""))
	return GameState.get_initial_map_neighborhood_id()

func _get_immediate_expansion_label_regions() -> Array[String]:
	var region_ids: Array[String] = []
	var projects := GameState.get_available_region_unlock_projects()
	for index in range(mini(projects.size(), MAX_IMMEDIATE_REGION_LABELS)):
		var project: Dictionary = projects[index]
		_append_region_id(region_ids, str(project.get("region_id", "")))
		_append_region_id(region_ids, str(project.get("unlock_target", "")))
	return region_ids

func _append_region_id(region_ids: Array[String], region_id: String) -> void:
	if region_id.is_empty() or region_ids.has(region_id):
		return
	region_ids.append(region_id)

func _get_region_overlay_color(region_id: String, bounds: Dictionary) -> Color:
	var state := GameState.get_region_expansion_visual_state(region_id)
	match state:
		"project_active":
			return MapVisualPalette.ROAD_PROJECT
		"project_available":
			return MapVisualPalette.INFO
		"project_source":
			return MapVisualPalette.COMPLETE
		"mature":
			return MapVisualPalette.GROUND_PREMIUM
		"partial":
			return MapVisualPalette.CONSTRUCTION
		"preview":
			return MapVisualPalette.WATER
		"blocked":
			return MapVisualPalette.BLOCKED
		"unlocked":
			return MapVisualPalette.COMPLETE
	if int(bounds.get("available", 0)) + int(bounds.get("owned", 0)) > 0:
		return MapVisualPalette.SELECTED
	return MapVisualPalette.REGION_COVER

func _get_region_stage_text(region_id: String) -> String:
	match GameState.get_region_expansion_visual_state(region_id):
		"project_active":
			return "obra"
		"project_available":
			return "projeto"
		"project_source":
			return "origem"
		"mature":
			return "maduro"
		"partial":
			return "parcial"
		"preview":
			return "previa"
		"blocked":
			return "bloq."
		"unlocked":
			return "livre"
	return ""

func _update_region_overlay_visibility() -> void:
	if _region_overlay_root == null:
		return
	_region_overlay_root.visible = _uses_region_overlays()

func _uses_region_overlays() -> bool:
	return current_visual_mode == "region" or current_visual_mode == "expansion"
