## BankProcessor — Sistema de Bancos, Crédito e Financiamentos
##
## Módulo 11 — Processador estático de regras de crédito:
##   - Empréstimos pessoais e empresariais
##   - Financiamento imobiliário para construção
##   - Análise de risco e score de crédito
##   - Garantias e colateral
##   - Cobrança e inadimplência
##   - Parcelamento e amortização (SAC)
##
## Padrão RefCounted estático (Módulo 6):
## recebe dados, processa regras, retorna resultados para GameState aplicar.
##
## Integra-se ao GameState.advance_day() no ciclo mensal.
## Retorna payloads de eventos para o GameState emitir via EventBus.
##
## Dependências:
##   Participant (static) — caixa, dívidas, reputação, ativos
##   GameState (autoload) — player, npcs, regras
##   EventCatalog — nomes oficiais de eventos de crédito

extends RefCounted

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const Participant := preload("res://scripts/participants/participant.gd")

# ─── Constantes de contrato ──────────────────────────────
const CONTRACT_TYPE_LOAN := "loan"
const CONTRACT_TYPE_FINANCING := "financing"

# ─── Status de contrato ──────────────────────────────────
const CONTRACT_ACTIVE := "active"
const CONTRACT_PAID := "paid"
const CONTRACT_DEFAULTED := "defaulted"
const CONTRACT_FORECLOSED := "foreclosed"

# ─── Chaves CSV ──────────────────────────────────────────
const CREDIT_RULES_CSV := "res://data/balance/credit_rules.csv"

# ─── Cache de regras ─────────────────────────────────────
static var _rules_cache: Dictionary = {}
static var _rules_loaded: bool = false

# ═══════════════════════════════════════════════════════════
# API Pública — Contratos
# ═══════════════════════════════════════════════════════════

## Analisa o risco de crédito de um participante.
## Retorna dicionário com score (0-100), faixa de risco, taxa de juros sugerida e elegibilidade.
static func analyze_credit(
	participant: Dictionary,
	rules: Dictionary,
	loan_amount: float = 0.0,
	guarantee_assets: Array = []
) -> Dictionary:
	if rules.is_empty():
		rules = _get_rules()
	
	var score := _calculate_credit_score(participant, rules)
	var risk_band := _get_risk_band(score)
	var approved := score >= 30.0
	
	# Verifica restrições de crédito
	if Participant.has_restriction(participant, Participant.RESTRICTION_CREDIT):
		approved = false
	
	# Verifica renda mínima para o valor solicitado
	if approved and loan_amount > 0.0:
		var max_debt_to_income := _get_rule_value(rules, "loan_max_debt_to_income", 0.40)
		var monthly_income := float(participant.get("monthly_income", 0.0))
		var existing_debt_payments := _get_total_debt_monthly_payments(participant)
		var max_allowed_payment := monthly_income * max_debt_to_income
		var estimated_payment := _estimate_monthly_payment(loan_amount, _get_interest_rate_for_band(risk_band, rules), 12)
		
		if existing_debt_payments + estimated_payment > max_allowed_payment:
			approved = false
	
	# Bônus por especialista de crédito
	var approval_bonus := _get_credit_specialist_bonus(participant, "approval_bonus", rules)
	score = clamp(score + approval_bonus, 0.0, 100.0)
	
	# Se tem especialista, reavalia aprovação
	if not approved and score >= 25.0:
		if _has_credit_specialist(participant):
			approved = true
	
	var interest_rate := _get_interest_rate_for_band(risk_band, rules)
	
	# Redução de juros por especialista de crédito
	var reduction := _get_credit_specialist_bonus(participant, "interest_reduction", rules) * interest_rate
	interest_rate = max(0.01, interest_rate - reduction)
	
	# Limite de crédito baseado em garantias
	var credit_limit := 0.0
	if not guarantee_assets.is_empty():
		credit_limit = _calculate_guarantee_limit(guarantee_assets, rules, CONTRACT_TYPE_LOAN)
	
	# Se não há garantias, usa patrimônio líquido como referência
	if credit_limit <= 0.0:
		var net_worth := float(participant.get("net_worth", 0.0))
		credit_limit = net_worth * 0.3  # até 30% do patrimônio sem garantia
	
	return {
		"score": score,
		"risk_band": risk_band,
		"approved": approved,
		"interest_rate": interest_rate,
		"credit_limit": credit_limit,
		"max_monthly_payment": _get_max_monthly_payment(participant, rules),
		"existing_debt_count": _get_active_contract_count(participant),
	}

