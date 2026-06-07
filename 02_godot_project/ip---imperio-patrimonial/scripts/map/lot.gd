extends StaticBody3D

const MapVisualPalette := preload("res://scripts/map/map_visual_palette.gd")
const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")
const SINGLE_LOT_BUILDING_RATIO := 0.54
const MERGED_LOT_BUILDING_RATIO := 0.62
const ANNEX_BUILDING_RATIO := 0.48
const FALLBACK_LOCAL_STREET_INTERVAL := 2
const FRONTAGE_SETBACK_RATIO := 0.08

var grid_x: int = 0
var grid_z: int = 0
var lot_id: String = ""
var price: float = 50000.0
var status: String = "available"
var owner_id: String = ""
var neighborhood_id: String = ""
var neighborhood_name: String = "Sem bairro"
var location_class: String = "C"
var regional_vocation: String = ""
var zone: String = ""
var market_demand: float = 1.0
var tourism_factor: float = 1.0
var lot_type_id: String = "lot_small"
var upt_capacity: int = 2
var upt_occupied: int = 0
var combined_upt_capacity: int = 0
var building_upt_occupied: int = 0
var reserved_by_lot_id: String = ""
var reserved_for_building_type: String = ""
var linked_lot_ids: Array = []

var building_type: String = ""
var visual_state: String = "terreno_vazio"
var building_cost: float = 10000.0
var building_market_value: float = 0.0
var monthly_revenue: float = 0.0
var monthly_cost: float = 0.0
var monthly_property_tax: float = 0.0
var monthly_income: float = 1200.0
var property_tax_year: int = 0
var annual_property_tax_base_value: float = 0.0
var annual_property_tax_amount: float = 0.0
var residential_capacity: float = 0.0
var residential_occupied_people: float = 0.0
var residential_occupancy_rate: float = 0.0
var residential_average_utility_people: float = 0.0
var salary_rent_total_units: float = 0.0
var salary_rent_occupied_units: float = 0.0
var salary_rent_occupied_people: float = 0.0
var salary_rent_utility_occupied_units: float = 0.0
var salary_rent_occupancy_rate: float = 0.0
var kitnet_total_units: float = 0.0
var kitnet_occupied_units: float = 0.0
var kitnet_occupied_people: float = 0.0
var kitnet_utility_occupied_units: float = 0.0
var kitnet_occupancy_rate: float = 0.0
var condo_total_apartments: float = 0.0
var condo_occupied_apartments: float = 0.0
var condo_occupied_people: float = 0.0
var condo_utility_occupied_apartments: float = 0.0
var condo_occupancy_rate: float = 0.0
var planned_building_type: String = ""
var construction_days_total: int = 0
var construction_days_remaining: int = 0

var mesh_instance: MeshInstance3D
var building_instance: MeshInstance3D
var construction_detail_container: Node3D
var building_detail_container: Node3D
var collision_instance: CollisionShape3D
var class_band_instance: MeshInstance3D
var status_marker_instance: MeshInstance3D
var upt_marker_instance: MeshInstance3D
var owner_marker_instance: MeshInstance3D

var available_material: StandardMaterial3D
var selected_material: StandardMaterial3D
var owned_material: StandardMaterial3D
var building_material: StandardMaterial3D
var lot_size: float = 4.0
var lot_gap: float = 0.08
var visual_mode: String = "ownership"
var detail_level: String = "near"
var is_selected_visual: bool = false
var _material_cache: Dictionary = {}

func setup(
	p_grid_x: int,
	p_grid_z: int,
	p_lot_size: float,
	p_lot_gap: float,
	p_available_material: StandardMaterial3D,
	p_selected_material: StandardMaterial3D,
	p_owned_material: StandardMaterial3D,
	p_building_material: StandardMaterial3D
) -> void:
	grid_x = p_grid_x
	grid_z = p_grid_z
	lot_size = p_lot_size
	lot_gap = p_lot_gap
	lot_id = "Lot_%02d_%02d" % [grid_x, grid_z]
	name = lot_id

	available_material = p_available_material
	selected_material = p_selected_material
	owned_material = p_owned_material
	building_material = p_building_material

	apply_lot_state(GameState.create_lot_config(grid_x, grid_z))
	_apply_lot_upt_type()

	var lot_mesh := BoxMesh.new()
	lot_mesh.size = Vector3(p_lot_size, 0.18, p_lot_size)

	mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "Visual"
	mesh_instance.mesh = lot_mesh
	mesh_instance.material_override = available_material
	add_child(mesh_instance)

	var shape := BoxShape3D.new()
	shape.size = Vector3(p_lot_size, 0.25, p_lot_size)

	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	collision.shape = shape
	add_child(collision)
	collision_instance = collision

	_create_visual_accents()
	_apply_status_material()
	_update_visual_accents()
	if not building_type.is_empty():
		_create_building_visual(GameState.get_building_data(building_type))

func apply_lot_state(lot_state: Dictionary) -> void:
	if lot_state.is_empty():
		return

	lot_id = str(lot_state.get("lot_id", lot_id))
	name = lot_id
	grid_x = int(lot_state.get("grid_x", grid_x))
	grid_z = int(lot_state.get("grid_z", grid_z))
	price = float(lot_state.get("price", price))
	status = str(lot_state.get("status", status))
	owner_id = str(lot_state.get("owner_id", owner_id))
	neighborhood_id = str(lot_state.get("neighborhood_id", neighborhood_id))
	neighborhood_name = str(lot_state.get("neighborhood_name", neighborhood_name))
	location_class = str(lot_state.get("location_class", location_class))
	regional_vocation = str(lot_state.get("regional_vocation", regional_vocation))
	zone = str(lot_state.get("zone", zone))
	market_demand = float(lot_state.get("market_demand", market_demand))
	tourism_factor = float(lot_state.get("tourism_factor", tourism_factor))
	lot_type_id = str(lot_state.get("lot_type_id", lot_type_id))
	upt_capacity = int(lot_state.get("upt_capacity", upt_capacity))
	upt_occupied = int(lot_state.get("upt_occupied", upt_occupied))
	combined_upt_capacity = int(lot_state.get("combined_upt_capacity", combined_upt_capacity))
	building_upt_occupied = int(lot_state.get("building_upt_occupied", building_upt_occupied))
	reserved_by_lot_id = str(lot_state.get("reserved_by_lot_id", reserved_by_lot_id))
	reserved_for_building_type = str(lot_state.get("reserved_for_building_type", reserved_for_building_type))
	var raw_linked_lot_ids: Variant = lot_state.get("linked_lot_ids", linked_lot_ids)
	if typeof(raw_linked_lot_ids) == TYPE_ARRAY:
		linked_lot_ids = raw_linked_lot_ids
	building_type = str(lot_state.get("building_type", building_type))
	visual_state = _normalize_visual_state(str(lot_state.get("visual_state", visual_state)))
	building_cost = float(lot_state.get("building_cost", building_cost))
	building_market_value = float(lot_state.get("building_market_value", building_market_value))
	monthly_revenue = float(lot_state.get("monthly_revenue", monthly_revenue))
	monthly_cost = float(lot_state.get("monthly_cost", monthly_cost))
	monthly_property_tax = float(lot_state.get("monthly_property_tax", monthly_property_tax))
	monthly_income = float(lot_state.get("monthly_income", monthly_income))
	property_tax_year = int(lot_state.get("property_tax_year", property_tax_year))
	annual_property_tax_base_value = float(lot_state.get("annual_property_tax_base_value", annual_property_tax_base_value))
	annual_property_tax_amount = float(lot_state.get("annual_property_tax_amount", annual_property_tax_amount))
	residential_capacity = float(lot_state.get("residential_capacity", residential_capacity))
	residential_occupied_people = float(lot_state.get("residential_occupied_people", residential_occupied_people))
	residential_occupancy_rate = float(lot_state.get("residential_occupancy_rate", residential_occupancy_rate))
	residential_average_utility_people = float(lot_state.get("residential_average_utility_people", residential_average_utility_people))
	salary_rent_total_units = float(lot_state.get("salary_rent_total_units", salary_rent_total_units))
	salary_rent_occupied_units = float(lot_state.get("salary_rent_occupied_units", salary_rent_occupied_units))
	salary_rent_occupied_people = float(lot_state.get("salary_rent_occupied_people", salary_rent_occupied_people))
	salary_rent_utility_occupied_units = float(lot_state.get("salary_rent_utility_occupied_units", salary_rent_utility_occupied_units))
	salary_rent_occupancy_rate = float(lot_state.get("salary_rent_occupancy_rate", salary_rent_occupancy_rate))
	kitnet_total_units = float(lot_state.get("kitnet_total_units", kitnet_total_units))
	kitnet_occupied_units = float(lot_state.get("kitnet_occupied_units", kitnet_occupied_units))
	kitnet_occupied_people = float(lot_state.get("kitnet_occupied_people", kitnet_occupied_people))
	kitnet_utility_occupied_units = float(lot_state.get("kitnet_utility_occupied_units", kitnet_utility_occupied_units))
	kitnet_occupancy_rate = float(lot_state.get("kitnet_occupancy_rate", kitnet_occupancy_rate))
	condo_total_apartments = float(lot_state.get("condo_total_apartments", condo_total_apartments))
	condo_occupied_apartments = float(lot_state.get("condo_occupied_apartments", condo_occupied_apartments))
	condo_occupied_people = float(lot_state.get("condo_occupied_people", condo_occupied_people))
	condo_utility_occupied_apartments = float(lot_state.get("condo_utility_occupied_apartments", condo_utility_occupied_apartments))
	condo_occupancy_rate = float(lot_state.get("condo_occupancy_rate", condo_occupancy_rate))
	planned_building_type = str(lot_state.get("planned_building_type", planned_building_type))
	construction_days_total = int(lot_state.get("construction_days_total", construction_days_total))
	construction_days_remaining = int(lot_state.get("construction_days_remaining", construction_days_remaining))
	_material_cache.clear()

