extends GutTest

# Testes para BankProcessor — Módulo 11: Bancos, Crédito e Financiamentos

const BankProcessor := preload("res://scripts/core/bank_processor.gd")
const BankFlowProcessor := preload("res://scripts/core/bank_flow_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const Participant := preload("res://scripts/participants/participant.gd")

var _rules: Dictionary = {}
var _participant: Dictionary = {}
var _rich_participant: Dictionary = {}
var _poor_participant: Dictionary = {}

func before_each() -> void:
	_rules = _create_test_rules()
	_participant = _create_test_participant("test_player", "Test Player", 100000.0, 50000.0, 200000.0)
	_rich_participant = _create_test_participant("rich", "Rich", 500000.0, 350000.0, 3500000.0)
	_poor_participant = _create_test_participant("poor", "Poor", 10000.0, 2000.0, 15000.0)

# ═══════════════════════════════════════════════════════════
# Testes de Análise de Crédito
# ═══════════════════════════════════════════════════════════

func test_analyze_credit_good_participant():
	# Participante com boa renda e patrimônio deve ter score alto
	var analysis := BankProcessor.analyze_credit(_rich_participant, _rules)
	
	assert_true(analysis.get("approved", false), "Rich participant should be approved")
	assert_gt(analysis.get("score", 0.0), 50.0, "Score should be > 50")
	assert_gt(analysis.get("credit_limit", 0.0), 0.0, "Should have credit limit")

func test_analyze_credit_poor_participant():
	# Participante com baixa renda pode ter score baixo
	var analysis := BankProcessor.analyze_credit(_poor_participant, _rules)
	
	assert_false(analysis.get("approved", false) if analysis.get("score", 0.0) < 30.0 else true, "Poor participant may be rejected")

func test_analyze_credit_blocked_by_restriction():
	# Participante com restrição de crédito deve ser rejeitado
	var restricted = _participant.duplicate(true)
	restricted["restrictions"] = ["credit_blocked"]
	
	var analysis := BankProcessor.analyze_credit(restricted, _rules)
	
	assert_false(analysis.get("approved", false), "Should not approve with credit restriction")

func test_analyze_credit_risk_bands():
	# Diferentes perfis devem gerar diferentes faixas de risco
	var poor_analysis := BankProcessor.analyze_credit(_poor_participant, _rules)
	var rich_analysis := BankProcessor.analyze_credit(_rich_participant, _rules)
	
	# O participante rico deve ter score maior que o pobre
	assert_gt(rich_analysis.get("score", 0.0), poor_analysis.get("score", 0.0), "Rich should have higher score")

func test_analyze_credit_with_specialist_bonus():
	# Participante com especialista de crédito deve ter bônus no score
	var participant_with_specialist = _participant.duplicate(true)
	participant_with_specialist["professionals"] = [
		{
			"type_id": "especialista_credito",
			"name": "Credit Specialist",
			"category": "credito",
			"level": 1,
			"monthly_cost": 5000.0,
			"active": true
		}
	]
	
	var analysis := BankProcessor.analyze_credit(participant_with_specialist, _rules)
	
	assert_true(analysis.get("approved", false), "Should be approved with specialist")

# ═══════════════════════════════════════════════════════════
# Testes de Empréstimos
# ═══════════════════════════════════════════════════════════

func test_request_loan_success():
	var result := BankProcessor.request_loan(_rich_participant, 50000.0, 12, _rules)
	
	assert_true(result.get("ok", false), "Loan should be approved")
	assert_has(result, "contract", "Should return a contract")
	assert_eq(result["contract"].get("type", ""), "loan", "Contract type should be 'loan'")
	assert_eq(result["contract"].get("original_amount", 0.0), 50000.0, "Amount should match")
	assert_eq(result["contract"].get("term_months", 0), 12, "Term should match")
	assert_eq(result["contract"].get("status", ""), "active", "Contract should be active")

func test_request_loan_negative_amount():
	var result := BankProcessor.request_loan(_rich_participant, -1000.0, 12, _rules)
	
	assert_false(result.get("ok", false), "Should reject negative amount")

func test_request_loan_above_limit():
	# Participante pobre tentando empréstimo grande deve ser rejeitado
	var result := BankProcessor.request_loan(_poor_participant, 50000.0, 12, _rules)
	
	assert_false(result.get("ok", false), "Should reject loan above limit for poor participant")

func test_request_loan_exceeds_max_active():
	# Participante com muitos contratos ativos deve ser rejeitado
	var overloaded = _participant.duplicate(true)
	overloaded["debts"] = [
		{"contract_id": "loan_1", "type": "loan", "status": "active", "original_amount": 10000.0, "remaining_balance": 5000.0},
		{"contract_id": "loan_2", "type": "loan", "status": "active", "original_amount": 10000.0, "remaining_balance": 5000.0},
		{"contract_id": "loan_3", "type": "loan", "status": "active", "original_amount": 10000.0, "remaining_balance": 5000.0},
	]
	
	var result := BankProcessor.request_loan(overloaded, 10000.0, 12, _rules)
	
	assert_false(result.get("ok", false), "Should reject when max active loans reached")

# ═══════════════════════════════════════════════════════════
# Testes de Financiamento
# ═══════════════════════════════════════════════════════════

func test_request_financing_success():
	var property := {"market_value": 300000.0, "type": "land"}
	var result := BankProcessor.request_financing(_rich_participant, 200000.0, 50000.0, 60, _rules, property)
	
	assert_true(result.get("ok", false), "Financing should be approved")
	assert_has(result, "contract", "Should return a contract")
	assert_eq(result["contract"].get("type", ""), "financing", "Contract type should be 'financing'")

func test_request_financing_insufficient_downpayment():
	# Entrada abaixo do mínimo deve ser rejeitada
	var property := {"market_value": 100000.0, "type": "land"}
	var result := BankProcessor.request_financing(_rich_participant, 200000.0, 10000.0, 60, _rules, property)
	
	assert_false(result.get("ok", false), "Should reject insufficient down payment")

func test_request_financing_max_term():
	var property := {"market_value": 500000.0, "type": "land"}
	# Termo acima do máximo (120) deve ser validado; o max real é 120 pelo CSV
	var result := BankProcessor.request_financing(_rich_participant, 100000.0, 25000.0, 150, _rules, property)
	
	assert_false(result.get("ok", false), "Should reject term above max 120 months")

# ═══════════════════════════════════════════════════════════
# Testes de Pagamento de Parcelas (SAC)
# ═══════════════════════════════════════════════════════════

func test_pay_installment_success():
	var contract := _create_test_contract("loan", 12000.0, 0.02, 12, "test_player")
	var result: Dictionary = BankProcessor.pay_installment(_participant, contract, 1, 2026)
	
	assert_true(result.get("ok", false), "Payment should succeed")
	assert_has(result, "installment", "Should return installment value")

func test_pay_installment_insufficient_cash():
	# Participante sem caixa suficiente deve ter parcela recusada
	var poor = _poor_participant.duplicate(true)
	var contract := _create_test_contract("loan", 50000.0, 0.05, 6, "poor")
	var result: Dictionary = BankProcessor.pay_installment(poor, contract, 1, 2026)
	
	assert_false(result.get("ok", false), "Payment should fail with insufficient cash")

func test_pay_installment_reduces_balance():
	var contract := _create_test_contract("loan", 12000.0, 0.02, 12, "test_player")
	var initial_balance: float = float(contract.get("remaining_balance", 0.0))
	
	var result: Dictionary = BankProcessor.pay_installment(_participant, contract, 1, 2026)
	
	assert_lt(result["contract"].get("remaining_balance", initial_balance), initial_balance, "Balance should decrease after payment")
	assert_eq(result["contract"].get("paid_months", 0), 1, "Paid months should increment")

func test_pay_installment_paid_off():
	# Pagamento final deve marcar contrato como quitado
	var small_contract := _create_test_contract("loan", 1000.0, 0.02, 1, "test_player")
	
	var result: Dictionary = BankProcessor.pay_installment(_rich_participant, small_contract, 1, 2026)
	
	assert_true(result.get("ok", false), "Final payment should succeed")
	assert_eq(result["contract"].get("status", ""), "paid", "Contract should be marked as paid")
	assert_true(result.get("paid_off", false), "Should indicate paid off")

# ═══════════════════════════════════════════════════════════
# Testes de Cobrança Mensal
# ═══════════════════════════════════════════════════════════

func test_monthly_collection_no_debts():
	# Participante sem dívidas não deve ter alterações
	var result := BankProcessor.process_monthly_collection(_participant, _rules, 2, 2026, true)
	
	assert_eq(result.get("installments_paid", []).size(), 0, "No payments should be made")
	assert_eq(result.get("installments_missed", []).size(), 0, "No missed payments")

func test_monthly_collection_pays_installment():
	# Participante com dívida ativa deve pagar parcela no ciclo mensal
	var participant_with_debt = _participant.duplicate(true)
	var contract := _create_test_contract("loan", 6000.0, 0.02, 6, "test_player")
	participant_with_debt["debts"] = [contract]
	
	var result := BankProcessor.process_monthly_collection(participant_with_debt, _rules, 3, 2026, true)
	
	assert_eq(result.get("installments_paid", []).size(), 1, "One installment should be paid")
	assert_gt(result.get("total_paid", 0.0), 0.0, "Total paid should be > 0")

func test_monthly_collection_misses_installment():
	# Participante sem caixa suficiente deve ter parcela como não paga
	var poor_with_debt = _poor_participant.duplicate(true)
	var contract := _create_test_contract("loan", 50000.0, 0.05, 6, "poor")
	poor_with_debt["debts"] = [contract]
	
	var result := BankProcessor.process_monthly_collection(poor_with_debt, _rules, 3, 2026, true)
	
	assert_eq(result.get("installments_missed", []).size(), 1, "Installment should be missed")
	assert_gt(result.get("total_missed", 0.0), 0.0, "Total missed should be > 0")

func test_build_collection_events_returns_event_payloads_without_emitting():
	var result := {
		"installments_paid": [{"contract_id": "loan_paid", "amount": 1000.0}],
		"installments_missed": [{"contract_id": "loan_missed", "amount": 500.0}],
		"late_fees": [{"contract_id": "loan_missed", "amount": 25.0}],
		"defaulted_contracts": ["loan_defaulted"],
		"total_paid": 1000.0,
		"total_missed": 500.0,
	}

	var events := BankProcessor.build_collection_events("player", result)
	var event_names := []
	for event in events:
		event_names.append(str(event.get("name", "")))

	assert_eq(events.size(), 5)
	assert_true(event_names.has(EventCatalog.LOAN_INSTALLMENT_PAID))
	assert_true(event_names.has(EventCatalog.LOAN_INSTALLMENT_MISSED))
	assert_true(event_names.has(EventCatalog.LOAN_LATE_FEE_APPLIED))
	assert_true(event_names.has(EventCatalog.LOAN_DEFAULTED))
	assert_true(event_names.has(EventCatalog.MONTHLY_COLLECTION_PROCESSED))
	assert_eq(events[0].get("data", {}).get("participant_id"), "player")

# ═══════════════════════════════════════════════════════════
# Testes de Cálculo de Dívida Total
# ═══════════════════════════════════════════════════════════

func test_calculate_total_debt_no_debts():
	var total := BankProcessor.calculate_total_debt(_participant)
	
	assert_eq(total, 0.0, "Total debt should be 0")

func test_calculate_total_debt_multiple():
	var participant_with_debts = _participant.duplicate(true)
	participant_with_debts["debts"] = [
		{"contract_id": "loan_1", "remaining_balance": 10000.0, "status": "active"},
		{"contract_id": "loan_2", "remaining_balance": 25000.0, "status": "active"},
	]
	
	var total := BankProcessor.calculate_total_debt(participant_with_debts)
	
	assert_eq(total, 35000.0, "Total debt should be sum of balances")

# ═══════════════════════════════════════════════════════════
# Testes de Contratos Ativos
# ═══════════════════════════════════════════════════════════

func test_get_active_contracts():
	var participant_with_debts = _participant.duplicate(true)
	participant_with_debts["debts"] = [
		{"contract_id": "loan_1", "remaining_balance": 10000.0, "status": "active"},
		{"contract_id": "loan_2", "remaining_balance": 0.0, "status": "paid"},
		{"contract_id": "loan_3", "remaining_balance": 5000.0, "status": "defaulted"},
	]
	
	var active := BankProcessor.get_active_contracts(participant_with_debts)
	
	assert_eq(active.size(), 1, "Only one contract should be active")

func test_bank_flow_request_loan_updates_participant_transaction_and_event():
	var result := BankFlowProcessor.request_player_loan(
		_rich_participant,
		50000.0,
		12,
		_rules,
		[],
		"Ano 1, Mês 1, Dia 1"
	)

	assert_true(result.get("ok", false), "Flow should approve and apply loan")

	var participant: Dictionary = result.get("participant", {})
	assert_eq(participant.get("debts", []).size(), 1, "Flow should add debt to participant")
	assert_eq(float(participant.get("cash", 0.0)), float(_rich_participant.get("cash", 0.0)) + 50000.0, "Flow should credit loan amount to cash")

	var ledger: Array = participant.get("financial_ledger", [])
	assert_eq(ledger.size(), 1, "Flow should record loan transaction")
	assert_eq(str(ledger[0].get("date", "")), "Ano 1, Mês 1, Dia 1", "Transaction should keep game date")

	var events: Array = result.get("events", [])
	assert_eq(events.size(), 1, "Flow should return one event")
	assert_eq(str(events[0].get("name", "")), EventCatalog.LOAN_GRANTED)

func test_bank_flow_request_loan_respects_participant_credit_block():
	var restricted := Participant.set_legal_state(_rich_participant, Participant.LEGAL_RESTRICTED)
	var result := BankFlowProcessor.request_player_loan(
		restricted,
		50000.0,
		12,
		_rules,
		[],
		"Ano 1, Mês 1, Dia 1"
	)

	assert_false(result.get("ok", false), "Flow should reject loan when Participant blocks credit")
	assert_eq(str(result.get("reason", "")), "Crédito bloqueado por reputação empresarial ou estado legal.")

	var participant: Dictionary = result.get("participant", {})
	assert_eq(participant.get("debts", []).size(), 0, "Blocked credit should not add debt")
	assert_eq(participant.get("financial_ledger", []).size(), 0, "Blocked credit should not record transaction")
	assert_eq(result.get("events", []).size(), 0, "Blocked credit should not emit events")

func test_bank_flow_request_financing_respects_participant_credit_block():
	var restricted := Participant.set_legal_state(_rich_participant, Participant.LEGAL_RESTRICTED)
	var property := {"market_value": 300000.0, "type": "land"}
	var result := BankFlowProcessor.request_player_financing(
		restricted,
		200000.0,
		50000.0,
		60,
		_rules,
		property,
		"Ano 1, Mês 1, Dia 1"
	)

	assert_false(result.get("ok", false), "Flow should reject financing when Participant blocks credit")
	assert_eq(str(result.get("reason", "")), "Crédito bloqueado por reputação empresarial ou estado legal.")

	var participant: Dictionary = result.get("participant", {})
	assert_eq(participant.get("debts", []).size(), 0, "Blocked financing should not add debt")
	assert_eq(participant.get("financial_ledger", []).size(), 0, "Blocked financing should not record transaction")
	assert_eq(result.get("events", []).size(), 0, "Blocked financing should not emit events")

func test_bank_flow_monthly_collection_updates_player_npcs_and_events():
	var player_with_debt := _rich_participant.duplicate(true)
	player_with_debt["debts"] = [_create_test_contract("loan", 12000.0, 0.02, 12, "rich")]

	var npc_with_debt := _create_test_participant("npc_001", "NPC", 100000.0, 50000.0, 200000.0)
	npc_with_debt["debts"] = [_create_test_contract("loan", 6000.0, 0.02, 12, "npc_001")]

	var result := BankFlowProcessor.process_monthly_credit_collection(
		player_with_debt,
		[npc_with_debt],
		_rules,
		2,
		2026
	)

	var updated_player: Dictionary = result.get("player", {})
	var updated_npcs: Array = result.get("npcs", [])
	var events: Array = result.get("events", [])

	assert_lt(float(updated_player.get("cash", 0.0)), float(player_with_debt.get("cash", 0.0)))
	assert_eq(updated_npcs.size(), 1)
	assert_lt(float(updated_npcs[0].get("cash", 0.0)), float(npc_with_debt.get("cash", 0.0)))
	assert_gt(events.size(), 0, "Flow should return bank events for GameState to emit")

# ═══════════════════════════════════════════════════════════
# Helpers
# ═══════════════════════════════════════════════════════════

func _create_test_rules() -> Dictionary:
	# Simula as regras carregadas do CSV
	return {
		"loan_interest_base": {"id": "loan_interest_base", "value": 0.02},
		"loan_interest_good": {"id": "loan_interest_good", "value": 0.035},
		"loan_interest_weak": {"id": "loan_interest_weak", "value": 0.08},
		"loan_interest_critical": {"id": "loan_interest_critical", "value": 0.12},
		"financing_annual_rate": {"id": "financing_annual_rate", "value": 0.08},
		"financing_max_term": {"id": "financing_max_term", "value": 120},
		"financing_min_downpayment": {"id": "financing_min_downpayment", "value": 0.20},
		"loan_max_term": {"id": "loan_max_term", "value": 36},
		"loan_min_amount": {"id": "loan_min_amount", "value": 5000.0},
		"loan_max_debt_to_income": {"id": "loan_max_debt_to_income", "value": 0.40},
		"credit_score_reputation_weight": {"id": "credit_score_reputation_weight", "value": 0.30},
		"credit_score_income_weight": {"id": "credit_score_income_weight", "value": 0.40},
		"credit_score_asset_weight": {"id": "credit_score_asset_weight", "value": 0.30},
		"default_grace_months": {"id": "default_grace_months", "value": 1},
		"late_fee_rate": {"id": "late_fee_rate", "value": 0.05},
		"default_reputation_penalty": {"id": "default_reputation_penalty", "value": -10.0},
		"default_legal_escalation_threshold": {"id": "default_legal_escalation_threshold", "value": 3},
		"guarantee_loan_pct": {"id": "guarantee_loan_pct", "value": 0.60},
		"guarantee_financing_pct": {"id": "guarantee_financing_pct", "value": 0.80},
		"max_loans_active": {"id": "max_loans_active", "value": 3},
		"max_financings_active": {"id": "max_financings_active", "value": 2},
		"credit_specialist_interest_reduction": {"id": "credit_specialist_interest_reduction", "value": 0.10},
		"credit_specialist_approval_bonus": {"id": "credit_specialist_approval_bonus", "value": 10.0},
	}

func _create_test_participant(id: String, name: String, cash: float, monthly_income: float, net_worth: float) -> Dictionary:
	return {
		"id": id,
		"name": name,
		"type": "player",
		"cash": cash,
		"monthly_income": monthly_income,
		"net_worth": net_worth,
		"gross_monthly_revenue": monthly_income,
		"monthly_costs": 0.0,
		"level": 3,
		"reputation": {
			"institutional": 10.0,
			"social": 5.0,
			"business": 15.0
		},
		"assets": [
			{"id": "asset_1", "type": "land", "market_value": 100000.0},
		],
		"debts": [],
		"titles": [],
		"professionals": [],
		"financial_ledger": [],
		"legal_state": "regular",
		"restrictions": [],
		"pending_bills": [],
		"manual_monthly_revenue": 0.0,
		"manual_net_worth_adjustment": 0.0,
	}

func _create_test_contract(contract_type: String, amount: float, interest_rate: float, term_months: int, participant_id: String) -> Dictionary:
	return {
		"contract_id": "%s_%s_test" % [contract_type, participant_id],
		"type": contract_type,
		"status": "active",
		"participant_id": participant_id,
		"original_amount": amount,
		"remaining_balance": amount,
		"interest_rate": interest_rate,
		"term_months": term_months,
		"paid_months": 0,
		"missed_months": 0,
		"missed_installments": [],
		"payment_history": [],
		"guarantee_assets": [],
	}
