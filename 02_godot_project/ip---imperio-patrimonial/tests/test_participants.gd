extends GutTest

const NpcCatalog := preload("res://scripts/npcs/npc_catalog.gd")
const Participant := preload("res://scripts/participants/participant.gd")

func test_create_player_participant_snapshot():
	var player := Participant.create_player(250000.0, 0.0, 250000.0)

	assert_true(player.get("id") == "player")
	assert_true(player.get("name") == "Jogador")
	assert_true(player.get("type") == "player")
	assert_true(float(player.get("cash")) == 250000.0)
	assert_true(float(player.get("monthly_income")) == 0.0)
	assert_true(float(player.get("net_worth")) == 250000.0)
	assert_true(int(player.get("level")) == Participant.LEVEL_APPRENTICE)
	assert_true(player.get("legal_state") == "regular")

func test_create_npc_with_personality_reference():
	var npc := Participant.create_npc("npc_001", "Antônio Valença", 500000.0, "imobiliario_patrimonialista")

	assert_true(npc.get("id") == "npc_001")
	assert_true(npc.get("name") == "Antônio Valença")
	assert_true(npc.get("type") == "npc")
	assert_true(float(npc.get("cash")) == 500000.0)
	assert_true(float(npc.get("net_worth")) == 500000.0)
	assert_true(npc.get("personality_id") == "imobiliario_patrimonialista")
	assert_true(str(npc.get("color_hex")) == "#E45756")

func test_initial_npcs_have_unique_visual_colors():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.player = Participant.create_player(250000.0, 0.0, 250000.0)
	GameState.npcs = NpcCatalog.load_active_npcs_for_player_level(GameState.get_player_level())

	var color_by_id: Dictionary = {}

	for npc in GameState.get_npc_participants_snapshot():
		var npc_id: String = str(npc.get("id", ""))
		var color_hex: String = str(npc.get("color_hex", ""))
		assert_false(color_hex.is_empty(), "NPC deve ter cor visual: %s" % npc_id)
		assert_false(color_by_id.has(color_hex), "Cor visual de NPC deve ser única: %s" % color_hex)
		color_by_id[color_hex] = npc_id

	assert_eq(GameState.get_total_npc_catalog_count(), 12, "Catálogo deve preservar os 12 NPCs planejados")
	assert_eq(color_by_id.size(), 3, "Jogo deve começar com 3 NPCs ativos")

	GameState.player = original_player
	GameState.npcs = original_npcs

func test_npc_activation_progresses_with_player_level():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()

	GameState.player = Participant.create_player(250000.0, 0.0, 250000.0)
	GameState.npcs = NpcCatalog.load_active_npcs_for_player_level(GameState.get_player_level())
	assert_eq(GameState.get_npc_participants_snapshot().size(), 3, "Aprendiz deve iniciar com 3 NPCs ativos")

	GameState.player_monthly_income = 100000.0
	assert_eq(GameState.get_player_level(), Participant.LEVEL_BRONZE)
	assert_eq(GameState.get_npc_participants_snapshot().size(), 6, "Bronze deve liberar 6 NPCs ativos")

	GameState.player_monthly_income = 500000.0
	assert_eq(GameState.get_player_level(), Participant.LEVEL_SILVER)
	assert_eq(GameState.get_npc_participants_snapshot().size(), 9, "Prata deve liberar 9 NPCs ativos")

	GameState.player_monthly_income = 1000000.0
	assert_eq(GameState.get_player_level(), Participant.LEVEL_GOLD)
	assert_eq(GameState.get_npc_participants_snapshot().size(), 12, "Ouro deve liberar os 12 NPCs ativos")

	GameState.player = original_player
	GameState.npcs = original_npcs

func test_participant_level_progression_by_monthly_income():
	assert_eq(Participant.LEVEL_GOLD, 5, "Ouro deve usar nivel numerico 5")
	assert_true(Participant.calculate_level(99999.0) == Participant.LEVEL_APPRENTICE)
	assert_true(Participant.calculate_level(100000.0) == Participant.LEVEL_BRONZE)
	assert_true(Participant.calculate_level(500000.0) == Participant.LEVEL_SILVER)
	assert_true(Participant.calculate_level(1000000.0) == Participant.LEVEL_GOLD)

func test_participant_cash_and_income_operations():
	var player := Participant.create_player(1000.0, 0.0, 1000.0)

	var after_spend := Participant.spend_cash(player, 250.0)
	assert_true(bool(after_spend.get("transaction_ok")))
	assert_true(float(after_spend.get("cash")) == 750.0)

	var after_failed_spend := Participant.spend_cash(after_spend, 1000.0)
	assert_true(not bool(after_failed_spend.get("transaction_ok")))
	assert_true(float(after_failed_spend.get("cash")) == 750.0)

	var after_income := Participant.add_monthly_income(after_spend, 100000.0)
	assert_true(float(after_income.get("monthly_income")) == 100000.0)
	assert_true(int(after_income.get("level")) == Participant.LEVEL_BRONZE)

