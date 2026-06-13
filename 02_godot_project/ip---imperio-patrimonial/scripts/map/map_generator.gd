extends Node3D

signal lot_selected(lot: Node)
signal visual_bootstrap_completed()

const Lot := preload("res://scripts/map/lot.gd")
const MapVisualPalette := preload("res://scripts/map/map_visual_palette.gd")
const NeighborhoodContextLayerBuilder := preload("res://scripts/map/neighborhood_context_layer_builder.gd")
const NeighborhoodSectorLayerBuilder := preload("res://scripts/map/neighborhood_sector_layer_builder.gd")
const QuadraLayerBuilder := preload("res://scripts/map/quadra_layer_builder.gd")
const RegionCoverBuilder := preload("res://scripts/map/region_cover_builder.gd")
const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")
const StrategicLandmarkLayerBuilder := preload("res://scripts/map/strategic_landmark_layer_builder.gd")
const CrosswalkLayerBuilder := preload("res://scripts/map/crosswalk_layer_builder.gd")
const TrafficLightLayerBuilder := preload("res://scripts/map/traffic_light_layer_builder.gd")
const UrbanTreeLayerBuilder := preload("res://scripts/map/urban_tree_layer_builder.gd")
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
var _crosswalk_layer_root: Node3D = null
var _traffic_light_layer_root: Node3D = null
var _urban_tree_layer_root: Node3D = null
var _region_overlays_dirty: bool = true
var _region_overlay_visual_mode: String = ""
var _lot_nodes_by_id: Dictionary = {}
var _linked_selection_ids: Array[String] = []
var _region_bounds_cache: Dictionary = {}
var _region_bounds_cache_dirty: bool = true
var _visual_bootstrap_started: bool = false
var _visual_bootstrap_complete: bool = false

func _ready() -> void:
	_create_materials()
	focused_region_id = GameState.get_initial_map_neighborhood_id()
	_create_ground()
	_create_geography_guides()
	_create_lots()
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
	EventBus.subscribe(EventCatalog.ASSET_REVENUES_RECALCULATED, _on_valuation_map_state_changed)
	EventBus.subscribe(EventCatalog.REGIONAL_POPULATION_UPDATED, _on_valuation_map_state_changed)
	EventBus.subscribe(EventCatalog.CIVIC_LANDMARK_BUILT, _on_civic_landmark_built)
	EventBus.subscribe(EventCatalog.STRATEGIC_LANDMARK_PROJECT_STARTED, _on_strategic_landmark_changed)
	EventBus.subscribe(EventCatalog.STRATEGIC_LANDMARK_COMPLETED, _on_strategic_landmark_changed)
	_schedule_visual_bootstrap()
	print("Mapa base criado: %dx%d lotes." % [grid_width, grid_depth])

func _schedule_visual_bootstrap() -> void:
	if _visual_bootstrap_started:
		return
	_visual_bootstrap_started = true
	call_deferred("_run_visual_bootstrap")

func _run_visual_bootstrap() -> void:
	if _visual_bootstrap_complete:
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _road_layer_root == null or not is_instance_valid(_road_layer_root):
		_create_road_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _sector_layer_root == null or not is_instance_valid(_sector_layer_root):
		_create_neighborhood_sector_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _block_layer_root == null or not is_instance_valid(_block_layer_root):
		_create_block_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _region_cover_root == null or not is_instance_valid(_region_cover_root):
		_create_region_covers()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _neighborhood_context_root == null or not is_instance_valid(_neighborhood_context_root):
		_create_neighborhood_context_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _strategic_landmark_root == null or not is_instance_valid(_strategic_landmark_root):
		_create_strategic_landmarks()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _crosswalk_layer_root == null or not is_instance_valid(_crosswalk_layer_root):
		_create_crosswalk_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _traffic_light_layer_root == null or not is_instance_valid(_traffic_light_layer_root):
		_create_traffic_light_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _urban_tree_layer_root == null or not is_instance_valid(_urban_tree_layer_root):
		_create_urban_tree_layer()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if _region_overlay_root == null or not is_instance_valid(_region_overlay_root):
		_create_region_overlays()
	_visual_bootstrap_complete = true
	visual_bootstrap_completed.emit()

func is_visual_bootstrap_complete() -> bool:
	return _visual_bootstrap_complete

func wait_for_visual_bootstrap() -> void:
	while not _visual_bootstrap_complete:
		await visual_bootstrap_completed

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
	if color.a < 0.99:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.no_depth_test = false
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

	_strategic_landmark_root = StrategicLandmarkLayerBuilder.create(self)
	add_child(_strategic_landmark_root)
	_apply_landmark_visibility()

func _create_crosswalk_layer() -> void:
	if _crosswalk_layer_root != null and is_instance_valid(_crosswalk_layer_root):
		_crosswalk_layer_root.free()

	_crosswalk_layer_root = CrosswalkLayerBuilder.create(self)
	add_child(_crosswalk_layer_root)
	_apply_detail_level_to_crosswalks()


