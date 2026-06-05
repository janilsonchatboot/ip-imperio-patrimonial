extends RefCounted


static func create(map_generator) -> Node3D:
	var layer: Node3D = Node3D.new()
	layer.name = "NeighborhoodSectorLayer"

	var region_id: String = map_generator._get_context_region_id()
	if region_id.is_empty():
		return layer

	var region_bounds: Dictionary = map_generator._collect_region_bounds()
	var bounds: Dictionary = region_bounds.get(region_id, {})
	if bounds.is_empty():
		return layer

	var sectors: Array[Dictionary] = _build_sectors(bounds)
	var next_sector_index: int = _find_next_locked_sector_index(map_generator, region_id, sectors)
	for index: int in range(sectors.size()):
		var sector: Dictionary = sectors[index]
		if int(sector.get("min_x", 0)) > int(sector.get("max_x", 0)) or int(sector.get("min_z", 0)) > int(sector.get("max_z", 0)):
			continue
		var stats: Dictionary = _collect_sector_stats(map_generator, region_id, sector)
		if int(stats.get("total", 0)) <= 0:
			continue
		var sector_state: String = _get_sector_state(stats, index == next_sector_index)
		_add_neighborhood_sector(map_generator, layer, region_id, sector, stats, sector_state)
	return layer


static func _build_sectors(bounds: Dictionary) -> Array[Dictionary]:
	var min_grid_x: int = int(bounds.get("min_grid_x", 0))
	var max_grid_x: int = int(bounds.get("max_grid_x", 0))
	var min_grid_z: int = int(bounds.get("min_grid_z", 0))
	var max_grid_z: int = int(bounds.get("max_grid_z", 0))
	var span_x: int = max_grid_x - min_grid_x + 1
	var span_z: int = max_grid_z - min_grid_z + 1
	var split_grid_x: int = clampi(min_grid_x + int(floor(float(span_x) * 0.56)) - 1, min_grid_x, max_grid_x)
	var split_grid_z: int = clampi(min_grid_z + int(floor(float(span_z) * 0.44)) - 1, min_grid_z, max_grid_z)
	return [
		{"name": "Setor_Noroeste", "min_x": min_grid_x, "max_x": split_grid_x, "min_z": min_grid_z, "max_z": split_grid_z},
		{"name": "Setor_Nordeste", "min_x": split_grid_x + 1, "max_x": max_grid_x, "min_z": min_grid_z, "max_z": split_grid_z},
		{"name": "Setor_Sudoeste", "min_x": min_grid_x, "max_x": split_grid_x, "min_z": split_grid_z + 1, "max_z": max_grid_z},
		{"name": "Setor_Sudeste", "min_x": split_grid_x + 1, "max_x": max_grid_x, "min_z": split_grid_z + 1, "max_z": max_grid_z}
	]


static func _find_next_locked_sector_index(map_generator, region_id: String, sectors: Array[Dictionary]) -> int:
	for index: int in range(sectors.size()):
		var stats: Dictionary = _collect_sector_stats(map_generator, region_id, sectors[index])
		if int(stats.get("total", 0)) > 0 and int(stats.get("released", 0)) <= 0:
			return index
	return -1


static func _collect_sector_stats(map_generator, region_id: String, sector: Dictionary) -> Dictionary:
	var stats: Dictionary = {
		"total": 0,
		"released": 0,
		"blocked": 0,
		"owned": 0,
		"available": 0,
		"vocations": {}
	}
	var lots_snapshot: Dictionary = map_generator.get_map_lots_snapshot()
	var min_x: int = int(sector.get("min_x", 0))
	var max_x: int = int(sector.get("max_x", 0))
	var min_z: int = int(sector.get("min_z", 0))
	var max_z: int = int(sector.get("max_z", 0))
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		if str(lot_state.get("neighborhood_id", "")) != region_id:
			continue
		var grid_x_value: int = int(lot_state.get("grid_x", 0))
		var grid_z_value: int = int(lot_state.get("grid_z", 0))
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
		var vocation: String = str(lot_state.get("regional_vocation", "misto"))
		var vocations: Dictionary = stats["vocations"]
		vocations[vocation] = int(vocations.get(vocation, 0)) + 1
	return stats


static func _get_sector_state(stats: Dictionary, is_next: bool) -> String:
	if int(stats.get("released", 0)) > 0:
		return "released"
	if is_next:
		return "next"
	return "locked"