func refresh_visual_from_state(is_selected: bool = false) -> void:
	set_selected(is_selected)
	_update_visual_accents()

	if building_type.is_empty() and planned_building_type.is_empty() and reserved_for_building_type.is_empty():
		if building_instance != null:
			building_instance.queue_free()
			building_instance = null
		_update_selection_collision()
		return

	if not reserved_by_lot_id.is_empty():
		_apply_secondary_annex_visual()
		return

	if not building_type.is_empty():
		_create_building_visual(GameState.get_building_data(building_type))
	elif not planned_building_type.is_empty():
		_create_building_visual(GameState.get_building_data(planned_building_type))
	else:
		_create_annex_visual(GameState.get_building_data(reserved_for_building_type))

func get_lot_state() -> Dictionary:
	return {
		"lot_id": lot_id,
		"grid_x": grid_x,
		"grid_z": grid_z,
		"price": price,
		"status": status,
		"owner_id": owner_id,
		"neighborhood_id": neighborhood_id,
		"neighborhood_name": neighborhood_name,
		"location_class": location_class,
		"regional_vocation": regional_vocation,
		"zone": zone,
		"market_demand": market_demand,
		"tourism_factor": tourism_factor,
		"lot_type_id": lot_type_id,
		"upt_capacity": upt_capacity,
		"upt_occupied": upt_occupied,
		"combined_upt_capacity": combined_upt_capacity,
		"building_upt_occupied": building_upt_occupied,
		"reserved_by_lot_id": reserved_by_lot_id,
		"reserved_for_building_type": reserved_for_building_type,
		"linked_lot_ids": linked_lot_ids.duplicate(true),
		"building_type": building_type,
		"visual_state": visual_state,
		"building_cost": building_cost,
		"building_market_value": building_market_value,
		"monthly_revenue": monthly_revenue,
		"monthly_cost": monthly_cost,
		"monthly_property_tax": monthly_property_tax,
		"monthly_income": monthly_income,
		"property_tax_year": property_tax_year,
		"annual_property_tax_base_value": annual_property_tax_base_value,
		"annual_property_tax_amount": annual_property_tax_amount,
		"residential_capacity": residential_capacity,
		"residential_occupied_people": residential_occupied_people,
		"residential_occupancy_rate": residential_occupancy_rate,
		"residential_average_utility_people": residential_average_utility_people,
		"salary_rent_total_units": salary_rent_total_units,
		"salary_rent_occupied_units": salary_rent_occupied_units,
		"salary_rent_occupied_people": salary_rent_occupied_people,
		"salary_rent_utility_occupied_units": salary_rent_utility_occupied_units,
		"salary_rent_occupancy_rate": salary_rent_occupancy_rate,
		"kitnet_total_units": kitnet_total_units,
		"kitnet_occupied_units": kitnet_occupied_units,
		"kitnet_occupied_people": kitnet_occupied_people,
		"kitnet_utility_occupied_units": kitnet_utility_occupied_units,
		"kitnet_occupancy_rate": kitnet_occupancy_rate,
		"condo_total_apartments": condo_total_apartments,
		"condo_occupied_apartments": condo_occupied_apartments,
		"condo_occupied_people": condo_occupied_people,
		"condo_utility_occupied_apartments": condo_utility_occupied_apartments,
		"condo_occupancy_rate": condo_occupancy_rate,
		"planned_building_type": planned_building_type,
		"construction_days_total": construction_days_total,
		"construction_days_remaining": construction_days_remaining
	}

func persist_state() -> void:
	GameState.update_lot_state(get_lot_state())

func set_selected(is_selected: bool) -> void:
	is_selected_visual = is_selected
	_apply_detail_visibility()
	if mesh_instance == null:
		return

	if is_selected:
		mesh_instance.material_override = selected_material
		_apply_selection_to_building_visual()
		return

	_apply_visual_mode_material()
	_restore_building_visual_material()

func set_visual_mode(mode: String, is_selected: bool = false) -> void:
	if visual_mode == mode and is_selected_visual == is_selected:
		return
	visual_mode = mode
	set_selected(is_selected)
	_update_visual_accents()

func get_visual_mode() -> String:
	return visual_mode

func set_detail_level(level: String) -> void:
	detail_level = level
	_apply_detail_visibility()
	_update_visual_accents()

func mark_owned(p_owner_id: String = "player") -> void:
	status = "owned"
	owner_id = p_owner_id
	visual_state = "terreno_vazio"

	_apply_visual_mode_material()
	_update_visual_accents()
	persist_state()

func is_available() -> bool:
	return status == "available"

func can_build() -> bool:
	return status == "owned" and building_type == "" and planned_building_type == "" and reserved_by_lot_id == ""

func can_build_type(building_id: String) -> bool:
	return can_build() and GameState.can_build_on_lot(building_id, upt_capacity)

func build(building_id: String) -> bool:
	if not can_build_type(building_id):
		return false

	var building_data: Dictionary = GameState.get_building_data(building_id)

	if building_data.is_empty():
		push_error("Tipo de construção desconhecido: %s" % building_id)
		return false

	building_type = building_id
	visual_state = "ativo_concluido"
	building_cost = building_data.get("cost", 0.0)
	building_market_value = building_data.get("market_value", 0.0)
	monthly_revenue = building_data.get("monthly_revenue", 0.0)
	monthly_cost = building_data.get("monthly_cost", 0.0)
	monthly_income = building_data.get("monthly_income", 0.0)
	upt_occupied = int(building_data.get("upt_cost", 0))

	_create_building_visual(building_data)
	persist_state()
	return true

func build_simple_house() -> void:
	build("casa_simples")

