class_name AssetVisualStateProcessor
extends RefCounted

## Processa transições mensais de estados visuais de ativos.
##
## O processor não acessa autoloads. Recebe snapshots, retorna cópias
## atualizadas e deixa o GameState emitir eventos e recálculos.

const Participant := preload("res://scripts/participants/participant.gd")

const DEGRADABLE_STATES := ["ativo_concluido", "premium_reformado"]
const RECOVERABLE_STATE := "em_recuperacao"
const DEGRADED_STATE := "degradado_abandonado"
const ACTIVE_STATE := "ativo_concluido"

static func process_monthly_visual_states(
	map_lots: Dictionary,
	player: Dictionary,
	npcs: Array,
	regional_population: Dictionary,
	decay_rules: Dictionary,
	transaction_date: String
) -> Dictionary:
	var updated_map_lots: Dictionary = map_lots.duplicate(true)
	var updated_player: Dictionary = player.duplicate(true)
	var updated_npcs: Array[Dictionary] = []
	for npc_data in npcs:
		if typeof(npc_data) == TYPE_DICTIONARY:
			updated_npcs.append((npc_data as Dictionary).duplicate(true))

	var changes: Array[Dictionary] = []
	for lot_id_data in updated_map_lots.keys():
		var lot_id := str(lot_id_data)
		var lot_data = updated_map_lots.get(lot_id, {})
		if typeof(lot_data) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = (lot_data as Dictionary).duplicate(true)
		var transition := _decide_monthly_transition(lot, regional_population, decay_rules)
		if transition.is_empty():
			continue

		var previous_state := str(lot.get("visual_state", ""))
		var new_state := str(transition.get("visual_state", previous_state))
		lot["visual_state"] = new_state
		lot["visual_state_reason"] = str(transition.get("reason", "monthly_visual_state"))
		lot["visual_state_changed_at"] = transaction_date
		updated_map_lots[lot_id] = lot

		var owner_id := str(lot.get("owner_id", ""))
		if owner_id == "player":
			updated_player = sync_participant_asset_visual_state(updated_player, lot_id, new_state, str(transition.get("reason", "")), transaction_date)
		else:
			for index in range(updated_npcs.size()):
				if str(updated_npcs[index].get("id", "")) == owner_id:
					updated_npcs[index] = sync_participant_asset_visual_state(updated_npcs[index], lot_id, new_state, str(transition.get("reason", "")), transaction_date)
					break

		changes.append({
			"lot_id": lot_id,
			"owner_id": owner_id,
			"previous_state": previous_state,
			"new_state": new_state,
			"visual_state": new_state,
			"reason": str(transition.get("reason", "")),
			"neighborhood_id": str(lot.get("neighborhood_id", "")),
			"decay_score": float(transition.get("decay_score", 0.0)),
			"occupancy_rate": float(transition.get("occupancy_rate", 0.0))
		})

	return {
		"map_lots": updated_map_lots,
		"player": updated_player,
		"npcs": updated_npcs,
		"changes": changes
	}

static func sync_participant_asset_visual_state(
	participant: Dictionary,
	lot_id: String,
	visual_state: String,
	reason: String = "",
	transaction_date: String = ""
) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var changed := false
	for index in range(assets.size()):
		var asset_data = assets[index]
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = (asset_data as Dictionary).duplicate(true)
		if str(asset.get("landplot_id", "")) != lot_id:
			continue
		asset["visual_state"] = visual_state
		if not reason.is_empty():
			asset["visual_state_reason"] = reason
		if not transaction_date.is_empty():
			asset["visual_state_changed_at"] = transaction_date
		assets[index] = asset
		changed = true
	if not changed:
		return updated
	updated["assets"] = assets
	return Participant.refresh_financials(updated)

static func _decide_monthly_transition(lot: Dictionary, regional_population: Dictionary, decay_rules: Dictionary) -> Dictionary:
	if _should_skip_lot(lot):
		return {}

	var visual_state := str(lot.get("visual_state", ""))
	var neighborhood_id := str(lot.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	if summary.is_empty():
		return {}

	var decay_score := clampf(float(summary.get("decay_score", 0.0)), 0.0, 1.0)
	var occupancy_rate := clampf(float(summary.get("occupancy_rate", 0.0)), 0.0, 1.0)
	var capacity := int(summary.get("population_capacity", 0))
	var critical_threshold := _get_rule_value(decay_rules, "decay_critical_threshold", 0.30)
	var low_occupancy_threshold := _get_rule_value(decay_rules, "asset_degradation_low_occupancy_threshold", 0.12)
	var recovery_decay_threshold := _get_rule_value(decay_rules, "asset_recovery_decay_threshold", critical_threshold * 0.5)
	var recovery_occupancy_threshold := _get_rule_value(decay_rules, "asset_recovery_occupancy_threshold", 0.35)

	if visual_state in DEGRADABLE_STATES:
		if decay_score >= critical_threshold:
			return _transition(DEGRADED_STATE, "regional_decay", decay_score, occupancy_rate)
		if capacity > 0 and occupancy_rate <= low_occupancy_threshold:
			return _transition(DEGRADED_STATE, "low_occupancy", decay_score, occupancy_rate)

	if visual_state == RECOVERABLE_STATE:
		var occupancy_ok := capacity <= 0 or occupancy_rate >= recovery_occupancy_threshold
		if decay_score <= recovery_decay_threshold and occupancy_ok:
			return _transition(ACTIVE_STATE, "regional_recovery", decay_score, occupancy_rate)

	return {}

static func _should_skip_lot(lot: Dictionary) -> bool:
	if str(lot.get("building_type", "")).is_empty():
		return true
	if str(lot.get("status", "")) != "owned":
		return true
	if not str(lot.get("planned_building_type", "")).is_empty():
		return true
	if not str(lot.get("reserved_by_lot_id", "")).is_empty():
		return true
	var visual_state := str(lot.get("visual_state", ""))
	return visual_state in ["area_anexada", "area_anexada_concluida", "obra_em_andamento", "bloqueado", "interditado", DEGRADED_STATE]

static func _transition(visual_state: String, reason: String, decay_score: float, occupancy_rate: float) -> Dictionary:
	return {
		"visual_state": visual_state,
		"reason": reason,
		"decay_score": decay_score,
		"occupancy_rate": occupancy_rate
	}

static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))
