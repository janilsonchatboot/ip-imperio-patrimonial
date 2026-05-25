extends RefCounted

const TYPE_PLAYER := "player"
const TYPE_NPC := "npc"

const LEVEL_APPRENTICE := 1
const LEVEL_BRONZE := 2
const LEVEL_SILVER := 3
const LEVEL_GOLD := 4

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
		"legal_state": "regular"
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
	return npc

static func calculate_level(monthly_income: float) -> int:
	if monthly_income >= 1000000.0:
		return LEVEL_GOLD
	if monthly_income >= 500000.0:
		return LEVEL_SILVER
	if monthly_income >= 100000.0:
		return LEVEL_BRONZE
	return LEVEL_APPRENTICE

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
	updated["transaction_ok"] = true
	return updated

static func add_cash(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["cash"] = float(updated.get("cash", 0.0)) + amount
	return updated

static func add_net_worth(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["net_worth"] = float(updated.get("net_worth", 0.0)) + amount
	return updated

static func add_monthly_income(participant: Dictionary, amount: float) -> Dictionary:
	var updated := participant.duplicate(true)
	updated["monthly_income"] = float(updated.get("monthly_income", 0.0)) + amount
	return refresh_level(updated)

static func get_operational_limits(participant: Dictionary) -> Dictionary:
	var level := int(participant.get("level", LEVEL_APPRENTICE))
	var professional_bonus := int(participant.get("operational_bonus", 0))
	var auction_limit := 1

	if level == LEVEL_BRONZE:
		auction_limit = 2
	elif level >= LEVEL_SILVER:
		auction_limit = 3

	auction_limit += professional_bonus
	auction_limit = clamp(auction_limit, 1, 5)

	return {
		"active_purchase_auctions": auction_limit,
		"active_sale_auctions": auction_limit,
		"stock_quantity": get_stock_limit(participant)
	}

static func get_stock_limit(participant: Dictionary) -> int:
	var level := int(participant.get("level", LEVEL_APPRENTICE))
	var professional_bonus := int(participant.get("investment_bonus", 0))

	if professional_bonus >= 2:
		return 10000
	if professional_bonus >= 1:
		return 5000
	if level >= LEVEL_GOLD:
		return 1000
	if level >= LEVEL_BRONZE:
		return 500
	return 100
