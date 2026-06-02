extends RefCounted
class_name MapState

const VisualState := preload("res://scripts/core/visual_state.gd")

const DEFAULT_MAP_GRID_WIDTH := 50
const DEFAULT_MAP_GRID_DEPTH := 40
const REGION_RELEASE_AREA_PERCENT := 0.25
const INITIAL_NEIGHBORHOOD_RELEASE_PERCENT := REGION_RELEASE_AREA_PERCENT

static func create_lot_config(
	map_lots: Dictionary,
	neighborhood_rows: Array[Dictionary],
	upt_lot_types: Dictionary,
	grid_x: int,
	grid_z: int,
	grid_depth: int = DEFAULT_MAP_GRID_DEPTH
) -> Dictionary:
	var lot_id := "Lot_%02d_%02d" % [grid_x, grid_z]
	if map_lots.has(lot_id):
		return map_lots[lot_id].duplicate(true)

	var neighborhood := get_neighborhood_for_lot(neighborhood_rows, grid_x, grid_z, grid_depth)
	var lot_type_id := select_lot_type_for_neighborhood(neighborhood, grid_x, grid_z)
	var lot_data: Dictionary = upt_lot_types.get(lot_type_id, {})
	var upt_capacity := int(lot_data.get("upt_value", 2))
	var price := calculate_land_price(neighborhood, lot_type_id, upt_lot_types)
	var status := "blocked"

	var config := {
		"lot_id": lot_id,
		"grid_x": grid_x,
		"grid_z": grid_z,
		"status": status,
		"owner_id": "",
		"neighborhood_id": str(neighborhood.get("id", "")),
		"neighborhood_name": str(neighborhood.get("name", "Sem bairro")),
		"location_class": str(neighborhood.get("location_class", "C")),
		"regional_vocation": str(neighborhood.get("vocation", "")),
		"zone": str(neighborhood.get("zone", "")),
		"market_demand": float(neighborhood.get("market_demand", 1.0)),
		"tourism_factor": float(neighborhood.get("tourism_factor", 1.0)),
		"road_access": str(neighborhood.get("road_access", "local")),
		"street_quality": int(neighborhood.get("street_quality", 50)),
		"main_access": int(neighborhood.get("main_access", 0)),
		"local_road_type": str(neighborhood.get("local_road_type", "rua_simples")),
		"main_road_type": str(neighborhood.get("main_road_type", "avenida")),
		"unlock_road_type": str(neighborhood.get("unlock_road_type", "rua_simples")),
		"logistics_access": int(neighborhood.get("logistics_access", 0)),
		"road_value_factor": calculate_road_value_factor(neighborhood),
		"road_demand_factor": calculate_road_demand_factor(neighborhood),
		"logistics_access_factor": calculate_logistics_access_factor(neighborhood),
		"lot_type_id": lot_type_id,
		"upt_capacity": upt_capacity,
		"upt_occupied": 0,
		"price": price,
		"building_type": "",
		"planned_building_type": "",
		"visual_state": VisualState.get_default(status, "", ""),
		"construction_days_total": 0,
		"construction_days_remaining": 0,
		"building_cost": 0.0,
		"building_market_value": 0.0,
		"monthly_revenue": 0.0,
		"monthly_cost": 0.0,
		"monthly_income": 0.0
	}
	map_lots[lot_id] = config.duplicate(true)
	return config

static func ensure_lots_initialized(
	map_lots: Dictionary,
	neighborhood_rows: Array[Dictionary],
	upt_lot_types: Dictionary,
	grid_width: int = DEFAULT_MAP_GRID_WIDTH,
	grid_depth: int = DEFAULT_MAP_GRID_DEPTH
) -> void:
	for x in range(grid_width):
		for z in range(grid_depth):
			create_lot_config(map_lots, neighborhood_rows, upt_lot_types, x, z, grid_depth)
	_ensure_initial_neighborhood_release(map_lots, neighborhood_rows)