func _create_traffic_light_layer() -> void:
	if _traffic_light_layer_root != null and is_instance_valid(_traffic_light_layer_root):
		_traffic_light_layer_root.free()

	_traffic_light_layer_root = TrafficLightLayerBuilder.create(self)
	add_child(_traffic_light_layer_root)
	_apply_detail_level_to_traffic_lights()


func _create_urban_tree_layer() -> void:
	if _urban_tree_layer_root != null and is_instance_valid(_urban_tree_layer_root):
		_urban_tree_layer_root.free()

	_urban_tree_layer_root = UrbanTreeLayerBuilder.create(self)
	add_child(_urban_tree_layer_root)
	_apply_detail_level_to_trees()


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

	_road_layer_root = RoadLayerBuilder.create(self)
	add_child(_road_layer_root)

	_apply_detail_level_to_roads()

func _create_neighborhood_sector_layer() -> void:
	if _sector_layer_root != null and is_instance_valid(_sector_layer_root):
		_sector_layer_root.free()

	_sector_layer_root = NeighborhoodSectorLayerBuilder.create(self)
	add_child(_sector_layer_root)

	_apply_detail_level_to_sectors()

func _get_context_region_id() -> String:
	if not focused_region_id.is_empty():
		return focused_region_id
	var selected_region := _get_selected_region_id()
	if not selected_region.is_empty():
		return selected_region
	return GameState.get_initial_map_neighborhood_id()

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

	_block_layer_root = QuadraLayerBuilder.create(self)
	add_child(_block_layer_root)

	_apply_detail_level_to_blocks()

func _create_region_covers() -> void:
	if _region_cover_root != null and is_instance_valid(_region_cover_root):
		_region_cover_root.free()

	_region_cover_root = RegionCoverBuilder.create(self)
	add_child(_region_cover_root)

	_apply_region_detail_visibility()

func _create_neighborhood_context_layer() -> void:
	if _neighborhood_context_root != null and is_instance_valid(_neighborhood_context_root):
		_neighborhood_context_root.free()

	_neighborhood_context_root = NeighborhoodContextLayerBuilder.create(self)
	add_child(_neighborhood_context_root)
	_apply_detail_level_to_context()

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
	_apply_detail_level_to_crosswalks()
	_apply_detail_level_to_traffic_lights()
	_apply_detail_level_to_trees()
	_apply_landmark_visibility()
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

func _apply_detail_level_to_crosswalks() -> void:
	if _crosswalk_layer_root == null:
		return
	_crosswalk_layer_root.visible = current_detail_level != "far"


func _apply_detail_level_to_traffic_lights() -> void:
	if _traffic_light_layer_root == null:
		return
	_traffic_light_layer_root.visible = current_detail_level != "far"


func _apply_detail_level_to_trees() -> void:
	if _urban_tree_layer_root == null:
		return
	_urban_tree_layer_root.visible = current_detail_level != "far"


func _apply_landmark_visibility() -> void:
	if _strategic_landmark_root == null:
		return
	StrategicLandmarkLayerBuilder.apply_visibility(self, _strategic_landmark_root)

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
		if _uses_region_overlays() and (_region_overlays_dirty or _region_overlay_visual_mode != current_visual_mode):
			_create_region_overlays()
		_apply_detail_level_to_blocks()
		_update_region_overlay_visibility()
		return
	current_visual_mode = mode
	for child in get_children():
		if child.has_method("set_visual_mode"):
			child.set_visual_mode(current_visual_mode, child == selected_lot)
	if _uses_region_overlays() and (_region_overlays_dirty or _region_overlay_visual_mode != current_visual_mode):
		_create_region_overlays()
	_apply_detail_level_to_blocks()
	_update_region_overlay_visibility()

func get_visual_mode() -> String:
	return current_visual_mode

func set_focused_region(region_id: String) -> void:
	if focused_region_id == region_id:
		return
	focused_region_id = region_id
	_invalidate_region_bounds_cache()
	_reconcile_detail_lot_nodes()
	_create_neighborhood_sector_layer()
	_create_region_covers()
	_create_neighborhood_context_layer()
	_create_strategic_landmarks()
	_create_crosswalk_layer()
	_create_traffic_light_layer()
	_create_urban_tree_layer()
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

func get_map_lots_snapshot() -> Dictionary:
	return GameState.get_map_lots_snapshot()

func get_region_expansion_visual_state(region_id: String) -> String:
	return GameState.get_region_expansion_visual_state(region_id)

func _on_game_loaded(_state: Dictionary) -> void:
	_refresh_lots_from_state()

func _on_construction_progress_updated(data: Dictionary) -> void:
	_refresh_lots_from_event(data)

func _on_map_state_changed(data = null) -> void:
	_refresh_lots_from_event(data)

