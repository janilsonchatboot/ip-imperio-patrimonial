## GovernanceProcessor — Sistema de Governança Patrimonial
##
## Módulo 15 — Processador estático de regras de governança:
##   - Multas por atraso em contas (late bills)
##   - Penalidades de reputação institucional
##   - Escalada de estado legal (regular → notificado → restrito)
##   - Multas por falta de profissionais obrigatórios
##   - Geração de eventos e notificações
##
## Integra-se ao GameState.advance_day() no ciclo mensal.
## Emite eventos via EventBus para NotificationManager e Gazeta.
##
## Dependências:
##   Participant (static) — ajuste de reputação, estado legal, finanças
##   GameState (autoload) — player, npcs, regras
##   EventBus (autoload) — eventos governance_fine_applied,
##                          governance_legal_state_changed,
##                          governance_violation_detected

extends RefCounted

const Participant := preload("res://scripts/participants/participant.gd")

# ─── Constantes de Infração ───────────────────────────────
const INFRACTION_LATE_BILL := "late_bill_payment"
const INFRACTION_MISSING_PROFESSIONAL := "missing_required_professional"
const INFRACTION_CONCENTRATION := "excessive_concentration"

# ─── Tipos de Penalidade ──────────────────────────────────
const PENALTY_FINE := "fine"
const PENALTY_REPUTATION := "reputation"
const PENALTY_LEGAL_ESCALATION := "legal_escalation"
const PENALTY_RESTRICTION := "restriction"

# ─── Chaves CSV ──────────────────────────────────────────
const GOVERNANCE_RULES_CSV := "res://data/balance/governance_rules.csv"

# ─── Atalhos para estados legais ─────────────────────────
const LEGAL_REGULAR := "regular"
const LEGAL_UNDER_NOTICE := "notificado"
const LEGAL_RESTRICTED := "restrito"
const LEGAL_BLOCKED := "bloqueado"
const LEGAL_BANKRUPT := "falido"

# ─── Cache de regras ─────────────────────────────────────
static var _rules_cache: Dictionary = {}
static var _rules_loaded: bool = false

# ═══════════════════════════════════════════════════════════
# API Pública
# ═══════════════════════════════════════════════════════════

## Processa governança para todos os participantes no ciclo mensal.
## Chamado por GameState.advance_day() quando month_changed.
static func process_monthly_governance(
	player_participant: Dictionary,
	npc_participants: Array,
	rules: Dictionary,
	month: int,
	year: int
) -> Dictionary:
	if rules.is_empty():
		rules = _get_rules()
	
	var results: Dictionary = {
		"player": _process_participant(player_participant, rules, month, year, true),
		"npcs": [],
	}
	
	for npc in npc_participants:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_id := str(npc.get("id", ""))
		if npc_id.is_empty():
			continue
		var npc_result := _process_participant(npc, rules, month, year, false)
		npc_result["participant_id"] = npc_id
		results["npcs"].append(npc_result)
	
	return results

## Tenta regularizar o participante depois de quitação/ajuste operacional.
## Estados graves continuam exigindo fluxo dedicado de acordo institucional.
static func try_regularize_participant(participant: Dictionary, rules: Dictionary = {}) -> Dictionary:
	if rules.is_empty():
		rules = _get_rules()
	var updated := participant.duplicate(true)
	if not _is_regularization_clean(updated, rules):
		return {
			"participant": updated,
			"regularized": false,
			"previous_legal_state": str(updated.get("legal_state", LEGAL_REGULAR)),
			"new_legal_state": str(updated.get("legal_state", LEGAL_REGULAR)),
			"reason": "Ainda existem pendencias ou exigencias obrigatorias."
		}

	var current_state := str(updated.get("legal_state", LEGAL_REGULAR))
	if current_state not in [LEGAL_UNDER_NOTICE, LEGAL_RESTRICTED]:
		return {
			"participant": updated,
			"regularized": false,
			"previous_legal_state": current_state,
			"new_legal_state": current_state,
			"reason": "Estado legal nao exige regularizacao automatica."
		}

	updated["governance_infraction_count"] = 0
	updated = Participant.set_legal_state(updated, LEGAL_REGULAR)
	return {
		"participant": updated,
		"regularized": true,
		"previous_legal_state": current_state,
		"new_legal_state": LEGAL_REGULAR,
		"reason": "Pendencias quitadas e exigencias obrigatorias atendidas."
	}