## Solicita um empréstimo pessoal/empresarial.
## Retorna dicionário com contrato ou erro.
static func request_loan(
	participant: Dictionary,
	amount: float,
	term_months: int,
	rules: Dictionary,
	guarantee_assets: Array = []
) -> Dictionary:
	if rules.is_empty():
		rules = _get_rules()
	
	# Validações básicas
	if amount <= 0.0:
		return {"ok": false, "reason": "Valor do empréstimo deve ser positivo."}
	
	var min_amount := _get_rule_value(rules, "loan_min_amount", 5000.0)
	if amount < min_amount:
		return {"ok": false, "reason": "Valor mínimo do empréstimo é R$ %.2f." % min_amount}
	
	var max_term := int(_get_rule_value(rules, "loan_max_term", 36))
	if term_months > max_term:
		return {"ok": false, "reason": "Prazo máximo é %d meses." % max_term}
	
	# Verifica limite de contratos ativos
	var max_active := int(_get_rule_value(rules, "max_loans_active", 3))
	var active_count := _get_active_contract_count(participant, CONTRACT_TYPE_LOAN)
	if active_count >= max_active:
		return {"ok": false, "reason": "Limite de %d empréstimos ativos atingido." % max_active}
	
	# Análise de crédito
	var analysis := analyze_credit(participant, rules, amount, guarantee_assets)
	if not analysis.get("approved", false):
		return {"ok": false, "reason": "Crédito não aprovado. Score: %.1f. Risco: %s." % [analysis.get("score", 0.0), analysis.get("risk_band", "desconhecido")]}
	
	# Verifica limite de crédito
	var credit_limit: float = float(analysis.get("credit_limit", 0.0))
	if amount > credit_limit:
		return {"ok": false, "reason": "Valor acima do limite de crédito (R$ %.2f)." % credit_limit}
	
	# Verifica capacidade de pagamento mensal
	var interest_rate: float = float(analysis.get("interest_rate", 0.05))
	var installment := _calculate_sac_first_installment(amount, interest_rate, term_months)
	var max_payment: float = float(analysis.get("max_monthly_payment", 0.0))
	if installment > max_payment:
		return {"ok": false, "reason": "Parcela mensal (R$ %.2f) excede capacidade de pagamento (R$ %.2f)." % [installment, max_payment]}
	
	# Cria o contrato
	var contract := _create_contract(
		CONTRACT_TYPE_LOAN,
		amount,
		interest_rate,
		term_months,
		str(participant.get("id", "")),
		guarantee_assets,
		rules
	)
	
	return {"ok": true, "contract": contract}

