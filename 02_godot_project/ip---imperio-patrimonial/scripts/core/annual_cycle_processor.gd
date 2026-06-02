extends RefCounted

# AnnualCycleProcessor — fechamento anual estrutural.
#
# Modulo 1 — calcula um resumo anual puro para o GameState emitir eventos e
# entregar dados para UI/Gazeta sem concentrar regras especializadas no nucleo.

const Participant := preload("res://scripts/participants/participant.gd")
const AnnualAuditProcessor := preload("res://scripts/core/annual_audit_processor.gd")
const TourismSeasonProcessor := preload("res://scripts/core/tourism_season_processor.gd")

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
	completed_region_unlocks: Array = []
) -> Dictionary:
	var player_summary := build_participant_annual_summary(player_participant)
	var npc_summary := build_npc_annual_summary(npc_participants)
	var audit_summary := AnnualAuditProcessor.process_annual_audit(
		player_participant,
		npc_participants,
		previous_year,
		current_year
	)
	var seasonality_summary := TourismSeasonProcessor.build_annual_seasonality_summary(current_year)
	var annual_events := _build_annual_events(
		player_summary,
		npc_summary,
		audit_summary,
		seasonality_summary,
		completed_constructions,
		finalized_auctions,
		completed_region_unlocks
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
		"completed_constructions": completed_constructions.size(),
		"finalized_auctions": finalized_auctions.size(),
		"completed_region_unlocks": completed_region_unlocks.size(),
		"annual_events": annual_events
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
	completed_region_unlocks: Array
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