## Processa governança para um único participante.
static func _process_participant(
	participant: Dictionary,
	rules: Dictionary,
	month: int,
	year: int,
	is_player: bool
) -> Dictionary:
	var result: Dictionary = {
		"participant": participant.duplicate(true),
		"fines": [],
		"reputation_changes": [],
		"legal_state_changed": false,
		"previous_legal_state": str(participant.get("legal_state", LEGAL_REGULAR)),
		"new_legal_state": str(participant.get("legal_state", LEGAL_REGULAR)),
		"infractions_detected": 0,
		"total_fine_amount": 0.0,
	}
	
	var updated: Dictionary = participant.duplicate(true)
	
	# 1. Verifica contas em atraso (não pagas)
	var bills_result := _check_late_bills(updated, rules, month, year)
	updated["pending_bills"] = bills_result.get("updated_bills", updated.get("pending_bills", []))
	result["fines"].append_array(bills_result.get("fines", []))
	result["infractions_detected"] += bills_result.get("infractions", 0)
	for fine in bills_result.get("fines", []):
		result["total_fine_amount"] += float(fine.get("amount", 0.0))
	
	# Registra multas como contas pendentes. Governanca nao deve retirar caixa
	# automaticamente; o jogador/NPC decide pagar, parcelar ou acumular risco.
	for fine in bills_result.get("fines", []):
		var amount := float(fine.get("amount", 0.0))
		if amount > 0.0:
			updated = Participant.add_pending_bill(updated, _create_fine_bill(fine))
			updated = Participant.record_transaction(updated, {
				"date": "%d/%d" % [month, year],
				"category": "governance_fine",
				"amount": amount,
				"description": "Multa lancada: %s" % str(fine.get("reason", "Multa de governança")),
				"flow_type": "pending",
				"source_module": "governance",
				"asset_id": ""
			})
	
	# 2. Aplica penalidades de reputação
	for fine in bills_result.get("fines", []):
		var rep_delta := _get_rule_value(rules, "reputation_penalty_late_bill", -5.0)
		updated = Participant.adjust_reputation(updated, "institutional", rep_delta)
		result["reputation_changes"].append({
			"key": "institutional",
			"delta": rep_delta,
			"reason": str(fine.get("reason", ""))
		})
	
	# 3. Verifica escalada de estado legal
	var infraction_count := int(updated.get("governance_infraction_count", 0))
	infraction_count += bills_result.get("infractions", 0)
	
	# Limpa infracoes se nao houver multas este mes (bonus)
	if bills_result.get("infractions", 0) == 0:
		infraction_count = max(0, infraction_count - 1)
	
	updated["governance_infraction_count"] = infraction_count
	
	var legal_state_result := _check_legal_state_escalation(
		updated, infraction_count, rules, result["previous_legal_state"]
	)
	if not legal_state_result.is_empty():
		if str(legal_state_result.get("new_legal_state", "")) != result["previous_legal_state"]:
			updated = Participant.set_legal_state(updated, str(legal_state_result["new_legal_state"]))
			result["legal_state_changed"] = true
			result["new_legal_state"] = str(legal_state_result["new_legal_state"])
			result["reputation_changes"].append({
				"key": "institutional",
				"delta": float(legal_state_result.get("reputation_delta", 0.0)),
				"reason": str(legal_state_result.get("reason", ""))
			})
	
	# 4. Verifica profissionais obrigatórios
	var prof_result := _check_missing_professionals(updated, rules, month, year)
	result["fines"].append_array(prof_result.get("fines", []))
	for fine in prof_result.get("fines", []):
		var amount := float(fine.get("amount", 0.0))
		if amount > 0.0:
			updated = Participant.add_pending_bill(updated, _create_fine_bill(fine))
			updated = Participant.record_transaction(updated, {
				"date": "%d/%d" % [month, year],
				"category": "governance_fine",
				"amount": amount,
				"description": "Multa lancada: %s" % str(fine.get("reason", "Multa por profissional obrigatório")),
				"flow_type": "pending",
				"source_module": "governance",
				"asset_id": ""
			})
			result["total_fine_amount"] += amount

	var regularization_result := try_regularize_participant(updated, rules)
	if bool(regularization_result.get("regularized", false)):
		updated = regularization_result.get("participant", updated)
		result["legal_state_changed"] = true
		result["new_legal_state"] = str(regularization_result.get("new_legal_state", LEGAL_REGULAR))
	
	# 5. Bônus de reputação por mês limpo
	if bills_result.get("infractions", 0) == 0 and infraction_count == 0:
		var bonus := _get_rule_value(rules, "reputation_bonus_clean_record", 2.0)
		if bonus > 0.0:
			updated = Participant.adjust_reputation(updated, "institutional", bonus)
			result["reputation_changes"].append({
				"key": "institutional",
				"delta": bonus,
				"reason": "Mês sem infrações"
			})
	
	result["participant"] = updated
	return result