static func update_lot_state(map_lots: Dictionary, lot_state: Dictionary) -> void:
	var lot_id := str(lot_state.get("lot_id", ""))
	if lot_id.is_empty():
		return
	var normalized_lot: Dictionary = lot_state.duplicate(true)
	normalized_lot["visual_state"] = VisualState.normalize(normalized_lot)
	map_lots[lot_id] = normalized_lot

static func set_lot_visual_state(map_lots: Dictionary, lot_id: String, visual_state: String, reason: String = "") -> Dictionary:
	var lot := get_lot_state(map_lots, lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if not VisualState.is_valid(visual_state):
		return {"ok": false, "reason": "Estado visual invalido.", "lot_id": lot_id, "visual_state": visual_state}

	var previous_visual_state := str(lot.get("visual_state", ""))
	lot["visual_state"] = visual_state
	map_lots[lot_id] = lot.duplicate(true)

	return {
		"ok": true,
		"lot_id": lot_id,
		"previous_visual_state": previous_visual_state,
		"visual_state": visual_state,
		"reason": reason,
		"lot": get_lot_state(map_lots, lot_id)
	}

static func get_lot_state(map_lots: Dictionary, lot_id: String) -> Dictionary:
	var lot: Dictionary = map_lots.get(lot_id, {}).duplicate(true)
	if not lot.is_empty():
		lot["visual_state"] = VisualState.normalize(lot)
	return lot

static func get_map_lots_snapshot(map_lots: Dictionary) -> Dictionary:
	return map_lots.duplicate(true)

static func get_monthly_active_lots(map_lots: Dictionary) -> Dictionary:
	var active_lots: Dictionary = {}
	for lot_id in map_lots.keys():
		var lot = map_lots.get(lot_id, {})
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var lot_data: Dictionary = lot
		if not _is_monthly_active_lot(lot_data):
			continue
		active_lots[lot_id] = lot_data.duplicate(true)
	return active_lots

static func get_region_upt_summary(map_lots: Dictionary, neighborhoods: Dictionary, neighborhood_id: String) -> Dictionary:
	var neighborhood: Dictionary = neighborhoods.get(neighborhood_id, {})
	var summary := {
		"neighborhood_id": neighborhood_id,
		"neighborhood_name": neighborhood.get("name", neighborhood_id),
		"location_class": neighborhood.get("location_class", ""),
		"regional_vocation": neighborhood.get("vocation", ""),
		"zone": neighborhood.get("zone", ""),
		"road_access": neighborhood.get("road_access", "local"),
		"street_quality": int(neighborhood.get("street_quality", 50)),
		"main_access": int(neighborhood.get("main_access", 0)),
		"logistics_access": int(neighborhood.get("logistics_access", 0)),
		"lot_count": 0,
		"available_lots": 0,
		"blocked_lots": 0,
		"owned_lots": 0,
		"upt_total": 0,
		"upt_occupied": 0,
		"upt_available": 0
	}

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue
		_add_lot_to_summary(summary, lot)

	summary["upt_available"] = int(summary["upt_total"]) - int(summary["upt_occupied"])
	return summary

static func get_all_region_upt_summaries(map_lots: Dictionary, neighborhoods: Dictionary) -> Dictionary:
	var summaries := {}
	for neighborhood_id in neighborhoods.keys():
		var summary := get_region_upt_summary(map_lots, neighborhoods, str(neighborhood_id))
		if int(summary.get("lot_count", 0)) > 0:
			summaries[neighborhood_id] = summary
	return summaries

static func get_map_upt_summary(map_lots: Dictionary) -> Dictionary:
	var summary := {
		"lot_count": 0,
		"available_lots": 0,
		"blocked_lots": 0,
		"owned_lots": 0,
		"upt_total": 0,
		"upt_occupied": 0,
		"upt_available": 0
	}

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		_add_lot_to_summary(summary, lot)

	summary["upt_available"] = int(summary["upt_total"]) - int(summary["upt_occupied"])
	return summary

static func unlock_next_lots_for_region(map_lots: Dictionary, neighborhood_id: String, count: int = 3) -> Array[String]:
	if count <= 0:
		return []

	var blocked_lots: Array[Dictionary] = _get_blocked_lots_by_release_priority(map_lots, neighborhood_id)

	var unlocked: Array[String] = []
	for lot in blocked_lots:
		if unlocked.size() >= count:
			break
		var lot_id := _unlock_lot(map_lots, lot)
		if not lot_id.is_empty():
			unlocked.append(lot_id)

	return unlocked

static func unlock_next_area_batch_for_region(map_lots: Dictionary, neighborhood_id: String, area_percent: float = REGION_RELEASE_AREA_PERCENT) -> Array[String]:
	var blocked_lots: Array[Dictionary] = _get_blocked_lots_by_release_priority(map_lots, neighborhood_id)
	if blocked_lots.is_empty():
		return []

	var normalized_percent: float = clampf(area_percent, 0.0, 1.0)
	if normalized_percent <= 0.0:
		return []

	var total_region_upt: int = _get_region_total_upt(map_lots, neighborhood_id)
	var target_upt: int = max(1, int(ceil(float(total_region_upt) * normalized_percent)))
	var released_upt: int = 0
	var unlocked: Array[String] = []

	for lot in blocked_lots:
		if released_upt >= target_upt:
			break
		var lot_id := _unlock_lot(map_lots, lot)
		if lot_id.is_empty():
			continue
		unlocked.append(lot_id)
		released_upt += int(lot.get("upt_capacity", 0))

	return unlocked

static func manifest_interest_in_lot(map_lots: Dictionary, lot_id: String, participant: Dictionary) -> Dictionary:
	var lot := get_lot_state(map_lots, lot_id)
	if lot.is_empty():
		return {"unlocked": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "blocked":
		return {"unlocked": false, "reason": "Lote nao esta bloqueado.", "lot_id": lot_id}

	var neighborhood_id := str(lot.get("neighborhood_id", ""))
	var reputation_required := get_unlock_reputation_requirement(str(lot.get("location_class", "C")))
	var institutional_reputation := float(participant.get("reputation", {}).get("institutional", 0.0))

	if institutional_reputation < reputation_required:
		return {
			"unlocked": false,
			"reason": "Reputacao institucional insuficiente.",
			"required_reputation": reputation_required,
			"current_reputation": institutional_reputation,
			"lot_id": lot_id
		}

	lot["status"] = "available"
	lot["visual_state"] = VisualState.get_default("available", str(lot.get("building_type", "")), str(lot.get("planned_building_type", "")))
	map_lots[lot_id] = lot.duplicate(true)
	return {
		"unlocked": true,
		"unlocked_lots": [lot_id],
		"lot_id": lot_id,
		"neighborhood_id": neighborhood_id
	}

static func calculate_land_price(neighborhood: Dictionary, lot_type_id: String, upt_lot_types: Dictionary) -> float:
	var lot_data: Dictionary = upt_lot_types.get(lot_type_id, {})
	var upt_capacity := float(lot_data.get("upt_value", 2.0))
	var area_m2 := upt_capacity * 18.0
	var price_m2 := float(neighborhood.get("price_m2", 3500.0))
	var demand := float(neighborhood.get("market_demand", 1.0))
	var class_factor := get_location_class_factor(str(neighborhood.get("location_class", "C")))
	return round(price_m2 * area_m2 * demand * class_factor)

static func get_neighborhood_for_lot(neighborhood_rows: Array[Dictionary], grid_x: int, grid_z: int, grid_depth: int) -> Dictionary:
	var ordered := get_neighborhood_rows_by_access_order(neighborhood_rows)
	if ordered.is_empty():
		return {}
	var rects := _build_neighborhood_rect_distribution(ordered, DEFAULT_MAP_GRID_WIDTH, grid_depth)
	for rect in rects:
		if (
			grid_x >= int(rect.get("min_x", 0))
			and grid_x <= int(rect.get("max_x", 0))
			and grid_z >= int(rect.get("min_z", 0))
			and grid_z <= int(rect.get("max_z", 0))
		):
			return ordered[int(rect.get("index", 0))]
	return ordered[ordered.size() - 1]

static func get_neighborhood_rows_by_access_order(neighborhood_rows: Array[Dictionary]) -> Array[Dictionary]:
	var ordered: Array[Dictionary] = []
	for row in neighborhood_rows:
		ordered.append(row.duplicate(true))
	ordered.sort_custom(_compare_neighborhood_access_order)
	return ordered

static func get_initial_neighborhood_id(neighborhood_rows: Array[Dictionary]) -> String:
	var ordered := get_neighborhood_rows_by_access_order(neighborhood_rows)
	if ordered.is_empty():
		return ""
	return str(ordered[0].get("id", ""))

static func select_lot_type_for_neighborhood(neighborhood: Dictionary, grid_x: int, grid_z: int) -> String:
	var location_class := str(neighborhood.get("location_class", "C"))
	var variation := (grid_x + grid_z) % 4
	match location_class:
		"S":
			if variation == 0:
				return "lot_strategic"
			return "lot_large"
		"A":
			if variation <= 1:
				return "lot_medium"
			return "lot_large"
		"B":
			if variation == 0:
				return "lot_medium"
			return "lot_small"
		"C":
			if variation == 0:
				return "lot_medium"
			return "lot_small"
		"D":
			if variation == 3:
				return "lot_small"
			return "lot_micro"
	return "lot_small"

static func get_location_class_factor(location_class: String) -> float:
	match location_class:
		"S":
			return 1.55
		"A":
			return 1.25
		"B":
			return 1.0
		"C":
			return 0.85
		"D":
			return 0.65
	return 1.0

static func calculate_road_value_factor(neighborhood: Dictionary) -> float:
	var quality := clampf(float(neighborhood.get("street_quality", 50)) / 100.0, 0.0, 1.0)
	var factor := 0.90 + quality * 0.20
	if int(neighborhood.get("main_access", 0)) > 0:
		factor += 0.04
	match str(neighborhood.get("road_access", "local")):
		"coastal", "port", "avenue":
			factor += 0.03
		"bridge", "logistics":
			factor += 0.02
	return snappedf(factor, 0.001)

static func calculate_road_demand_factor(neighborhood: Dictionary) -> float:
	var quality := clampf(float(neighborhood.get("street_quality", 50)) / 100.0, 0.0, 1.0)
	var factor := 0.92 + quality * 0.16
	if int(neighborhood.get("main_access", 0)) > 0:
		factor += 0.04
	if str(neighborhood.get("road_access", "local")) == "coastal":
		factor += 0.02
	return snappedf(factor, 0.001)

static func calculate_logistics_access_factor(neighborhood: Dictionary) -> float:
	var logistics := clampf(float(neighborhood.get("logistics_access", 0)) / 100.0, 0.0, 1.0)
	var factor := 0.85 + logistics * 0.30
	match str(neighborhood.get("road_access", "local")):
		"port", "logistics":
			factor += 0.08
		"bridge":
			factor += 0.04
	return snappedf(factor, 0.001)

static func get_unlock_reputation_requirement(location_class: String) -> float:
	match location_class:
		"S":
			return 70.0
		"A":
			return 40.0
		"B":
			return 10.0
		"C":
			return 0.0
		"D":
			return -25.0
	return 0.0

static func _add_lot_to_summary(summary: Dictionary, lot: Dictionary) -> void:
	var status := str(lot.get("status", ""))
	var upt_capacity := int(lot.get("upt_capacity", 0))
	var upt_occupied := int(lot.get("upt_occupied", 0))
	summary["lot_count"] = int(summary["lot_count"]) + 1
	summary["upt_total"] = int(summary["upt_total"]) + upt_capacity
	summary["upt_occupied"] = int(summary["upt_occupied"]) + upt_occupied
	if status == "available":
		summary["available_lots"] = int(summary["available_lots"]) + 1
	elif status == "blocked":
		summary["blocked_lots"] = int(summary["blocked_lots"]) + 1
	elif status == "owned":
		summary["owned_lots"] = int(summary["owned_lots"]) + 1

static func _is_monthly_active_lot(lot: Dictionary) -> bool:
	var status := str(lot.get("status", ""))
	if status in ["available", "owned", "under_construction", "in_auction"]:
		return true
	if not str(lot.get("owner_id", "")).is_empty():
		return true
	if not str(lot.get("building_type", "")).is_empty():
		return true
	if not str(lot.get("planned_building_type", "")).is_empty():
		return true
	if int(lot.get("upt_occupied", 0)) > 0:
		return true
	return false

static func _get_blocked_lots_by_release_priority(map_lots: Dictionary, neighborhood_id: String) -> Array[Dictionary]:
	var blocked_lots: Array[Dictionary] = []
	var bounds: Dictionary = _get_region_grid_bounds(map_lots, neighborhood_id)
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("neighborhood_id", "")) == neighborhood_id and str(lot.get("status", "")) == "blocked":
			var lot_copy: Dictionary = lot.duplicate(true)
			lot_copy["_release_sector_rank"] = _get_release_sector_rank(lot_copy, bounds)
			blocked_lots.append(lot_copy)

	blocked_lots.sort_custom(_compare_lot_release_priority)
	return blocked_lots

static func _compare_lot_release_priority(a: Dictionary, b: Dictionary) -> bool:
	var sector_rank_a := int(a.get("_release_sector_rank", 0))
	var sector_rank_b := int(b.get("_release_sector_rank", 0))
	if sector_rank_a != sector_rank_b:
		return sector_rank_a < sector_rank_b

	var class_rank_a := _get_release_class_rank(str(a.get("location_class", "C")))
	var class_rank_b := _get_release_class_rank(str(b.get("location_class", "C")))
	if class_rank_a != class_rank_b:
		return class_rank_a < class_rank_b

	var price_a := float(a.get("price", 0.0))
	var price_b := float(b.get("price", 0.0))
	if not is_equal_approx(price_a, price_b):
		return price_a < price_b

	return str(a.get("lot_id", "")) < str(b.get("lot_id", ""))

static func _get_release_class_rank(location_class: String) -> int:
	match location_class:
		"D":
			return 0
		"C":
			return 1
		"B":
			return 2
		"A":
			return 3
		"S":
			return 4
	return 2

static func _ensure_initial_neighborhood_release(map_lots: Dictionary, neighborhood_rows: Array[Dictionary]) -> void:
	if _has_released_or_owned_lot(map_lots):
		return
	var initial_neighborhood_id := get_initial_neighborhood_id(neighborhood_rows)
	if initial_neighborhood_id.is_empty():
		return
	unlock_next_area_batch_for_region(map_lots, initial_neighborhood_id, INITIAL_NEIGHBORHOOD_RELEASE_PERCENT)

static func _has_released_or_owned_lot(map_lots: Dictionary) -> bool:
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var status := str(lot.get("status", ""))
		if status != "blocked":
			return true
	return false

static func _compare_neighborhood_access_order(a: Dictionary, b: Dictionary) -> bool:
	var rank_a := _get_release_class_rank(str(a.get("location_class", "C")))
	var rank_b := _get_release_class_rank(str(b.get("location_class", "C")))
	if rank_a != rank_b:
		return rank_a < rank_b

	var cost_a := _get_neighborhood_base_cost(a)
	var cost_b := _get_neighborhood_base_cost(b)
	if not is_equal_approx(cost_a, cost_b):
		return cost_a < cost_b

	return str(a.get("id", "")) < str(b.get("id", ""))

static func _get_neighborhood_base_cost(neighborhood: Dictionary) -> float:
	var price_m2 := float(neighborhood.get("price_m2", 3500.0))
	var demand := float(neighborhood.get("market_demand", 1.0))
	var class_factor := get_location_class_factor(str(neighborhood.get("location_class", "C")))
	return price_m2 * demand * class_factor

static func _get_region_grid_bounds(map_lots: Dictionary, neighborhood_id: String) -> Dictionary:
	var bounds := {
		"ok": false,
		"min_x": 0,
		"max_x": 0,
		"min_z": 0,
		"max_z": 0
	}
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue
		var grid_x := int(lot.get("grid_x", 0))
		var grid_z := int(lot.get("grid_z", 0))
		if not bool(bounds.get("ok", false)):
			bounds["ok"] = true
			bounds["min_x"] = grid_x
			bounds["max_x"] = grid_x
			bounds["min_z"] = grid_z
			bounds["max_z"] = grid_z
			continue
		bounds["min_x"] = mini(int(bounds["min_x"]), grid_x)
		bounds["max_x"] = maxi(int(bounds["max_x"]), grid_x)
		bounds["min_z"] = mini(int(bounds["min_z"]), grid_z)
		bounds["max_z"] = maxi(int(bounds["max_z"]), grid_z)
	return bounds

static func _get_release_sector_rank(lot: Dictionary, bounds: Dictionary) -> int:
	if not bool(bounds.get("ok", false)):
		return 0
	var min_x := int(bounds.get("min_x", 0))
	var min_z := int(bounds.get("min_z", 0))
	var grid_x := int(lot.get("grid_x", 0))
	var grid_z := int(lot.get("grid_z", 0))
	var local_x := maxi(0, grid_x - min_x)
	var local_z := maxi(0, grid_z - min_z)
	var sector_x := int(floor(float(local_x) / 4.0))
	var sector_z := int(floor(float(local_z) / 4.0))
	return sector_x + sector_z * 100

static func _build_neighborhood_cell_distribution(ordered: Array[Dictionary], total_cells: int) -> Array[int]:
	var distribution: Array[int] = []
	if ordered.is_empty() or total_cells <= 0:
		return distribution

	var total_weight := 0
	for neighborhood in ordered:
		total_weight += maxi(1, int(neighborhood.get("playable_lots_reference", 1)))

	var assigned := 0
	var remainders: Array[Dictionary] = []
	for index in range(ordered.size()):
		var weight := maxi(1, int(ordered[index].get("playable_lots_reference", 1)))
		var exact_cells := float(total_cells) * float(weight) / float(total_weight)
		var cells := maxi(1, int(floor(exact_cells)))
		distribution.append(cells)
		assigned += cells
		remainders.append({"index": index, "remainder": exact_cells - floor(exact_cells)})

	remainders.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var remainder_a := float(a.get("remainder", 0.0))
		var remainder_b := float(b.get("remainder", 0.0))
		if not is_equal_approx(remainder_a, remainder_b):
			return remainder_a > remainder_b
		return int(a.get("index", 0)) < int(b.get("index", 0))
	)

	var remaining := total_cells - assigned
	var cursor := 0
	while remaining > 0 and not remainders.is_empty():
		var distribution_index := int(remainders[cursor % remainders.size()].get("index", 0))
		distribution[distribution_index] += 1
		remaining -= 1
		cursor += 1

	while remaining < 0 and not remainders.is_empty():
		var distribution_index := int(remainders[remainders.size() - 1 - (cursor % remainders.size())].get("index", 0))
		if int(distribution[distribution_index]) > 1:
			distribution[distribution_index] -= 1
			remaining += 1
		cursor += 1

	return distribution