func _create_building_visual(building_data: Dictionary = {}) -> void:
	if building_instance != null:
		building_instance.queue_free()
	if building_detail_container != null:
		building_detail_container.queue_free()
		building_detail_container = null
	if construction_detail_container != null:
		construction_detail_container.queue_free()
		construction_detail_container = null

	var height: float = building_data.get("height", 1.4)
	var visual_height: float = _get_building_visual_height(height)
	var name_suffix: String = building_data.get("name", building_type).replace(" ", "_")
	var merged_footprint: Dictionary = _get_merged_footprint()
	var footprint_x: float = float(merged_footprint.get("size_x", lot_size * 0.76))
	var footprint_z: float = float(merged_footprint.get("size_z", lot_size * 0.76))
	var offset_x: float = float(merged_footprint.get("offset_x", 0.0))
	var offset_z: float = float(merged_footprint.get("offset_z", 0.0))
	var facade_side: String = _get_primary_facade_side()
	var setback_offset: Vector3 = _get_frontage_setback_offset(facade_side, footprint_x, footprint_z)
	offset_x += setback_offset.x
	offset_z += setback_offset.z

	var building_mesh := BoxMesh.new()
	building_mesh.size = Vector3(footprint_x, visual_height, footprint_z)

	building_instance = MeshInstance3D.new()
	building_instance.name = "Building_%s" % name_suffix
	building_instance.mesh = building_mesh
	building_instance.position = Vector3(offset_x, visual_height / 2.0, offset_z)

	var building_mat: StandardMaterial3D = building_material.duplicate()
	building_mat = _apply_building_category_material(building_mat, building_data)
	building_mat = _apply_visual_state_to_building_material(building_mat)
	building_mat = _apply_owner_color_to_building_material(building_mat)

	var color_offset: float = building_data.get("color_offset", 0.0)
	if color_offset != 0.0 and not _has_npc_owner():
		var base_color: Color = building_mat.albedo_color
		building_mat.albedo_color = Color(
			clamp(base_color.r + color_offset, 0.0, 1.0),
			clamp(base_color.g - color_offset * 0.3, 0.0, 1.0),
			clamp(base_color.b - color_offset * 0.3, 0.0, 1.0),
			1.0
		)

	if is_selected_visual:
		building_mat = _get_selected_building_material()

	building_instance.material_override = building_mat
	add_child(building_instance)
	if visual_state == "obra_em_andamento":
		_create_construction_progress_details(visual_height, footprint_x, footprint_z, offset_x, offset_z)
	else:
		_create_completed_building_details(building_data, visual_height, footprint_x, footprint_z, offset_x, offset_z)
	_apply_detail_visibility()
	_update_selection_collision(visual_height, Vector3(footprint_x, visual_height, footprint_z), Vector3(offset_x, 0.0, offset_z))

func _get_merged_footprint() -> Dictionary:
	if linked_lot_ids.size() <= 1:
		return {
			"size_x": lot_size * SINGLE_LOT_BUILDING_RATIO,
			"size_z": lot_size * SINGLE_LOT_BUILDING_RATIO,
			"offset_x": 0.0,
			"offset_z": 0.0
		}

	var min_x: int = grid_x
	var max_x: int = grid_x
	var min_z: int = grid_z
	var max_z: int = grid_z
	for linked_lot_id in linked_lot_ids:
		var lot_state: Dictionary = GameState.get_lot_state(str(linked_lot_id))
		if lot_state.is_empty():
			continue
		var linked_x: int = int(lot_state.get("grid_x", grid_x))
		var linked_z: int = int(lot_state.get("grid_z", grid_z))
		min_x = mini(min_x, linked_x)
		max_x = maxi(max_x, linked_x)
		min_z = mini(min_z, linked_z)
		max_z = maxi(max_z, linked_z)

	var bounds := {
		"min_x": min_x,
		"max_x": max_x,
		"min_z": min_z,
		"max_z": max_z
	}
	if _linked_bounds_cross_local_road(bounds):
		return {
			"size_x": lot_size * SINGLE_LOT_BUILDING_RATIO,
			"size_z": lot_size * SINGLE_LOT_BUILDING_RATIO,
			"offset_x": 0.0,
			"offset_z": 0.0
		}

	var step: float = lot_size + lot_gap
	var cells_x: int = max_x - min_x + 1
	var cells_z: int = max_z - min_z + 1
	var size_x: float = float(cells_x) * lot_size + float(cells_x - 1) * lot_gap
	var size_z: float = float(cells_z) * lot_size + float(cells_z - 1) * lot_gap
	var center_x: float = (float(min_x) + float(max_x)) * 0.5
	var center_z: float = (float(min_z) + float(max_z)) * 0.5
	return {
		"size_x": maxf(lot_size * SINGLE_LOT_BUILDING_RATIO, size_x * MERGED_LOT_BUILDING_RATIO),
		"size_z": maxf(lot_size * SINGLE_LOT_BUILDING_RATIO, size_z * MERGED_LOT_BUILDING_RATIO),
		"offset_x": (center_x - float(grid_x)) * step,
		"offset_z": (center_z - float(grid_z)) * step
	}

func _linked_bounds_cross_local_road(bounds: Dictionary) -> bool:
	var region_bounds := _get_region_grid_bounds()
	if region_bounds.is_empty():
		return false
	return (
		_bounds_cross_local_road_axis(bounds, region_bounds, "x")
		or _bounds_cross_local_road_axis(bounds, region_bounds, "z")
	)

func _bounds_cross_local_road_axis(bounds: Dictionary, region_bounds: Dictionary, axis: String) -> bool:
	var min_key := "min_%s" % axis
	var max_key := "max_%s" % axis
	var min_grid := int(bounds.get(min_key, 0))
	var max_grid := int(bounds.get(max_key, 0))
	if min_grid == max_grid:
		return false
	for boundary_data in _get_local_road_boundaries(axis, region_bounds):
		var boundary := int(boundary_data)
		if boundary > min_grid and boundary <= max_grid:
			return true
	return false

func _apply_secondary_annex_visual() -> void:
	if building_instance != null:
		building_instance.queue_free()
		building_instance = null
	if mesh_instance != null:
		mesh_instance.visible = false
	if class_band_instance != null:
		class_band_instance.visible = false
	if status_marker_instance != null:
		status_marker_instance.visible = false
	if upt_marker_instance != null:
		upt_marker_instance.visible = false
	if owner_marker_instance != null:
		owner_marker_instance.visible = false
	_update_selection_collision(0.25)

func _create_annex_visual(building_data: Dictionary = {}) -> void:
	if building_instance != null:
		building_instance.queue_free()

	var annex_height: float = 0.34
	if visual_state == "area_anexada_concluida":
		annex_height = clamp(float(building_data.get("height", 1.4)) * 0.22, 0.42, 1.1)
	var footprint: float = lot_size * ANNEX_BUILDING_RATIO
	var annex_mesh := BoxMesh.new()
	annex_mesh.size = Vector3(footprint, annex_height, footprint)

	building_instance = MeshInstance3D.new()
	building_instance.name = "Annex_%s" % str(building_data.get("name", reserved_for_building_type)).replace(" ", "_")
	building_instance.mesh = annex_mesh
	building_instance.position = Vector3(0.0, annex_height / 2.0, 0.0)

	var annex_mat: StandardMaterial3D = building_material.duplicate()
	annex_mat.albedo_color = MapVisualPalette.INFO
	if visual_state == "area_anexada_concluida":
		annex_mat = _apply_owner_color_to_building_material(annex_mat)
		annex_mat.albedo_color = annex_mat.albedo_color.lerp(MapVisualPalette.INFO, 0.35)
	annex_mat.emission_enabled = true
	annex_mat.emission = annex_mat.albedo_color
	annex_mat.emission_energy_multiplier = 0.08
	if is_selected_visual:
		annex_mat = _get_selected_building_material()

	building_instance.material_override = annex_mat
	add_child(building_instance)
	_apply_detail_visibility()
	_update_selection_collision(annex_height)

func _apply_selection_to_building_visual() -> void:
	if building_instance == null:
		return
	building_instance.material_override = _get_selected_building_material()

func _restore_building_visual_material() -> void:
	if building_instance == null:
		return
	var current_building_type := building_type
	if current_building_type.is_empty():
		current_building_type = planned_building_type
	if current_building_type.is_empty():
		return
	_create_building_visual(GameState.get_building_data(current_building_type))

func _get_selected_building_material() -> StandardMaterial3D:
	var material: StandardMaterial3D = selected_material.duplicate()
	material.albedo_color = MapVisualPalette.SELECTED
	material.emission_enabled = true
	material.emission = material.albedo_color
	material.emission_energy_multiplier = 0.24
	return material

