## UrbanTreeLayerBuilder — árvores urbanas procedurais
##
## Cria árvores nas calçadas, miolos de quadra e áreas verdes.
## Segue o padrão dos builders visuais do Módulo 3.
## Visual-only: não cria regra econômica nem estado persistente.

extends RefCounted

const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")

# Distância entre árvores ao longo das calçadas (em grid cells)
const TREE_SPACING := 4
# Recuo da árvore em relação ao centro da rua
const TREE_ROAD_OFFSET := 0.22
# Recuo adicional para manter a árvore fora da faixa de rolamento
const TREE_SIDEWALK_OFFSET := 0.16
# Tamanhos da copa
const CANOPY_SMALL := 0.07
const CANOPY_MEDIUM := 0.10
const CANOPY_LARGE := 0.13
# Altura do tronco
const TRUNK_HEIGHT_SMALL := 0.12
const TRUNK_HEIGHT_MEDIUM := 0.18
const TRUNK_HEIGHT_LARGE := 0.24

# Cores de copa (verde urbano)
const LEAF_GREEN := Color(0.28, 0.52, 0.30, 1.0)
const LEAF_LIGHT := Color(0.38, 0.62, 0.34, 1.0)
const LEAF_DARK := Color(0.20, 0.40, 0.22, 1.0)
const LEAF_AUTUMN := Color(0.60, 0.48, 0.22, 1.0)

const TRUNK_COLOR := Color(0.34, 0.24, 0.14, 1.0)
const TRUNK_DARK := Color(0.22, 0.16, 0.10, 1.0)


static func create(map_generator) -> Node3D:
	var layer := Node3D.new()
	layer.name = "UrbanTreeLayer"

	var step: float = map_generator.lot_size + map_generator.lot_gap
	var offset_x: float = (map_generator.grid_width - 1) * step / 2.0
	var offset_z: float = (map_generator.grid_depth - 1) * step / 2.0
	var region_bounds: Dictionary = map_generator._collect_region_bounds()

	for region_id: String in region_bounds.keys():
		var bounds: Dictionary = region_bounds[region_id]
		if not map_generator._region_has_detailed_lots(bounds):
			continue

		var min_grid_x: int = int(bounds.get("min_grid_x", 0))
		var max_grid_x: int = int(bounds.get("max_grid_x", 0))
		var min_grid_z: int = int(bounds.get("min_grid_z", 0))
		var max_grid_z: int = int(bounds.get("max_grid_z", 0))
		var span_x: int = max_grid_x - min_grid_x + 1
		var span_z: int = max_grid_z - min_grid_z + 1
		var region_seed: int = absi(region_id.hash())

		# Árvores nas calçadas ao longo de ruas no eixo X (laterais norte/sul)
		_add_sidewalk_trees_east_west(
			map_generator, layer, step, offset_x, offset_z,
			min_grid_x, max_grid_x, min_grid_z, max_grid_z,
			region_seed
		)

		# Árvores nas calçadas ao longo de ruas no eixo Z (laterais leste/oeste)
		_add_sidewalk_trees_north_south(
			map_generator, layer, step, offset_x, offset_z,
			min_grid_x, max_grid_x, min_grid_z, max_grid_z,
			region_seed
		)

		# Árvores no miolo das quadras
		_add_block_inner_trees(
			map_generator, layer, step, offset_x, offset_z,
			min_grid_x, max_grid_x, min_grid_z, max_grid_z,
			region_seed
		)

	return layer


static func _add_sidewalk_trees_east_west(
	map_generator, layer: Node3D,
	step: float, offset_x: float, offset_z: float,
	min_grid_x: int, max_grid_x: int,
	min_grid_z: int, max_grid_z: int,
	region_seed: int
) -> void:
	# Ruas no eixo X (correm na direção L-O): obtém os boundaries X
	var x_boundaries: Array[int] = _collect_x_road_boundaries(
		map_generator, region_seed, min_grid_x, max_grid_x
	)
	var span_z: float = (float(max_grid_z) - float(min_grid_z) + 1.0) * step

	for boundary_x in x_boundaries:
		var pos_x: float = (float(boundary_x) - 0.5) * step - offset_x
		var tree_seed: int = absi(region_seed * 7 + boundary_x * 13)

		# Árvores no lado oeste da rua
		var x_west: float = pos_x - TREE_SIDEWALK_OFFSET
		var z_start_north: float = float(min_grid_z) * step - offset_z - step * 0.3
		var z_end_north: float = float(max_grid_z) * step - offset_z + step * 0.3
		var count_north: int = maxi(1, int(floor(span_z / (step * float(TREE_SPACING)))))

		for i in range(count_north):
			var t: float = (float(i) + 0.5) / float(count_north)
			var pos_z: float = lerpf(z_start_north, z_end_north, t)
			var rng_seed: int = absi(tree_seed * 31 + i * 17)
			var skip: bool = (rng_seed % 7) == 0  # 1 em 7 não tem árvore
			if skip:
				continue
			_add_single_tree(map_generator, layer, Vector3(x_west, 0.05, pos_z), rng_seed)

		# Árvores no lado leste da rua
		var x_east: float = pos_x + TREE_SIDEWALK_OFFSET
		var z_start_south: float = float(max_grid_z) * step - offset_z + step * 0.3
		var z_end_south: float = float(min_grid_z) * step - offset_z - step * 0.3
		var count_south: int = count_north

		for i in range(count_south):
			var t: float = (float(i) + 0.5) / float(count_south)
			var pos_z: float = lerpf(z_start_south, z_end_south, t)
			var rng_seed: int = absi(tree_seed * 37 + i * 23 + 5)
			var skip: bool = (rng_seed % 7) == 0
			if skip:
				continue
			_add_single_tree(map_generator, layer, Vector3(x_east, 0.05, pos_z), rng_seed)