func test_participant_financials_are_derived_from_assets_and_debts():
	var player := Participant.create_player(1000.0, 0.0, 1000.0)
	var with_asset := Participant.add_asset(player, {
		"id": "asset_001",
		"type": "building",
		"market_value": 500.0,
		"monthly_revenue": 100.0,
		"monthly_cost": 25.0
	})
	var with_debt := Participant.add_debt(with_asset, {
		"id": "debt_001",
		"balance": 200.0,
		"monthly_payment": 10.0
	})
	with_debt = Participant.refresh_financials(with_debt)

	assert_true(float(with_debt.get("net_worth")) == 1300.0)
	assert_true(float(with_debt.get("gross_monthly_revenue")) == 100.0)
	assert_true(float(with_debt.get("monthly_costs")) == 35.0)
	assert_true(float(with_debt.get("monthly_income")) == 65.0)

func test_participant_taxable_property_value_excludes_exempt_social_assets():
	var participant := Participant.create_player(1000.0, 0.0, 1000.0)
	participant = Participant.add_asset(participant, {"id": "land_1", "type": "land", "market_value": 100000.0})
	participant = Participant.add_asset(participant, {"id": "building_1", "type": "building", "market_value": 250000.0})
	participant = Participant.add_asset(participant, {
		"id": "social_1",
		"type": "building",
		"market_value": 500000.0,
		"property_tax_exempt": true
	})
	participant = Participant.add_asset(participant, {"id": "stock_1", "type": "stock", "market_value": 75000.0})

	assert_almost_eq(Participant.calculate_taxable_property_value(participant), 350000.0, 0.01)

func test_participant_operational_limits():
	var apprentice := Participant.create_player(1000.0, 0.0, 1000.0)
	var bronze := Participant.add_monthly_income(apprentice, 100000.0)
	var silver := Participant.add_monthly_income(apprentice, 500000.0)
	var silver_with_professional := Participant.add_professional(silver, {
		"id": "consultor_leiloes",
		"monthly_cost": 0.0,
		"operational_bonus": 1,
		"investment_bonus": 1
	})

	assert_true(Participant.get_operational_limits(apprentice).get("active_purchase_auctions") == 1)
	assert_true(Participant.get_operational_limits(bronze).get("active_purchase_auctions") == 2)
	assert_true(Participant.get_operational_limits(silver).get("active_purchase_auctions") == 3)
	assert_true(Participant.get_operational_limits(silver_with_professional).get("active_purchase_auctions") == 4)
	assert_true(Participant.get_operational_limits(apprentice).get("stock_quantity") == 1000)
	assert_true(Participant.get_operational_limits(bronze).get("stock_quantity") == 1000)
	assert_true(Participant.get_operational_limits(silver_with_professional).get("stock_quantity") == 1000)

func test_reputation_legal_state_and_operation_blocking():
	var participant := Participant.create_player(1000.0, 500000.0, 1000.0)

	assert_true(bool(Participant.can_start_operation(participant, Participant.OPERATION_PURCHASE_AUCTION, 0).get("allowed")))
	assert_true(not bool(Participant.can_start_operation(participant, Participant.OPERATION_CONCESSION, 0).get("allowed")))

	var trusted := Participant.adjust_reputation(participant, "institutional", 30.0)
	assert_true(bool(Participant.can_start_operation(trusted, Participant.OPERATION_CONCESSION, 0).get("allowed")))

	var distrusted := Participant.adjust_reputation(trusted, "institutional", -80.0)
	assert_true(distrusted.get("restrictions").has(Participant.RESTRICTION_CONCESSIONS))
	assert_true(not bool(Participant.can_start_operation(distrusted, Participant.OPERATION_CONCESSION, 0).get("allowed")))
	assert_true(bool(Participant.can_start_operation(distrusted, Participant.OPERATION_PURCHASE_AUCTION, 0).get("allowed")))
	assert_true(Participant.get_operational_limits(distrusted).get("active_purchase_auctions") == 3)

	var blocked := Participant.set_legal_state(trusted, Participant.LEGAL_BLOCKED)
	assert_true(blocked.get("restrictions").has(Participant.RESTRICTION_AUCTIONS))
	assert_true(not bool(Participant.can_start_operation(blocked, Participant.OPERATION_PURCHASE_AUCTION, 0).get("allowed")))

