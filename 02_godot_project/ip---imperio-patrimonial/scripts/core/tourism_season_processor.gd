extends RefCounted

# TourismSeasonProcessor — annual tourism seasonality baseline.
#
# Module 9 owns the seasonality curve. AnnualCycleProcessor only aggregates
# this payload for reports, Gazeta and future tourism revenue rules.

const Participant := preload("res://scripts/participants/participant.gd")

const BASELINE_TOURISM_OCCUPANCY := 0.65

const MONTH_NAMES: Array[String] = [
	"Janeiro",
	"Fevereiro",
	"Marco",
	"Abril",
	"Maio",
	"Junho",
	"Julho",
	"Agosto",
	"Setembro",
	"Outubro",
	"Novembro",
	"Dezembro"
]

static func build_annual_seasonality_summary(year: int) -> Dictionary:
	var months: Array[Dictionary] = []
	var occupancy_sum := 0.0
	var high_season_months := 0
	var low_season_months := 0

	for month in range(1, 13):
		var profile := get_month_profile(month)
		months.append(profile)
		var occupancy := float(profile.get("occupancy_factor", 0.0))
		occupancy_sum += occupancy
		if occupancy >= 0.75:
			high_season_months += 1
		elif occupancy <= 0.30:
			low_season_months += 1

	return {
		"year": year,
		"months": months,
		"average_occupancy_factor": occupancy_sum / 12.0,
		"high_season_months": high_season_months,
		"low_season_months": low_season_months,
		"rule_version": "tourism_seasonality_v0_1"
	}


static func get_month_profile(month: int) -> Dictionary:
	var normalized_month := clampi(month, 1, 12)
	var name := MONTH_NAMES[normalized_month - 1]
	match normalized_month:
		12, 1:
			return _profile(normalized_month, name, "alta_temporada", 0.95, "verao_fim_de_ano")
		2, 11:
			return _profile(normalized_month, name, "transicao_forte", 0.75, "pos_verao_ou_subida_fim_de_ano")
		6, 7:
			return _profile(normalized_month, name, "ferias_meio_ano", 0.50, "ferias_feriados")
		10:
			return _profile(normalized_month, name, "retomada", 0.45, "subida_para_fim_de_ano")
		_:
			return _profile(normalized_month, name, "baixa_temporada", 0.25, "baixa_estacao")

static func apply_monthly_tourism_seasonality(
	player: Dictionary,
	npcs: Array[Dictionary],
	_map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary,
	month: int
) -> Dictionary:
	var profile := get_month_profile(month)
	var player_result := apply_monthly_seasonality_to_participant(
		player,
		building_types,
		regional_population,
		profile
	)
	var updated_player: Dictionary = player_result.get("participant", player)
	var lot_updates: Dictionary = player_result.get("lot_updates", {})
	var updated_assets := int(player_result.get("updated_assets", 0))
	var suppressed_demand_index := float(player_result.get("suppressed_demand_index", 0.0))

	var updated_npcs: Array[Dictionary] = []
	var npc_updated_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := apply_monthly_seasonality_to_participant(
			npc,
			building_types,
			regional_population,
			profile
		)
		updated_npcs.append(npc_result.get("participant", npc))
		lot_updates = _merge_lot_updates(lot_updates, npc_result.get("lot_updates", {}))
		npc_updated_assets += int(npc_result.get("updated_assets", 0))
		suppressed_demand_index += float(npc_result.get("suppressed_demand_index", 0.0))

	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"lot_updates": lot_updates,
		"summary": {
			"month": int(profile.get("month", month)),
			"season": str(profile.get("season", "")),
			"occupancy_factor": float(profile.get("occupancy_factor", 0.0)),
			"player_updated_assets": updated_assets,
			"npc_updated_assets": npc_updated_assets,
			"suppressed_demand_index": _round_to(suppressed_demand_index, 3),
			"rule_version": "tourism_monthly_seasonality_v0_1"
		}
	}

