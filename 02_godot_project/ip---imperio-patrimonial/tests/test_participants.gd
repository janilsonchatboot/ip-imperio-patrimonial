extends Node

const Participant := preload("res://scripts/participants/participant.gd")

func test_create_player_participant_snapshot():
	var player := Participant.create_player(250000.0, 0.0, 250000.0)

	assert(player.get("id") == "player")
	assert(player.get("name") == "Jogador")
	assert(player.get("type") == "player")
	assert(float(player.get("cash")) == 250000.0)
	assert(float(player.get("monthly_income")) == 0.0)
	assert(float(player.get("net_worth")) == 250000.0)
	assert(int(player.get("level")) == Participant.LEVEL_APPRENTICE)
	assert(player.get("legal_state") == "regular")

func test_create_npc_with_personality_reference():
	var npc := Participant.create_npc("npc_001", "Antônio Valença", 500000.0, "imobiliario")

	assert(npc.get("id") == "npc_001")
	assert(npc.get("name") == "Antônio Valença")
	assert(npc.get("type") == "npc")
	assert(float(npc.get("cash")) == 500000.0)
	assert(float(npc.get("net_worth")) == 500000.0)
	assert(npc.get("personality_id") == "imobiliario")

func test_participant_level_progression_by_monthly_income():
	assert(Participant.calculate_level(99999.0) == Participant.LEVEL_APPRENTICE)
	assert(Participant.calculate_level(100000.0) == Participant.LEVEL_BRONZE)
	assert(Participant.calculate_level(500000.0) == Participant.LEVEL_SILVER)
	assert(Participant.calculate_level(1000000.0) == Participant.LEVEL_GOLD)

func test_participant_cash_and_income_operations():
	var player := Participant.create_player(1000.0, 0.0, 1000.0)

	var after_spend := Participant.spend_cash(player, 250.0)
	assert(bool(after_spend.get("transaction_ok")))
	assert(float(after_spend.get("cash")) == 750.0)

	var after_failed_spend := Participant.spend_cash(after_spend, 1000.0)
	assert(not bool(after_failed_spend.get("transaction_ok")))
	assert(float(after_failed_spend.get("cash")) == 750.0)

	var after_income := Participant.add_monthly_income(after_spend, 100000.0)
	assert(float(after_income.get("monthly_income")) == 100000.0)
	assert(int(after_income.get("level")) == Participant.LEVEL_BRONZE)

func test_participant_operational_limits():
	var apprentice := Participant.create_player(1000.0, 0.0, 1000.0)
	var bronze := Participant.add_monthly_income(apprentice, 100000.0)
	var silver := Participant.add_monthly_income(apprentice, 500000.0)

	assert(Participant.get_operational_limits(apprentice).get("active_purchase_auctions") == 1)
	assert(Participant.get_operational_limits(bronze).get("active_purchase_auctions") == 2)
	assert(Participant.get_operational_limits(silver).get("active_purchase_auctions") == 3)
	assert(Participant.get_operational_limits(apprentice).get("stock_quantity") == 100)
	assert(Participant.get_operational_limits(bronze).get("stock_quantity") == 500)

func test_game_state_exposes_player_participant_snapshot():
	var original_cash := GameState.player_cash
	var original_net_worth := GameState.player_net_worth
	var original_income := GameState.player_monthly_income

	GameState.player_cash = 1234.0
	GameState.player_net_worth = 5678.0
	GameState.player_monthly_income = 100000.0

	var player := GameState.get_player_participant_snapshot()

	assert(player.get("id") == "player")
	assert(float(player.get("cash")) == 1234.0)
	assert(float(player.get("net_worth")) == 5678.0)
	assert(float(player.get("monthly_income")) == 100000.0)
	assert(GameState.get_player_level() == Participant.LEVEL_BRONZE)

	GameState.player_cash = original_cash
	GameState.player_net_worth = original_net_worth
	GameState.player_monthly_income = original_income