static func _is_regularization_clean(participant: Dictionary, rules: Dictionary) -> bool:
	var pending_total := Participant.get_pending_bills_total(participant)
	if float(pending_total.get("total_unpaid", 0.0)) > 0.0:
		return false
	var professional_result := _check_missing_professionals(participant, rules, 0, 0)
	return int(professional_result.get("infractions", 0)) == 0

## Verifica contas em atraso e gera multas.
## Apenas considera contas de meses ANTERIORES como em atraso.
## Contas geradas no mês corrente ainda não venceram.
static func _check_late_bills(
	participant: Dictionary,
	rules: Dictionary,
	month: int,
	year: int
) -> Dictionary:
	var result: Dictionary = {
		"fines": [],
		"infractions": 0,
		"updated_bills": participant.get("pending_bills", []).duplicate(true),
	}
	
	var bills: Array = participant.get("pending_bills", []).duplicate(true)
	if bills.is_empty():
		return result
	
	for bill_index in range(bills.size()):
		var bill_data: Variant = bills[bill_index]
		if typeof(bill_data) != TYPE_DICTIONARY:
			continue
		var bill: Dictionary = bill_data
		if bool(bill.get("paid", false)):
			continue
		
		# Só considera em atraso se for de mês ANTERIOR
		var bill_month := int(bill.get("month", month))
		var bill_year := int(bill.get("year", year))
		if bill_year > year or (bill_year == year and bill_month >= month):
			continue
		
		var grace_days := _get_rule_int(rules, "late_bill_days_grace", 30)
		var late_days := _calculate_late_days(bill_month, bill_year, month, year)
		if late_days <= grace_days:
			continue
		if bool(bill.get("governance_fine_applied", false)):
			continue

		# Conta não paga vencida após carência = infração
		result["infractions"] += 1
		
		var bill_amount := float(bill.get("amount", 0.0))
		if bill_amount <= 0.0:
			continue
		
		var fine_rate := _get_rule_value(rules, "late_bill_fine_rate", 0.02)
		var max_fine_rate := _get_rule_value(rules, "late_bill_fine_max_rate", 0.02)
		fine_rate = min(fine_rate, max_fine_rate)
		var fine_amount := _round_to(bill_amount * fine_rate, 2)
		
		if fine_amount <= 0.0:
			continue
		
		result["fines"].append(_create_fine(
			fine_amount,
			"Conta %s em atraso: %s (R$ %.2f)" % [
				str(bill.get("type", "desconhecida")),
				str(bill.get("recipient_name", "")),
				bill_amount
			],
			INFRACTION_LATE_BILL,
			str(participant.get("id", "")),
			month,
			year,
			{
				"source_bill_type": str(bill.get("type", "")),
				"source_bill_month": bill_month,
				"source_bill_year": bill_year,
				"late_days": late_days
			}
		))
		bill["governance_fine_applied"] = true
		bills[bill_index] = bill
	
	result["updated_bills"] = bills
	return result

## Verifica escalada de estado legal com base no número de infrações.
static func _check_legal_state_escalation(
	participant: Dictionary,
	infraction_count: int,
	rules: Dictionary,
	current_legal_state: String
) -> Dictionary:
	var thresholds: Dictionary = {
		LEGAL_REGULAR: _get_rule_int(rules, "legal_state_escalation_regular_to_notice", 3),
		LEGAL_UNDER_NOTICE: _get_rule_int(rules, "legal_state_escalation_notice_to_restricted", 5),
	}
	
	var threshold: int = thresholds.get(current_legal_state, 999)
	
	if infraction_count < threshold:
		return {}
	
	match current_legal_state:
		LEGAL_REGULAR:
			return {
				"new_legal_state": LEGAL_UNDER_NOTICE,
				"reason": "Acumulou %d infrações — estado alterado para Notificado" % infraction_count,
				"reputation_delta": -10.0,
			}
		LEGAL_UNDER_NOTICE:
			return {
				"new_legal_state": LEGAL_RESTRICTED,
				"reason": "Acumulou %d infrações — estado alterado para Restrito" % infraction_count,
				"reputation_delta": -20.0,
			}
		LEGAL_RESTRICTED:
			return {
				"new_legal_state": LEGAL_BLOCKED,
				"reason": "Acumulou %d infrações — estado alterado para Bloqueado" % infraction_count,
				"reputation_delta": -30.0,
			}
	
	return {}