## Solicita um financiamento imobiliário para construção.
## Retorna dicionário com contrato ou erro.
static func request_financing(
	participant: Dictionary,
	total_amount: float,
	down_payment: float,
	term_months: int,
	rules: Dictionary,
	property_asset: Dictionary = {}
) -> Dictionary:
	if rules.is_empty():
		rules = _get_rules()
	
	# Validações básicas
	if total_amount <= 0.0:
		return {"ok": false, "reason": "Valor total do financiamento deve ser positivo."}
	
	var min_down_payment_pct := _get_rule_value(rules, "financing_min_downpayment", 0.20)
	var min_down_payment := total_amount * min_down_payment_pct
	if down_payment < min_down_payment:
		return {"ok": false, "reason": "Entrada mínima é R$ %.2f (%.1f%% do total)." % [min_down_payment, min_down_payment_pct * 100.0]}
	
	# Verifica se participante pode pagar a entrada
	if float(participant.get("cash", 0.0)) < down_payment:
		return {"ok": false, "reason": "Saldo insuficiente para a entrada de R$ %.2f." % down_payment}
	
	var max_term := int(_get_rule_value(rules, "financing_max_term", 120))
	if term_months > max_term:
		return {"ok": false, "reason": "Prazo máximo é %d meses." % max_term}
	
	# Verifica garantia: o próprio imóvel financiado
	var guarantee_pct := _get_rule_value(rules, "guarantee_financing_pct", 0.80)
	var financed_amount := total_amount - down_payment
	var guarantee_value := 0.0
	if not property_asset.is_empty():
		guarantee_value = float(property_asset.get("market_value", 0.0)) * guarantee_pct
	else:
		# Sem imóvel específico, usa uma estimativa conservadora
		guarantee_value = financed_amount * 0.9
	
	# Verifica limite de contratos ativos
	var max_active := int(_get_rule_value(rules, "max_financings_active", 2))
	var active_count := _get_active_contract_count(participant, CONTRACT_TYPE_FINANCING)
	if active_count >= max_active:
		return {"ok": false, "reason": "Limite de %d financiamentos ativos atingido." % max_active}
	
	if financed_amount > guarantee_value:
		return {"ok": false, "reason": "Valor financiado (R$ %.2f) excede o valor da garantia (R$ %.2f)." % [financed_amount, guarantee_value]}
	
	# Análise de crédito simplificada para financiamento (usa regras mais amenas)
	var score := _calculate_credit_score(participant, rules)
	var annual_rate := _get_rule_value(rules, "financing_annual_rate", 0.08)
	var monthly_rate := _calculate_monthly_rate_from_annual(annual_rate)
	
	# Financiamento tem critérios mais brandos (imóvel como garantia forte)
	if score < 20.0:
		return {"ok": false, "reason": "Score de crédito muito baixo para financiamento (%.1f)." % score}
	
	# Cria o contrato
	var contract := _create_contract(
		CONTRACT_TYPE_FINANCING,
		financed_amount,
		monthly_rate,
		term_months,
		str(participant.get("id", "")),
		[property_asset] if not property_asset.is_empty() else [],
		rules
	)
	contract["down_payment"] = down_payment
	contract["total_amount"] = total_amount
	contract["annual_interest_rate"] = annual_rate
	
	return {"ok": true, "contract": contract, "down_payment": down_payment}

## Processa pagamento de parcela de um contrato.
## Retorna dicionário com contrato atualizado e resultado financeiro.
static func pay_installment(
	participant: Dictionary,
	contract: Dictionary,
	current_month: int,
	current_year: int
) -> Dictionary:
	var updated_participant := participant.duplicate(true)
	var updated_contract := contract.duplicate(true)
	
	if str(updated_contract.get("status", CONTRACT_ACTIVE)) != CONTRACT_ACTIVE:
		return {"ok": false, "reason": "Contrato não está ativo.", "participant": updated_participant, "contract": updated_contract}
	
	# Calcula parcela do mês (SAC)
	var original_amount := float(updated_contract.get("original_amount", 0.0))
	var interest_rate := float(updated_contract.get("interest_rate", 0.02))
	var term_months := int(updated_contract.get("term_months", 12))
	var paid_months := int(updated_contract.get("paid_months", 0))
	var remaining_balance := float(updated_contract.get("remaining_balance", original_amount))
	
	var amortization := original_amount / term_months
	var interest := remaining_balance * interest_rate
	var installment := _round_to(amortization + interest, 2)
	
	# Verifica se pode pagar
	var cash := float(updated_participant.get("cash", 0.0))
	if cash < installment:
		# Marca como atrasada
		var missed_months := int(updated_contract.get("missed_months", 0)) + 1
		updated_contract["missed_months"] = missed_months
		updated_contract["last_missed_month"] = current_month
		updated_contract["last_missed_year"] = current_year
		
		var missed_installments: Array = updated_contract.get("missed_installments", [])
		missed_installments.append({
			"due_month": current_month,
			"due_year": current_year,
			"amount": installment,
			"remaining_balance_at_due": remaining_balance
		})
		updated_contract["missed_installments"] = missed_installments
		
		return {
			"ok": false,
			"reason": "Saldo insuficiente para parcela de R$ %.2f." % installment,
			"participant": updated_participant,
			"contract": updated_contract,
			"installment": installment,
			"amortization": amortization,
			"interest": interest
		}
	
	# Processa pagamento
	updated_participant["cash"] = cash - installment
	updated_contract["remaining_balance"] = _round_to(remaining_balance - amortization, 2)
	updated_contract["paid_months"] = paid_months + 1
	updated_contract["missed_months"] = 0  # zera atrasos ao pagar
	
	# Registra histórico de pagamento
	var payment_history: Array = updated_contract.get("payment_history", [])
	payment_history.append({
		"month": current_month,
		"year": current_year,
		"amount_paid": installment,
		"amortization": amortization,
		"interest": interest,
		"remaining_balance": updated_contract["remaining_balance"]
	})
	updated_contract["payment_history"] = payment_history
	
	# Verifica se quitou
	if updated_contract["remaining_balance"] <= 0.0:
		updated_contract["status"] = CONTRACT_PAID
		updated_contract["remaining_balance"] = 0.0
	
	# Atualiza patrimônio e dívidas
	updated_participant["net_worth"] = Participant.calculate_net_worth(updated_participant)
	
	# Registra transação
	updated_participant = Participant.record_transaction(updated_participant, {
		"date": "%d/%d" % [current_month, current_year],
		"category": "debt_payment",
		"amount": -installment,
		"description": "Parcela %d/%d: %s (R$ %.2f)" % [paid_months + 1, term_months, str(updated_contract.get("contract_id", "")), installment],
		"flow_type": "expense",
		"source_module": "bank",
		"asset_id": str(updated_contract.get("contract_id", ""))
	})
	
	return {
		"ok": true,
		"participant": updated_participant,
		"contract": updated_contract,
		"installment": installment,
		"amortization": amortization,
		"interest": interest,
		"paid_months": paid_months + 1,
		"total_months": term_months,
		"remaining_balance": updated_contract["remaining_balance"],
		"paid_off": updated_contract["status"] == CONTRACT_PAID
	}