static func _build_neighborhood_rect_distribution(ordered: Array[Dictionary], grid_width: int, grid_depth: int) -> Array[Dictionary]:
	var rects: Array[Dictionary] = []
	if ordered.is_empty() or grid_width <= 0 or grid_depth <= 0:
		return rects

	var band_count: int = clampi(int(ceil(sqrt(float(ordered.size()) * float(grid_depth) / float(grid_width)))), 1, grid_depth)
	var region_cursor := 0
	var z_cursor := 0

	for band_index in range(band_count):
		var bands_left := band_count - band_index
		var regions_left := ordered.size() - region_cursor
		if regions_left <= 0:
			break

		var group_count: int = int(ceil(float(regions_left) / float(bands_left)))
		var band_height: int = grid_depth - z_cursor
		if bands_left > 1:
			band_height = maxi(1, int(round(float(grid_depth - z_cursor) / float(bands_left))))

		var group_start := region_cursor
		var group_end: int = mini(region_cursor + group_count, ordered.size())
		var widths := _build_neighborhood_band_widths(ordered, group_start, group_end, grid_width)
		var x_cursor := 0

		for local_index in range(widths.size()):
			var width: int = int(widths[local_index])
			var global_index := group_start + local_index
			var min_x := x_cursor
			var max_x := grid_width - 1
			if local_index < widths.size() - 1:
				max_x = mini(grid_width - 1, x_cursor + width - 1)
			rects.append({
				"index": global_index,
				"min_x": min_x,
				"max_x": max_x,
				"min_z": z_cursor,
				"max_z": mini(grid_depth - 1, z_cursor + band_height - 1)
			})
			x_cursor = max_x + 1

		region_cursor = group_end
		z_cursor += band_height

	return rects

