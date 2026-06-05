extends RefCounted

# AnnualCycleProcessor — fechamento anual estrutural.
#
# Modulo 1 — calcula um resumo anual puro para o GameState emitir eventos e
# entregar dados para UI/Gazeta sem concentrar regras especializadas no nucleo.

const Participant := preload("res://scripts/participants/participant.gd")
const AnnualAuditProcessor := preload("res://scripts/core/annual_audit_processor.gd")
const TourismSeasonProcessor := preload("res://scripts/core/tourism_season_processor.gd")

const DEFAULT_ANNUAL_AUDIT_FINE_RATE := 0.02
const CONCESSION_ANNUAL_REVIEW_MONTHS := 12

static func process_annual_cycle(
	player_participant: Dictionary,
	npc_participants: Array[Dictionary],
	map_summary: Dictionary,
	pending_bills_total: Dictionary,
	previous_year: int,
	current_year: int,
	date_text: String,
	completed_constructions: Array = [],
	finalized_auctions: Array = [],
	completed_region_unlocks: Array = [],
	governance_rules: Dictionary = {}
) -> Dictionary:
	var audit_summary := AnnualAuditProcessor.process_annual_audit(
		player_participant,
		npc_participants,
		previous_year,
		current_year
	)
	var annual_obligations := build_annual_obligations(
		player_participant,
		npc_participants,
		audit_summary,
		current_year,
		governance_rules
	)
	var updated_player := _apply_annual_obligations(
		player_participant,
		annual_obligations.get("player", [])
	)
	var updated_npcs := _apply_npc_annual_obligations(
		npc_participants,
		annual_obligations.get("npcs", {})
	)
	var concession_result := process_annual_concession_terms(updated_player, updated_npcs)
	updated_player = concession_result.get("player", updated_player)
	updated_npcs = concession_result.get("npcs", updated_npcs)

	var player_summary := build_participant_annual_summary(updated_player)
	var npc_summary := build_npc_annual_summary(updated_npcs)
	var seasonality_summary := TourismSeasonProcessor.build_annual_seasonality_summary(current_year)
	var annual_events := _build_annual_events(
		player_summary,
		npc_summary,
		audit_summary,
		seasonality_summary,
		completed_constructions,
		finalized_auctions,
		completed_region_unlocks,
		annual_obligations,
		concession_result.get("summary", {})
	)

	return {
		"date": date_text,
		"previous_year": previous_year,
		"year": current_year,
		"player": player_summary,
		"npcs": npc_summary,
		"map": map_summary.duplicate(true),
		"pending_bills": pending_bills_total.duplicate(true),
		"audit": audit_summary,
		"seasonality": seasonality_summary,
		"annual_obligations": annual_obligations,
		"concessions": concession_result.get("summary", {}),
		"completed_constructions": completed_constructions.size(),
		"finalized_auctions": finalized_auctions.size(),
		"completed_region_unlocks": completed_region_unlocks.size(),
		"annual_events": annual_events,
		"updated_player": updated_player,
		"updated_npcs": updated_npcs
	}


static func build_participant_annual_summary(participant: Dictionary) -> Dictionary:
	var pending_total := Participant.get_pending_bills_total(participant)
	var assets: Array = participant.get("assets", [])
	var debts: Array = participant.get("debts", [])
	var ledger: Array = participant.get("financial_ledger", [])
	return {
		"id": str(participant.get("id", "")),
		"name": str(participant.get("name", "")),
		"cash": float(participant.get("cash", 0.0)),
		"net_worth": float(participant.get("net_worth", 0.0)),
		"monthly_income": float(participant.get("monthly_income", 0.0)),
		"gross_monthly_revenue": float(participant.get("gross_monthly_revenue", 0.0)),
		"monthly_costs": float(participant.get("monthly_costs", 0.0)),
		"assets_count": assets.size(),
		"debts_count": debts.size(),
		"pending_bills_total": float(pending_total.get("total_unpaid", 0.0)),
		"pending_bills_count": int(pending_total.get("bill_count", 0)),
		"transactions_count": ledger.size(),
		"legal_state": str(participant.get("legal_state", "regular")),
		"level": int(participant.get("level", 1))
	}


static func build_npc_annual_summary(npc_participants: Array[Dictionary]) -> Dictionary:
	var rankings: Array[Dictionary] = []
	var total_cash := 0.0
	var total_net_worth := 0.0
	var total_monthly_income := 0.0

	for npc in npc_participants:
		var summary := build_participant_annual_summary(npc)
		total_cash += float(summary.get("cash", 0.0))
		total_net_worth += float(summary.get("net_worth", 0.0))
		total_monthly_income += float(summary.get("monthly_income", 0.0))
		rankings.append(summary)

	rankings.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var net_worth_a := float(a.get("net_worth", 0.0))
		var net_worth_b := float(b.get("net_worth", 0.0))
		if not is_equal_approx(net_worth_a, net_worth_b):
			return net_worth_a > net_worth_b
		return str(a.get("name", "")) < str(b.get("name", ""))
	)

	var leader := {}
	if not rankings.is_empty():
		leader = rankings[0].duplicate(true)

	return {
		"count": npc_participants.size(),
		"total_cash": total_cash,
		"total_net_worth": total_net_worth,
		"total_monthly_income": total_monthly_income,
		"leader": leader,
		"rankings": rankings
	}


