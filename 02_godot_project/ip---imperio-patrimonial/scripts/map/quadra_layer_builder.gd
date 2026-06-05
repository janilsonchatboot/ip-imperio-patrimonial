extends RefCounted

const VISUAL_BLOCK_LOT_SPAN := 2

static func create(map_generator) -> Node3D:
	var layer: Node3D = Node3D.new()
	layer.name = "QuadraLayer"

	var step: float = map_generator.lot_size + map_generator.lot_gap
	var offset_x: float = (map_generator.grid_width - 1) * step / 2.0
	var offset_z: float = (map_generator.grid_depth - 1) * step / 2.0
	var lot_index: Dictionary = _build_lot_index(map_generator)
	var consumed: Dictionary = {}

	for z in range(0, map_generator.grid_depth):
		for x in range(0, map_generator.grid_width):
			var key := "%d:%d" % [x, z]
			if consumed.has(key):
				continue
			var block_cells: Vector2i = _get_visual_block_cells(map_generator, lot_index, x, z)
			var last_x: int = mini(x + block_cells.x - 1, map_generator.grid_width - 1)
			var last_z: int = mini(z + block_cells.y - 1, map_generator.grid_depth - 1)
			_mark_consumed_cells(consumed, x, last_x, z, last_z)
			var min_x: float = float(x) * step - offset_x - map_generator.lot_size * 0.5
			var max_x: float = float(last_x) * step - offset_x + map_generator.lot_size * 0.5
			var min_z: float = float(z) * step - offset_z - map_generator.lot_size * 0.5
			var max_z: float = float(last_z) * step - offset_z + map_generator.lot_size * 0.5
			var center_x: float = (min_x + max_x) * 0.5
			var center_z: float = (min_z + max_z) * 0.5
			var width: float = max_x - min_x
			var depth: float = max_z - min_z
			var block_name: String = "Quadra_%02d_%02d" % [int(x / VISUAL_BLOCK_LOT_SPAN), int(z / VISUAL_BLOCK_LOT_SPAN)]
			var stats: Dictionary = _collect_block_stats(map_generator, x, last_x, z, last_z)
			stats["cells_x"] = block_cells.x
			stats["cells_z"] = block_cells.y
			if int(stats.get("released", 0)) <= 0 and int(stats.get("focused", 0)) <= 0:
				continue

			map_generator._add_road_segment(
				layer,
				block_name,
				Vector3(width, 0.025, depth),
				Vector3(center_x, 0.11, center_z),
				_get_block_material_for_stats(map_generator, stats)
			)
			_add_block_urban_details(map_generator, layer, block_name, Vector3(center_x, 0.26, center_z), width, depth, stats)
	return layer

static func _build_lot_index(map_generator) -> Dictionary:
	var index: Dictionary = {}
	var lots_snapshot: Dictionary = map_generator.get_map_lots_snapshot()
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		var grid_x_value: int = int(lot_state.get("grid_x", 0))
		var grid_z_value: int = int(lot_state.get("grid_z", 0))
		index["%d:%d" % [grid_x_value, grid_z_value]] = lot_state
	return index

static func _mark_consumed_cells(consumed: Dictionary, min_grid_x: int, max_grid_x: int, min_grid_z: int, max_grid_z: int) -> void:
	for x in range(min_grid_x, max_grid_x + 1):
		for z in range(min_grid_z, max_grid_z + 1):
			consumed["%d:%d" % [x, z]] = true

static func _get_visual_block_cells(map_generator, lot_index: Dictionary, grid_x: int, grid_z: int) -> Vector2i:
	var default_size := Vector2i(VISUAL_BLOCK_LOT_SPAN, VISUAL_BLOCK_LOT_SPAN)
	var lot_state: Dictionary = lot_index.get("%d:%d" % [grid_x, grid_z], {})
	if lot_state.is_empty():
		return default_size
	var region_id: String = str(lot_state.get("neighborhood_id", ""))
	var is_visible_region: bool = str(lot_state.get("status", "")) != "blocked" or region_id == map_generator.focused_region_id
	if not is_visible_region:
		return default_size

	var vocation: String = str(lot_state.get("regional_vocation", "")).to_lower()
	var roll: int = absi(("%s:%d:%d" % [region_id, grid_x, grid_z]).hash()) % 4
	var candidates: Array[Vector2i] = []
	if vocation.contains("comercial") or vocation.contains("logistica"):
		candidates = [Vector2i(3, 2), Vector2i(2, 2), Vector2i(2, 3)]
	elif vocation.contains("turismo") or vocation.contains("verde") or vocation.contains("ambiental"):
		candidates = [Vector2i(2, 3), Vector2i(3, 2), Vector2i(2, 2)]
	else:
		candidates = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3)]
	for offset in range(candidates.size()):
		var candidate: Vector2i = candidates[(roll + offset) % candidates.size()]
		if _candidate_stays_inside_region(map_generator, lot_index, grid_x, grid_z, candidate, region_id):
			return candidate
	return default_size

