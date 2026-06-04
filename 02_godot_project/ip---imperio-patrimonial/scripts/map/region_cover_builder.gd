extends RefCounted


static func create(map_generator) -> Node3D:
	var layer := Node3D.new()
	layer.name = "RegionCovers"

	var region_bounds: Dictionary = map_generator._collect_region_bounds()
	for region_id: String in region_bounds.keys():
		var bounds: Dictionary = region_bounds[region_id]
		if map_generator._region_has_detailed_lots(bounds):
			continue
		_add_region_cover(map_generator, layer, region_id, bounds)
	return layer


static func _add_region_cover(map_generator, parent: Node3D, region_id: String, bounds: Dictionary) -> void:
	var min_x: float = float(bounds.get("min_x", 0.0)) - map_generator.lot_size * 0.54
	var max_x: float = float(bounds.get("max_x", 0.0)) + map_generator.lot_size * 0.54
	var min_z: float = float(bounds.get("min_z", 0.0)) - map_generator.lot_size * 0.54
	var max_z: float = float(bounds.get("max_z", 0.0)) + map_generator.lot_size * 0.54
	var center_x: float = (min_x + max_x) * 0.5
	var center_z: float = (min_z + max_z) * 0.5
	var width: float = max_x - min_x
	var depth: float = max_z - min_z

	map_generator._add_road_segment(
		parent,
		"Cover_%s" % region_id,
		Vector3(width, 0.06, depth),
		Vector3(center_x, 0.23, center_z),
		map_generator.region_cover_material
	)
