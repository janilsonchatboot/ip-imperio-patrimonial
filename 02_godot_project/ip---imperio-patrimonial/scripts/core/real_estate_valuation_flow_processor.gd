extends RefCounted

## RealEstateValuationFlowProcessor — fluxos de valorização imobiliária.
##
## RealEstateValuationProcessor calcula por participante; este fluxo consolida
## jogador/NPCs para o GameState apenas aplicar estado e lot_updates.

const AssetRevenueProcessor := preload("res://scripts/core/asset_revenue_processor.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")

static func apply_annual_rent_valuation(
	player: Dictionary,
	npcs: Array[Dictionary],
	building_types: Dictionary,
	regional_population: Dictionary,
	demand_rules: Dictionary,
	rent_rules: Dictionary,
	occupancy_rules: Dictionary,
	current_year: int = 1
) -> Dictionary:
	var lot_updates: Dictionary = {}
	var player_rent_result := RealEstateValuationProcessor.apply_annual_rent_valuation(
		player,
		building_types,
		regional_population,
		rent_rules
	)
	var updated_player: Dictionary = player_rent_result.get("participant", player)
	var player_revenue_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
		updated_player,
		building_types,
		regional_population,
		demand_rules,
		rent_rules,
		occupancy_rules,
		false,
		current_year
	)
	updated_player = player_revenue_result.get("participant", updated_player)
	_merge_lot_updates(lot_updates, player_revenue_result.get("lot_updates", {}))

	var updated_npcs: Array[Dictionary] = []
	var updated_npc_rents := 0
	var updated_npc_revenues := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_rent_result := RealEstateValuationProcessor.apply_annual_rent_valuation(
			npc,
			building_types,
			regional_population,
			rent_rules
		)
		var updated_npc: Dictionary = npc_rent_result.get("participant", npc)
		var npc_revenue_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
			updated_npc,
			building_types,
			regional_population,
			demand_rules,
			rent_rules,
			occupancy_rules,
			false,
			current_year
		)
		updated_npc = npc_revenue_result.get("participant", updated_npc)
		_merge_lot_updates(lot_updates, npc_revenue_result.get("lot_updates", {}))
		updated_npcs.append(updated_npc)
		updated_npc_rents += int(npc_rent_result.get("updated_assets", 0))
		updated_npc_revenues += int(npc_revenue_result.get("updated_assets", 0))

	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"lot_updates": lot_updates,
		"player_updated_rents": int(player_rent_result.get("updated_assets", 0)),
		"player_updated_revenues": int(player_revenue_result.get("updated_assets", 0)),
		"npc_updated_rents": updated_npc_rents,
		"npc_updated_revenues": updated_npc_revenues
	}

static func _merge_lot_updates(target: Dictionary, source: Dictionary) -> void:
	for lot_id in source:
		var update: Dictionary = source[lot_id]
		if target.has(lot_id):
			var existing: Dictionary = target[lot_id]
			for key in update:
				existing[key] = update[key]
			target[lot_id] = existing
		else:
			target[lot_id] = update.duplicate(true)