static func _add_sidewalk_trees_north_south(
	map_generator, layer: Node3D,
	step: float, offset_x: float, offset_z: float,
	min_grid_x: int, max_grid_x: int,
	min_grid_z: int, max_grid_z: int,
	region_seed: int
) -> void:
	# Ruas no eixo Z (correm na direção N-S): obtém os boundaries Z
	var z_boundaries: Array[int] = _collect_z_road_boundaries(
		map_generator, region_seed, min_grid_z, max_grid_z
	)
	var span_x: float = (float(max_grid_x) - float(min_grid_x) + 1.0) * step

	for boundary_z in z_boundaries:
		var pos_z: float = (float(boundary_z) - 0.5) * step - offset_z
		var tree_seed: int = absi(region_seed * 11 + boundary_z * 19)

		# Árvores no lado norte da rua
		var z_north: float = pos_z - TREE_SIDEWALK_OFFSET
		var x_start_west: float = float(min_grid_x) * step - offset_x - step * 0.3
		var x_end_west: float = float(max_grid_x) * step - offset_x + step * 0.3
		var count_west: int = maxi(1, int(floor(span_x / (step * float(TREE_SPACING)))))

		for i in range(count_west):
			var t: float = (float(i) + 0.5) / float(count_west)
			var pos_x: float = lerpf(x_start_west, x_end_west, t)
			var rng_seed: int = absi(tree_seed * 41 + i * 29)
			var skip: bool = (rng_seed % 7) == 0
			if skip:
				continue
			_add_single_tree(map_generator, layer, Vector3(pos_x, 0.05, z_north), rng_seed)

		# Árvores no lado sul da rua
		var z_south: float = pos_z + TREE_SIDEWALK_OFFSET
		var x_start_east: float = float(max_grid_x) * step - offset_x + step * 0.3
		var x_end_east: float = float(min_grid_x) * step - offset_x - step * 0.3
		var count_east: int = count_west

		for i in range(count_east):
			var t: float = (float(i) + 0.5) / float(count_east)
			var pos_x: float = lerpf(x_start_east, x_end_east, t)
			var rng_seed: int = absi(tree_seed * 43 + i * 53 + 7)
			var skip: bool = (rng_seed % 7) == 0
			if skip:
				continue
			_add_single_tree(map_generator, layer, Vector3(pos_x, 0.05, z_south), rng_seed)


static func _add_block_inner_trees(
	map_generator, layer: Node3D,
	step: float, offset_x: float, offset_z: float,
	min_grid_x: int, max_grid_x: int,
	min_grid_z: int, max_grid_z: int,
	region_seed: int
) -> void:
	# Planta árvores no centro aproximado de cada quadra (a cada ~TREE_SPACING células)
	var block_step: int = TREE_SPACING
	for gx in range(min_grid_x, max_grid_x + 1, block_step):
		for gz in range(min_grid_z, max_grid_z + 1, block_step):
			var rng_seed: int = absi(region_seed * 59 + gx * 61 + gz * 67)
			var skip: bool = (rng_seed % 5) == 0  # 1 em 5 quadras sem árvore
			if skip:
				continue

			var cx: float = (float(gx) + float(block_step) * 0.5) * step - offset_x
			var cz: float = (float(gz) + float(block_step) * 0.5) * step - offset_z

			# Pequeno deslocamento pseudoaleatório
			cx += (float(rng_seed % 7) - 3.0) * 0.04
			cz += (float((rng_seed / 7) % 7) - 3.0) * 0.04

			_add_single_tree(map_generator, layer, Vector3(cx, 0.05, cz), rng_seed, true)


