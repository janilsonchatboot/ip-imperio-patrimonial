## ProfessionalFlowProcessor — fluxo de contratação/demissão.
##
## ProfessionalProcessor mantém regras de catálogo; este fluxo monta transação
## e payloads para o GameState apenas aplicar participante e emitir evento.

extends RefCounted

const ProfessionalProcessor := preload("res://scripts/professionals/professional_processor.gd")

static func hire_professional(
	participant: Dictionary,
	participant_id: String,
	type_id: String,
	professional_types: Dictionary,
	date_text: String
) -> Dictionary:
	var ptype: Dictionary = ProfessionalProcessor.get_professional_type(professional_types, type_id)
	if ptype.is_empty():
		return {"ok": false, "reason": "Tipo de profissional inexistente.", "type_id": type_id}
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "participant_id": participant_id}

	var monthly_cost: float = float(ptype.get("monthly_cost", 0.0))
	var transaction: Dictionary = {
		"date": date_text,
		"category": "professional_hire",
		"amount": -monthly_cost,
		"description": "Contratacao: %s" % str(ptype.get("name", type_id)),
		"flow_type": "expense",
		"source_module": "professional",
		"asset_id": ""
	}
	var hire_result: Dictionary = ProfessionalProcessor.hire_professional_for_participant(
		participant,
		ptype,
		professional_types,
		transaction
	)
	if not bool(hire_result.get("ok", false)):
		return hire_result

	return {
		"ok": true,
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional": hire_result.get("professional", {}),
		"professional_name": str(hire_result.get("professional", {}).get("person_name", ptype.get("name", ""))),
		"monthly_cost": monthly_cost,
		"participant": hire_result.get("participant", participant),
		"event": {
			"participant_id": participant_id,
			"professional_type": type_id,
			"professional_name": str(hire_result.get("professional", {}).get("person_name", ptype.get("name", ""))),
			"monthly_cost": monthly_cost
		}
	}

static func fire_professional(participant: Dictionary, participant_id: String, type_id: String) -> Dictionary:
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "participant_id": participant_id}

	var fire_result: Dictionary = ProfessionalProcessor.fire_professional_from_participant(participant, type_id)
	if not bool(fire_result.get("ok", false)):
		return fire_result

	return {
		"ok": true,
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional_name": str(fire_result.get("professional_name", type_id)),
		"monthly_cost": float(fire_result.get("monthly_cost", 0.0)),
		"participant": fire_result.get("participant", participant),
		"event": {
			"participant_id": participant_id,
			"professional_type": type_id,
			"professional_name": fire_result.get("professional_name", type_id),
			"monthly_cost": float(fire_result.get("monthly_cost", 0.0))
		}
	}