static func _candidate_stays_inside_region(map_generator, lot_index: Dictionary, grid_x: int, grid_z: int, cells: Vector2i, region_id: String) -> bool:
	if grid_x + cells.x > map_generator.grid_width or grid_z + cells.y > map_generator.grid_depth:
		return false
	for x in range(grid_x, grid_x + cells.x):
		for z in range(grid_z, grid_z + cells.y):
			var lot_state: Dictionary = lot_index.get("%d:%d" % [x, z], {})
			if lot_state.is_empty() or str(lot_state.get("neighborhood_id", "")) != region_id:
				return false
	return true

static func _get_block_material_for_stats(map_generator, stats: Dictionary) -> StandardMaterial3D:
	if int(stats.get("released", 0)) <= 0 and int(stats.get("focused", 0)) <= 0:
		return map_generator.block_outline_material
	var vocation: String = str(stats.get("dominant_vocation", "misto")).to_lower()
	if vocation.contains("institucional"):
		return map_generator.block_institutional_material
	if vocation.contains("comercial") or vocation.contains("servicos"):
		return map_generator.block_commercial_material
	if vocation.contains("turismo"):
		return map_generator.block_tourism_material
	if vocation.contains("verde") or vocation.contains("ambiental"):
		return map_generator.block_green_material
	if vocation.contains("residencial"):
		return map_generator.block_residential_material
	return map_generator.block_mixed_material

static func _add_block_urban_details(
	map_generator,
	layer: Node3D,
	block_name: String,
	center: Vector3,
	width: float,
	depth: float,
	stats: Dictionary
) -> void:
	if int(stats.get("released", 0)) <= 0 and int(stats.get("focused", 0)) <= 0:
		return
	var sidewalk_width: float = 0.075
	var corner_size: float = 0.24
	var inner_width: float = maxf(0.36, width * 0.38)
	var inner_depth: float = maxf(0.30, depth * 0.30)
	var detail_offset: Vector3 = _get_block_detail_offset(block_name, width, depth, stats)

	map_generator._add_road_segment(layer, "Calcada_%s_Norte" % block_name, Vector3(width * 0.86, 0.026, sidewalk_width), center + Vector3(0.0, 0.035, -depth * 0.36), map_generator.block_sidewalk_material)
	map_generator._add_road_segment(layer, "Calcada_%s_Sul" % block_name, Vector3(width * 0.86, 0.026, sidewalk_width), center + Vector3(0.0, 0.035, depth * 0.36), map_generator.block_sidewalk_material)
	map_generator._add_road_segment(layer, "Calcada_%s_Oeste" % block_name, Vector3(sidewalk_width, 0.026, depth * 0.72), center + Vector3(-width * 0.36, 0.035, 0.0), map_generator.block_sidewalk_material)
	map_generator._add_road_segment(layer, "Calcada_%s_Leste" % block_name, Vector3(sidewalk_width, 0.026, depth * 0.72), center + Vector3(width * 0.36, 0.035, 0.0), map_generator.block_sidewalk_material)
	_add_block_corner_markers(map_generator, layer, block_name, center, width, depth, corner_size)
	_add_block_edge_breaks(map_generator, layer, block_name, center, width, depth, stats)
	_add_block_inner_variation(map_generator, layer, block_name, center + detail_offset, inner_width, inner_depth, stats)

static func _get_block_detail_offset(block_name: String, width: float, depth: float, stats: Dictionary) -> Vector3:
	var cells_x: int = int(stats.get("cells_x", VISUAL_BLOCK_LOT_SPAN))
	var cells_z: int = int(stats.get("cells_z", VISUAL_BLOCK_LOT_SPAN))
	if cells_x == VISUAL_BLOCK_LOT_SPAN and cells_z == VISUAL_BLOCK_LOT_SPAN:
		return Vector3.ZERO
	var roll: int = absi(block_name.hash()) % 4
	var offset_x: float = width * 0.055
	var offset_z: float = depth * 0.055
	match roll:
		0:
			return Vector3(offset_x, 0.0, 0.0)
		1:
			return Vector3(-offset_x, 0.0, offset_z)
		2:
			return Vector3(0.0, 0.0, -offset_z)
	return Vector3(offset_x, 0.0, offset_z)