func _on_region_map_state_changed(_data = null) -> void:
	_refresh_lots_from_state()

func _on_valuation_map_state_changed(_data = null) -> void:
	_mark_region_overlays_dirty()

func _on_civic_landmark_built(_data: Dictionary = {}) -> void:
	_create_strategic_landmarks()
	_apply_landmark_visibility()

func _on_strategic_landmark_changed(_data: Dictionary = {}) -> void:
	_create_strategic_landmarks()
	_apply_landmark_visibility()

func _refresh_lots_from_state() -> void:
	_invalidate_region_bounds_cache()
	_reconcile_detail_lot_nodes()
	_create_road_layer()
	_create_neighborhood_sector_layer()
	_create_block_layer()
	_create_neighborhood_context_layer()
	_create_region_covers()
	_create_strategic_landmarks()
	_create_crosswalk_layer()
	_create_traffic_light_layer()
	_create_urban_tree_layer()
	if _uses_region_overlays():
		_create_region_overlays()
	else:
		_region_overlays_dirty = true

func _refresh_lots_from_event(data = null) -> void:
	_invalidate_region_bounds_cache()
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
	_region_overlay_visual_mode = current_visual_mode
	_update_region_overlay_visibility()

func _invalidate_region_bounds_cache() -> void:
	_region_bounds_cache.clear()
	_region_bounds_cache_dirty = true

func _collect_region_bounds() -> Dictionary:
	if not _region_bounds_cache_dirty and not _region_bounds_cache.is_empty():
		return _region_bounds_cache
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
	_region_bounds_cache = bounds_by_region
	_region_bounds_cache_dirty = false
	return _region_bounds_cache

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
	if current_visual_mode == "valuation":
		_add_valuation_heatmap_surface(overlay, bounds, Vector3(width, 0.035, depth), Vector3(center_x, 0.16, center_z))
	if _should_show_region_label(region_id):
		_add_region_label(overlay, bounds, Vector3(center_x, 0.72, center_z), color)

func _add_valuation_heatmap_surface(parent: Node3D, bounds: Dictionary, size: Vector3, position_value: Vector3) -> void:
	var valuation_factor := _calculate_region_valuation_factor(bounds)
	var mesh := BoxMesh.new()
	mesh.size = size

	var instance := MeshInstance3D.new()
	instance.name = "ValuationHeatmapSurface"
	instance.mesh = mesh
	instance.position = position_value
	instance.material_override = _make_material(MapVisualPalette.valuation_heat_color(valuation_factor), 0.04)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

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
		_get_region_label_suffix(str(bounds.get("region_id", "")), bounds)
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
	if current_visual_mode == "valuation":
		return true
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
	if current_visual_mode == "valuation":
		return MapVisualPalette.valuation_heat_color(_calculate_region_valuation_factor(bounds))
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

func _get_region_label_suffix(region_id: String, bounds: Dictionary) -> String:
	if current_visual_mode == "valuation":
		return "val. %.2fx" % _calculate_region_valuation_factor(bounds)
	return _get_region_stage_text(region_id)

func _calculate_region_valuation_factor(bounds: Dictionary) -> float:
	var region_id := str(bounds.get("region_id", ""))
	if region_id.is_empty():
		return 1.0
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	var factor_sum := 0.0
	var factor_count := 0
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		if str(lot_state.get("neighborhood_id", "")) != region_id:
			continue
		var current_value := _get_lot_current_market_value(lot_state)
		var base_value := _get_lot_base_market_value(lot_state)
		if current_value <= 0.0 or base_value <= 0.0:
			continue
		factor_sum += current_value / base_value
		factor_count += 1
	if factor_count <= 0:
		return 1.0
	return snappedf(clampf(factor_sum / float(factor_count), 0.65, 2.40), 0.01)

func _get_lot_current_market_value(lot_state: Dictionary) -> float:
	var building_value := float(lot_state.get("building_market_value", 0.0))
	var land_value := float(lot_state.get("market_value", lot_state.get("price", 0.0)))
	return maxf(land_value, land_value + building_value)

func _get_lot_base_market_value(lot_state: Dictionary) -> float:
	var land_base := float(lot_state.get("base_market_value", lot_state.get("price", 0.0)))
	var building_base := float(lot_state.get("base_building_market_value", lot_state.get("building_cost", 0.0)))
	return maxf(land_base, land_base + building_base)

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
	var overlays_visible := _uses_region_overlays()
	_region_overlay_root.visible = overlays_visible
	var labels_visible := overlays_visible and current_detail_level != "near"
	for overlay in _region_overlay_root.get_children():
		var label: Node = overlay.get_node_or_null("Label")
		if label is Node3D:
			(label as Node3D).visible = labels_visible

func _uses_region_overlays() -> bool:
	return current_visual_mode == "region" or current_visual_mode == "expansion" or current_visual_mode == "valuation"
