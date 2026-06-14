extends RefCounted

const LOCAL_STREET_INTERVAL := 2

static func create(map_generator) -> Node3D:
	var layer: Node3D = Node3D.new()
	layer.name = "RoadLayer"

	_add_local_street_grid(map_generator, layer)
	_add_main_avenues(map_generator, layer)
	_add_special_region_roads(map_generator, layer)
	return layer

static func _add_local_street_grid(map_generator, parent: Node3D) -> void:
	var step: float = map_generator.lot_size + map_generator.lot_gap
	var offset_x: float = (map_generator.grid_width - 1) * step / 2.0
	var offset_z: float = (map_generator.grid_depth - 1) * step / 2.0
	var road_width: float = maxf(0.22, map_generator.lot_gap * 2.75)
	var region_bounds: Dictionary = map_generator._collect_region_bounds()

	for region_id: String in region_bounds.keys():
		var bounds: Dictionary = region_bounds[region_id]
		if not map_generator._region_has_detailed_lots(bounds):
			continue
		var min_grid_x: int = int(bounds.get("min_grid_x", 0))
		var max_grid_x: int = int(bounds.get("max_grid_x", 0))
		var min_grid_z: int = int(bounds.get("min_grid_z", 0))
		var max_grid_z: int = int(bounds.get("max_grid_z", 0))
		var min_x: float = float(min_grid_x) * step - offset_x - map_generator.lot_size * 0.5
		var max_x: float = float(max_grid_x) * step - offset_x + map_generator.lot_size * 0.5
		var min_z: float = float(min_grid_z) * step - offset_z - map_generator.lot_size * 0.5
		var max_z: float = float(max_grid_z) * step - offset_z + map_generator.lot_size * 0.5
		var span_x: float = max_x - min_x
		var span_z: float = max_z - min_z
		var center_x: float = (min_x + max_x) * 0.5
		var center_z: float = (min_z + max_z) * 0.5

		_add_region_perimeter_roads(map_generator, parent, region_id, min_x, max_x, min_z, max_z, road_width)

		var vertical_boundaries: Array[int] = _get_local_road_boundaries(region_id, min_grid_x, max_grid_x, "x")
		for x: int in vertical_boundaries:
			var pos_x: float = (float(x) - 0.5) * step - offset_x
			_add_local_road_with_sidewalks(
				map_generator,
				parent,
				"Rua_Local_%s_X_%02d" % [region_id, x],
				Vector3(road_width, 0.050, span_z),
				Vector3(pos_x, 0.03, center_z),
				false
			)

		var horizontal_boundaries: Array[int] = _get_local_road_boundaries(region_id, min_grid_z, max_grid_z, "z")
		for z: int in horizontal_boundaries:
			var pos_z: float = (float(z) - 0.5) * step - offset_z
			_add_local_road_with_sidewalks(
				map_generator,
				parent,
				"Rua_Local_%s_Z_%02d" % [region_id, z],
				Vector3(span_x, 0.050, road_width),
				Vector3(center_x, 0.03, pos_z),
				true
			)

static func _get_local_road_boundaries(region_id: String, min_grid: int, max_grid: int, axis: String) -> Array[int]:
	var result: Array[int] = []
	var span: int = max_grid - min_grid + 1
	if span <= LOCAL_STREET_INTERVAL:
		return result
	var pattern: Array[int] = _get_local_road_interval_pattern(region_id, axis)
	var boundary: int = min_grid + LOCAL_STREET_INTERVAL
	var pattern_index: int = 0
	while boundary <= max_grid:
		result.append(boundary)
		var interval: int = pattern[pattern_index % pattern.size()]
		boundary += interval
		pattern_index += 1
	return result

static func _get_local_road_interval_pattern(region_id: String, axis: String) -> Array[int]:
	var roll: int = absi(("%s:%s" % [region_id, axis]).hash()) % 3
	if axis == "x":
		match roll:
			0:
				return [3, 2, 2]
			1:
				return [2, 3, 2]
		return [2, 2, 3]
	match roll:
		0:
			return [2, 3, 2]
		1:
			return [3, 2, 2]
	return [2, 2, 3]

