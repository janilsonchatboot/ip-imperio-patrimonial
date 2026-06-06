extends RefCounted

const BankProcessor := preload("res://scripts/core/bank_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const Participant := preload("res://scripts/participants/participant.gd")

static func process_monthly_credit_collection(
	player: Dictionary,
	npcs: Array[Dictionary],
	credit_rules: Dictionary,
	current_month: int,
	current_year: int
) -> Dictionary:
	var events: Array[Dictionary] = []
	var player_result := BankProcessor.process_monthly_collection(
		player, credit_rules, current_month, current_year, true
	)
	var updated_player: Dictionary = player_result.get("participant", player)
	events.append_array(BankProcessor.build_collection_events("player", player_result))

	var updated_npcs: Array[Dictionary] = []
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			updated_npcs.append(npc)
			continue

		var npc_id := str(npc.get("id", ""))
		if npc_id.is_empty():
			updated_npcs.append(npc)
			continue

		var npc_result := BankProcessor.process_monthly_collection(
			npc, credit_rules, current_month, current_year, false
		)
		updated_npcs.append(npc_result.get("participant", npc))
		events.append_array(BankProcessor.build_collection_events(npc_id, npc_result))

	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"events": events
	}

static func request_player_loan(
	player: Dictionary,
	amount: float,
	term_months: int,
	credit_rules: Dictionary,
	guarantee_assets: Array = [],
	game_date_text: String = ""
) -> Dictionary:
	var operation_check := Participant.can_start_operation(player, Participant.OPERATION_CREDIT)
	if not bool(operation_check.get("allowed", false)):
		return _blocked_credit_result(player, str(operation_check.get("reason", "Credito indisponivel.")))

	var result := BankProcessor.request_loan(player, amount, term_months, credit_rules, guarantee_assets)
	if not bool(result.get("ok", false)):
		result["participant"] = player
		result["events"] = []
		return result

	var contract: Dictionary = result["contract"]
	var updated_player := Participant.add_cash(player, amount)
	updated_player = Participant.add_debt(updated_player, contract)
	updated_player = Participant.record_transaction(updated_player, _create_transaction(
		"loan_received",
		amount,
		"Emprestimo: %s (%d meses, %.1f%% ao mes)" % [
			contract.get("contract_id", ""),
			term_months,
			float(contract.get("interest_rate", 0.0)) * 100.0
		],
		"income",
		"bank",
		contract.get("contract_id", ""),
		game_date_text
	))

	result["participant"] = updated_player
	result["events"] = [{
		"name": EventCatalog.LOAN_GRANTED,
		"data": {
			"participant_id": "player",
			"contract_id": contract.get("contract_id", ""),
			"amount": amount,
			"interest_rate": contract.get("interest_rate", 0.0),
			"term_months": term_months,
			"credit_score": BankProcessor.analyze_credit(updated_player, credit_rules).get("score", 0.0)
		}
	}]
	return result

static func request_player_financing(
	player: Dictionary,
	total_amount: float,
	down_payment: float,
	term_months: int,
	credit_rules: Dictionary,
	property_asset: Dictionary = {},
	game_date_text: String = ""
) -> Dictionary:
	var operation_check := Participant.can_start_operation(player, Participant.OPERATION_CREDIT)
	if not bool(operation_check.get("allowed", false)):
		return _blocked_credit_result(player, str(operation_check.get("reason", "Credito indisponivel.")))

	var result := BankProcessor.request_financing(
		player, total_amount, down_payment, term_months, credit_rules, property_asset
	)
	if not bool(result.get("ok", false)):
		result["participant"] = player
		result["events"] = []
		return result

	var contract: Dictionary = result["contract"]
	var down := float(result.get("down_payment", 0.0))
	var updated_player := Participant.spend_cash(player, down)
	updated_player = Participant.add_debt(updated_player, contract)
	updated_player = Participant.record_transaction(updated_player, _create_transaction(
		"financing_received",
		contract.get("original_amount", 0.0),
		"Financiamento: %s (entrada R$ %.2f, %d meses)" % [
			contract.get("contract_id", ""),
			down,
			term_months
		],
		"income",
		"bank",
		contract.get("contract_id", ""),
		game_date_text
	))
	updated_player = Participant.record_transaction(updated_player, _create_transaction(
		"financing_down_payment",
		-down,
		"Entrada de financiamento: %s" % contract.get("contract_id", ""),
		"expense",
		"bank",
		contract.get("contract_id", ""),
		game_date_text
	))

	result["participant"] = updated_player
	result["events"] = [{
		"name": EventCatalog.FINANCING_GRANTED,
		"data": {
			"participant_id": "player",
			"contract_id": contract.get("contract_id", ""),
			"amount": contract.get("original_amount", 0.0),
			"down_payment": down,
			"total_amount": total_amount,
			"annual_interest_rate": contract.get("annual_interest_rate", 0.08),
			"term_months": term_months
		}
	}]
	return result

static func get_player_complete_financial_summary(player: Dictionary, credit_rules: Dictionary) -> Dictionary:
	var summary := Participant.get_financial_summary(player)
	summary["active_loans"] = BankProcessor.get_active_contracts(player).size()
	summary["total_debt"] = BankProcessor.calculate_total_debt(player)
	summary["credit_score"] = BankProcessor.analyze_credit(player, credit_rules).get("score", 0.0)
	return summary

static func _blocked_credit_result(player: Dictionary, reason: String) -> Dictionary:
	return {
		"ok": false,
		"reason": reason,
		"participant": player,
		"events": []
	}

static func _create_transaction(
	transaction_type: String,
	amount: float,
	description: String,
	flow: String,
	source_module: String,
	asset_id: String = "",
	game_date_text: String = ""
) -> Dictionary:
	return {
		"date": game_date_text,
		"type": transaction_type,
		"amount": amount,
		"description": description,
		"flow": flow,
		"source_module": source_module,
		"asset_id": asset_id
	}