func _update_selection_collision(building_height: float = 0.0, merged_size: Vector3 = Vector3.ZERO, merged_offset: Vector3 = Vector3.ZERO) -> void:
	if collision_instance == null:
		return
	var shape := collision_instance.shape as BoxShape3D
	if shape == null:
		return
	var height: float = max(0.25, building_height)
	if merged_size != Vector3.ZERO:
		shape.size = Vector3(merged_size.x, height, merged_size.z)
		collision_instance.position = Vector3(merged_offset.x, height * 0.5 - 0.05, merged_offset.z)
	else:
		shape.size = Vector3(lot_size, height, lot_size)
		collision_instance.position = Vector3(0.0, height * 0.5 - 0.05, 0.0)

func get_summary() -> String:
	return "%s | Bairro: %s | Classe: %s | Vocação: %s | Preço: R$ %.2f | UPT: %d/%d | Status: %s | Construção: %s" % [
		lot_id,
		neighborhood_name,
		location_class,
		regional_vocation,
		price,
		upt_occupied,
		upt_capacity,
		status,
		get_building_text()
	]

func get_building_text() -> String:
	if building_type == "" and planned_building_type == "":
		return "Nenhuma"
	if building_type == "" and not planned_building_type.is_empty():
		return "Obra: %s (%d dias, %d%%)" % [
			GameState.get_building_name(planned_building_type),
			construction_days_remaining,
			_get_construction_progress_percent()
		]

	return GameState.get_building_name(building_type)

func get_status_text() -> String:
	match status:
		"available":
			return "Disponível"
		"owned":
			return "Comprado"
		"blocked":
			return "Bloqueado"
		"in_auction":
			return "Em leilão"
		"under_construction":
			return "Obra em andamento"
		_:
			return status

func get_visual_state_text() -> String:
	match visual_state:
		"terreno_vazio":
			return "Terreno vazio"
		"obra_em_andamento":
			return "Obra em andamento"
		"ativo_concluido":
			return "Ativo concluído"
		"area_anexada":
			return "Área anexada à obra"
		"area_anexada_concluida":
			return "Área anexada ao ativo"
		"premium_reformado":
			return "Premium/reformado"
		"degradado_abandonado":
			return "Degradado/abandonado"
		"em_leilao_publico", "em_leilao_privado", "em_leilao_forcado", "em_leilao_concessao":
			return "Em leilão"
		"interditado":
			return "Interditado"
		"em_recuperacao":
			return "Em recuperação"
		"bloqueado":
			return "Bloqueado"
		_:
			return visual_state

func _apply_lot_upt_type() -> void:
	var lot_data := GameState.get_upt_lot_data(lot_type_id)
	if lot_data.is_empty():
		return

	upt_capacity = int(lot_data.get("upt_value", upt_capacity))

func _apply_status_material() -> void:
	_apply_visual_mode_material()

func _apply_visual_mode_material() -> void:
	if mesh_instance == null:
		return

	match visual_mode:
		"vocation":
			mesh_instance.material_override = _make_lot_material(_get_vocation_color(), 0.06)
		"class":
			mesh_instance.material_override = _make_lot_material(_get_class_color(), 0.08)
		"upt":
			var fill_ratio: float = 0.0
			if upt_capacity > 0:
				fill_ratio = clamp(float(upt_occupied) / float(upt_capacity), 0.0, 1.0)
			mesh_instance.material_override = _make_lot_material(_get_upt_color(fill_ratio), 0.07)
		"activity":
			mesh_instance.material_override = _make_lot_material(_get_activity_color(), 0.08)
		"expansion":
			mesh_instance.material_override = _make_lot_material(_get_expansion_color(), 0.10)
		"region":
			mesh_instance.material_override = _make_lot_material(_get_region_color(), 0.08)
		_:
			mesh_instance.material_override = _make_lot_material(_get_ownership_color(), 0.08)

func _get_activity_color() -> Color:
	match visual_state:
		"bloqueado":
			return MapVisualPalette.BLOCKED
		"em_leilao_publico", "em_leilao_privado", "em_leilao_forcado", "em_leilao_concessao":
			return MapVisualPalette.AUCTION
		"obra_em_andamento":
			return MapVisualPalette.CONSTRUCTION
		"area_anexada":
			return MapVisualPalette.INFO
		"premium_reformado":
			return MapVisualPalette.SELECTED
		"degradado_abandonado":
			return MapVisualPalette.DEGRADED
		"interditado":
			return MapVisualPalette.INTERDICTED
		"em_recuperacao":
			return MapVisualPalette.INFO
	if status == "in_auction":
		return MapVisualPalette.AUCTION
	if status == "under_construction":
		return MapVisualPalette.CONSTRUCTION
	if visual_state == "area_anexada":
		return MapVisualPalette.INFO
	if status == "blocked":
		return MapVisualPalette.BLOCKED
	return MapVisualPalette.AVAILABLE

func _get_ownership_color() -> Color:
	if status == "blocked" or visual_state == "bloqueado":
		return MapVisualPalette.BLOCKED_IN_FOCUS
	if status == "in_auction" or visual_state.begins_with("em_leilao"):
		return MapVisualPalette.AUCTION
	if visual_state == "area_anexada" or visual_state == "area_anexada_concluida":
		return MapVisualPalette.INFO
	if status == "under_construction" or visual_state == "obra_em_andamento":
		return MapVisualPalette.CONSTRUCTION
	if not owner_id.is_empty():
		return GameState.get_participant_color(owner_id, owned_material.albedo_color)
	if status == "available":
		return MapVisualPalette.AVAILABLE
	return _get_activity_color()

func _create_visual_accents() -> void:
	class_band_instance = _create_accent_box(
		"ClassBand",
		Vector3(lot_size * 0.92, 0.07, 0.16),
		Vector3(0.0, 0.16, -lot_size * 0.41)
	)
	status_marker_instance = _create_accent_box(
		"StatusMarker",
		Vector3(0.34, 0.16, 0.34),
		Vector3(-lot_size * 0.34, 0.24, -lot_size * 0.34)
	)
	upt_marker_instance = _create_accent_box(
		"UptMarker",
		Vector3(lot_size * 0.34, 0.025, 0.08),
		Vector3(0.0, 0.155, lot_size * 0.40)
	)
	owner_marker_instance = _create_accent_box(
		"OwnerMarker",
		Vector3(0.22, 0.48, 0.22),
		Vector3(lot_size * 0.34, 0.42, lot_size * 0.34)
	)

func _create_accent_box(box_name: String, size: Vector3, position_value: Vector3) -> MeshInstance3D:
	var box_mesh := BoxMesh.new()
	box_mesh.size = size

	var instance := MeshInstance3D.new()
	instance.name = box_name
	instance.mesh = box_mesh
	instance.position = position_value
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance

func _update_visual_accents() -> void:
	if not reserved_by_lot_id.is_empty():
		if class_band_instance != null:
			class_band_instance.visible = false
		if status_marker_instance != null:
			status_marker_instance.visible = false
		if owner_marker_instance != null:
			owner_marker_instance.visible = false
		if upt_marker_instance != null:
			upt_marker_instance.visible = false
		return

	var show_detail_markers := detail_level == "near" or is_selected_visual
	if class_band_instance != null:
		class_band_instance.visible = show_detail_markers and (visual_mode == "class" or visual_mode == "region")
		class_band_instance.material_override = _make_lot_material(_get_class_color(), 0.12)

	if status_marker_instance != null:
		status_marker_instance.visible = show_detail_markers and (visual_mode == "activity" or visual_mode == "expansion" or visual_mode == "region")
		var marker_color := _get_status_marker_color()
		if visual_mode == "expansion":
			marker_color = _get_expansion_marker_color()
		status_marker_instance.material_override = _make_lot_material(marker_color, 0.14)

	if owner_marker_instance != null:
		owner_marker_instance.visible = show_detail_markers and visual_mode != "ownership" and not owner_id.is_empty()
		var owner_color: Color = GameState.get_participant_color(owner_id, MapVisualPalette.PLAYER)
		owner_marker_instance.material_override = _make_lot_material(owner_color, 0.18)

	if upt_marker_instance != null:
		upt_marker_instance.visible = show_detail_markers and visual_mode == "upt"
		var fill_ratio: float = 0.0
		if upt_capacity > 0:
			fill_ratio = clamp(float(upt_occupied) / float(upt_capacity), 0.0, 1.0)
		var marker_mesh := upt_marker_instance.mesh as BoxMesh
		if marker_mesh != null:
			var marker_length: float = lot_size * (0.22 + 0.48 * max(fill_ratio, 0.12))
			marker_mesh.size = Vector3(marker_length, 0.025, 0.08)
		upt_marker_instance.material_override = _make_lot_material(_get_upt_color(fill_ratio), 0.08)