static func _add_region_perimeter_roads(
	map_generator,
	parent: Node3D,
	region_id: String,
	min_x: float,
	max_x: float,
	min_z: float,
	max_z: float,
	road_width: float
) -> void:
	var span_x: float = max_x - min_x
	var span_z: float = max_z - min_z
	var center_x: float = (min_x + max_x) * 0.5
	var center_z: float = (min_z + max_z) * 0.5
	var perimeter_width: float = road_width * 1.15
	var outside_offset: float = perimeter_width * 1.45
	var road_extent_x: float = span_x + perimeter_width * 2.0
	var road_extent_z: float = span_z + perimeter_width * 2.0

	_add_local_road_with_sidewalks(
		map_generator,
		parent,
		"Rua_Perimetral_%s_Norte" % region_id,
		Vector3(road_extent_x, 0.052, perimeter_width),
		Vector3(center_x, 0.035, min_z - outside_offset),
		true
	)
	_add_local_road_with_sidewalks(
		map_generator,
		parent,
		"Rua_Perimetral_%s_Sul" % region_id,
		Vector3(road_extent_x, 0.052, perimeter_width),
		Vector3(center_x, 0.035, max_z + outside_offset),
		true
	)
	_add_local_road_with_sidewalks(
		map_generator,
		parent,
		"Rua_Perimetral_%s_Oeste" % region_id,
		Vector3(perimeter_width, 0.052, road_extent_z),
		Vector3(min_x - outside_offset, 0.035, center_z),
		false
	)
	_add_local_road_with_sidewalks(
		map_generator,
		parent,
		"Rua_Perimetral_%s_Leste" % region_id,
		Vector3(perimeter_width, 0.052, road_extent_z),
		Vector3(max_x + outside_offset, 0.035, center_z),
		false
	)

static func _add_main_avenues(map_generator, parent: Node3D) -> void:
	var step: float = map_generator.lot_size + map_generator.lot_gap
	var offset_x: float = (map_generator.grid_width - 1) * step / 2.0
	var offset_z: float = (map_generator.grid_depth - 1) * step / 2.0
	var span_x: float = map_generator.grid_width * step
	var span_z: float = map_generator.grid_depth * step
	var avenue_width: float = maxf(0.20, map_generator.lot_gap * 2.3)
	var center_x: float = (float(map_generator.grid_width) * 0.5 - 0.5) * step - offset_x
	var center_z: float = (float(map_generator.grid_depth) * 0.5 - 0.5) * step - offset_z

	_add_hierarchical_road_segment(
		map_generator,
		parent,
		"Avenida_Central_Norte_Sul",
		Vector3(avenue_width, 0.045, span_z),
		Vector3(center_x, 0.028, 0.0),
		map_generator.road_avenue_material,
		false
	)
	_add_hierarchical_road_segment(
		map_generator,
		parent,
		"Avenida_Imperial_Leste_Oeste",
		Vector3(span_x, 0.045, avenue_width),
		Vector3(0.0, 0.028, center_z),
		map_generator.road_avenue_material,
		true
	)

static func _add_special_region_roads(map_generator, parent: Node3D) -> void:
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
		var from_region: String = str(route.get("from", ""))
		var to_region: String = str(route.get("to", ""))
		if not map_generator.has_region(from_region) or not map_generator.has_region(to_region):
			continue
		var start: Vector3 = map_generator.get_region_center(from_region)
		var end: Vector3 = map_generator.get_region_center(to_region)
		var road_type: String = str(route.get("type", "rua_simples"))
		var state: String = map_generator.get_region_expansion_visual_state(to_region)
		var material: StandardMaterial3D = _get_road_material(map_generator, road_type, state)
		var width: float = _get_road_width(road_type)
		_add_road_connector(map_generator, parent, str(route.get("name", "Road")), start, end, width, material)

