## TrafficLightLayerBuilder — semáforos nos cruzamentos principais
##
## Adiciona postes de semáforo nos cruzamentos de avenidas com ruas
## locais e nos cruzamentos de avenidas entre si.
## Visual-only, sem estado persistente nem regra econômica.

extends RefCounted

const RoadLayerBuilder := preload("res://scripts/map/road_layer_builder.gd")

# Altura do poste
const POLE_HEIGHT := 0.32
# Raio do poste
const POLE_RADIUS := 0.012
# Tamanho da caixa do semáforo
const BOX_WIDTH := 0.05
const BOX_HEIGHT := 0.10
const BOX_DEPTH := 0.04
# Raio de cada luz
const LIGHT_RADIUS := 0.012
# Espaçamento vertical entre as luzes
const LIGHT_SPACING := 0.028

const POLE_COLOR := Color(0.16, 0.17, 0.18, 1.0)
const HOUSING_COLOR := Color(0.22, 0.22, 0.24, 1.0)
const LIGHT_RED := Color(1.0, 0.18, 0.12, 1.0)
const LIGHT_YELLOW := Color(1.0, 0.82, 0.12, 1.0)
const LIGHT_GREEN := Color(0.18, 0.85, 0.30, 1.0)
const LIGHT_OFF := Color(0.10, 0.10, 0.10, 1.0)


static func create(map_generator) -> Node3D:
	var layer := Node3D.new()
	layer.name = "TrafficLightLayer"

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

		var x_roads: Array[int] = _collect_x_road_boundaries(
			map_generator, region_seed, min_grid_x, max_grid_x
		)
		var z_roads: Array[int] = _collect_z_road_boundaries(
			map_generator, region_seed, min_grid_z, max_grid_z
		)

		# Semáforos apenas em cruzamentos que envolvem avenida
		var mid_x: int = map_generator.grid_width / 2
		var mid_z: int = map_generator.grid_depth / 2
		var major_x: Array[int] = []
		var major_z: Array[int] = []
		for bx in x_roads:
			if bx == mid_x or absi(bx - mid_x) <= 2:
				major_x.append(bx)
		for bz in z_roads:
			if bz == mid_z or absi(bz - mid_z) <= 2:
				major_z.append(bz)

		if major_x.is_empty():
			major_x = [x_roads[0], x_roads[-1]]
		if major_z.is_empty():
			major_z = [z_roads[0], z_roads[-1]]

		# Coloca semáforos nos cruzamentos de vias importantes
		for bx in major_x:
			var pos_x: float = (float(bx) - 0.5) * step - offset_x
			for bz in major_z:
				var pos_z: float = (float(bz) - 0.5) * step - offset_z
				var seed: int = absi(region_seed * 5 + bx * 17 + bz * 23)

				if (seed % 4) == 0:
					continue

				var on_state: int = seed % 3
				var offset_corner: Vector3 = _get_corner_offset(bx, bz, seed, step)
				var corner_pos: Vector3 = Vector3(pos_x, 0.05, pos_z) + offset_corner

				_add_traffic_light(
					map_generator, layer,
					corner_pos, seed, on_state
				)

	return layer


static func _get_corner_offset(bx: int, bz: int, seed: int, step: float) -> Vector3:
	var dir_x: float = 1.0 if (seed % 2) == 0 else -1.0
	var dir_z: float = 1.0 if ((seed / 2) % 2) == 0 else -1.0
	return Vector3(dir_x * step * 0.22, 0.0, dir_z * step * 0.22)


static func _add_traffic_light(
	map_generator, layer: Node3D,
	position: Vector3, seed: int, on_state: int
) -> void:
	var light_root := Node3D.new()
	light_root.name = "TrafficLight_%d_%d" % [int(position.x * 100.0), int(position.z * 100.0)]
	light_root.position = position

	# Poste
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = POLE_RADIUS * 0.7
	pole_mesh.bottom_radius = POLE_RADIUS
	pole_mesh.height = POLE_HEIGHT

	var pole_instance := MeshInstance3D.new()
	pole_instance.name = "Pole"
	pole_instance.mesh = pole_mesh
	pole_instance.position = Vector3(0.0, POLE_HEIGHT * 0.5, 0.0)
	pole_instance.material_override = _make_tl_material(POLE_COLOR, 0.0)
	pole_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	light_root.add_child(pole_instance)

	# Caixa do semáforo
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(BOX_WIDTH, BOX_HEIGHT, BOX_DEPTH)

	var box_instance := MeshInstance3D.new()
	box_instance.name = "Housing"
	box_instance.mesh = box_mesh
	box_instance.position = Vector3(0.0, POLE_HEIGHT, 0.0)
	box_instance.material_override = _make_tl_material(HOUSING_COLOR, 0.0)
	light_root.add_child(box_instance)

	# Três luzes (R, A, V)
	var light_y_start: float = POLE_HEIGHT + BOX_HEIGHT * 0.5 - LIGHT_SPACING
	var colors: Array[Color] = [LIGHT_RED, LIGHT_YELLOW, LIGHT_GREEN]
	var light_names: Array[String] = ["Red", "Yellow", "Green"]

	for i in range(3):
		var light_mesh := SphereMesh.new()
		light_mesh.radius = LIGHT_RADIUS
		light_mesh.height = LIGHT_RADIUS * 2.0

		var light_instance := MeshInstance3D.new()
		light_instance.name = "Light_%s" % light_names[i]
		light_instance.mesh = light_mesh
		light_instance.position = Vector3(0.0, light_y_start - float(i) * LIGHT_SPACING, BOX_DEPTH * 0.5 + 0.001)

		var is_on: bool = (on_state == i)
		var mat := _make_tl_material(colors[i] if is_on else LIGHT_OFF, 0.25 if is_on else 0.0)
		if is_on:
			mat.emission_enabled = true
			mat.emission = colors[i]
			mat.emission_energy_multiplier = 0.35
		light_instance.material_override = mat
		light_root.add_child(light_instance)

	# Braço (pequena extensão horizontal)
	var arm_mesh := CylinderMesh.new()
	arm_mesh.top_radius = POLE_RADIUS * 0.5
	arm_mesh.bottom_radius = POLE_RADIUS * 0.5
	arm_mesh.height = BOX_WIDTH * 0.8

	var arm_instance := MeshInstance3D.new()
	arm_instance.name = "Arm"
	arm_instance.mesh = arm_mesh
	var arm_dir: float = 1.0 if (seed % 2) == 0 else -1.0
	arm_instance.position = Vector3(arm_dir * BOX_WIDTH * 0.4, POLE_HEIGHT - 0.02, 0.0)
	arm_instance.rotation.z = 1.5708
	arm_instance.material_override = _make_tl_material(POLE_COLOR, 0.0)
	light_root.add_child(arm_instance)

	layer.add_child(light_root)


static func _make_tl_material(color: Color, emission: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.55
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