## Verifica falta de profissionais obrigatórios nos ativos.
static func _check_missing_professionals(
	participant: Dictionary,
	rules: Dictionary,
	month: int,
	year: int
) -> Dictionary:
	var result: Dictionary = {
		"fines": [],
		"infractions": 0,
	}
	
	# Identifica ativos que exigem profissional obrigatório
	var assets: Array = participant.get("assets", [])
	var accountant_asset_value := 0.0
	var manager_asset_value := 0.0

	for asset in assets:
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		if bool(asset.get("requires_accountant", false)):
			accountant_asset_value += _get_asset_value(asset)
		if bool(asset.get("requires_manager", false)):
			manager_asset_value += _get_asset_value(asset)

	var requires_accountant := accountant_asset_value > 0.0
	var requires_manager := manager_asset_value > 0.0
	if not requires_accountant and not requires_manager:
		return result
	
	# Verifica profissionais contratados
	var professionals: Array = participant.get("professionals", [])
	var has_accountant := false
	var has_manager := false
	
	for prof in professionals:
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var category := str(prof.get("category", prof.get("type", "")))
		if category in ["contador", "accountant"]:
			has_accountant = true
		if category in ["gerente", "manager"]:
			has_manager = true

	var base_fine := _get_rule_value(rules, "missing_professional_fine_base", 5000.0)
	var per_missing := _get_rule_value(rules, "missing_professional_fine_per_missing", 2000.0)
	var max_asset_rate := _get_rule_value(rules, "missing_professional_fine_max_asset_rate", 0.10)

	if requires_accountant and not has_accountant:
		var fine_amount := _calculate_missing_professional_fine(base_fine, per_missing, accountant_asset_value, max_asset_rate)
		result["fines"].append(_create_fine(
			fine_amount,
			"Profissional obrigatório ausente: Contador",
			INFRACTION_MISSING_PROFESSIONAL,
			str(participant.get("id", "")),
			month,
			year,
			{"affected_asset_value": accountant_asset_value}
		))
		result["infractions"] += 1

	if requires_manager and not has_manager:
		var fine_amount := _calculate_missing_professional_fine(base_fine, per_missing, manager_asset_value, max_asset_rate)
		result["fines"].append(_create_fine(
			fine_amount,
			"Profissional obrigatório ausente: Gerente",
			INFRACTION_MISSING_PROFESSIONAL,
			str(participant.get("id", "")),
			month,
			year,
			{"affected_asset_value": manager_asset_value}
		))
		result["infractions"] += 1

	return result

static func _get_asset_value(asset: Dictionary) -> float:
	var value := float(asset.get("market_value", 0.0))
	if value <= 0.0:
		value = float(asset.get("construction_cost", asset.get("cost", 0.0)))
	return max(0.0, value)

static func _calculate_missing_professional_fine(
	base_fine: float,
	per_missing: float,
	affected_asset_value: float,
	max_asset_rate: float
) -> float:
	var raw_fine := base_fine + per_missing
	var cap := affected_asset_value * max_asset_rate
	if cap <= 0.0:
		return _round_to(raw_fine, 2)
	return _round_to(min(raw_fine, cap), 2)

## Cria um dicionário de multa padronizado.
static func _create_fine(
	amount: float,
	reason: String,
	infraction_type: String,
	participant_id: String,
	month: int,
	year: int,
	extra: Dictionary = {}
) -> Dictionary:
	var fine := {
		"amount": amount,
		"reason": reason,
		"infraction_type": infraction_type,
		"participant_id": participant_id,
		"month": month,
		"year": year,
		"date": "%d/%d" % [month, year],
		"paid": false,
	}
	for key in extra.keys():
		fine[key] = extra[key]
	return fine

static func _create_fine_bill(fine: Dictionary) -> Dictionary:
	return {
		"type": "governance_fine",
		"amount": float(fine.get("amount", 0.0)),
		"month": int(fine.get("month", 1)),
		"year": int(fine.get("year", 1)),
		"paid": false,
		"recipient_id": "imperio_governance",
		"recipient_name": "Governanca do Imperio",
		"description": str(fine.get("reason", "Multa de governanca")),
		"source_module": "governance",
		"infraction_type": str(fine.get("infraction_type", "")),
		"late_days": int(fine.get("late_days", 0))
	}

static func _calculate_late_days(bill_month: int, bill_year: int, current_month: int, current_year: int) -> int:
	var month_delta := (current_year - bill_year) * 12 + (current_month - bill_month)
	return maxi(0, month_delta * 30)

## Carrega regras do CSV.
static func _get_rules() -> Dictionary:
	if _rules_loaded:
		return _rules_cache
	
	var rows := _load_csv_rows(GOVERNANCE_RULES_CSV)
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
		push_error("GovernanceProcessor: Falha ao abrir %s" % path)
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
## rules é um dicionário no formato: {"rule_id": {"id": ..., "description": ..., "value": N}}
static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

## Obtém valor int de uma regra.
static func _get_rule_int(rules: Dictionary, rule_id: String, fallback: int) -> int:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return int(rule.get("value", fallback))

## Arredonda para casas decimais.
static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