static func _add_neighborhood_sector(
	map_generator,
	layer: Node3D,
	region_id: String,
	sector: Dictionary,
	stats: Dictionary,
	sector_state: String
) -> void:
	var min_grid_x: int = int(sector.get("min_x", 0))
	var max_grid_x: int = int(sector.get("max_x", 0))
	var min_grid_z: int = int(sector.get("min_z", 0))
	var max_grid_z: int = int(sector.get("max_z", 0))
	var min_pos: Vector3 = map_generator._get_lot_position(min_grid_x, min_grid_z)
	var max_pos: Vector3 = map_generator._get_lot_position(max_grid_x, max_grid_z)
	var min_x: float = min_pos.x - map_generator.lot_size * 0.54
	var max_x: float = max_pos.x + map_generator.lot_size * 0.54
	var min_z: float = min_pos.z - map_generator.lot_size * 0.54
	var max_z: float = max_pos.z + map_generator.lot_size * 0.54
	var center_x: float = (min_x + max_x) * 0.5
	var center_z: float = (min_z + max_z) * 0.5
	var width: float = max_x - min_x
	var depth: float = max_z - min_z
	var material: StandardMaterial3D = _get_sector_material(map_generator, sector_state)
	var sector_root: Node3D = Node3D.new()
	sector_root.name = "%s_%s_%s" % [str(sector.get("name", "Setor")), region_id, sector_state]
	layer.add_child(sector_root)

	map_generator._add_road_segment(
		sector_root,
		"Base",
		Vector3(width, 0.018, depth),
		Vector3(center_x, 0.085, center_z),
		material
	)
	var frame_material: StandardMaterial3D = map_generator.sector_next_material if sector_state == "next" else map_generator.block_outline_material
	if sector_state == "released":
		frame_material = map_generator.road_avenue_material
	_add_sector_frame(map_generator, sector_root, width, depth, Vector3(center_x, 0.19, center_z), frame_material)
	_add_sector_corner_plazas(map_generator, sector_root, str(sector.get("name", "Setor")), width, depth, Vector3(center_x, 0.215, center_z), frame_material)
	_add_sector_label(map_generator, sector_root, stats, sector_state, Vector3(center_x, 1.08, center_z))


static func _get_sector_material(map_generator, sector_state: String) -> StandardMaterial3D:
	match sector_state:
		"released":
			return map_generator.sector_released_material
		"next":
			return map_generator.sector_next_material
	return map_generator.sector_locked_material


static func _add_sector_frame(
	map_generator,
	parent: Node3D,
	width: float,
	depth: float,
	center: Vector3,
	material: StandardMaterial3D
) -> void:
	var frame_thickness: float = 0.075
	map_generator._add_road_segment(parent, "Frame_North", Vector3(width, 0.035, frame_thickness), center + Vector3(0.0, 0.0, -depth * 0.5), material)
	map_generator._add_road_segment(parent, "Frame_South", Vector3(width, 0.035, frame_thickness), center + Vector3(0.0, 0.0, depth * 0.5), material)
	map_generator._add_road_segment(parent, "Frame_West", Vector3(frame_thickness, 0.035, depth), center + Vector3(-width * 0.5, 0.0, 0.0), material)
	map_generator._add_road_segment(parent, "Frame_East", Vector3(frame_thickness, 0.035, depth), center + Vector3(width * 0.5, 0.0, 0.0), material)


static func _add_sector_corner_plazas(
	map_generator,
	parent: Node3D,
	sector_name: String,
	width: float,
	depth: float,
	center: Vector3,
	material: StandardMaterial3D
) -> void:
	var marker_size: float = 0.34
	var roll: int = absi(sector_name.hash()) % 4
	var offsets: Array[Vector3] = [
		Vector3(-width * 0.43, 0.0, -depth * 0.43),
		Vector3(width * 0.43, 0.0, -depth * 0.43),
		Vector3(-width * 0.43, 0.0, depth * 0.43),
		Vector3(width * 0.43, 0.0, depth * 0.43)
	]
	for index in range(2):
		var offset: Vector3 = offsets[(roll + index * 2) % offsets.size()]
		map_generator._add_road_segment(
			parent,
			"SectorSoftCorner_%02d" % [index + 1],
			Vector3(marker_size, 0.032, marker_size),
			center + offset,
			material
		)


static func _add_sector_label(
	map_generator,
	parent: Node3D,
	stats: Dictionary,
	sector_state: String,
	position_value: Vector3
) -> void:
	var text: String = ""
	match sector_state:
		"released":
			text = "Lib. %d/%d" % [int(stats.get("released", 0)), int(stats.get("total", 0))]
		"next":
			text = "Prox."
		_:
			text = "Bloq."
	var label: Label3D = map_generator._add_map_callout(
		parent,
		"SectorLabel",
		text,
		position_value + Vector3(0.0, -0.30, 0.0),
		Vector3(position_value.x, 0.20, position_value.z),
		11,
		0.010
	)
	label.modulate = Color(1.0, 0.88, 0.48, 1.0)