## Processa cobrança de todos os contratos ativos de um participante no ciclo mensal.
## Aplica multas por atraso e escalada legal.
## Chamado por GameState.advance_day() quando month_changed.
static func process_monthly_collection(
	participant: Dictionary,
	rules: Dictionary,
	month: int,
	year: int,
	is_player: bool
) -> Dictionary:
	if rules.is_empty():
		rules = _get_rules()
	
	var result: Dictionary = {
		"participant": participant.duplicate(true),
		"contracts_updated": [],
		"installments_paid": [],
		"installments_missed": [],
		"late_fees": [],
		"defaulted_contracts": [],
		"default_threshold_reached": false,
		"total_paid": 0.0,
		"total_missed": 0.0,
	}
	
	var updated: Dictionary = participant.duplicate(true)
	var debts: Array = updated.get("debts", [])
	
	if debts.is_empty():
		return result
	
	var updated_debts: Array = []
	var default_threshold := int(_get_rule_value(rules, "default_legal_escalation_threshold", 3))
	
	for debt in debts:
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		
		var contract_id := str(debt.get("contract_id", ""))
		var contract_type := str(debt.get("type", CONTRACT_TYPE_LOAN))
		var status := str(debt.get("status", CONTRACT_ACTIVE))
		
		# Ignora contratos já quitados ou executados
		if status != CONTRACT_ACTIVE:
			updated_debts.append(debt)
			continue
		
		# Tenta pagar parcela do mês
		var payment := pay_installment(updated, debt, month, year)
		
		if payment.get("ok", false):
			updated = payment["participant"]
			result["installments_paid"].append({
				"contract_id": contract_id,
				"amount": payment.get("installment", 0.0)
			})
			result["total_paid"] += payment.get("installment", 0.0)
			
			# Se quitou, registra
			if payment.get("paid_off", false):
				pass
			
			updated_debts.append(payment["contract"])
		else:
			# Parcela não paga
			var missed_amount: float = float(payment.get("installment", 0.0))
			result["installments_missed"].append({
				"contract_id": contract_id,
				"amount": missed_amount
			})
			result["total_missed"] += missed_amount
			
			var missed_contract: Dictionary = payment.get("contract", debt)
			var missed_months := int(missed_contract.get("missed_months", 0))
			
			# Aplica multa por atraso
			if missed_months > 0:
				var late_fee_rate: float = _get_rule_value(rules, "late_fee_rate", 0.05)
				var late_fee: float = _round_to(missed_amount * late_fee_rate, 2)
				
				if late_fee > 0.0:
					var cash := float(updated.get("cash", 0.0))
					if cash >= late_fee:
						updated["cash"] = cash - late_fee
						updated = Participant.record_transaction(updated, {
							"date": "%d/%d" % [month, year],
							"category": "late_fee",
							"amount": -late_fee,
							"description": "Multa por atraso: %s" % contract_id,
							"flow_type": "expense",
							"source_module": "bank",
							"asset_id": contract_id
						})
						result["late_fees"].append({
							"contract_id": contract_id,
							"amount": late_fee
						})
				
				# Penalidade de reputação
				if missed_months == 1:
					var rep_penalty: float = _get_rule_value(rules, "default_reputation_penalty", -10.0)
					updated = Participant.adjust_reputation(updated, "business", rep_penalty)
			
			# Escalada legal por inadimplência prolongada
			if missed_months >= default_threshold and contract_type == CONTRACT_TYPE_LOAN:
				missed_contract["status"] = CONTRACT_DEFAULTED
				result["defaulted_contracts"].append(contract_id)
				result["default_threshold_reached"] = true
				
				# Penalidade de reputação adicional
				updated = Participant.adjust_reputation(updated, "institutional", -15.0)
				updated = Participant.adjust_reputation(updated, "business", -20.0)
				
				# Aplica restrição de crédito
				updated = Participant.add_restriction(updated, Participant.RESTRICTION_CREDIT)
			
			updated_debts.append(missed_contract)
	
	updated["debts"] = updated_debts
	updated["net_worth"] = Participant.calculate_net_worth(updated)
	result["participant"] = updated
	
	return result

