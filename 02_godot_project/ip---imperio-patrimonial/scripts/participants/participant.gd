extends RefCounted

const TYPE_PLAYER := "player"
const TYPE_NPC := "npc"

const LEVEL_APPRENTICE := 1
const LEVEL_BRONZE := 2
const LEVEL_SILVER := 3
const LEVEL_GOLD := 4

const LEGAL_REGULAR := "regular"
const LEGAL_UNDER_NOTICE := "notificado"
const LEGAL_RESTRICTED := "restrito"
const LEGAL_BLOCKED := "bloqueado"
const LEGAL_BANKRUPT := "falido"

const RESTRICTION_AUCTIONS := "auctions_blocked"
const RESTRICTION_CONCESSIONS := "concessions_blocked"
const RESTRICTION_CREDIT := "credit_blocked"
const RESTRICTION_INVESTMENTS := "investments_blocked"

const OPERATION_PURCHASE_AUCTION := "purchase_auction"
const OPERATION_SALE_AUCTION := "sale_auction"
const OPERATION_STOCK_PURCHASE := "stock_purchase"
const OPERATION_CONCESSION := "concession"
const OPERATION_CREDIT := "credit"

const PLAYER_COLOR_HEX := "#4C7AC9"
const DEFAULT_AUTO_BILL_PAYMENT_TYPES := ["living_cost", "utility", "property_tax", "income_tax"]
const NPC_COLOR_HEX_BY_ID := {
	"npc_001": "#E45756",
	"npc_002": "#4E79A7",
	"npc_003": "#F28E2B",
	"npc_004": "#59A14F",
	"npc_005": "#B07AA1",
	"npc_006": "#EDC948",
	"npc_007": "#76B7B2",
	"npc_008": "#FF9DA7",
	"npc_009": "#9C755F",
	"npc_010": "#BAB0AC",
	"npc_011": "#2F9C95",
	"npc_012": "#8CD17D"
}

static func create_participant(
	participant_id: String,
	participant_name: String,
	participant_type: String,
	cash: float = 0.0,
	monthly_income: float = 0.0,
	net_worth: float = 0.0
) -> Dictionary:
	return {
		"id": participant_id,
		"name": participant_name,
		"type": participant_type,
		"cash": cash,
		"monthly_income": monthly_income,
		"net_worth": net_worth,
		"color_hex": get_default_color_hex(participant_id),
		"level": calculate_level(monthly_income),
		"reputation": {
			"institutional": 0,
			"social": 0,
			"business": 0
		},
		"titles": [],
		"professionals": [],
		"assets": [],
		"debts": [],
		"financial_ledger": [],
		"manual_monthly_revenue": monthly_income,
		"manual_net_worth_adjustment": net_worth - cash,
		"gross_monthly_revenue": monthly_income,
		"monthly_costs": 0.0,
		"legal_state": LEGAL_REGULAR,
		"restrictions": [],
		"pending_bills": [],
		"auto_bill_payment_enabled": false,
		"auto_bill_payment_all_types": true,
		"auto_bill_payment_types": DEFAULT_AUTO_BILL_PAYMENT_TYPES.duplicate()
	}

static func create_player(cash: float, monthly_income: float, net_worth: float) -> Dictionary:
	return create_participant("player", "Jogador", TYPE_PLAYER, cash, monthly_income, net_worth)

static func create_npc(
	participant_id: String,
	participant_name: String,
	cash: float = 0.0,
	personality_id: String = ""
) -> Dictionary:
	var npc := create_participant(participant_id, participant_name, TYPE_NPC, cash, 0.0, cash)
	npc["personality_id"] = personality_id
	npc["color_hex"] = get_default_color_hex(participant_id)
	return npc