func test_npc_blocked_legal_state_blocks_operations():
	var npc := Participant.create_npc("npc_blocked", "NPC Bloqueado", 50000.0, "conservador")
	var blocked := Participant.set_legal_state(npc, Participant.LEGAL_BLOCKED)

	assert_eq(str(blocked.get("type", "")), Participant.TYPE_NPC)
	assert_true(blocked.get("restrictions").has(Participant.RESTRICTION_AUCTIONS))
	assert_true(blocked.get("restrictions").has(Participant.RESTRICTION_CREDIT))
	assert_false(bool(Participant.can_start_operation(blocked, Participant.OPERATION_PURCHASE_AUCTION, 0).get("allowed")))
	assert_false(bool(Participant.can_start_operation(blocked, Participant.OPERATION_SALE_AUCTION, 0).get("allowed")))
	assert_false(bool(Participant.can_start_operation(blocked, Participant.OPERATION_STOCK_PURCHASE, 0, 100).get("allowed")))
	assert_false(bool(Participant.can_start_operation(blocked, Participant.OPERATION_CREDIT, 0).get("allowed")))

func test_npc_bankrupt_legal_state_blocks_operations():
	var npc := Participant.create_npc("npc_bankrupt", "NPC Falido", 50000.0, "empresarial")
	var bankrupt := Participant.set_legal_state(npc, Participant.LEGAL_BANKRUPT)

	assert_eq(str(bankrupt.get("type", "")), Participant.TYPE_NPC)
	assert_true(bankrupt.get("restrictions").has(Participant.RESTRICTION_AUCTIONS))
	assert_true(bankrupt.get("restrictions").has(Participant.RESTRICTION_INVESTMENTS))
	assert_eq(str(Participant.can_start_operation(bankrupt, Participant.OPERATION_PURCHASE_AUCTION, 0).get("reason", "")), "Participante falido.")
	assert_false(bool(Participant.can_start_operation(bankrupt, Participant.OPERATION_PURCHASE_AUCTION, 0).get("allowed")))
	assert_false(bool(Participant.can_start_operation(bankrupt, Participant.OPERATION_CONCESSION, 0).get("allowed")))
	assert_false(bool(Participant.can_start_operation(bankrupt, Participant.OPERATION_STOCK_PURCHASE, 0, 100).get("allowed")))

func test_game_state_exposes_player_participant_snapshot():
	var original_cash := GameState.player_cash
	var original_net_worth := GameState.player_net_worth
	var original_income := GameState.player_monthly_income
	var original_npcs := GameState.get_npc_participants_snapshot()

	GameState.player_cash = 1234.0
	GameState.player_net_worth = 5678.0
	GameState.player_monthly_income = 100000.0

	var player := GameState.get_player_participant_snapshot()

	assert_true(player.get("id") == "player")
	assert_true(float(player.get("cash")) == 1234.0)
	assert_true(float(player.get("net_worth")) == 5678.0)
	assert_true(float(player.get("monthly_income")) == 100000.0)
	assert_true(GameState.get_player_level() == Participant.LEVEL_BRONZE)

	GameState.player_cash = original_cash
	GameState.player_net_worth = original_net_worth
	GameState.player_monthly_income = original_income
	GameState.npcs = original_npcs

func test_game_state_has_initial_npc_collection_and_financial_ledger():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()

	GameState.player = Participant.create_player(250000.0, 0.0, 250000.0)
	GameState.npcs = NpcCatalog.load_active_npcs_for_player_level(GameState.get_player_level())

	assert_true(GameState.get_npc_participants_snapshot().size() == 3)
	assert_true(GameState.get_npc_participants_snapshot()[0].has("personality_id"))
	var personality_ids := {}
	for npc in GameState.get_npc_participants_snapshot():
		personality_ids[npc.get("personality_id")] = true
	assert_true(personality_ids.size() == 3)
	assert_true(personality_ids.has("empresarial"))
	assert_true(GameState.get_total_npc_catalog_count() == 12)
	var catalog_personalities := {}
	for row in NpcCatalog.load_initial_npc_rows():
		catalog_personalities[row.get("personality_id")] = true
	assert_true(catalog_personalities.has("concessionario_infraestrutura"))

	assert_true(GameState.spend_cash(100.0, "Teste de extrato", "test_expense"))
	var ledger := GameState.get_player_financial_ledger()

	assert_true(ledger.size() > 0)
	assert_true(ledger[ledger.size() - 1].get("category") == "test_expense")
	assert_true(float(ledger[ledger.size() - 1].get("amount")) == -100.0)
	assert_true(GameState.get_player_financial_summary().has("gross_monthly_revenue"))

	GameState.player = original_player
	GameState.npcs = original_npcs