## Converte resultado de cobrança mensal em eventos oficiais do Módulo 11.
## Não emite EventBus diretamente; o GameState continua como orquestrador.
static func build_collection_events(participant_id: String, result: Dictionary) -> Array[Dictionary]:
	var events: Array[Dictionary] = []

	for paid in result.get("installments_paid", []):
		events.append({
			"name": EventCatalog.LOAN_INSTALLMENT_PAID,
			"data": {
				"participant_id": participant_id,
				"contract_id": paid.get("contract_id", ""),
				"amount": paid.get("amount", 0.0),
			}
		})

	for missed in result.get("installments_missed", []):
		events.append({
			"name": EventCatalog.LOAN_INSTALLMENT_MISSED,
			"data": {
				"participant_id": participant_id,
				"contract_id": missed.get("contract_id", ""),
				"amount": missed.get("amount", 0.0),
			}
		})

	for fee in result.get("late_fees", []):
		events.append({
			"name": EventCatalog.LOAN_LATE_FEE_APPLIED,
			"data": {
				"participant_id": participant_id,
				"contract_id": fee.get("contract_id", ""),
				"amount": fee.get("amount", 0.0),
				"reason": "Multa por atraso em parcela"
			}
		})

	for contract_id in result.get("defaulted_contracts", []):
		events.append({
			"name": EventCatalog.LOAN_DEFAULTED,
			"data": {
				"participant_id": participant_id,
				"contract_id": contract_id,
				"missed_months": 0,
			}
		})

	events.append({
		"name": EventCatalog.MONTHLY_COLLECTION_PROCESSED,
		"data": {
			"participant_id": participant_id,
			"installments_paid": result.get("installments_paid", []).size(),
			"installments_missed": result.get("installments_missed", []).size(),
			"late_fees": result.get("late_fees", []).size(),
			"defaulted": result.get("defaulted_contracts", []).size(),
			"total_paid": result.get("total_paid", 0.0),
			"total_missed": result.get("total_missed", 0.0),
		}
	})

	return events

## Calcula o saldo total devedor de todos os contratos de um participante.
static func calculate_total_debt(participant: Dictionary) -> float:
	var total := 0.0
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		total += float(debt.get("remaining_balance", 0.0))
	return total

## Retorna contratos ativos de um participante.
static func get_active_contracts(participant: Dictionary) -> Array[Dictionary]:
	var active: Array[Dictionary] = []
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		if str(debt.get("status", CONTRACT_ACTIVE)) == CONTRACT_ACTIVE:
			active.append(debt.duplicate(true))
	return active

## Calcula o total de parcelas mensais de dívidas ativas.
static func _get_total_debt_monthly_payments(participant: Dictionary) -> float:
	var total := 0.0
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		if str(debt.get("status", CONTRACT_ACTIVE)) != CONTRACT_ACTIVE:
			continue
		var original := float(debt.get("original_amount", 0.0))
		var term := int(debt.get("term_months", 12))
		if term <= 0:
			continue
		var amortization := original / term
		var balance := float(debt.get("remaining_balance", original))
		var rate := float(debt.get("interest_rate", 0.02))
		var interest := balance * rate
		total += amortization + interest
	return total

# ═══════════════════════════════════════════════════════════
# Métodos Internos
# ═══════════════════════════════════════════════════════════