func _apply_detail_visibility() -> void:
	if mesh_instance != null:
		mesh_instance.visible = reserved_by_lot_id.is_empty() and (detail_level != "far" or is_selected_visual)
	if building_instance != null:
		building_instance.visible = detail_level != "far" or is_selected_visual
	if construction_detail_container != null:
		construction_detail_container.visible = detail_level != "far" or is_selected_visual
	if building_detail_container != null:
		building_detail_container.visible = detail_level == "near" or is_selected_visual

func _get_vocation_color() -> Color:
	var vocation := regional_vocation.to_lower()
	if vocation.contains("turismo"):
		return Color(0.34, 0.72, 0.78, 1.0)
	if vocation.contains("residencial"):
		return Color(0.46, 0.68, 0.50, 1.0)
	if vocation.contains("comercial") or vocation.contains("servicos"):
		return Color(0.48, 0.56, 0.76, 1.0)
	if vocation.contains("logistica") or vocation.contains("porto"):
		return Color(0.56, 0.50, 0.68, 1.0)
	if vocation.contains("institucional"):
		return Color(0.70, 0.62, 0.42, 1.0)
	if vocation.contains("misto"):
		return Color(0.48, 0.62, 0.58, 1.0)
	return Color(0.50, 0.58, 0.48, 1.0)

func _get_region_color() -> Color:
	if neighborhood_id.is_empty():
		return Color(0.50, 0.50, 0.48, 1.0)
	var palette: Array[Color] = [
		Color(0.36, 0.62, 0.80, 1.0),
		Color(0.46, 0.68, 0.48, 1.0),
		Color(0.74, 0.58, 0.36, 1.0),
		Color(0.58, 0.50, 0.72, 1.0),
		Color(0.34, 0.70, 0.68, 1.0),
		Color(0.70, 0.48, 0.42, 1.0),
		Color(0.62, 0.66, 0.38, 1.0),
		Color(0.48, 0.58, 0.76, 1.0),
		Color(0.76, 0.62, 0.32, 1.0),
		Color(0.42, 0.64, 0.56, 1.0),
		Color(0.66, 0.46, 0.62, 1.0),
		Color(0.50, 0.64, 0.36, 1.0)
	]
	var hash_value := 0
	for index in range(neighborhood_id.length()):
		hash_value += neighborhood_id.unicode_at(index) * (index + 1)
	return palette[hash_value % palette.size()]

func _get_class_color() -> Color:
	return MapVisualPalette.class_color(location_class)

func _get_status_marker_color() -> Color:
	if visual_state == "bloqueado" or status == "blocked":
		return MapVisualPalette.BLOCKED
	if status == "in_auction" or visual_state.begins_with("em_leilao"):
		return MapVisualPalette.AUCTION
	if status == "under_construction" or visual_state == "obra_em_andamento":
		return MapVisualPalette.CONSTRUCTION
	if not owner_id.is_empty():
		return GameState.get_participant_color(owner_id, MapVisualPalette.PLAYER)
	return MapVisualPalette.COMPLETE

func _get_expansion_color() -> Color:
	match _get_expansion_state():
		"project_active":
			return Color(0.96, 0.72, 0.24, 1.0)
		"project_available":
			return Color(0.28, 0.74, 0.92, 1.0)
		"project_source":
			return Color(0.42, 0.70, 0.48, 1.0)
		"mature":
			return Color(0.52, 0.72, 0.36, 1.0)
		"partial":
			return Color(0.54, 0.55, 0.42, 1.0)
		"preview":
			return Color(0.30, 0.42, 0.48, 1.0)
		"blocked":
			return Color(0.18, 0.18, 0.18, 1.0)
		"unlocked":
			return Color(0.56, 0.78, 0.42, 1.0)
	if status == "blocked" or visual_state == "bloqueado":
		return Color(0.22, 0.22, 0.22, 1.0)
	return Color(0.48, 0.50, 0.46, 1.0)

func _get_expansion_marker_color() -> Color:
	match _get_expansion_state():
		"project_active":
			return Color(1.00, 0.62, 0.12, 1.0)
		"project_available":
			return Color(0.18, 0.86, 1.0, 1.0)
		"project_source":
			return Color(0.30, 0.95, 0.48, 1.0)
		"mature":
			return Color(0.72, 1.00, 0.34, 1.0)
		"partial":
			return Color(0.95, 0.76, 0.26, 1.0)
		"preview":
			return Color(0.32, 0.68, 0.86, 1.0)
		"blocked":
			return Color(0.20, 0.20, 0.20, 1.0)
		"unlocked":
			return Color(0.65, 1.00, 0.30, 1.0)
	return _get_status_marker_color()

func _get_expansion_state() -> String:
	if neighborhood_id.is_empty():
		return "none"
	return GameState.get_region_expansion_visual_state(neighborhood_id)

func _get_upt_color(fill_ratio: float) -> Color:
	return MapVisualPalette.upt_color(fill_ratio)

func _make_lot_material(color: Color, emission_energy: float = 0.0) -> StandardMaterial3D:
	var cache_key := "%0.3f:%0.3f:%0.3f:%0.3f:%0.3f" % [
		color.r,
		color.g,
		color.b,
		color.a,
		emission_energy
	]
	if _material_cache.has(cache_key):
		return _material_cache[cache_key]

	var material: StandardMaterial3D = available_material.duplicate()
	material.albedo_color = color
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy
	_material_cache[cache_key] = material
	return material

func _get_owned_lot_material() -> StandardMaterial3D:
	if _has_npc_owner():
		var owner_color: Color = GameState.get_participant_color(owner_id, owned_material.albedo_color)
		return _make_lot_material(owner_color, 0.12)
	return owned_material

func _apply_owner_color_to_building_material(material: StandardMaterial3D) -> StandardMaterial3D:
	if not _has_npc_owner():
		return material
	var owner_color: Color = GameState.get_participant_color(owner_id, material.albedo_color)
	material.albedo_color = owner_color
	material.emission_enabled = true
	material.emission = owner_color
	material.emission_energy_multiplier = 0.08
	return material

func _has_npc_owner() -> bool:
	return not owner_id.is_empty() and owner_id != "player"

func _apply_visual_state_to_building_material(material: StandardMaterial3D) -> StandardMaterial3D:
	match visual_state:
		"premium_reformado":
			material.albedo_color = MapVisualPalette.SELECTED
		"degradado_abandonado":
			material.albedo_color = MapVisualPalette.BUILDING_DEGRADED
		"interditado":
			material.albedo_color = MapVisualPalette.INTERDICTED
		"em_recuperacao":
			material.albedo_color = MapVisualPalette.INFO
		"obra_em_andamento":
			material.albedo_color = MapVisualPalette.CONSTRUCTION
	return material

func _apply_building_category_material(material: StandardMaterial3D, building_data: Dictionary) -> StandardMaterial3D:
	match str(building_data.get("category", "")):
		"commercial":
			material.albedo_color = MapVisualPalette.BUILDING_COMMERCIAL
		"tourism":
			material.albedo_color = MapVisualPalette.BEACH.lerp(MapVisualPalette.BUILDING_COMMON, 0.45)
		"logistics":
			material.albedo_color = MapVisualPalette.ROAD_LOGISTICS
		"institutional":
			material.albedo_color = MapVisualPalette.BUILDING_INSTITUTIONAL
		_:
			material.albedo_color = MapVisualPalette.BUILDING_COMMON
	return material

func _get_building_visual_height(full_height: float) -> float:
	if visual_state != "obra_em_andamento":
		return full_height
	var progress: float = _get_construction_progress_ratio()
	if progress < 0.25:
		return max(0.24, full_height * 0.14)
	if progress < 0.50:
		return max(0.36, full_height * 0.30)
	if progress < 0.75:
		return max(0.56, full_height * 0.52)
	return max(0.78, full_height * 0.78)