static func _add_local_road_with_sidewalks(
	map_generator,
	parent: Node3D,
	road_name: String,
	size: Vector3,
	position_value: Vector3,
	horizontal: bool
) -> void:
	map_generator._add_road_segment(parent, road_name, size, position_value, map_generator.road_local_material)

	var sidewalk_size: Vector3 = size
	var sidewalk_offset: float = 0.0
	if horizontal:
		sidewalk_size.z = 0.075
		sidewalk_size.y = 0.035
		sidewalk_offset = maxf(0.11, size.z * 0.78)
		map_generator._add_road_segment(
			parent,
			"%s_Calcada_Norte" % road_name,
			sidewalk_size,
			position_value + Vector3(0.0, 0.018, -sidewalk_offset),
			map_generator.block_sidewalk_material
		)
		map_generator._add_road_segment(
			parent,
			"%s_Calcada_Sul" % road_name,
			sidewalk_size,
			position_value + Vector3(0.0, 0.018, sidewalk_offset),
			map_generator.block_sidewalk_material
		)
	else:
		sidewalk_size.x = 0.075
		sidewalk_size.y = 0.035
		sidewalk_offset = maxf(0.11, size.x * 0.78)
		map_generator._add_road_segment(
			parent,
			"%s_Calcada_Oeste" % road_name,
			sidewalk_size,
			position_value + Vector3(-sidewalk_offset, 0.018, 0.0),
			map_generator.block_sidewalk_material
		)
		map_generator._add_road_segment(
			parent,
			"%s_Calcada_Leste" % road_name,
			sidewalk_size,
			position_value + Vector3(sidewalk_offset, 0.018, 0.0),
			map_generator.block_sidewalk_material
		)

static func _add_road_connector(
	map_generator,
	parent: Node3D,
	road_name: String,
	start: Vector3,
	end: Vector3,
	width: float,
	material: StandardMaterial3D
) -> void:
	var delta: Vector3 = end - start
	var length: float = Vector2(delta.x, delta.z).length()
	if length <= 0.01:
		return
	var center: Vector3 = (start + end) * 0.5
	center.y = 0.028
	var rotation_y: float = atan2(delta.x, delta.z)
	_add_hierarchical_road_segment(map_generator, parent, road_name, Vector3(width, 0.055, length), center, material, false, rotation_y)

static func _add_hierarchical_road_segment(
	map_generator,
	parent: Node3D,
	road_name: String,
	size: Vector3,
	position_value: Vector3,
	material: StandardMaterial3D,
	horizontal: bool = false,
	rotation_y: float = 0.0
) -> void:
	map_generator._add_road_segment(parent, road_name, size, position_value, material, rotation_y)

	var edge_size: Vector3 = size
	var marking_size: Vector3 = size
	var edge_offset: float = maxf(0.012, minf(size.x, size.z) * 0.40)
	var side_axis: Vector3 = Vector3(cos(rotation_y), 0.0, -sin(rotation_y))
	if horizontal:
		side_axis = Vector3(sin(rotation_y), 0.0, cos(rotation_y))
		edge_size.z = maxf(0.016, size.z * 0.06)
		marking_size.z = maxf(0.016, size.z * 0.05)
		map_generator._add_road_segment(parent, "%s_Borda_Norte" % road_name, edge_size, position_value - side_axis * edge_offset + Vector3(0.0, 0.012, 0.0), map_generator.road_edge_material, rotation_y)
		map_generator._add_road_segment(parent, "%s_Borda_Sul" % road_name, edge_size, position_value + side_axis * edge_offset + Vector3(0.0, 0.012, 0.0), map_generator.road_edge_material, rotation_y)
	else:
		edge_size.x = maxf(0.016, size.x * 0.06)
		marking_size.x = maxf(0.016, size.x * 0.05)
		map_generator._add_road_segment(parent, "%s_Borda_Oeste" % road_name, edge_size, position_value - side_axis * edge_offset + Vector3(0.0, 0.012, 0.0), map_generator.road_edge_material, rotation_y)
		map_generator._add_road_segment(parent, "%s_Borda_Leste" % road_name, edge_size, position_value + side_axis * edge_offset + Vector3(0.0, 0.012, 0.0), map_generator.road_edge_material, rotation_y)
	map_generator._add_road_segment(
		parent,
		"%s_Faixa_Central" % road_name,
		marking_size,
		position_value + Vector3(0.0, 0.018, 0.0),
		map_generator.road_marking_material,
		rotation_y
	)

static func _get_road_material(map_generator, road_type: String, expansion_state: String) -> StandardMaterial3D:
	if expansion_state == "blocked" or expansion_state == "preview":
		return map_generator.road_inactive_material
	if expansion_state == "project_active" or expansion_state == "project_available":
		return map_generator.road_project_material
	match road_type:
		"avenida":
			return map_generator.road_avenue_material
		"estrada_costeira":
			return map_generator.road_coastal_material
		"ponte_acesso":
			return map_generator.road_bridge_material
		"corredor_logistico":
			return map_generator.road_logistics_material
		"via_portuaria":
			return map_generator.road_port_material
	return map_generator.road_local_material

static func _get_road_width(road_type: String) -> float:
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