static func _add_block_edge_breaks(
	map_generator,
	layer: Node3D,
	block_name: String,
	center: Vector3,
	width: float,
	depth: float,
	stats: Dictionary
) -> void:
	var cells_x: int = int(stats.get("cells_x", VISUAL_BLOCK_LOT_SPAN))
	var cells_z: int = int(stats.get("cells_z", VISUAL_BLOCK_LOT_SPAN))
	if cells_x == VISUAL_BLOCK_LOT_SPAN and cells_z == VISUAL_BLOCK_LOT_SPAN:
		return
	var cut_size: float = 0.28
	var roll: int = absi(block_name.hash()) % 4
	var offsets: Array[Vector3] = [
		Vector3(-width * 0.39, 0.066, -depth * 0.39),
		Vector3(width * 0.39, 0.066, -depth * 0.39),
		Vector3(-width * 0.39, 0.066, depth * 0.39),
		Vector3(width * 0.39, 0.066, depth * 0.39)
	]
	for index in range(2):
		var offset: Vector3 = offsets[(roll + index * 2) % offsets.size()]
		map_generator._add_road_segment(
			layer,
			"Recorte_%s_%02d" % [block_name, index + 1],
			Vector3(cut_size, 0.032, cut_size),
			center + offset,
			map_generator.block_sidewalk_material
		)

static func _add_block_corner_markers(
	map_generator,
	layer: Node3D,
	block_name: String,
	center: Vector3,
	width: float,
	depth: float,
	corner_size: float
) -> void:
	var corners: Array[Dictionary] = [
		{"name": "NO", "offset": Vector3(-width * 0.36, 0.060, -depth * 0.36)},
		{"name": "NE", "offset": Vector3(width * 0.36, 0.060, -depth * 0.36)},
		{"name": "SO", "offset": Vector3(-width * 0.36, 0.060, depth * 0.36)},
		{"name": "SE", "offset": Vector3(width * 0.36, 0.060, depth * 0.36)}
	]
	for corner in corners:
		var offset: Vector3 = corner.get("offset", Vector3.ZERO)
		map_generator._add_road_segment(
			layer,
			"Esquina_%s_%s" % [block_name, str(corner.get("name", ""))],
			Vector3(corner_size, 0.030, corner_size),
			center + offset,
			map_generator.block_corner_material
		)

static func _add_block_inner_variation(
	map_generator,
	layer: Node3D,
	block_name: String,
	center: Vector3,
	inner_width: float,
	inner_depth: float,
	stats: Dictionary
) -> void:
	var inner_kind: String = _get_block_inner_kind(block_name, stats)
	match inner_kind:
		"green":
			_add_block_green_core(map_generator, layer, block_name, center, inner_width, inner_depth)
		"patio":
			_add_block_patio_core(map_generator, layer, block_name, center, inner_width, inner_depth)
		"technical":
			_add_block_technical_core(map_generator, layer, block_name, center, inner_width, inner_depth)
		"plaza":
			_add_block_plaza_core(map_generator, layer, block_name, center, inner_width, inner_depth)
		_:
			_add_block_internal_walk_core(map_generator, layer, block_name, center, inner_width, inner_depth)

static func _get_block_inner_kind(block_name: String, stats: Dictionary) -> String:
	var vocation: String = str(stats.get("dominant_vocation", "misto")).to_lower()
	var roll: int = absi(block_name.hash()) % 5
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