static func apply_monthly_seasonality_to_participant(
	participant: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary,
	month_profile: Dictionary
) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var lot_updates: Dictionary = {}
	var updated_assets := 0
	var suppressed_demand_index := 0.0
	var occupancy_factor := float(month_profile.get("occupancy_factor", BASELINE_TOURISM_OCCUPANCY))
	var revenue_factor := _round_to(occupancy_factor / BASELINE_TOURISM_OCCUPANCY, 3)

	for index in range(assets.size()):
		var asset_data = assets[index]
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = (asset_data as Dictionary).duplicate(true)
		var building_id := str(asset.get("building_type", ""))
		var building_data: Dictionary = building_types.get(building_id, {})
		if not is_tourism_asset(asset, building_data):
			continue

		var monthly_income := float(asset.get("monthly_income", building_data.get("monthly_income", 0.0)))
		var monthly_cost := float(asset.get("monthly_cost", building_data.get("monthly_cost", 0.0)))
		var monthly_tax := float(asset.get("monthly_property_tax", building_data.get("monthly_property_tax", 0.0)))
		var adjusted_income := _round_to(monthly_income * revenue_factor, 2)
		var adjusted_revenue := _round_to(adjusted_income + monthly_cost + monthly_tax, 2)
		var suppressed_index := _calculate_suppressed_demand_index(asset, building_data, regional_population, occupancy_factor)

		asset["tourism_season"] = str(month_profile.get("season", ""))
		asset["tourism_season_reason"] = str(month_profile.get("reason", ""))
		asset["tourism_occupancy_factor"] = occupancy_factor
		asset["tourism_revenue_factor"] = revenue_factor
		asset["tourism_suppressed_demand_index"] = suppressed_index
		asset["pre_tourism_monthly_income"] = monthly_income
		asset["monthly_income"] = adjusted_income
		asset["monthly_revenue"] = adjusted_revenue

		assets[index] = asset
		updated_assets += 1
		suppressed_demand_index += suppressed_index

		var lot_id := str(asset.get("landplot_id", ""))
		if not lot_id.is_empty():
			lot_updates[lot_id] = {
				"monthly_income": adjusted_income,
				"monthly_revenue": adjusted_revenue,
				"tourism_season": str(month_profile.get("season", "")),
				"tourism_occupancy_factor": occupancy_factor,
				"tourism_revenue_factor": revenue_factor,
				"tourism_suppressed_demand_index": suppressed_index
			}

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"updated_assets": updated_assets,
		"lot_updates": lot_updates,
		"suppressed_demand_index": _round_to(suppressed_demand_index, 3)
	}

static func is_tourism_asset(asset: Dictionary, building_data: Dictionary) -> bool:
	var category := str(asset.get("category", building_data.get("category", "")))
	var operation_regime := str(asset.get("operation_regime", building_data.get("operation_regime", "")))
	return (
		category == "tourism"
		or operation_regime == "seasonal_tourism"
		or bool(asset.get("tourism_sensitive", building_data.get("tourism_sensitive", false)))
	)

static func _calculate_suppressed_demand_index(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	occupancy_factor: float
) -> float:
	if occupancy_factor < 0.90:
		return 0.0
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	if summary.is_empty():
		return 0.0
	var tourism_demand: float = float(summary.get("tourism_demand_index", summary.get("market_demand", 0.0)))
	var tourism_capacity: float = max(1.0, float(asset.get("tourism_capacity", building_data.get("tourism_capacity", 1.0))))
	var demand_capacity_index: float = tourism_capacity / 20.0
	return _round_to(max(0.0, tourism_demand - demand_capacity_index), 3)

static func _merge_lot_updates(base_updates: Dictionary, extra_updates: Dictionary) -> Dictionary:
	var merged := base_updates.duplicate(true)
	for lot_id in extra_updates.keys():
		merged[str(lot_id)] = extra_updates[lot_id]
	return merged

static func _profile(month: int, name: String, season: String, occupancy_factor: float, reason: String) -> Dictionary:
	return {
		"month": month,
		"name": name,
		"season": season,
		"occupancy_factor": occupancy_factor,
		"reason": reason
	}

static func _round_to(value: float, decimals: int) -> float:
	var factor := pow(10.0, decimals)
	return round(value * factor) / factor
