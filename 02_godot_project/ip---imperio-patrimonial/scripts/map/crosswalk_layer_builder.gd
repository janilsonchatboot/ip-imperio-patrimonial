## CrosswalkLayerBuilder — faixas de pedestres nos cruzamentos
##
## Adiciona faixas zebradas nas interseções de ruas locais, avenidas
## e vias perimetrais. Visual-only, sem regra econômica.

extends RefCounted

const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")

# Número de faixas por cruzamento
const STRIPES_PER_CROSSWALK := 5
# Espaçamento entre faixas
const STRIPE_GAP := 0.025
# Largura de cada faixa
const STRIPE_WIDTH := 0.040
# Comprimento de cada faixa
const STRIPE_LENGTH := 0.18
# Altura (bem fina para ficar sobre o asfalto)
const STRIPE_HEIGHT := 0.008


static func create(map_generator) -> Node3D:
	var layer := Node3D.new()
	layer.name = "CrosswalkLayer"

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
		var region_seed: int = absi(region_id.hash())

		# Obtém todas as posições de ruas (boundaries) na região
		var x_roads: Array[int] = _collect_x_road_boundaries(
			map_generator, region_seed, min_grid_x, max_grid_x
		)
		var z_roads: Array[int] = _collect_z_road_boundaries(
			map_generator, region_seed, min_grid_z, max_grid_z
		)

		# Para cada par de ruas que se cruzam, adiciona faixas
		for bx in x_roads:
			var pos_x: float = (float(bx) - 0.5) * step - offset_x
			for bz in z_roads:
				var pos_z: float = (float(bz) - 0.5) * step - offset_z
				var seed: int = absi(region_seed * 3 + bx * 7 + bz * 11)

				# Pula algumas interseções aleatoriamente
				if (seed % 5) == 0:
					continue

				_add_crosswalk_at_intersection(
					map_generator, layer,
					Vector3(pos_x, 0.27, pos_z),
					bx, bz, seed
				)

	return layer


static func _add_crosswalk_at_intersection(
	map_generator, layer: Node3D,
	center: Vector3, bx: int, bz: int, seed: int
) -> void:
	# Decide orientação baseado no seed: maioria no eixo Z (atravessando a rua X)
	var orient_z: bool = (seed % 3) != 0
	var stripe_step: float = STRIPE_WIDTH + STRIPE_GAP
	var total_span: float = float(STRIPES_PER_CROSSWALK) * stripe_step
	var start_offset: float = -total_span * 0.5 + STRIPE_WIDTH * 0.5

	for i in range(STRIPES_PER_CROSSWALK):
		var offset: float = start_offset + float(i) * stripe_step
		var stripe_name := "Crosswalk_%d_%d_S%d" % [bx, bz, i]
		var size: Vector3
		var pos: Vector3

		if orient_z:
			# Faixas paralelas ao eixo Z (atravessa rua no eixo X)
			size = Vector3(STRIPE_LENGTH, STRIPE_HEIGHT, STRIPE_WIDTH)
			pos = Vector3(center.x + offset * 0.0, center.y, center.z + offset)
		else:
			# Faixas paralelas ao eixo X (atravessa rua no eixo Z)
			size = Vector3(STRIPE_WIDTH, STRIPE_HEIGHT, STRIPE_LENGTH)
			pos = Vector3(center.x + offset, center.y, center.z + offset * 0.0)

		map_generator._add_road_segment(
			layer, stripe_name, size, pos,
			map_generator.road_marking_material
		)


static func _collect_x_road_boundaries(
	map_generator, region_seed: int, min_grid_x: int, max_grid_x: int
) -> Array[int]:
	var boundaries: Array[int] = []
	# Perímetro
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
	# Avenidas centrais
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
