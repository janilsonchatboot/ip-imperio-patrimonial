extends RefCounted

# AnnualAuditProcessor — annual governance audit snapshot.
#
# Module 15 rules stay outside GameState. This processor is intentionally pure:
# it reads participant snapshots and returns an annual risk/audit payload.

const Participant := preload("res://scripts/participants/participant.gd")

static func process_annual_audit(
	player_participant: Dictionary,
	npc_participants: Array[Dictionary],
	previous_year: int,
	current_year: int
) -> Dictionary:
	var player_audit := build_participant_audit(player_participant, true)
	var npc_audits: Array[Dictionary] = []
	var violations_count := int(player_audit.get("violations_count", 0))
	var high_risk_count := 1 if str(player_audit.get("risk_level", "")) == "alto" else 0

	for npc in npc_participants:
		var npc_audit := build_participant_audit(npc, false)
		npc_audits.append(npc_audit)
		violations_count += int(npc_audit.get("violations_count", 0))
		if str(npc_audit.get("risk_level", "")) == "alto":
			high_risk_count += 1

	return {
		"previous_year": previous_year,
		"year": current_year,
		"player": player_audit,
		"npcs": npc_audits,
		"summary": {
			"audited_count": npc_audits.size() + 1,
			"violations_count": violations_count,
			"high_risk_count": high_risk_count
		}
	}


static func build_participant_audit(participant: Dictionary, is_player: bool) -> Dictionary:
	var pending_total := Participant.get_pending_bills_total(participant)
	var restrictions: Array = participant.get("restrictions", [])
	var reputation: Dictionary = participant.get("reputation", {})
	var legal_state := str(participant.get("legal_state", "regular"))
	var institutional_reputation := float(reputation.get("institutional", 0.0))

	var findings: Array[Dictionary] = []
	var pending_amount := float(pending_total.get("total_unpaid", 0.0))
	var pending_count := int(pending_total.get("bill_count", pending_total.get("count_unpaid", 0)))

	if pending_amount > 0.0:
		findings.append({
			"type": "pending_bills",
			"severity": "media" if pending_amount < 10000.0 else "alta",
			"description": "Contas pendentes no fechamento anual",
			"amount": pending_amount,
			"count": pending_count
		})

	if legal_state != "regular":
		findings.append({
			"type": "legal_state",
			"severity": "alta" if legal_state in ["restrito", "bloqueado", "falido"] else "media",
			"description": "Estado legal exige acompanhamento",
			"state": legal_state
		})

	if institutional_reputation < -40.0:
		findings.append({
			"type": "institutional_reputation",
			"severity": "alta",
			"description": "Reputacao institucional baixa pode bloquear concessoes",
			"value": institutional_reputation
		})

	if restrictions.size() > 0:
		findings.append({
			"type": "restrictions",
			"severity": "alta",
			"description": "Restricoes operacionais ativas",
			"count": restrictions.size()
		})

	return {
		"participant_id": str(participant.get("id", "")),
		"name": str(participant.get("name", "")),
		"is_player": is_player,
		"risk_level": _risk_level(findings),
		"violations_count": findings.size(),
		"pending_bills_total": pending_amount,
		"legal_state": legal_state,
		"institutional_reputation": institutional_reputation,
		"findings": findings
	}


static func _risk_level(findings: Array[Dictionary]) -> String:
	for finding in findings:
		if str(finding.get("severity", "")) == "alta":
			return "alto"
	if not findings.is_empty():
		return "medio"
	return "baixo"