static func _build_neighborhood_band_widths(
	ordered: Array[Dictionary],
	group_start: int,
	group_end: int,
	grid_width: int
) -> Array[int]:
	var widths: Array[int] = []
	if group_end <= group_start or grid_width <= 0:
		return widths

	var total_weight := 0
	for index in range(group_start, group_end):
		total_weight += maxi(1, int(ordered[index].get("playable_lots_reference", 1)))

	var assigned := 0
	var remainders: Array[Dictionary] = []
	for index in range(group_start, group_end):
		var weight := maxi(1, int(ordered[index].get("playable_lots_reference", 1)))
		var exact_width := float(grid_width) * float(weight) / float(total_weight)
		var width := maxi(1, int(floor(exact_width)))
		widths.append(width)
		assigned += width
		remainders.append({"index": widths.size() - 1, "remainder": exact_width - floor(exact_width)})

	remainders.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var remainder_a := float(a.get("remainder", 0.0))
		var remainder_b := float(b.get("remainder", 0.0))
		if not is_equal_approx(remainder_a, remainder_b):
			return remainder_a > remainder_b
		return int(a.get("index", 0)) < int(b.get("index", 0))
	)

	var remaining := grid_width - assigned
	var cursor := 0
	while remaining > 0 and not remainders.is_empty():
		var width_index := int(remainders[cursor % remainders.size()].get("index", 0))
		widths[width_index] += 1
		remaining -= 1
		cursor += 1

	while remaining < 0 and not remainders.is_empty():
		var width_index := int(remainders[remainders.size() - 1 - (cursor % remainders.size())].get("index", 0))
		if int(widths[width_index]) > 1:
			widths[width_index] -= 1
			remaining += 1
		cursor += 1

	return widths

static func _get_region_total_upt(map_lots: Dictionary, neighborhood_id: String) -> int:
	var total := 0
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue
		total += int(lot.get("upt_capacity", 0))
	return total

static func _unlock_lot(map_lots: Dictionary, lot: Dictionary) -> String:
	var lot_id := str(lot.get("lot_id", ""))
	if lot_id.is_empty():
		return ""
	lot.erase("_release_sector_rank")
	lot["status"] = "available"
	lot["visual_state"] = VisualState.get_default("available", str(lot.get("building_type", "")), str(lot.get("planned_building_type", "")))
	map_lots[lot_id] = lot.duplicate(true)
	return lot_id