static func _build_annual_events(
	player_summary: Dictionary,
	npc_summary: Dictionary,
	audit_summary: Dictionary,
	seasonality_summary: Dictionary,
	completed_constructions: Array,
	finalized_auctions: Array,
	completed_region_unlocks: Array,
	annual_obligations: Dictionary = {},
	concession_summary: Dictionary = {}
) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	events.append({
		"type": "annual_balance",
		"description": "Balanco anual consolidado",
		"cash": float(player_summary.get("cash", 0.0)),
		"net_worth": float(player_summary.get("net_worth", 0.0)),
		"monthly_income": float(player_summary.get("monthly_income", 0.0))
	})

	var leader: Dictionary = npc_summary.get("leader", {})
	if not leader.is_empty():
		events.append({
			"type": "npc_ranking",
			"description": "Lider patrimonial entre NPCs",
			"participant_id": str(leader.get("id", "")),
			"participant_name": str(leader.get("name", "")),
			"net_worth": float(leader.get("net_worth", 0.0))
		})

	var audit_totals: Dictionary = audit_summary.get("summary", {})
	if int(audit_totals.get("violations_count", 0)) > 0:
		events.append({
			"type": "annual_audit",
			"description": "Auditoria anual encontrou pendencias",
			"audited_count": int(audit_totals.get("audited_count", 0)),
			"violations_count": int(audit_totals.get("violations_count", 0)),
			"high_risk_count": int(audit_totals.get("high_risk_count", 0))
		})

	if int(annual_obligations.get("total_count", 0)) > 0:
		events.append({
			"type": "annual_obligations",
			"description": "Obrigacoes anuais geradas pela auditoria",
			"count": int(annual_obligations.get("total_count", 0)),
			"total_amount": float(annual_obligations.get("total_amount", 0.0))
		})

	if int(concession_summary.get("reviewed_count", 0)) > 0:
		events.append({
			"type": "concession_annual_review",
			"description": "Concessoes revisadas na virada anual",
			"reviewed_count": int(concession_summary.get("reviewed_count", 0)),
			"expired_count": int(concession_summary.get("expired_count", 0)),
			"expiring_count": int(concession_summary.get("expiring_count", 0))
		})

	events.append({
		"type": "tourism_seasonality",
		"description": "Calendario turistico anual atualizado",
		"average_occupancy_factor": float(seasonality_summary.get("average_occupancy_factor", 0.0)),
		"high_season_months": int(seasonality_summary.get("high_season_months", 0)),
		"low_season_months": int(seasonality_summary.get("low_season_months", 0))
	})

	if completed_constructions.size() > 0:
		events.append({
			"type": "construction_closeout",
			"description": "Obras concluidas na virada anual",
			"count": completed_constructions.size()
		})

	if finalized_auctions.size() > 0:
		events.append({
			"type": "auction_closeout",
			"description": "Leiloes finalizados na virada anual",
			"count": finalized_auctions.size()
		})

	if completed_region_unlocks.size() > 0:
		events.append({
			"type": "territorial_expansion",
			"description": "Expansoes territoriais concluidas na virada anual",
			"count": completed_region_unlocks.size()
		})

	return events


static func build_annual_obligations(
	player_participant: Dictionary,
	npc_participants: Array[Dictionary],
	audit_summary: Dictionary,
	current_year: int,
	governance_rules: Dictionary = {}
) -> Dictionary:
	var player_bills := _build_participant_annual_obligations(
		player_participant,
		audit_summary.get("player", {}),
		current_year,
		governance_rules
	)
	var npc_bills_by_id: Dictionary = {}
	var total_amount := 0.0
	var total_count := player_bills.size()
	for bill in player_bills:
		total_amount += float(bill.get("amount", 0.0))

	var npc_audit_by_id: Dictionary = {}
	for audit_data in audit_summary.get("npcs", []):
		if typeof(audit_data) != TYPE_DICTIONARY:
			continue
		var audit: Dictionary = audit_data
		npc_audit_by_id[str(audit.get("participant_id", ""))] = audit

	for npc in npc_participants:
		var npc_id := str(npc.get("id", ""))
		if npc_id.is_empty():
			continue
		var npc_bills := _build_participant_annual_obligations(
			npc,
			npc_audit_by_id.get(npc_id, {}),
			current_year,
			governance_rules
		)
		if npc_bills.is_empty():
			continue
		npc_bills_by_id[npc_id] = npc_bills
		total_count += npc_bills.size()
		for bill in npc_bills:
			total_amount += float(bill.get("amount", 0.0))

	return {
		"player": player_bills,
		"npcs": npc_bills_by_id,
		"total_count": total_count,
		"total_amount": _round_money(total_amount)
	}


