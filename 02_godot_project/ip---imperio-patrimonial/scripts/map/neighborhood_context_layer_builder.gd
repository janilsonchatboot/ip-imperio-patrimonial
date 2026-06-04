extends RefCounted


static func create(map_generator) -> Node3D:
	var layer: Node3D = Node3D.new()
	layer.name = "NeighborhoodContextLayer"

	var region_id: String = map_generator._get_context_region_id()
	if region_id.is_empty():
		return layer

	var bounds_by_region: Dictionary = map_generator._collect_region_bounds()
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
	if bounds.is_empty():
		return layer

	var center: Vector3 = map_generator.get_region_center(region_id)
	var label: Label3D = map_generator._add_map_callout(
		layer,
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
	return layer


static func _get_context_region_progress_text(bounds: Dictionary) -> String:
	var released: int = int(bounds.get("available", 0)) + int(bounds.get("owned", 0))
	var total: int = int(bounds.get("total", 0))
	if total <= 0:
		return "sem lotes"
	var percent: int = int(round(float(released) / float(total) * 100.0))
	return "%d%% liberado" % percent