func _create_construction_progress_details(
	visual_height: float,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float
) -> void:
	var progress: float = _get_construction_progress_ratio()
	construction_detail_container = Node3D.new()
	construction_detail_container.name = "ConstructionProgress"
	add_child(construction_detail_container)

	var slab_height := 0.07
	_add_construction_detail_box(
		"ConstructionBase",
		Vector3(footprint_x * 0.92, slab_height, footprint_z * 0.92),
		Vector3(offset_x, slab_height * 0.5 + 0.015, offset_z),
		MapVisualPalette.CONSTRUCTION.lerp(MapVisualPalette.EMPTY_LOT, 0.55)
	)

	if progress < 0.25:
		_add_material_piles(footprint_x, footprint_z, offset_x, offset_z)
	elif progress < 0.50:
		_add_scaffold_ring(visual_height, footprint_x, footprint_z, offset_x, offset_z, 0.45)
		_add_material_piles(footprint_x, footprint_z, offset_x, offset_z)
	elif progress < 0.75:
		_add_scaffold_ring(visual_height, footprint_x, footprint_z, offset_x, offset_z, 0.70)
	else:
		_add_scaffold_ring(visual_height, footprint_x, footprint_z, offset_x, offset_z, 0.92)
		_add_construction_detail_box(
			"TopWork",
			Vector3(footprint_x * 0.28, 0.08, footprint_z * 0.28),
			Vector3(offset_x, visual_height + 0.045, offset_z),
			MapVisualPalette.SIDEWALK
		)

func _add_material_piles(footprint_x: float, footprint_z: float, offset_x: float, offset_z: float) -> void:
	var pile_height := 0.10
	var margin_x := footprint_x * 0.36
	var margin_z := footprint_z * 0.36
	_add_construction_detail_box(
		"MaterialPileA",
		Vector3(footprint_x * 0.13, pile_height, footprint_z * 0.12),
		Vector3(offset_x - margin_x, pile_height * 0.5 + 0.08, offset_z - margin_z),
		MapVisualPalette.EMPTY_LOT
	)
	_add_construction_detail_box(
		"MaterialPileB",
		Vector3(footprint_x * 0.11, pile_height * 0.75, footprint_z * 0.14),
		Vector3(offset_x + margin_x, pile_height * 0.38 + 0.08, offset_z - margin_z * 0.55),
		MapVisualPalette.SIDEWALK
	)

func _add_scaffold_ring(
	visual_height: float,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float,
	height_ratio: float
) -> void:
	var rail_height: float = clamp(visual_height * height_ratio, 0.22, visual_height + 0.05)
	var rail_thickness := 0.045
	var rail_color: Color = MapVisualPalette.CONSTRUCTION.lerp(MapVisualPalette.EMPTY_LOT, 0.45)
	_add_construction_detail_box(
		"ScaffoldFront",
		Vector3(footprint_x * 0.98, rail_thickness, rail_thickness),
		Vector3(offset_x, rail_height, offset_z - footprint_z * 0.48),
		rail_color
	)
	_add_construction_detail_box(
		"ScaffoldBack",
		Vector3(footprint_x * 0.98, rail_thickness, rail_thickness),
		Vector3(offset_x, rail_height, offset_z + footprint_z * 0.48),
		rail_color
	)
	_add_construction_detail_box(
		"ScaffoldLeft",
		Vector3(rail_thickness, rail_thickness, footprint_z * 0.98),
		Vector3(offset_x - footprint_x * 0.48, rail_height, offset_z),
		rail_color
	)
	_add_construction_detail_box(
		"ScaffoldRight",
		Vector3(rail_thickness, rail_thickness, footprint_z * 0.98),
		Vector3(offset_x + footprint_x * 0.48, rail_height, offset_z),
		rail_color
	)

func _add_construction_detail_box(box_name: String, size: Vector3, position: Vector3, color: Color) -> void:
	if construction_detail_container == null:
		return
	var detail_mesh := BoxMesh.new()
	detail_mesh.size = size

	var detail := MeshInstance3D.new()
	detail.name = box_name
	detail.mesh = detail_mesh
	detail.position = position

	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.05
	detail.material_override = material
	construction_detail_container.add_child(detail)

func _create_completed_building_details(
	building_data: Dictionary,
	visual_height: float,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float
) -> void:
	var category: String = str(building_data.get("category", "residential"))
	var size: String = str(building_data.get("business_size", "pequeno"))
	building_detail_container = Node3D.new()
	building_detail_container.name = "BuildingDetails"
	add_child(building_detail_container)

	match category:
		"residential":
			var facade_side := _get_primary_facade_side()
			_add_residential_facade_details(facade_side, visual_height, footprint_x, footprint_z, offset_x, offset_z)
			_add_completed_detail_box(
				"Roof",
				Vector3(footprint_x * 0.84, 0.12, footprint_z * 0.84),
				Vector3(offset_x, visual_height + 0.06, offset_z),
				MapVisualPalette.SELECTED.lerp(MapVisualPalette.EMPTY_LOT, 0.30)
			)
			if size != "pequeno":
				_add_completed_floor_bands(visual_height, footprint_x, footprint_z, offset_x, offset_z, "Residential", facade_side)
				_add_completed_detail_box(
					"UpperVolume",
					Vector3(footprint_x * 0.48, visual_height * 0.22, footprint_z * 0.48),
					Vector3(offset_x, visual_height + visual_height * 0.11, offset_z),
					MapVisualPalette.SIDEWALK
				)
		"commercial":
			_add_commercial_facade_details(_get_primary_facade_side(), visual_height, footprint_x, footprint_z, offset_x, offset_z)
		"tourism":
			_add_completed_floor_bands(visual_height, footprint_x, footprint_z, offset_x, offset_z, "Tourism", _get_primary_facade_side())
			_add_completed_detail_box(
				"Terrace",
				Vector3(footprint_x * 0.92, 0.10, footprint_z * 0.30),
				Vector3(offset_x, minf(visual_height * 0.36, 0.75), offset_z + footprint_z * 0.36),
				MapVisualPalette.BEACH
			)
			_add_completed_detail_box(
				"PoolDeck",
				Vector3(footprint_x * 0.42, 0.055, footprint_z * 0.24),
				Vector3(offset_x + footprint_x * 0.22, 0.14, offset_z + footprint_z * 0.04),
				MapVisualPalette.WATER
			)
		"logistics":
			_add_completed_detail_box(
				"LoadingDock",
				Vector3(footprint_x * 0.90, 0.18, 0.16),
				Vector3(offset_x, 0.18, offset_z - footprint_z * 0.54),
				MapVisualPalette.ROAD_LOGISTICS
			)
			_add_completed_detail_box(
				"WarehouseGate",
				Vector3(footprint_x * 0.42, minf(visual_height * 0.42, 0.70), 0.070),
				Vector3(offset_x, minf(visual_height * 0.25, 0.44), offset_z - footprint_z * 0.52),
				MapVisualPalette.ROAD_LOCAL
			)
		"institutional":
			_add_completed_detail_box(
				"Cornice",
				Vector3(footprint_x * 0.92, 0.12, footprint_z * 0.92),
				Vector3(offset_x, visual_height + 0.06, offset_z),
				MapVisualPalette.BUILDING_INSTITUTIONAL
			)
			_add_completed_detail_box(
				"FrontSteps",
				Vector3(footprint_x * 0.70, 0.08, footprint_z * 0.18),
				Vector3(offset_x, 0.12, offset_z - footprint_z * 0.56),
				MapVisualPalette.SIDEWALK
			)
			_add_completed_detail_box(
				"InstitutionalSeal",
				Vector3(footprint_x * 0.20, 0.10, footprint_z * 0.20),
				Vector3(offset_x, visual_height + 0.17, offset_z),
				MapVisualPalette.SELECTED
			)

func _add_completed_floor_bands(
	visual_height: float,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float,
	prefix: String,
	facade_side: String = "north"
) -> void:
	var usable_height := maxf(visual_height - 0.35, 0.0)
	var floors: int = clampi(int(floor(usable_height / 0.55)), 1, 5)
	for floor_index in range(floors):
		var floor_y := 0.45 + float(floor_index) * 0.52
		if floor_y >= visual_height - 0.08:
			break
		_add_completed_facade_box(
			"%sFloorBand%02d" % [prefix, floor_index + 1],
			facade_side,
			footprint_x,
			footprint_z,
			offset_x,
			offset_z,
			footprint_x * 0.70,
			0.045,
			0.030,
			0.0,
			floor_y,
			MapVisualPalette.SIDEWALK.lerp(MapVisualPalette.INFO, 0.22)
		)

