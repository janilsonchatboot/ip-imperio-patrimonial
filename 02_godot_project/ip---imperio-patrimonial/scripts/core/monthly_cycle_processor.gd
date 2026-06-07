extends RefCounted

# MonthlyCycleProcessor — processamento financeiro mensal.
#
# Modulo 1 — mantem regras mensais puras fora do GameState. Nao acessa
# autoloads; recebe dados, atualiza participantes e retorna payloads para
# o GameState emitir eventos e coordenar outros modulos.

const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const NpcDecisionProcessor := preload("res://scripts/npcs/npc_decision_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

static func process_player_monthly_cycle(
	participant: Dictionary,
	gross_revenue: float,
	monthly_costs: float,
	net_worth: float,
	tax_rules: Dictionary,
	current_month: int,
	current_year: int,
	transaction_date: String,
	cash_revenue_override: float = -1.0
) -> Dictionary:
	var income_sources: Dictionary = {}
	var expense_sources: Dictionary = {}

	if gross_revenue > 0.0:
		var cash_revenue := cash_revenue_override if cash_revenue_override >= 0.0 else gross_revenue
		if cash_revenue > 0.0:
			income_sources["gross_collected_revenue"] = cash_revenue
	elif gross_revenue < 0.0:
		expense_sources["negative_asset_revenue"] = abs(gross_revenue)

	var monthly_property_tax := Participant.calculate_monthly_property_tax(participant)
	var property_tax_override := monthly_property_tax if monthly_property_tax > 0.0 else -1.0
	var new_bills := EconomyProcessor.generate_monthly_bills(
		gross_revenue,
		monthly_costs,
		net_worth,
		tax_rules,
		current_month,
		current_year,
		Participant.calculate_taxable_property_value(participant),
		int(participant.get("level", Participant.LEVEL_APPRENTICE)),
		property_tax_override
	)

	var updated_participant := participant.duplicate(true)
	for bill in new_bills:
		updated_participant = Participant.add_pending_bill(updated_participant, bill)

	var pending_total: float = float(Participant.get_pending_bills_total(updated_participant).get("total_unpaid", 0.0))
	var economy_result := EconomyProcessor.process_monthly_cycle(
		float(updated_participant.get("cash", 0.0)),
		income_sources,
		expense_sources
	)

	var monthly_result: float = float(economy_result.get("monthly_result", 0.0))
	updated_participant = Participant.add_cash(updated_participant, monthly_result)

	if monthly_result != 0.0:
		var category: String = "monthly_income" if monthly_result > 0.0 else "monthly_expense"
		var flow_type: String = "income" if monthly_result > 0.0 else "expense"
		updated_participant = Participant.record_transaction(
			updated_participant,
			_create_transaction(transaction_date, category, monthly_result, "Receita bruta de alugueis (contas pendentes separadas)", flow_type, "core", "")
		)

	return {
		"participant": updated_participant,
		"economy_result": economy_result,
		"new_bills": new_bills,
		"pending_total": pending_total,
		"monthly_result": monthly_result,
		"income_received": float(economy_result.get("income_received", 0.0)),
		"expense_paid": float(economy_result.get("expense_paid", 0.0))
	}

static func process_npc_monthly_cycle(
	npcs: Array[Dictionary],
	tax_rules: Dictionary,
	current_month: int,
	current_year: int,
	transaction_date: String,
	cash_revenue_overrides: Dictionary = {}
) -> Dictionary:
	var updated_npcs: Array[Dictionary] = []
	var npc_results: Array[Dictionary] = []

	for npc in npcs:
		var result := process_single_npc_monthly_cycle(
			npc,
			tax_rules,
			current_month,
			current_year,
			transaction_date,
			float(cash_revenue_overrides.get(str(npc.get("id", "")), -1.0))
		)
		var updated_npc: Dictionary = result.get("participant", npc)
		updated_npcs.append(updated_npc)
		npc_results.append(result)

	return {
		"npcs": updated_npcs,
		"results": npc_results
	}

static func process_single_npc_monthly_cycle(
	npc: Dictionary,
	tax_rules: Dictionary,
	current_month: int,
	current_year: int,
	transaction_date: String,
	cash_revenue_override: float = -1.0
) -> Dictionary:
	var gross_revenue: float = float(npc.get("gross_monthly_revenue", 0.0))
	var monthly_costs: float = float(npc.get("monthly_costs", 0.0))
	var net_worth: float = float(npc.get("net_worth", 0.0))

	var economy_result := EconomyProcessor.process_monthly_cash_flow(
		float(npc.get("cash", 0.0)),
		cash_revenue_override if cash_revenue_override >= 0.0 else gross_revenue
	)
	var monthly_result: float = float(economy_result.get("monthly_result", 0.0))
	var updated_npc := Participant.add_cash(npc, monthly_result)

	var monthly_property_tax := Participant.calculate_monthly_property_tax(npc)
	var property_tax_override := monthly_property_tax if monthly_property_tax > 0.0 else -1.0
	var new_bills := EconomyProcessor.generate_monthly_bills(
		gross_revenue,
		monthly_costs,
		net_worth,
		tax_rules,
		current_month,
		current_year,
		Participant.calculate_taxable_property_value(npc),
		int(npc.get("level", Participant.LEVEL_APPRENTICE)),
		property_tax_override
	)
	for bill in new_bills:
		updated_npc = Participant.add_pending_bill(updated_npc, bill)

	var payment_decision := NpcDecisionProcessor.decide_bill_payment(updated_npc)
	var payment_result := _apply_npc_bill_payment_decision(updated_npc, payment_decision)
	updated_npc = payment_result.get("participant", updated_npc)

	if monthly_result != 0.0:
		var category: String = "monthly_income" if monthly_result > 0.0 else "monthly_expense"
		var flow_type: String = "income" if monthly_result > 0.0 else "expense"
		updated_npc = Participant.record_transaction(
			updated_npc,
			_create_transaction(transaction_date, category, monthly_result, "Receita bruta mensal NPC", flow_type, "core", "")
		)

	var total_paid: float = float(payment_result.get("total_paid", 0.0))
	if total_paid > 0.0:
		updated_npc = Participant.record_transaction(
			updated_npc,
			_create_transaction(transaction_date, "bill_payment", -total_paid, "Pagamento de contas NPC", "expense", "core", "")
		)

	return {
		"participant_id": str(updated_npc.get("id", "")),
		"participant": updated_npc,
		"economy_result": economy_result,
		"new_bills": new_bills,
		"payment_decision": payment_decision,
		"payment_result": payment_result,
		"monthly_result": monthly_result,
		"total_paid": total_paid
	}

static func _apply_npc_bill_payment_decision(npc: Dictionary, payment_decision: Dictionary) -> Dictionary:
	var mode := str(payment_decision.get("mode", "none"))
	if mode == "all":
		return Participant.pay_pending_bills(npc)

	var updated_npc := npc.duplicate(true)
	var paid_bills: Array = []
	var unpaid_bills: Array = []
	var total_paid := 0.0
	var bill_indexes: Array = payment_decision.get("bill_indexes", [])

	for bill_index_data in bill_indexes:
		var bill_index := int(bill_index_data)
		var result := Participant.pay_pending_bill(updated_npc, bill_index)
		updated_npc = result.get("participant", updated_npc)
		total_paid += float(result.get("total_paid", 0.0))
		paid_bills.append_array(result.get("paid_bills", []))
		unpaid_bills.append_array(result.get("unpaid_bills", []))

	if mode == "none":
		var bills: Array = updated_npc.get("pending_bills", [])
		for bill_data in bills:
			if typeof(bill_data) != TYPE_DICTIONARY:
				continue
			var bill: Dictionary = bill_data
			if not bool(bill.get("paid", false)):
				unpaid_bills.append(bill)

	return {
		"participant": updated_npc,
		"paid_bills": paid_bills,
		"total_paid": total_paid,
		"unpaid_bills": unpaid_bills,
		"remaining_cash": float(updated_npc.get("cash", 0.0)),
		"ok": total_paid > 0.0 or mode == "none",
		"reason": str(payment_decision.get("reason", mode))
	}

static func _create_transaction(
	transaction_date: String,
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	source_module: String = "",
	asset_id: String = ""
) -> Dictionary:
	return {
		"date": transaction_date,
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": source_module,
		"asset_id": asset_id
	}