static func _add_block_green_core(map_generator, layer: Node3D, block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	map_generator._add_road_segment(layer, "MioloVerde_%s" % block_name, Vector3(inner_width, 0.030, inner_depth), center + Vector3(0.0, 0.055, 0.0), map_generator.block_inner_green_material)
	map_generator._add_road_segment(layer, "CaminhoVerde_%s" % block_name, Vector3(inner_width * 0.86, 0.034, 0.055), center + Vector3(0.0, 0.075, 0.0), map_generator.block_sidewalk_material)

static func _add_block_patio_core(map_generator, layer: Node3D, block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	map_generator._add_road_segment(layer, "MioloPatio_%s" % block_name, Vector3(inner_width, 0.030, inner_depth), center + Vector3(0.0, 0.055, 0.0), map_generator.block_inner_patio_material)
	map_generator._add_road_segment(layer, "FaixaPatio_%s" % block_name, Vector3(inner_width * 0.62, 0.034, 0.060), center + Vector3(0.0, 0.075, -inner_depth * 0.20), map_generator.block_sidewalk_material)

static func _add_block_technical_core(map_generator, layer: Node3D, block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	map_generator._add_road_segment(layer, "MioloTecnico_%s" % block_name, Vector3(inner_width, 0.030, inner_depth), center + Vector3(0.0, 0.055, 0.0), map_generator.block_inner_technical_material)
	map_generator._add_road_segment(layer, "ModuloTecnico_%s_A" % block_name, Vector3(inner_width * 0.28, 0.110, inner_depth * 0.22), center + Vector3(-inner_width * 0.22, 0.115, 0.0), map_generator.block_mixed_material)
	map_generator._add_road_segment(layer, "ModuloTecnico_%s_B" % block_name, Vector3(inner_width * 0.22, 0.080, inner_depth * 0.18), center + Vector3(inner_width * 0.24, 0.100, inner_depth * 0.16), map_generator.block_inner_civic_material)

static func _add_block_plaza_core(map_generator, layer: Node3D, block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	map_generator._add_road_segment(layer, "MioloPraca_%s" % block_name, Vector3(inner_width, 0.030, inner_depth), center + Vector3(0.0, 0.055, 0.0), map_generator.block_inner_plaza_material)
	map_generator._add_road_segment(layer, "JardimPraca_%s" % block_name, Vector3(inner_width * 0.48, 0.038, inner_depth * 0.42), center + Vector3(0.0, 0.078, 0.0), map_generator.block_inner_green_material)
	map_generator._add_road_segment(layer, "EixoPraca_%s" % block_name, Vector3(inner_width * 0.90, 0.040, 0.050), center + Vector3(0.0, 0.090, 0.0), map_generator.block_sidewalk_material)

static func _add_block_internal_walk_core(map_generator, layer: Node3D, block_name: String, center: Vector3, inner_width: float, inner_depth: float) -> void:
	map_generator._add_road_segment(layer, "MioloCaminho_%s" % block_name, Vector3(inner_width * 0.82, 0.030, inner_depth * 0.22), center + Vector3(0.0, 0.055, 0.0), map_generator.block_sidewalk_material)
	map_generator._add_road_segment(layer, "MioloCaminho_%s_Cruz" % block_name, Vector3(inner_width * 0.20, 0.034, inner_depth * 0.82), center + Vector3(0.0, 0.075, 0.0), map_generator.block_sidewalk_material)

static func _collect_block_stats(map_generator, min_grid_x: int, max_grid_x: int, min_grid_z: int, max_grid_z: int) -> Dictionary:
	var stats: Dictionary = {
		"released": 0,
		"focused": 0,
		"vocations": {},
		"dominant_vocation": "misto"
	}
	var lots_snapshot: Dictionary = map_generator.get_map_lots_snapshot()
	for lot_state_value in lots_snapshot.values():
		if typeof(lot_state_value) != TYPE_DICTIONARY:
			continue
		var lot_state: Dictionary = lot_state_value
		var grid_x_value: int = int(lot_state.get("grid_x", 0))
		var grid_z_value: int = int(lot_state.get("grid_z", 0))
		if grid_x_value < min_grid_x or grid_x_value > max_grid_x or grid_z_value < min_grid_z or grid_z_value > max_grid_z:
			continue
		if str(lot_state.get("neighborhood_id", "")) == map_generator.focused_region_id:
			stats["focused"] = int(stats["focused"]) + 1
		if str(lot_state.get("status", "")) != "blocked":
			stats["released"] = int(stats["released"]) + 1
		var vocation: String = str(lot_state.get("regional_vocation", "misto"))
		var vocations: Dictionary = stats["vocations"]
		vocations[vocation] = int(vocations.get(vocation, 0)) + 1
	var best_count: int = -1
	var vocations_result: Dictionary = stats["vocations"]
	for vocation_key in vocations_result.keys():
		var count: int = int(vocations_result.get(vocation_key, 0))
		if count > best_count:
			best_count = count
			stats["dominant_vocation"] = str(vocation_key)
	return stats