func _add_residential_facade_details(
	facade_side: String,
	visual_height: float,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float
) -> void:
	var facade_width: float = _get_facade_width(facade_side, footprint_x, footprint_z)
	var door_height := minf(visual_height * 0.34, 0.42)
	var door_width := clampf(facade_width * 0.13, 0.075, 0.13)
	var window_width := clampf(facade_width * 0.12, 0.070, 0.12)
	var window_height := minf(visual_height * 0.13, 0.16)
	var window_y := clampf(visual_height * 0.48, 0.34, 0.62)
	var window_color := MapVisualPalette.INFO.lerp(MapVisualPalette.SIDEWALK, 0.38)

	_add_completed_facade_box(
		"ResidentialDoor",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		door_width,
		door_height,
		0.030,
		0.0,
		door_height * 0.50,
		MapVisualPalette.ROAD_LOCAL.lerp(Color.BLACK, 0.18)
	)
	_add_completed_facade_box(
		"ResidentialDoorFrame",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		door_width * 1.28,
		0.035,
		0.018,
		0.0,
		door_height + 0.020,
		MapVisualPalette.SIDEWALK.lerp(MapVisualPalette.SELECTED, 0.18)
	)
	_add_completed_facade_access_path(facade_side, footprint_x, footprint_z, offset_x, offset_z, "ResidentialAccessPath")
	_add_completed_facade_box(
		"ResidentialWindowA",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		window_width,
		window_height,
		0.024,
		-facade_width * 0.22,
		window_y,
		window_color
	)
	_add_completed_facade_box(
		"ResidentialWindowB",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		window_width,
		window_height,
		0.024,
		facade_width * 0.22,
		window_y,
		window_color
	)

func _add_commercial_facade_details(
	facade_side: String,
	visual_height: float,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float
) -> void:
	var facade_width: float = _get_facade_width(facade_side, footprint_x, footprint_z)
	var storefront_y := minf(visual_height * 0.26, 0.38)
	_add_completed_facade_box(
		"Storefront",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		facade_width * 0.62,
		0.17,
		0.032,
		0.0,
		storefront_y,
		MapVisualPalette.INFO.lerp(MapVisualPalette.SIDEWALK, 0.16)
	)
	_add_completed_facade_box(
		"Awning",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		facade_width * 0.70,
		0.07,
		0.070,
		0.0,
		minf(visual_height * 0.45, 0.62),
		MapVisualPalette.SELECTED.lerp(MapVisualPalette.BUILDING_COMMERCIAL, 0.25)
	)
	_add_completed_facade_box(
		"DisplayLeft",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		facade_width * 0.18,
		0.14,
		0.028,
		-facade_width * 0.22,
		minf(visual_height * 0.22, 0.32),
		MapVisualPalette.INFO.lerp(MapVisualPalette.SIDEWALK, 0.22)
	)
	_add_completed_facade_box(
		"DisplayRight",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		facade_width * 0.18,
		0.14,
		0.028,
		facade_width * 0.22,
		minf(visual_height * 0.22, 0.32),
		MapVisualPalette.INFO.lerp(MapVisualPalette.SIDEWALK, 0.22)
	)
	_add_completed_facade_box(
		"Sign",
		facade_side,
		footprint_x,
		footprint_z,
		offset_x,
		offset_z,
		facade_width * 0.48,
		0.10,
		0.026,
		0.0,
		visual_height * 0.72,
		MapVisualPalette.SELECTED
	)
	_add_completed_facade_access_path(facade_side, footprint_x, footprint_z, offset_x, offset_z, "CommercialAccessPath")

func _get_primary_facade_side() -> String:
	return _get_frontage_side_for_bounds(_get_linked_grid_bounds())


func _get_merged_primary_facade_side() -> String:
	return _get_frontage_side_for_bounds(_get_linked_grid_bounds())


func _get_linked_grid_bounds() -> Dictionary:
	var min_x: int = grid_x
	var max_x: int = grid_x
	var min_z: int = grid_z
	var max_z: int = grid_z
	for linked_lot_id in linked_lot_ids:
		var lot_state: Dictionary = GameState.get_lot_state(str(linked_lot_id))
		if lot_state.is_empty():
			continue
		var linked_x: int = int(lot_state.get("grid_x", grid_x))
		var linked_z: int = int(lot_state.get("grid_z", grid_z))
		min_x = mini(min_x, linked_x)
		max_x = maxi(max_x, linked_x)
		min_z = mini(min_z, linked_z)
		max_z = maxi(max_z, linked_z)
	return {
		"min_x": min_x,
		"max_x": max_x,
		"min_z": min_z,
		"max_z": max_z
	}


func _get_frontage_side_for_bounds(bounds: Dictionary) -> String:
	var min_x: int = int(bounds.get("min_x", grid_x))
	var max_x: int = int(bounds.get("max_x", grid_x))
	var min_z: int = int(bounds.get("min_z", grid_z))
	var max_z: int = int(bounds.get("max_z", grid_z))
	var span_x: int = max_x - min_x + 1
	var span_z: int = max_z - min_z + 1
	if span_x > span_z:
		if _has_north_frontage(min_z):
			return "north"
		if _has_south_frontage(max_z):
			return "south"
		return _get_horizontal_fallback_frontage(min_z, max_z)
	if span_z > span_x:
		if _has_west_frontage(min_x):
			return "west"
		if _has_east_frontage(max_x):
			return "east"
		return _get_vertical_fallback_frontage(min_x, max_x)
	if _has_north_frontage(min_z):
		return "north"
	if _has_west_frontage(min_x):
		return "west"
	if _has_south_frontage(max_z):
		return "south"
	if _has_east_frontage(max_x):
		return "east"
	return "north"


func _has_north_frontage(min_z: int) -> bool:
	var bounds: Dictionary = _get_region_grid_bounds()
	if bounds.is_empty():
		return min_z == 0 or min_z % FALLBACK_LOCAL_STREET_INTERVAL == 0
	return min_z <= int(bounds.get("min_grid_z", min_z)) or _is_local_road_boundary(min_z, "z", bounds)


func _has_south_frontage(max_z: int) -> bool:
	var bounds: Dictionary = _get_region_grid_bounds()
	if bounds.is_empty():
		return (max_z + 1) % FALLBACK_LOCAL_STREET_INTERVAL == 0
	return max_z >= int(bounds.get("max_grid_z", max_z)) or _is_local_road_boundary(max_z + 1, "z", bounds)


func _has_west_frontage(min_x: int) -> bool:
	var bounds: Dictionary = _get_region_grid_bounds()
	if bounds.is_empty():
		return min_x == 0 or min_x % FALLBACK_LOCAL_STREET_INTERVAL == 0
	return min_x <= int(bounds.get("min_grid_x", min_x)) or _is_local_road_boundary(min_x, "x", bounds)


func _has_east_frontage(max_x: int) -> bool:
	var bounds: Dictionary = _get_region_grid_bounds()
	if bounds.is_empty():
		return (max_x + 1) % FALLBACK_LOCAL_STREET_INTERVAL == 0
	return max_x >= int(bounds.get("max_grid_x", max_x)) or _is_local_road_boundary(max_x + 1, "x", bounds)


func _get_horizontal_fallback_frontage(min_z: int, max_z: int) -> String:
	var bounds: Dictionary = _get_region_grid_bounds()
	if bounds.is_empty():
		if min_z % FALLBACK_LOCAL_STREET_INTERVAL == 0:
			return "north"
		return "south"
	var north_distance: int = _get_distance_to_previous_road_boundary(min_z, "z", bounds)
	var south_distance: int = _get_distance_to_next_road_boundary(max_z + 1, "z", bounds)
	if north_distance <= south_distance:
		return "north"
	return "south"