static func ensure_visual_identity(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	if str(updated.get("color_hex", "")).is_empty():
		updated["color_hex"] = get_default_color_hex(str(updated.get("id", "")))
	return updated

static func get_default_color_hex(participant_id: String) -> String:
	if participant_id == "player":
		return PLAYER_COLOR_HEX
	if NPC_COLOR_HEX_BY_ID.has(participant_id):
		return str(NPC_COLOR_HEX_BY_ID.get(participant_id, PLAYER_COLOR_HEX))
	return "#9A9080"

static func calculate_level(monthly_income: float) -> int:
	if monthly_income >= 1000000.0:
		return LEVEL_GOLD
	if monthly_income >= 500000.0:
		return LEVEL_SILVER
	if monthly_income >= 100000.0:
		return LEVEL_BRONZE
	return LEVEL_APPRENTICE

static func get_level_definitions() -> Array[Dictionary]:
	return [
		{
			"id": "aprendiz_microempresario",
			"level": LEVEL_APPRENTICE,
			"name": get_level_name(LEVEL_APPRENTICE),
			"minimum_monthly_income": 10000.0
		},
		{
			"id": "bronze_pequeno_empresario",
			"level": LEVEL_BRONZE,
			"name": get_level_name(LEVEL_BRONZE),
			"minimum_monthly_income": 100000.0
		},
		{
			"id": "prata_empresario_nivel_2",
			"level": LEVEL_SILVER,
			"name": get_level_name(LEVEL_SILVER),
			"minimum_monthly_income": 500000.0
		},
		{
			"id": "ouro_gestor_organizado",
			"level": LEVEL_GOLD,
			"name": get_level_name(LEVEL_GOLD),
			"minimum_monthly_income": 1000000.0
		}
	]

static func get_level_name(level: int) -> String:
	match level:
		LEVEL_GOLD:
			return "Ouro / Empresário Nível 3 / Gestor Organizado"
		LEVEL_SILVER:
			return "Prata / Empresário Nível 2"
		LEVEL_BRONZE:
			return "Bronze / Pequeno Empresário"
		_:
			return "Aprendiz / Microempresário Autônomo"

static func refresh_level(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["level"] = calculate_level(float(updated.get("monthly_income", 0.0)))
	return updated

static func can_afford(participant: Dictionary, amount: float) -> bool:
	return float(participant.get("cash", 0.0)) >= amount

static func spend_cash(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	if amount <= 0.0 or not can_afford(updated, amount):
		updated["transaction_ok"] = false
		return updated

	updated["cash"] = float(updated.get("cash", 0.0)) - amount
	updated["net_worth"] = calculate_net_worth(updated)
	updated["transaction_ok"] = true
	return updated

static func add_cash(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["cash"] = float(updated.get("cash", 0.0)) + amount
	updated["net_worth"] = calculate_net_worth(updated)
	return updated

static func add_net_worth(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["manual_net_worth_adjustment"] = float(updated.get("manual_net_worth_adjustment", 0.0)) + amount
	updated["net_worth"] = calculate_net_worth(updated)
	return updated

static func add_monthly_income(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["manual_monthly_revenue"] = float(updated.get("manual_monthly_revenue", 0.0)) + amount
	updated["gross_monthly_revenue"] = calculate_gross_monthly_revenue(updated)
	updated["monthly_income"] = calculate_monthly_income(updated)
	return refresh_level(updated)

static func add_asset(participant: Dictionary, asset: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	assets.append(asset.duplicate(true))
	updated["assets"] = assets
	updated["net_worth"] = calculate_net_worth(updated)
	updated["gross_monthly_revenue"] = calculate_gross_monthly_revenue(updated)
	updated["monthly_costs"] = calculate_monthly_costs(updated)
	updated["monthly_income"] = calculate_monthly_income(updated)
	return refresh_level(updated)

static func remove_asset_by_id(participant: Dictionary, asset_id: String) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var remaining_assets: Array = []
	var removed := false
	for asset_data in assets:
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		if not removed and str(asset.get("id", "")) == asset_id:
			removed = true
			continue
		remaining_assets.append(asset.duplicate(true))
	updated["assets"] = remaining_assets
	updated["net_worth"] = calculate_net_worth(updated)
	updated["gross_monthly_revenue"] = calculate_gross_monthly_revenue(updated)
	updated["monthly_costs"] = calculate_monthly_costs(updated)
	updated["monthly_income"] = calculate_monthly_income(updated)
	return refresh_level(updated)

static func add_debt(participant: Dictionary, debt: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var debts: Array = updated.get("debts", [])
	debts.append(debt.duplicate(true))
	updated["debts"] = debts
	updated["net_worth"] = calculate_net_worth(updated)
	updated["monthly_costs"] = calculate_monthly_costs(updated)
	updated["monthly_income"] = calculate_monthly_income(updated)
	return updated

static func add_professional(participant: Dictionary, professional: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var professionals: Array = updated.get("professionals", [])
	professionals.append(professional.duplicate(true))
	updated["professionals"] = professionals
	updated["monthly_costs"] = calculate_monthly_costs(updated)
	updated["monthly_income"] = calculate_monthly_income(updated)
	return refresh_level(updated)

static func record_transaction(participant: Dictionary, transaction: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var ledger: Array = updated.get("financial_ledger", [])
	ledger.append(transaction.duplicate(true))
	updated["financial_ledger"] = ledger
	return updated

static func get_financial_summary(participant: Dictionary) -> Dictionary:
	return {
		"cash": float(participant.get("cash", 0.0)),
		"gross_monthly_revenue": calculate_gross_monthly_revenue(participant),
		"monthly_costs": calculate_monthly_costs(participant),
		"monthly_income": calculate_monthly_income(participant),
		"asset_value": calculate_asset_value(participant),
		"debt_value": calculate_debt_value(participant),
		"net_worth": calculate_net_worth(participant),
		"ledger_entries": participant.get("financial_ledger", []).size()
	}

static func calculate_asset_value(participant: Dictionary) -> float:
	var total := 0.0
	for asset in participant.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		total += float(asset.get("market_value", asset.get("value", 0.0)))
	return total

static func calculate_taxable_property_value(participant: Dictionary) -> float:
	var total := 0.0
	for asset in participant.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		if bool(asset.get("property_tax_exempt", false)):
			continue
		var asset_type := str(asset.get("type", ""))
		if asset_type in ["land", "building", "business", "hotel", "warehouse", "store", "market", "apartment", "house"]:
			total += float(asset.get("market_value", asset.get("value", 0.0)))
	return total

static func calculate_monthly_property_tax(participant: Dictionary) -> float:
	var total := 0.0
	for asset in participant.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		if bool(asset.get("property_tax_exempt", false)):
			continue
		total += float(asset.get("monthly_property_tax", 0.0))
	return total

static func calculate_debt_value(participant: Dictionary) -> float:
	var total := 0.0
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		total += float(debt.get("balance", debt.get("value", 0.0)))
	return total

static func calculate_gross_monthly_revenue(participant: Dictionary) -> float:
	var total := float(participant.get("manual_monthly_revenue", 0.0))
	for asset in participant.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		total += float(asset.get("monthly_revenue", 0.0))
	return total

static func calculate_monthly_costs(participant: Dictionary) -> float:
	var total := 0.0
	for asset in participant.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		total += float(asset.get("monthly_cost", 0.0))
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		total += float(debt.get("monthly_payment", 0.0))
	for professional in participant.get("professionals", []):
		if typeof(professional) != TYPE_DICTIONARY:
			continue
		total += float(professional.get("monthly_cost", 0.0))
	return total

static func calculate_monthly_income(participant: Dictionary) -> float:
	var total := float(participant.get("manual_monthly_revenue", 0.0))
	for asset in participant.get("assets", []):
		if typeof(asset) != TYPE_DICTIONARY:
			continue
		if asset.has("monthly_income"):
			total += float(asset.get("monthly_income", 0.0))
		else:
			total += (
				float(asset.get("monthly_revenue", 0.0))
				- float(asset.get("monthly_cost", 0.0))
				- float(asset.get("monthly_property_tax", 0.0))
			)
	for debt in participant.get("debts", []):
		if typeof(debt) != TYPE_DICTIONARY:
			continue
		total -= float(debt.get("monthly_payment", 0.0))
	for professional in participant.get("professionals", []):
		if typeof(professional) != TYPE_DICTIONARY:
			continue
		total -= float(professional.get("monthly_cost", 0.0))
	return total

static func calculate_net_worth(participant: Dictionary) -> float:
	return (
		float(participant.get("cash", 0.0))
		+ float(participant.get("manual_net_worth_adjustment", 0.0))
		+ calculate_asset_value(participant)
		- calculate_debt_value(participant)
	)

static func refresh_financials(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	if not updated.has("manual_monthly_revenue"):
		updated["manual_monthly_revenue"] = float(updated.get("monthly_income", 0.0))
	if not updated.has("manual_net_worth_adjustment"):
		updated["manual_net_worth_adjustment"] = (
			float(updated.get("net_worth", 0.0))
			- float(updated.get("cash", 0.0))
			- calculate_asset_value(updated)
			+ calculate_debt_value(updated)
		)
	if not updated.has("reputation"):
		updated["reputation"] = {
			"institutional": 0,
			"social": 0,
			"business": 0
		}
	if not updated.has("legal_state"):
		updated["legal_state"] = LEGAL_REGULAR
	if not updated.has("restrictions"):
		updated["restrictions"] = []
	if not updated.has("financial_ledger"):
		updated["financial_ledger"] = []
	if not updated.has("pending_bills"):
		updated["pending_bills"] = []
	if not updated.has("auto_bill_payment_enabled"):
		updated["auto_bill_payment_enabled"] = false
	if not updated.has("auto_bill_payment_all_types"):
		updated["auto_bill_payment_all_types"] = true
	if not updated.has("auto_bill_payment_types"):
		updated["auto_bill_payment_types"] = DEFAULT_AUTO_BILL_PAYMENT_TYPES.duplicate()
	updated["gross_monthly_revenue"] = calculate_gross_monthly_revenue(updated)
	updated["monthly_costs"] = calculate_monthly_costs(updated)
	updated["monthly_income"] = calculate_monthly_income(updated)
	updated["net_worth"] = calculate_net_worth(updated)
	return refresh_level(updated)

static func get_operational_limits(participant: Dictionary) -> Dictionary:
	var level := int(participant.get("level", LEVEL_APPRENTICE))
	var professional_bonus := get_professional_bonus(participant, "operational_bonus")
	var auction_limit := 1

	if level == LEVEL_BRONZE:
		auction_limit = 2
	elif level >= LEVEL_SILVER:
		auction_limit = 3

	auction_limit += professional_bonus
	if str(participant.get("legal_state", LEGAL_REGULAR)) == LEGAL_RESTRICTED:
		auction_limit -= 1
	auction_limit = clamp(auction_limit, 1, 5)

	return {
		"active_purchase_auctions": auction_limit,
		"active_sale_auctions": auction_limit,
		"stock_quantity": get_stock_limit(participant),
		"concessions": get_concession_limit(participant)
	}

static func get_stock_limit(participant: Dictionary) -> int:
	var level := int(participant.get("level", LEVEL_APPRENTICE))
	var professional_bonus := get_professional_bonus(participant, "investment_bonus")

	if professional_bonus >= 2:
		return 10000
	if professional_bonus >= 1:
		return 5000
	if level >= LEVEL_GOLD:
		return 1000
	if level >= LEVEL_BRONZE:
		return 500
	return 100

static func get_concession_limit(participant: Dictionary) -> int:
	var level := int(participant.get("level", LEVEL_APPRENTICE))
	var institutional_reputation := float(participant.get("reputation", {}).get("institutional", 0.0))

	if level < LEVEL_SILVER or institutional_reputation < 20.0:
		return 0
	if level >= LEVEL_GOLD and institutional_reputation >= 70.0:
		return 3
	return 1

static func get_professional_bonus(participant: Dictionary, bonus_key: String) -> int:
	var total := int(participant.get(bonus_key, 0))
	for professional in participant.get("professionals", []):
		if typeof(professional) != TYPE_DICTIONARY:
			continue
		total += int(professional.get(bonus_key, 0))
	return total

static func adjust_reputation(participant: Dictionary, reputation_key: String, delta: float) -> Dictionary:
	var updated := participant.duplicate(true)
	var reputation: Dictionary = updated.get("reputation", {}).duplicate(true)
	reputation[reputation_key] = clamp(float(reputation.get(reputation_key, 0.0)) + delta, -100.0, 100.0)
	updated["reputation"] = reputation
	return apply_reputation_effects(updated)

static func set_legal_state(participant: Dictionary, legal_state: String) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["legal_state"] = legal_state
	return apply_legal_state_effects(updated)

static func add_restriction(participant: Dictionary, restriction: String) -> Dictionary:
	var updated := participant.duplicate(true)
	var restrictions: Array = updated.get("restrictions", [])
	if not restrictions.has(restriction):
		restrictions.append(restriction)
	updated["restrictions"] = restrictions
	return updated

static func remove_restriction(participant: Dictionary, restriction: String) -> Dictionary:
	var updated := participant.duplicate(true)
	var restrictions: Array = updated.get("restrictions", [])
	restrictions.erase(restriction)
	updated["restrictions"] = restrictions
	return updated

static func has_restriction(participant: Dictionary, restriction: String) -> bool:
	return participant.get("restrictions", []).has(restriction)

static func apply_reputation_effects(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var institutional := float(updated.get("reputation", {}).get("institutional", 0.0))
	var business := float(updated.get("reputation", {}).get("business", 0.0))
	var legal_state := str(updated.get("legal_state", LEGAL_REGULAR))

	if institutional < -40.0:
		updated = add_restriction(updated, RESTRICTION_CONCESSIONS)
	elif legal_state == LEGAL_REGULAR:
		updated = remove_restriction(updated, RESTRICTION_CONCESSIONS)

	if business < -60.0:
		updated = add_restriction(updated, RESTRICTION_CREDIT)
	elif legal_state == LEGAL_REGULAR or legal_state == LEGAL_UNDER_NOTICE:
		updated = remove_restriction(updated, RESTRICTION_CREDIT)

	return updated

static func add_pending_bill(participant: Dictionary, bill: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var bills: Array = updated.get("pending_bills", [])
	bills.append(bill.duplicate(true))
	updated["pending_bills"] = bills
	return updated

static func pay_pending_bills(participant: Dictionary) -> Dictionary:
	return _pay_pending_bills_internal(participant, [], false)

static func pay_pending_bills_by_types(participant: Dictionary, allowed_bill_types: Array) -> Dictionary:
	return _pay_pending_bills_internal(participant, allowed_bill_types, true)

static func auto_pay_pending_bills(participant: Dictionary) -> Dictionary:
	var settings := get_bill_payment_settings(participant)
	if not bool(settings.get("enabled", false)):
		return _empty_bill_payment_result(participant, "Pagamento automatico desligado")
	if bool(settings.get("all_types", true)):
		return pay_pending_bills(participant)
	var selected_types: Array = settings.get("types", [])
	if selected_types.is_empty():
		return _empty_bill_payment_result(participant, "Nenhum tipo de conta selecionado")
	return pay_pending_bills_by_types(participant, selected_types)

static func set_auto_bill_payment(
	participant: Dictionary,
	enabled: bool,
	all_types: bool,
	selected_types: Array
) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["auto_bill_payment_enabled"] = enabled
	updated["auto_bill_payment_all_types"] = all_types
	updated["auto_bill_payment_types"] = _sanitize_bill_type_list(selected_types)
	return updated

static func get_bill_payment_settings(participant: Dictionary) -> Dictionary:
	return {
		"enabled": bool(participant.get("auto_bill_payment_enabled", false)),
		"all_types": bool(participant.get("auto_bill_payment_all_types", true)),
		"types": _sanitize_bill_type_list(participant.get("auto_bill_payment_types", DEFAULT_AUTO_BILL_PAYMENT_TYPES))
	}

static func _pay_pending_bills_internal(participant: Dictionary, allowed_bill_types: Array, filter_by_type: bool) -> Dictionary:
	var updated := participant.duplicate(true)
	var bills: Array = updated.get("pending_bills", [])
	var total_paid := 0.0
	var cash := float(updated.get("cash", 0.0))
	var paid_bills: Array = []
	var unpaid_bills: Array = []
	var allowed_types := _sanitize_bill_type_list(allowed_bill_types)
	var payment_order: Array[int] = _get_pending_bill_payment_order(bills)

	for bill_index: int in payment_order:
		var bill: Dictionary = (bills[bill_index] as Dictionary).duplicate(true)
		if bool(bill.get("paid", false)):
			continue
		if filter_by_type and not allowed_types.has(str(bill.get("type", ""))):
			unpaid_bills.append(bill)
			continue
		var amount := float(bill.get("amount", 0.0))
		if amount <= 0.0:
			continue
		if cash < amount:
			bill["paid"] = false
			unpaid_bills.append(bill)
			continue
		cash -= amount
		total_paid += amount
		bill["paid"] = true
		bill["paid_date"] = _get_current_date_str()
		bills[bill_index] = bill
		paid_bills.append(bill)

	# Mantem contas pagas e nao pagas no historico
	var final_bills: Array = bills.duplicate(true)

	updated["pending_bills"] = final_bills
	updated["cash"] = cash
	updated["net_worth"] = calculate_net_worth(updated)

	if total_paid > 0.0:
		var ledger: Array = updated.get("financial_ledger", [])
		ledger.append({
			"date": _get_current_date_str(),
			"category": "bill_payment",
			"amount": -total_paid,
			"description": "Pagamento de contas pendentes (%d itens)" % paid_bills.size(),
			"flow_type": "expense",
			"source_module": "core",
			"asset_id": ""
		})
		updated["financial_ledger"] = ledger

	return {
		"participant": updated,
		"paid_bills": paid_bills,
		"total_paid": total_paid,
		"unpaid_bills": unpaid_bills,
		"remaining_cash": cash,
		"ok": total_paid > 0.0,
		"reason": "Contas pagas" if total_paid > 0.0 else "Nenhuma conta paga"
	}

static func _empty_bill_payment_result(participant: Dictionary, reason: String) -> Dictionary:
	return {
		"participant": participant.duplicate(true),
		"paid_bills": [],
		"total_paid": 0.0,
		"unpaid_bills": [],
		"remaining_cash": float(participant.get("cash", 0.0)),
		"ok": false,
		"reason": reason
	}

static func _sanitize_bill_type_list(types_data) -> Array:
	var result: Array = []
	if typeof(types_data) != TYPE_ARRAY:
		return DEFAULT_AUTO_BILL_PAYMENT_TYPES.duplicate()
	for type_data in types_data:
		var bill_type := str(type_data)
		if bill_type.is_empty() or result.has(bill_type):
			continue
		result.append(bill_type)
	return result

static func _get_pending_bill_payment_order(bills: Array) -> Array[int]:
	var indexes: Array[int] = []
	for index: int in range(bills.size()):
		var bill: Dictionary = bills[index]
		if not bool(bill.get("paid", false)):
			indexes.append(index)
	indexes.sort_custom(func(a: int, b: int) -> bool:
		var bill_a: Dictionary = bills[a]
		var bill_b: Dictionary = bills[b]
		var year_a := int(bill_a.get("year", 0))
		var year_b := int(bill_b.get("year", 0))
		if year_a != year_b:
			return year_a < year_b
		var month_a := int(bill_a.get("month", 0))
		var month_b := int(bill_b.get("month", 0))
		if month_a != month_b:
			return month_a < month_b
		var amount_a := float(bill_a.get("amount", 0.0))
		var amount_b := float(bill_b.get("amount", 0.0))
		if not is_equal_approx(amount_a, amount_b):
			return amount_a < amount_b
		return a < b
	)
	return indexes

static func pay_pending_bill(participant: Dictionary, bill_index: int) -> Dictionary:
	var updated := participant.duplicate(false)
	var bills: Array = (updated.get("pending_bills", []) as Array).duplicate(false)
	var cash := float(updated.get("cash", 0.0))
	var paid_bills: Array = []
	var unpaid_bills: Array = []
	var total_paid := 0.0

	if bill_index < 0 or bill_index >= bills.size():
		return {
			"participant": updated,
			"paid_bills": paid_bills,
			"total_paid": total_paid,
			"unpaid_bills": unpaid_bills,
			"remaining_cash": cash,
			"ok": false,
			"reason": "Conta invalida"
		}

	var bill: Dictionary = (bills[bill_index] as Dictionary).duplicate(true)
	if bool(bill.get("paid", false)):
		return {
			"participant": updated,
			"paid_bills": paid_bills,
			"total_paid": total_paid,
			"unpaid_bills": unpaid_bills,
			"remaining_cash": cash,
			"ok": false,
			"reason": "Conta ja paga"
		}

	var amount := float(bill.get("amount", 0.0))
	if amount <= 0.0:
		return {
			"participant": updated,
			"paid_bills": paid_bills,
			"total_paid": total_paid,
			"unpaid_bills": unpaid_bills,
			"remaining_cash": cash,
			"ok": false,
			"reason": "Valor invalido"
		}

	if cash < amount:
		bill["paid"] = false
		unpaid_bills.append(bill)
		return {
			"participant": updated,
			"paid_bills": paid_bills,
			"total_paid": total_paid,
			"unpaid_bills": unpaid_bills,
			"remaining_cash": cash,
			"ok": false,
			"reason": "Caixa insuficiente"
		}

	cash -= amount
	total_paid = amount
	bill["paid"] = true
	bill["paid_date"] = _get_current_date_str()
	bills[bill_index] = bill
	paid_bills.append(bill)

	updated["pending_bills"] = bills
	updated["cash"] = cash
	updated["net_worth"] = calculate_net_worth(updated)

	var ledger: Array = (updated.get("financial_ledger", []) as Array).duplicate(false)
	ledger.append({
		"date": _get_current_date_str(),
		"category": "bill_payment",
		"amount": -total_paid,
		"description": "Pagamento de conta pendente: %s" % str(bill.get("description", bill.get("type", "conta"))),
		"flow_type": "expense",
		"source_module": "core",
		"asset_id": str(bill.get("asset_id", ""))
	})
	updated["financial_ledger"] = ledger

	return {
		"participant": updated,
		"paid_bills": paid_bills,
		"total_paid": total_paid,
		"unpaid_bills": unpaid_bills,
		"remaining_cash": cash,
		"ok": true,
		"reason": "Conta paga"
	}

static func get_pending_bills_total(participant: Dictionary) -> Dictionary:
	var bills: Array = participant.get("pending_bills", [])
	var total_unpaid := 0.0
	var by_type := {}

	for bill in bills:
		if bool(bill.get("paid", false)):
			continue
		var amount := float(bill.get("amount", 0.0))
		total_unpaid += amount
		var bill_type := str(bill.get("type", "unknown"))
		by_type[bill_type] = float(by_type.get(bill_type, 0.0)) + amount

	return {
		"total_unpaid": total_unpaid,
		"by_type": by_type,
		"bill_count": bills.size()
	}

static func _get_current_date_str() -> String:
	return "Ano X, Mes X, Dia X"

static func apply_legal_state_effects(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	match str(updated.get("legal_state", LEGAL_REGULAR)):
		LEGAL_REGULAR:
			updated = remove_restriction(updated, RESTRICTION_AUCTIONS)
			updated = remove_restriction(updated, RESTRICTION_CONCESSIONS)
			updated = remove_restriction(updated, RESTRICTION_CREDIT)
			updated = remove_restriction(updated, RESTRICTION_INVESTMENTS)
		LEGAL_UNDER_NOTICE:
			updated = add_restriction(updated, RESTRICTION_CONCESSIONS)
		LEGAL_RESTRICTED:
			updated = add_restriction(updated, RESTRICTION_CONCESSIONS)
			updated = add_restriction(updated, RESTRICTION_CREDIT)
		LEGAL_BLOCKED, LEGAL_BANKRUPT:
			updated = add_restriction(updated, RESTRICTION_AUCTIONS)
			updated = add_restriction(updated, RESTRICTION_CONCESSIONS)
			updated = add_restriction(updated, RESTRICTION_CREDIT)
			updated = add_restriction(updated, RESTRICTION_INVESTMENTS)
	return apply_reputation_effects(updated)

static func can_start_operation(
	participant: Dictionary,
	operation_type: String,
	current_active: int = 0,
	quantity: int = 1
) -> Dictionary:
	var limits := get_operational_limits(participant)
	var legal_state := str(participant.get("legal_state", LEGAL_REGULAR))

	if legal_state == LEGAL_BANKRUPT:
		return {"allowed": false, "reason": "Participante falido."}
	if legal_state == LEGAL_BLOCKED:
		return {"allowed": false, "reason": "Participante bloqueado legalmente."}

	match operation_type:
		OPERATION_PURCHASE_AUCTION:
			if has_restriction(participant, RESTRICTION_AUCTIONS):
				return {"allowed": false, "reason": "Leilões bloqueados por restrição legal."}
			if current_active >= int(limits.get("active_purchase_auctions", 1)):
				return {"allowed": false, "reason": "Limite de leilões de compra atingido."}
		OPERATION_SALE_AUCTION:
			if has_restriction(participant, RESTRICTION_AUCTIONS):
				return {"allowed": false, "reason": "Leilões bloqueados por restrição legal."}
			if current_active >= int(limits.get("active_sale_auctions", 1)):
				return {"allowed": false, "reason": "Limite de leilões de venda atingido."}
		OPERATION_STOCK_PURCHASE:
			if has_restriction(participant, RESTRICTION_INVESTMENTS):
				return {"allowed": false, "reason": "Investimentos bloqueados por restrição legal."}
			if quantity > int(limits.get("stock_quantity", 100)):
				return {"allowed": false, "reason": "Quantidade de papéis acima do limite operacional."}
		OPERATION_CONCESSION:
			if has_restriction(participant, RESTRICTION_CONCESSIONS):
				return {"allowed": false, "reason": "Concessões bloqueadas por reputação ou estado legal."}
			if int(limits.get("concessions", 0)) <= 0:
				return {"allowed": false, "reason": "Nível ou reputação institucional insuficiente para concessões."}
		OPERATION_CREDIT:
			if has_restriction(participant, RESTRICTION_CREDIT):
				return {"allowed": false, "reason": "Crédito bloqueado por reputação empresarial ou estado legal."}

	return {"allowed": true, "reason": ""}