static func _add_single_tree(
	map_generator, layer: Node3D,
	position: Vector3, seed_value: int,
	force_large: bool = false
) -> void:
	var tree := Node3D.new()
	tree.name = "Tree_%d_%d" % [int(position.x * 100.0), int(position.z * 100.0)]
	tree.position = position

	# Define porte da árvore
	var size_roll: int = seed_value % 10
	var canopy_radius: float
	var trunk_height: float
	var leaf_color: Color

	if force_large or size_roll < 4:
		canopy_radius = CANOPY_MEDIUM
		trunk_height = TRUNK_HEIGHT_MEDIUM
	elif size_roll < 7:
		canopy_radius = CANOPY_LARGE
		trunk_height = TRUNK_HEIGHT_LARGE
	else:
		canopy_radius = CANOPY_SMALL
		trunk_height = TRUNK_HEIGHT_SMALL

	# Cor da copa
	var color_roll: int = (seed_value / 10) % 10
	match color_roll:
		0, 1, 2:
			leaf_color = LEAF_GREEN
		3, 4:
			leaf_color = LEAF_LIGHT
		5, 6:
			leaf_color = LEAF_DARK
		7:
			leaf_color = LEAF_AUTUMN
		_:
			leaf_color = LEAF_GREEN

	var trunk_color := TRUNK_COLOR if (seed_value % 3) != 0 else TRUNK_DARK

	# Tronco
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.012
	trunk_mesh.bottom_radius = 0.015
	trunk_mesh.height = trunk_height

	var trunk_instance := MeshInstance3D.new()
	trunk_instance.name = "Trunk"
	trunk_instance.mesh = trunk_mesh
	trunk_instance.position = Vector3(0.0, trunk_height * 0.5, 0.0)
	trunk_instance.material_override = _make_tree_material(trunk_color)
	trunk_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	tree.add_child(trunk_instance)

	# Copa
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = canopy_radius
	canopy_mesh.height = canopy_radius * 1.6

	var canopy_instance := MeshInstance3D.new()
	canopy_instance.name = "Canopy"
	canopy_instance.mesh = canopy_mesh
	canopy_instance.position = Vector3(0.0, trunk_height + canopy_radius * 0.6, 0.0)
	canopy_instance.material_override = _make_tree_material(leaf_color)
	canopy_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	tree.add_child(canopy_instance)

	layer.add_child(tree)


static func _make_tree_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.75
	return mat


static func _collect_x_road_boundaries(
	map_generator, region_seed: int, min_grid_x: int, max_grid_x: int
) -> Array[int]:
	var boundaries: Array[int] = []
	# Percímetro
	boundaries.append(min_grid_x)
	boundaries.append(max_grid_x + 1)
	# Ruas locais
	var span: int = max_grid_x - min_grid_x + 1
	if span > RoadLayerBuilder.LOCAL_STREET_INTERVAL:
		var pattern: Array[int] = RoadLayerBuilder._get_local_road_interval_pattern(
			str(region_seed), "x"
		)
		var boundary: int = min_grid_x + RoadLayerBuilder.LOCAL_STREET_INTERVAL
		var pattern_index: int = 0
		while boundary <= max_grid_x:
			boundaries.append(boundary)
			var interval: int = pattern[pattern_index % pattern.size()]
			boundary += interval
			pattern_index += 1
	# Avenidas centrais (meio do grid)
	var mid_x: int = map_generator.grid_width / 2
	if mid_x > min_grid_x and mid_x < max_grid_x and not boundaries.has(mid_x):
		boundaries.append(mid_x)
	boundaries.sort()
	return boundaries


static func _collect_z_road_boundaries(
	map_generator, region_seed: int, min_grid_z: int, max_grid_z: int
) -> Array[int]:
	var boundaries: Array[int] = []
	boundaries.append(min_grid_z)
	boundaries.append(max_grid_z + 1)
	var span: int = max_grid_z - min_grid_z + 1
	if span > RoadLayerBuilder.LOCAL_STREET_INTERVAL:
		var pattern: Array[int] = RoadLayerBuilder._get_local_road_interval_pattern(
			str(region_seed), "z"
		)
		var boundary: int = min_grid_z + RoadLayerBuilder.LOCAL_STREET_INTERVAL
		var pattern_index: int = 0
		while boundary <= max_grid_z:
			boundaries.append(boundary)
			var interval: int = pattern[pattern_index % pattern.size()]
			boundary += interval
			pattern_index += 1
	var mid_z: int = map_generator.grid_depth / 2
	if mid_z > min_grid_z and mid_z < max_grid_z and not boundaries.has(mid_z):
		boundaries.append(mid_z)
	boundaries.sort()
	return boundaries