static func process_annual_concession_terms(
	player_participant: Dictionary,
	npc_participants: Array[Dictionary]
) -> Dictionary:
	var player_result := _process_participant_concessions(player_participant)
	var updated_npcs: Array[Dictionary] = []
	var reviews: Array = player_result.get("reviews", [])

	for npc in npc_participants:
		var npc_result := _process_participant_concessions(npc)
		updated_npcs.append(npc_result.get("participant", npc))
		reviews.append_array(npc_result.get("reviews", []))

	var expired_count := 0
	var expiring_count := 0
	for review_data in reviews:
		if typeof(review_data) != TYPE_DICTIONARY:
			continue
		var review: Dictionary = review_data
		if str(review.get("status", "")) == "expired":
			expired_count += 1
		elif int(review.get("remaining_months", 0)) <= CONCESSION_ANNUAL_REVIEW_MONTHS:
			expiring_count += 1

	return {
		"player": player_result.get("participant", player_participant),
		"npcs": updated_npcs,
		"summary": {
			"reviewed_count": reviews.size(),
			"expired_count": expired_count,
			"expiring_count": expiring_count,
			"reviews": reviews
		}
	}


static func get_public_event_payload(result: Dictionary) -> Dictionary:
	var payload := result.duplicate(true)
	payload.erase("updated_player")
	payload.erase("updated_npcs")
	return payload


static func _build_participant_annual_obligations(
	participant: Dictionary,
	audit: Dictionary,
	current_year: int,
	governance_rules: Dictionary
) -> Array[Dictionary]:
	var bills: Array[Dictionary] = []
	var pending_amount := float(audit.get("pending_bills_total", 0.0))
	if pending_amount <= 0.0:
		return bills
	if _has_annual_audit_bill(participant, current_year):
		return bills

	var fine_rate := _get_rule_value(governance_rules, "late_bill_fine_rate", DEFAULT_ANNUAL_AUDIT_FINE_RATE)
	var fine_amount := _round_money(max(0.0, pending_amount * fine_rate))
	if fine_amount <= 0.0:
		return bills

	bills.append({
		"type": "governance_fine",
		"amount": fine_amount,
		"month": 1,
		"year": current_year,
		"paid": false,
		"recipient_id": "governo_imperial",
		"recipient_name": "Governo Imperial",
		"description": "Multa anual de auditoria por contas pendentes",
		"source_module": "annual_audit",
		"audit_year": current_year,
		"source_finding": "pending_bills",
		"base_amount": pending_amount,
		"rate": fine_rate
	})
	return bills


static func _apply_annual_obligations(participant: Dictionary, bills: Array) -> Dictionary:
	var updated := participant.duplicate(true)
	for bill_data in bills:
		if typeof(bill_data) != TYPE_DICTIONARY:
			continue
		updated = Participant.add_pending_bill(updated, bill_data)
	return Participant.refresh_financials(updated)


static func _apply_npc_annual_obligations(npc_participants: Array[Dictionary], npc_bills_by_id: Dictionary) -> Array[Dictionary]:
	var updated_npcs: Array[Dictionary] = []
	for npc in npc_participants:
		var npc_id := str(npc.get("id", ""))
		updated_npcs.append(_apply_annual_obligations(npc, npc_bills_by_id.get(npc_id, [])))
	return updated_npcs


static func _process_participant_concessions(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var reviews: Array[Dictionary] = []
	for index in range(assets.size()):
		if typeof(assets[index]) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = (assets[index] as Dictionary).duplicate(true)
		if str(asset.get("type", "")) != "concession":
			continue
		if str(asset.get("status", "active")) == "expired":
			continue

		var previous_remaining := int(asset.get("remaining_months", int(asset.get("term_years", 0)) * 12))
		var remaining_months: int = max(0, previous_remaining - CONCESSION_ANNUAL_REVIEW_MONTHS)
		asset["remaining_months"] = remaining_months
		if remaining_months <= 0:
			asset["status"] = "expired"
			asset["monthly_revenue"] = 0.0
			asset["monthly_cost"] = 0.0
			asset["monthly_income"] = 0.0
		assets[index] = asset
		reviews.append({
			"participant_id": str(updated.get("id", "")),
			"asset_id": str(asset.get("id", "")),
			"concession_id": str(asset.get("concession_id", "")),
			"name": str(asset.get("name", asset.get("concession_id", ""))),
			"previous_remaining_months": previous_remaining,
			"remaining_months": remaining_months,
			"status": str(asset.get("status", "active"))
		})

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"reviews": reviews
	}


static func _has_annual_audit_bill(participant: Dictionary, current_year: int) -> bool:
	for bill_data in participant.get("pending_bills", []):
		if typeof(bill_data) != TYPE_DICTIONARY:
			continue
		var bill: Dictionary = bill_data
		if str(bill.get("source_module", "")) == "annual_audit" and int(bill.get("audit_year", 0)) == current_year:
			return true
	return false


static func _get_rule_value(rules: Dictionary, id: String, default_value: float) -> float:
	var rule: Dictionary = rules.get(id, {})
	if rule.is_empty():
		return default_value
	return float(rule.get("value", default_value))


static func _round_money(value: float) -> float:
	return round(value * 100.0) / 100.0