## Calcula o score de crédito (0-100) baseado em reputação, renda e patrimônio.
static func _calculate_credit_score(participant: Dictionary, rules: Dictionary) -> float:
	var reputation_weight: float = _get_rule_value(rules, "credit_score_reputation_weight", 0.30)
	var income_weight: float = _get_rule_value(rules, "credit_score_income_weight", 0.40)
	var asset_weight: float = _get_rule_value(rules, "credit_score_asset_weight", 0.30)
	
	# Reputação empresarial (normalizada de -100..100 para 0..100)
	var business_rep := float(participant.get("reputation", {}).get("business", 0.0))
	var rep_score: float = (business_rep + 100.0) / 2.0
	
	# Renda mensal (normalizada, teto de R$ 500k+ = score 100)
	var monthly_income := float(participant.get("monthly_income", 0.0))
	var income_score: float = clamp(monthly_income / 500000.0 * 100.0, 0.0, 100.0)
	
	# Patrimônio líquido (normalizado, teto de R$ 10M+ = score 100)
	var net_worth := float(participant.get("net_worth", 0.0))
	var asset_score: float = clamp(net_worth / 10000000.0 * 100.0, 0.0, 100.0)
	
	var score: float = (rep_score * reputation_weight) + (income_score * income_weight) + (asset_score * asset_weight)
	
	# Penalidade por histórico de inadimplência
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		if str(debt.get("status", "")) == CONTRACT_DEFAULTED:
			score *= 0.5  # -50% se já teve calote
			break
		var missed := int(debt.get("missed_months", 0))
		if missed > 0:
			score *= max(0.3, 1.0 - (missed * 0.15))  # -15% por mês de atraso
	
	return clamp(score, 0.0, 100.0)

## Retorna a faixa de risco com base no score.
static func _get_risk_band(score: float) -> String:
	if score >= 80.0:
		return "baixissimo"
	elif score >= 65.0:
		return "baixo"
	elif score >= 50.0:
		return "moderado"
	elif score >= 30.0:
		return "elevado"
	else:
		return "critico"

## Retorna a taxa de juros mensal para uma faixa de risco.
static func _get_interest_rate_for_band(risk_band: String, rules: Dictionary) -> float:
	match risk_band:
		"baixissimo":
			return _get_rule_value(rules, "loan_interest_base", 0.02)
		"baixo":
			return _get_rule_value(rules, "loan_interest_good", 0.035)
		"moderado":
			# Média entre bom e fraco
			var good := _get_rule_value(rules, "loan_interest_good", 0.035)
			var weak := _get_rule_value(rules, "loan_interest_weak", 0.08)
			return (good + weak) / 2.0
		"elevado":
			return _get_rule_value(rules, "loan_interest_weak", 0.08)
		"critico":
			return _get_rule_value(rules, "loan_interest_critical", 0.12)
		_:
			return _get_rule_value(rules, "loan_interest_good", 0.035)

## Calcula o limite de crédito baseado em ativos dados como garantia.
static func _calculate_guarantee_limit(guarantee_assets: Array, rules: Dictionary, contract_type: String) -> float:
	var total := 0.0
	var guarantee_pct := _get_rule_value(rules, "guarantee_loan_pct", 0.60)
	if contract_type == CONTRACT_TYPE_FINANCING:
		guarantee_pct = _get_rule_value(rules, "guarantee_financing_pct", 0.80)
	
	for asset in guarantee_assets:
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		var market_value := float(asset.get("market_value", 0.0))
		total += market_value * guarantee_pct
	
	return total

## Calcula o pagamento mensal máximo permitido (baseado na regra debt-to-income).
static func _get_max_monthly_payment(participant: Dictionary, rules: Dictionary) -> float:
	var max_dti := _get_rule_value(rules, "loan_max_debt_to_income", 0.40)
	var monthly_income := float(participant.get("monthly_income", 0.0))
	var existing_payments := _get_total_debt_monthly_payments(participant)
	return max(0.0, (monthly_income * max_dti) - existing_payments)

## Estima parcela mensal para um novo empréstimo (SAC simplificado).
static func _estimate_monthly_payment(amount: float, interest_rate: float, term_months: int) -> float:
	if term_months <= 0:
		return 0.0
	var amortization := amount / term_months
	var first_interest := amount * interest_rate
	return amortization + first_interest