func _get_vertical_fallback_frontage(min_x: int, max_x: int) -> String:
	var bounds: Dictionary = _get_region_grid_bounds()
	if bounds.is_empty():
		if min_x % FALLBACK_LOCAL_STREET_INTERVAL == 0:
			return "west"
		return "east"
	var west_distance: int = _get_distance_to_previous_road_boundary(min_x, "x", bounds)
	var east_distance: int = _get_distance_to_next_road_boundary(max_x + 1, "x", bounds)
	if west_distance <= east_distance:
		return "west"
	return "east"


func _get_region_grid_bounds() -> Dictionary:
	if neighborhood_id.is_empty():
		return {}
	var result: Dictionary = {}
	var lots_snapshot: Dictionary = GameState.get_map_lots_snapshot()
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		if str(lot_state.get("neighborhood_id", "")) != neighborhood_id:
			continue
		var lot_grid_x: int = int(lot_state.get("grid_x", grid_x))
		var lot_grid_z: int = int(lot_state.get("grid_z", grid_z))
		if result.is_empty():
			result = {
				"min_grid_x": lot_grid_x,
				"max_grid_x": lot_grid_x,
				"min_grid_z": lot_grid_z,
				"max_grid_z": lot_grid_z
			}
			continue
		result["min_grid_x"] = mini(int(result.get("min_grid_x", lot_grid_x)), lot_grid_x)
		result["max_grid_x"] = maxi(int(result.get("max_grid_x", lot_grid_x)), lot_grid_x)
		result["min_grid_z"] = mini(int(result.get("min_grid_z", lot_grid_z)), lot_grid_z)
		result["max_grid_z"] = maxi(int(result.get("max_grid_z", lot_grid_z)), lot_grid_z)
	return result


func _is_local_road_boundary(boundary: int, axis: String, bounds: Dictionary) -> bool:
	return _get_local_road_boundaries(axis, bounds).has(boundary)


func _get_distance_to_previous_road_boundary(edge: int, axis: String, bounds: Dictionary) -> int:
	var best_distance: int = 999999
	for boundary in _get_road_and_perimeter_boundaries(axis, bounds):
		var typed_boundary: int = int(boundary)
		if typed_boundary <= edge:
			best_distance = mini(best_distance, edge - typed_boundary)
	return best_distance


func _get_distance_to_next_road_boundary(edge: int, axis: String, bounds: Dictionary) -> int:
	var best_distance: int = 999999
	for boundary in _get_road_and_perimeter_boundaries(axis, bounds):
		var typed_boundary: int = int(boundary)
		if typed_boundary >= edge:
			best_distance = mini(best_distance, typed_boundary - edge)
	return best_distance


func _get_road_and_perimeter_boundaries(axis: String, bounds: Dictionary) -> Array[int]:
	var boundaries: Array[int] = []
	if axis == "x":
		boundaries.append(int(bounds.get("min_grid_x", grid_x)))
		boundaries.append_array(_get_local_road_boundaries(axis, bounds))
		boundaries.append(int(bounds.get("max_grid_x", grid_x)) + 1)
	else:
		boundaries.append(int(bounds.get("min_grid_z", grid_z)))
		boundaries.append_array(_get_local_road_boundaries(axis, bounds))
		boundaries.append(int(bounds.get("max_grid_z", grid_z)) + 1)
	return boundaries


func _get_local_road_boundaries(axis: String, bounds: Dictionary) -> Array[int]:
	if axis == "x":
		return RoadLayerBuilder._get_local_road_boundaries(
			neighborhood_id,
			int(bounds.get("min_grid_x", grid_x)),
			int(bounds.get("max_grid_x", grid_x)),
			axis
		)
	return RoadLayerBuilder._get_local_road_boundaries(
		neighborhood_id,
		int(bounds.get("min_grid_z", grid_z)),
		int(bounds.get("max_grid_z", grid_z)),
		axis
	)


func _get_facade_width(facade_side: String, footprint_x: float, footprint_z: float) -> float:
	if facade_side == "east" or facade_side == "west":
		return footprint_z
	return footprint_x


func _get_frontage_setback_offset(facade_side: String, footprint_x: float, footprint_z: float) -> Vector3:
	var setback_x: float = maxf(0.0, (lot_size - footprint_x) * FRONTAGE_SETBACK_RATIO)
	var setback_z: float = maxf(0.0, (lot_size - footprint_z) * FRONTAGE_SETBACK_RATIO)
	match facade_side:
		"south":
			return Vector3(0.0, 0.0, -setback_z)
		"north":
			return Vector3(0.0, 0.0, setback_z)
		"east":
			return Vector3(-setback_x, 0.0, 0.0)
		"west":
			return Vector3(setback_x, 0.0, 0.0)
	return Vector3.ZERO

func _add_completed_facade_box(
	box_name: String,
	facade_side: String,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float,
	width: float,
	height: float,
	depth: float,
	lateral_offset: float,
	y: float,
	color: Color
) -> void:
	var size := Vector3(width, height, depth)
	var position := Vector3(offset_x + lateral_offset, y, offset_z)
	match facade_side:
		"south":
			position = Vector3(offset_x + lateral_offset, y, offset_z + footprint_z * 0.505 + depth * 0.45)
		"east":
			size = Vector3(depth, height, width)
			position = Vector3(offset_x + footprint_x * 0.505 + depth * 0.45, y, offset_z + lateral_offset)
		"west":
			size = Vector3(depth, height, width)
			position = Vector3(offset_x - footprint_x * 0.505 - depth * 0.45, y, offset_z + lateral_offset)
		_:
			position = Vector3(offset_x + lateral_offset, y, offset_z - footprint_z * 0.505 - depth * 0.45)
	_add_completed_detail_box(box_name, size, position, color)

func _add_completed_facade_access_path(
	facade_side: String,
	footprint_x: float,
	footprint_z: float,
	offset_x: float,
	offset_z: float,
	path_name: String
) -> void:
	var path_width: float = minf(maxf(footprint_x * 0.26, 0.09), 0.18)
	var path_length: float = 0.16
	var y := 0.055
	var color := MapVisualPalette.SIDEWALK.lerp(MapVisualPalette.ROAD_MARKING, 0.16)
	match facade_side:
		"south":
			_add_completed_detail_box(
				path_name,
				Vector3(path_width, 0.035, path_length),
				Vector3(offset_x, y, offset_z + footprint_z * 0.52 + path_length * 0.50),
				color
			)
		"east":
			_add_completed_detail_box(
				path_name,
				Vector3(path_length, 0.035, path_width),
				Vector3(offset_x + footprint_x * 0.52 + path_length * 0.50, y, offset_z),
				color
			)
		"west":
			_add_completed_detail_box(
				path_name,
				Vector3(path_length, 0.035, path_width),
				Vector3(offset_x - footprint_x * 0.52 - path_length * 0.50, y, offset_z),
				color
			)
		_:
			_add_completed_detail_box(
				path_name,
				Vector3(path_width, 0.035, path_length),
				Vector3(offset_x, y, offset_z - footprint_z * 0.52 - path_length * 0.50),
				color
			)

func _add_completed_detail_box(box_name: String, size: Vector3, position: Vector3, color: Color) -> void:
	if building_detail_container == null:
		return
	var detail_mesh := BoxMesh.new()
	detail_mesh.size = size

	var detail := MeshInstance3D.new()
	detail.name = box_name
	detail.mesh = detail_mesh
	detail.position = position

	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.68
	detail.material_override = material
	building_detail_container.add_child(detail)

func _get_construction_progress_ratio() -> float:
	if construction_days_total <= 0:
		return 0.0
	var elapsed_days: int = clamp(construction_days_total - construction_days_remaining, 0, construction_days_total)
	return clampf(float(elapsed_days) / float(construction_days_total), 0.0, 1.0)

func _get_construction_progress_percent() -> int:
	return int(round(_get_construction_progress_ratio() * 100.0))

func _normalize_visual_state(candidate: String) -> String:
	if not candidate.is_empty():
		return candidate
	if status == "blocked":
		return "bloqueado"
	if status == "in_auction":
		return "em_leilao_publico"
	if status == "under_construction":
		return "obra_em_andamento"
	if not planned_building_type.is_empty():
		return "obra_em_andamento"
	if not building_type.is_empty():
		return "ativo_concluido"
	return "terreno_vazio"