## Calcula a primeira parcela de um financiamento SAC.
## SAC = amortização constante, juros sobre saldo devedor.
static func _calculate_sac_first_installment(amount: float, interest_rate: float, term_months: int) -> float:
	if term_months <= 0:
		return 0.0
	var amortization := amount / term_months
	var interest := amount * interest_rate
	return _round_to(amortization + interest, 2)

## Cria um contrato de crédito.
static func _create_contract(
	contract_type: String,
	amount: float,
	interest_rate: float,
	term_months: int,
	participant_id: String,
	guarantee_assets: Array,
	rules: Dictionary
) -> Dictionary:
	var contract_id := "%s_%s_%d" % [contract_type, participant_id, Time.get_ticks_usec()]
	
	var contract := {
		"contract_id": contract_id,
		"type": contract_type,
		"status": CONTRACT_ACTIVE,
		"participant_id": participant_id,
		"original_amount": amount,
		"remaining_balance": amount,
		"interest_rate": interest_rate,
		"term_months": term_months,
		"paid_months": 0,
		"missed_months": 0,
		"missed_installments": [],
		"payment_history": [],
		"guarantee_assets": guarantee_assets.duplicate(true),
		"created_month": 0,
		"created_year": 0,
		"last_missed_month": 0,
		"last_missed_year": 0,
	}
	
	return contract

## Verifica se participante possui especialista de crédito.
static func _has_credit_specialist(participant: Dictionary) -> bool:
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		if str(prof.get("category", "")) == "credito" or str(prof.get("type_id", "")) == "especialista_credito":
			return true
	return false

## Calcula o bônus de especialista de crédito.
static func _get_credit_specialist_bonus(participant: Dictionary, bonus_key: String, rules: Dictionary) -> float:
	if not _has_credit_specialist(participant):
		return 0.0
	
	match bonus_key:
		"approval_bonus":
			return _get_rule_value(rules, "credit_specialist_approval_bonus", 10.0)
		"interest_reduction":
			return _get_rule_value(rules, "credit_specialist_interest_reduction", 0.10)
	return 0.0

## Retorna o número de contratos ativos de um tipo específico.
static func _get_active_contract_count(participant: Dictionary, contract_type: String = "") -> int:
	var count := 0
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		if str(debt.get("status", "")) != CONTRACT_ACTIVE:
			continue
		if contract_type.is_empty() or str(debt.get("type", "")) == contract_type:
			count += 1
	return count

## Converte taxa anual para mensal (juros compostos).
static func _calculate_monthly_rate_from_annual(annual_rate: float) -> float:
	return pow(1.0 + annual_rate, 1.0 / 12.0) - 1.0

# ═══════════════════════════════════════════════════════════
# Carregamento de Regras
# ═══════════════════════════════════════════════════════════

## Carrega regras do CSV.
static func _get_rules() -> Dictionary:
	if _rules_loaded:
		return _rules_cache
	
	var rows := _load_csv_rows(CREDIT_RULES_CSV)
	for row in rows:
		var rule_id := str(row.get("id", ""))
		if not rule_id.is_empty():
			_rules_cache[rule_id] = {
				"id": rule_id,
				"description": row.get("description", ""),
				"value": _convert_value(row.get("value", "0"))
			}
	
	_rules_loaded = true
	return _rules_cache

## Carrega linhas de um CSV.
static func _load_csv_rows(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("BankProcessor: Falha ao abrir %s" % path)
		return []
	
	var headers := PackedStringArray(file.get_csv_line())
	var rows: Array[Dictionary] = []
	
	while not file.eof_reached():
		var values := PackedStringArray(file.get_csv_line())
		if values.size() == 0 or (values.size() == 1 and values[0].strip_edges().is_empty()):
			continue
		
		var row: Dictionary = {}
		for index in range(headers.size()):
			var key := headers[index]
			var value := ""
			if index < values.size():
				value = values[index]
			row[key] = _convert_value(value)
		rows.append(row)
	
	return rows

## Converte valor string para tipo apropriado.
static func _convert_value(value) -> Variant:
	if typeof(value) != TYPE_STRING:
		return value
	
	var normalized := str(value).strip_edges()
	var lowered := normalized.to_lower()
	
	if lowered == "true":
		return true
	if lowered == "false":
		return false
	if normalized.is_empty():
		return ""
	if normalized.is_valid_int():
		return int(normalized)
	if normalized.is_valid_float():
		return float(normalized)
	
	return value

## Obtém valor float de uma regra no dicionário de regras.
static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

## Arredonda para casas decimais.
static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
