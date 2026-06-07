extends GutTest

const Calendar := preload("res://scripts/core/calendar.gd")
const AnnualCycleProcessor := preload("res://scripts/core/annual_cycle_processor.gd")
const AssetRevenueProcessor := preload("res://scripts/core/asset_revenue_processor.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const GovernanceProcessor := preload("res://scripts/core/governance_processor.gd")
const MonthlyCycleProcessor := preload("res://scripts/core/monthly_cycle_processor.gd")
const NpcDecisionProcessor := preload("res://scripts/npcs/npc_decision_processor.gd")
const NpcRelationshipProcessor := preload("res://scripts/npcs/npc_relationship_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

var _last_month_event: Dictionary = {}
var _last_year_event: Dictionary = {}
var _event_bus_call_count := 0

func test_calendar_advances_day_month_and_year():
	var day_result := Calendar.advance_day(1, 1, 1)
	assert_true(day_result["day"] == 2)
	assert_true(day_result["month"] == 1)
	assert_true(day_result["year"] == 1)
	assert_true(not day_result["month_changed"])
	assert_true(not day_result["year_changed"])

	var month_result := Calendar.advance_day(30, 1, 1)
	assert_true(month_result["day"] == 1)
	assert_true(month_result["month"] == 2)
	assert_true(month_result["year"] == 1)
	assert_true(month_result["month_changed"])
	assert_true(not month_result["year_changed"])

	var year_result := Calendar.advance_day(30, 12, 1)
	assert_true(year_result["day"] == 1)
	assert_true(year_result["month"] == 1)
	assert_true(year_result["year"] == 2)
	assert_true(year_result["month_changed"])
	assert_true(year_result["year_changed"])
	assert_eq(Calendar.format_time(8, 0, 0), "08:00")
	assert_eq(Calendar.format_date_time(1, 1, 1, 8, 0, 0), "Ano 1, Mês 1, Dia 1 08:00")

func test_game_state_advance_time_moves_clock_and_closes_day():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.npcs.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.auctions.duplicate(true)
	var original_regional_population := GameState.get_regional_population_snapshot()
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_hour := GameState.current_hour
	var original_minute := GameState.current_minute
	var original_second := GameState.current_second
	var original_autosave := GameState.autosave_enabled

	GameState.autosave_enabled = false
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.current_hour = 8
	GameState.current_minute = 0
	GameState.current_second = 0

	var second_result := GameState.advance_time_seconds(90)
	assert_eq(int(second_result.get("hour", 0)), 8)
	assert_eq(int(second_result.get("minute", 0)), 1)
	assert_eq(int(second_result.get("second", 0)), 30)
	assert_eq(GameState.get_game_time_text(), "08:01")

	var hour_result := GameState.advance_time(4)
	assert_eq(int(hour_result.get("hour", 0)), 12)
	assert_eq(int(hour_result.get("minute", 0)), 1)
	assert_eq(int(hour_result.get("second", 0)), 30)
	assert_eq(GameState.current_day, 1)
	assert_eq(GameState.get_game_time_text(), "12:01")

	var day_result := GameState.advance_time_seconds((19 * 3600) + (58 * 60) + 30)
	assert_eq(int(day_result.get("days_completed", 0)), 1)
	assert_eq(GameState.current_day, 2)
	assert_eq(GameState.current_hour, 8)
	assert_eq(GameState.current_minute, 0)
	assert_eq(GameState.current_second, 0)
	assert_eq(GameState.get_game_time_text(), "08:00")

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.current_hour = original_hour
	GameState.current_minute = original_minute
	GameState.current_second = original_second
	GameState.autosave_enabled = original_autosave
	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.regional_population = original_regional_population

func test_realtime_clock_rule_ten_real_minutes_equal_one_game_day():
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_hour := GameState.current_hour
	var original_minute := GameState.current_minute
	var original_second := GameState.current_second
	var original_realtime_enabled := GameState.realtime_clock_enabled
	var original_autosave := GameState.autosave_enabled

	GameState.realtime_clock_enabled = false
	GameState.autosave_enabled = false
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.current_hour = 0
	GameState.current_minute = 0
	GameState.current_second = 0
	GameState._realtime_game_seconds_accumulator = 0.0

	GameState._advance_realtime_clock(600.0)
	assert_eq(GameState.current_day, 2)
	assert_eq(GameState.current_hour, 0)
	assert_eq(GameState.current_minute, 0)
	assert_eq(GameState.get_game_time_text(), "00:00")
	assert_eq(int(GameState.GAME_SECONDS_PER_REAL_SECOND), 144)

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.current_hour = original_hour
	GameState.current_minute = original_minute
	GameState.current_second = original_second
	GameState.realtime_clock_enabled = original_realtime_enabled
	GameState.autosave_enabled = original_autosave

func test_npc_relationship_processor_applies_dynamic_event_memory():
	var rules := NpcRelationshipProcessor.load_relationship_rules("res://data/npcs/relationship_rules.json")
	var npc := Participant.create_npc("npc_rel", "NPC Relacao", 100000.0, "agressivo_leiloes")

	var rivalry_result := NpcRelationshipProcessor.apply_player_event(
		npc,
		"player_wins_important_auction_against_npc",
		rules,
		"Ano 1, Mês 1, Dia 1",
		{"auction_id": "auction_test"}
	)
	assert_true(bool(rivalry_result.get("ok", false)))
	assert_eq(int(rivalry_result.get("delta", 0)), -18)

	var updated_npc: Dictionary = rivalry_result.get("npc", {})
	var relationship: Dictionary = updated_npc.get("relationship_with_player", {})
	assert_eq(int(relationship.get("score", 0)), -18)
	assert_eq(str(relationship.get("state", "")), "neutro")
	assert_eq((updated_npc.get("relationship_event_memory", []) as Array).size(), 1)

	var partnership_result := NpcRelationshipProcessor.apply_player_event(
		updated_npc,
		"player_invests_in_npc_company",
		rules,
		"Ano 1, Mês 1, Dia 2",
		{"ticker": "HOTL3"}
	)
	assert_true(bool(partnership_result.get("ok", false)))
	assert_eq(int(partnership_result.get("delta", 0)), 15)

	var partnered_npc: Dictionary = partnership_result.get("npc", {})
	var final_relationship: Dictionary = partnered_npc.get("relationship_with_player", {})
	assert_eq(int(final_relationship.get("score", 0)), -3)
	assert_eq((partnered_npc.get("relationship_event_memory", []) as Array).size(), 2)

func test_economy_processor_applies_positive_monthly_income():
	var result := EconomyProcessor.process_monthly_income(1000.0, 250.0)

	assert_true(result["cash"] == 1250.0)
	assert_true(result["monthly_result"] == 250.0)
	assert_true(result["income_received"] == 250.0)
	assert_true(result["expense_paid"] == 0.0)

func test_economy_processor_applies_negative_monthly_cash_flow():
	var result := EconomyProcessor.process_monthly_cash_flow(1000.0, -125.0)

	assert_true(result["cash"] == 875.0)
	assert_true(result["monthly_result"] == -125.0)
	assert_true(result["income_received"] == 0.0)
	assert_true(result["expense_paid"] == 125.0)

func test_asset_revenue_processor_pays_daily_commercial_sales():
	var participant := Participant.create_player(1000.0, 0.0, 1000.0)
	participant["assets"] = [{
		"id": "asset_loja",
		"type": "business",
		"name": "Loja Pequena",
		"building_type": "loja_pequena",
		"category": "commercial",
		"operation_regime": "day_business",
		"monthly_revenue": 900.0,
		"monthly_income": 630.0
	}]
	var building_types := {
		"loja_pequena": {
			"name": "Loja Pequena",
			"category": "commercial",
			"operation_regime": "day_business",
			"monthly_revenue": 900.0
		}
	}

	var result := AssetRevenueProcessor.process_daily_business_revenues(
		participant,
		building_types,
		"Ano 1, Mês 1, Dia 1"
	)
	var updated: Dictionary = result.get("participant", {})

	assert_almost_eq(float(result.get("income_received", 0.0)), 30.0, 0.01)
	assert_eq(int(result.get("asset_count", 0)), 1)
	assert_almost_eq(float(updated.get("cash", 0.0)), 1030.0, 0.01)
	assert_eq(str((updated.get("financial_ledger", []) as Array).back().get("category", "")), "daily_business_revenue")

func test_economy_processor_generates_monthly_bills():
	var tax_rules := {
		"property_tax_rate": {"id": "property_tax_rate", "description": "IPTU mensal", "value": 0.0003},
		"income_tax_rate": {"id": "income_tax_rate", "description": "IR", "value": 0.10},
		"tax_free_threshold": {"id": "tax_free_threshold", "description": "Limite isencao", "value": 5000.0}
	}

	# Caso 1: receita bruta positiva com custos
	var bills := EconomyProcessor.generate_monthly_bills(
		5000.0,  # gross_income
		1000.0,  # monthly_costs
		300000.0, # net_worth
		tax_rules,
		1, 2026,
		300000.0,
		1
	)

	assert_true(bills.size() >= 3, "Deve gerar custo de vida + utilidade + IPTU")

	# Verifica conta de utilidade
	var living_bill := {}
	var utility_bill := {}
	var iptu_bill := {}
	for bill in bills:
		if bill["type"] == "living_cost":
			living_bill = bill
		elif bill["type"] == "utility":
			utility_bill = bill
		elif bill["type"] == "property_tax":
			iptu_bill = bill

	assert_true(not living_bill.is_empty(), "Deve gerar custo de vida")
	assert_almost_eq(living_bill.get("amount", 0.0), 1621.0, 0.01, "Custo de vida nivel 1")

	assert_true(not utility_bill.is_empty(), "Deve gerar conta de utilidade")
	assert_eq(utility_bill.get("amount", 0.0), 1000.0, "Custo de utilidade deve ser 1000.0")
	assert_false(utility_bill.get("paid", true), "Conta deve comecar como nao paga")

	assert_true(not iptu_bill.is_empty(), "Deve gerar conta de IPTU")
	assert_almost_eq(iptu_bill.get("amount", 0.0), 90.0, 0.01, "IPTU = 300000 * 0.0003 = 90.0")

	# Caso 2: sem custos e sem patrimonio
	bills = EconomyProcessor.generate_monthly_bills(
		3000.0, 0.0, 0.0, tax_rules, 1, 2026
	)
	assert_eq(bills.size(), 1, "Sem ativos deve gerar apenas custo de vida")
	assert_eq(bills[0].get("type", ""), "living_cost")

	# Caso 3: com imposto de renda (receita acima do limite)
	bills = EconomyProcessor.generate_monthly_bills(
		10000.0,  # acima de 5000
		2000.0,
		500000.0,
		tax_rules,
		1, 2026,
		500000.0,
		1
	)
	assert_true(bills.size() >= 4, "Deve gerar custo de vida + utilidade + IPTU + IR")
	var has_income_tax := false
	for bill in bills:
		if bill["type"] == "income_tax":
			has_income_tax = true
			assert_almost_eq(bill["amount"], 1000.0, 0.01, "IR = 10000 * 0.10 = 1000")
	assert_true(has_income_tax, "Deve gerar imposto de renda")

func test_economy_processor_living_cost_by_level():
	assert_almost_eq(EconomyProcessor.calculate_living_cost(1), 1621.00, 0.01)
	assert_almost_eq(EconomyProcessor.calculate_living_cost(2), 2107.30, 0.01)
	assert_almost_eq(EconomyProcessor.calculate_living_cost(3), 2739.49, 0.01)
	assert_almost_eq(EconomyProcessor.calculate_living_cost(4), 4109.24, 0.01)
	assert_almost_eq(EconomyProcessor.calculate_living_cost(5), 6163.85, 0.01)

func test_participant_pending_bills():
	var participant := Participant.create_participant("test", "Teste", "player", 50000.0)

	# Adiciona contas pendentes
	var bill1 := {"type": "utility", "amount": 1000.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "utility_co"}
	var bill2 := {"type": "property_tax", "amount": 300.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "city_hall"}

	participant = Participant.add_pending_bill(participant, bill1)
	participant = Participant.add_pending_bill(participant, bill2)

	var total := Participant.get_pending_bills_total(participant)
	assert_eq(total.get("total_unpaid", 0.0), 1300.0, "Total de contas nao pagas = 1300")
	assert_eq(total.get("by_type", {}).get("utility", 0.0), 1000.0, "Utilidade = 1000")
	assert_eq(total.get("by_type", {}).get("property_tax", 0.0), 300.0, "IPTU = 300")

	# Paga as contas
	var payment_result := Participant.pay_pending_bills(participant)
	participant = payment_result.get("participant", participant)

	assert_eq(payment_result.get("total_paid", 0.0), 1300.0, "Total pago = 1300")
	assert_eq(participant.get("cash", 0.0), 48700.0, "Caixa apos pagamento = 50000 - 1300 = 48700")
	assert_eq(payment_result.get("paid_bills", []).size(), 2, "2 contas pagas")
	assert_true(payment_result.get("unpaid_bills", []).is_empty(), "Nenhuma conta nao paga")

func test_participant_pending_bills_insufficient_funds():
	var participant := Participant.create_participant("test", "Teste", "player", 500.0)

	var bill := {"type": "utility", "amount": 1000.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "utility_co"}
	participant = Participant.add_pending_bill(participant, bill)

	var payment_result := Participant.pay_pending_bills(participant)
	participant = payment_result.get("participant", participant)

	assert_eq(payment_result.get("total_paid", 0.0), 0.0, "Nada pago - saldo insuficiente")
	assert_eq(payment_result.get("unpaid_bills", []).size(), 1, "1 conta nao paga")
	assert_eq(participant.get("cash", 0.0), 500.0, "Caixa permanece 500")

func test_participant_pay_all_prioritizes_oldest_and_smallest_bills():
	var participant := Participant.create_participant("test", "Teste", "player", 800.0)
	var new_small := {"type": "utility", "amount": 100.0, "month": 3, "year": 2026, "paid": false, "recipient_id": "utility_co", "description": "Nova pequena"}
	var old_big := {"type": "utility", "amount": 900.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "utility_co", "description": "Antiga grande"}
	var old_small := {"type": "property_tax", "amount": 300.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "city_hall", "description": "Antiga pequena"}
	var middle_small := {"type": "living_cost", "amount": 500.0, "month": 2, "year": 2026, "paid": false, "recipient_id": "living", "description": "Intermediaria pequena"}

	participant = Participant.add_pending_bill(participant, new_small)
	participant = Participant.add_pending_bill(participant, old_big)
	participant = Participant.add_pending_bill(participant, old_small)
	participant = Participant.add_pending_bill(participant, middle_small)

	var payment_result := Participant.pay_pending_bills(participant)
	participant = payment_result.get("participant", participant)
	var paid_bills: Array = payment_result.get("paid_bills", [])
	var bills: Array = participant.get("pending_bills", [])

	assert_almost_eq(float(payment_result.get("total_paid", 0.0)), 800.0, 0.01, "Paga o maximo possivel com caixa limitado")
	assert_eq(paid_bills.size(), 2, "Paga duas contas priorizadas")
	assert_eq(str(paid_bills[0].get("description", "")), "Antiga pequena", "Primeiro paga conta antiga de menor valor")
	assert_eq(str(paid_bills[1].get("description", "")), "Intermediaria pequena", "Depois paga proxima conta antiga que cabe no caixa")
	assert_false(bool(bills[0].get("paid", false)), "Conta nova pequena fica pendente quando caixa acaba")
	assert_false(bool(bills[1].get("paid", false)), "Conta antiga grande fica pendente se nao cabe no caixa")
	assert_true(bool(bills[2].get("paid", false)), "Conta antiga pequena fica paga")
	assert_true(bool(bills[3].get("paid", false)), "Conta intermediaria pequena fica paga")
	assert_almost_eq(float(participant.get("cash", 0.0)), 0.0, 0.01, "Caixa restante fica zerado")

func test_participant_pays_single_pending_bill_only():
	var participant := Participant.create_participant("test", "Teste", "player", 2000.0)

	var bill1 := {"type": "utility", "amount": 700.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "utility_co", "description": "Utilidades"}
	var bill2 := {"type": "property_tax", "amount": 300.0, "month": 1, "year": 2026, "paid": false, "recipient_id": "city_hall", "description": "IPTU"}
	participant = Participant.add_pending_bill(participant, bill1)
	participant = Participant.add_pending_bill(participant, bill2)

	var payment_result := Participant.pay_pending_bill(participant, 0)
	participant = payment_result.get("participant", participant)
	var bills: Array = participant.get("pending_bills", [])

	assert_true(bool(payment_result.get("ok", false)), "Pagamento individual deve ser aceito")
	assert_eq(payment_result.get("total_paid", 0.0), 700.0, "Paga somente a primeira conta")
	assert_eq(participant.get("cash", 0.0), 1300.0, "Caixa deduz apenas 700")
	assert_true(bool(bills[0].get("paid", false)), "Primeira conta fica paga")
	assert_false(bool(bills[1].get("paid", false)), "Segunda conta permanece pendente")

func test_participant_auto_bill_payment_respects_selected_types():
	var participant := Participant.create_participant("test", "Teste", "player", 2000.0)
	participant = Participant.set_auto_bill_payment(participant, true, false, ["utility", "property_tax"])
	participant = Participant.add_pending_bill(participant, {"type": "living_cost", "amount": 500.0, "month": 1, "year": 1, "paid": false, "description": "Custo de Vida"})
	participant = Participant.add_pending_bill(participant, {"type": "utility", "amount": 300.0, "month": 1, "year": 1, "paid": false, "description": "Utilidades"})
	participant = Participant.add_pending_bill(participant, {"type": "property_tax", "amount": 200.0, "month": 1, "year": 1, "paid": false, "description": "IPTU"})

	var payment_result := Participant.auto_pay_pending_bills(participant)
	participant = payment_result.get("participant", participant)
	var bills: Array = participant.get("pending_bills", [])

	assert_almost_eq(float(payment_result.get("total_paid", 0.0)), 500.0, 0.01, "Pagamento automatico paga so tipos selecionados")
	assert_false(bool(bills[0].get("paid", false)), "Custo de vida nao selecionado fica pendente")
	assert_true(bool(bills[1].get("paid", false)), "Utilidades selecionadas sao pagas")
	assert_true(bool(bills[2].get("paid", false)), "IPTU selecionado e pago")
	assert_almost_eq(float(participant.get("cash", 0.0)), 1500.0, 0.01, "Caixa deduz apenas contas selecionadas")

func test_game_state_auto_bill_payment_uses_player_settings():
	var original_player := GameState.player.duplicate(true)
	GameState.player = Participant.create_player(1200.0, 0.0, 1200.0)
	GameState.player = Participant.set_auto_bill_payment(GameState.player, true, false, ["utility"])
	GameState.player = Participant.add_pending_bill(GameState.player, {"type": "utility", "amount": 300.0, "month": 1, "year": 1, "paid": false, "description": "Utilidades"})
	GameState.player = Participant.add_pending_bill(GameState.player, {"type": "property_tax", "amount": 200.0, "month": 1, "year": 1, "paid": false, "description": "IPTU"})

	var payment_result: Dictionary = GameState.call("_apply_player_auto_bill_payment")
	var bills: Array = GameState.get_player_pending_bills()

	assert_almost_eq(float(payment_result.get("total_paid", 0.0)), 300.0, 0.01, "GameState aplica pagamento automatico selecionado")
	assert_true(bool(bills[0].get("paid", false)), "Conta do tipo selecionado fica paga")
	assert_false(bool(bills[1].get("paid", false)), "Conta nao selecionada fica pendente")
	assert_almost_eq(GameState.player_cash, 900.0, 0.01, "Caixa reflete pagamento automatico")

	GameState.player = original_player

func test_npc_decides_partial_bill_payment_when_cash_is_limited():
	var npc := Participant.create_npc("npc_test", "NPC Teste", 1000.0, "conservador")
	npc["monthly_costs"] = 800.0
	npc = Participant.add_pending_bill(npc, {"type": "utility", "amount": 700.0, "paid": false})
	npc = Participant.add_pending_bill(npc, {"type": "property_tax", "amount": 400.0, "paid": false})
	npc = Participant.add_pending_bill(npc, {"type": "living_cost", "amount": 300.0, "paid": false})

	var decision := NpcDecisionProcessor.decide_bill_payment(npc)
	var indexes: Array = decision.get("bill_indexes", [])

	assert_eq(decision.get("mode", ""), "partial", "NPC com caixa limitado deve pagar em partes")
	assert_true(indexes.has(1), "IPTU deve ter prioridade quando cabe no caixa disponivel")
	assert_false(indexes.has(0), "Conta maior que o orcamento parcial nao deve ser paga")

func test_npc_monthly_cycle_applies_partial_bill_payment():
	var npc := Participant.create_npc("npc_test", "NPC Teste", 1000.0, "conservador")
	npc = Participant.add_pending_bill(npc, {"type": "property_tax", "amount": 400.0, "month": 1, "year": 1, "paid": false})
	npc = Participant.add_pending_bill(npc, {"type": "utility", "amount": 300.0, "month": 1, "year": 1, "paid": false})
	var tax_rules := {
		"property_tax_rate": {"id": "property_tax_rate", "description": "IPTU mensal", "value": 0.0003},
		"income_tax_rate": {"id": "income_tax_rate", "description": "IR", "value": 0.10},
		"tax_free_threshold": {"id": "tax_free_threshold", "description": "Limite isencao", "value": 5000.0}
	}

	var result := MonthlyCycleProcessor.process_single_npc_monthly_cycle(npc, tax_rules, 2, 1, "Ano 1, Mês 2, Dia 1")
	var updated_npc: Dictionary = result.get("participant", {})
	var bills: Array = updated_npc.get("pending_bills", [])

	assert_eq(result.get("payment_decision", {}).get("mode", ""), "partial", "Ciclo mensal deve aplicar decisao parcial")
	assert_almost_eq(float(result.get("total_paid", 0.0)), 400.0, 0.01, "NPC paga so uma conta no caixa limitado")
	assert_almost_eq(float(updated_npc.get("cash", 0.0)), 600.0, 0.01, "Caixa reduz apenas pelo pagamento parcial")
	assert_true(bool(bills[0].get("paid", false)), "Conta priorizada foi paga")
	assert_false(bool(bills[1].get("paid", false)), "Conta restante continua pendente")

func test_npc_monthly_cycle_uses_asset_monthly_property_tax_like_player():
	var npc := Participant.create_npc("npc_test", "NPC Teste", 0.0, "conservador")
	npc = Participant.add_asset(npc, {
		"id": "asset_iptu_npc",
		"type": "building",
		"market_value": 1000000.0,
		"taxable_market_value": 1000000.0,
		"monthly_property_tax": 45.0,
		"property_tax_year": 1
	})
	var tax_rules := {
		"property_tax_rate": {"id": "property_tax_rate", "description": "IPTU mensal legado", "value": 0.0003},
		"income_tax_rate": {"id": "income_tax_rate", "description": "IR", "value": 0.10},
		"tax_free_threshold": {"id": "tax_free_threshold", "description": "Limite isencao", "value": 5000.0}
	}

	var result := MonthlyCycleProcessor.process_single_npc_monthly_cycle(npc, tax_rules, 2, 1, "Ano 1, Mês 2, Dia 1")
	var property_tax_bill := {}
	for bill in result.get("new_bills", []):
		if str(bill.get("type", "")) == "property_tax":
			property_tax_bill = bill
			break

	assert_false(property_tax_bill.is_empty(), "NPC com ativo tributavel deve gerar IPTU")
	assert_almost_eq(float(property_tax_bill.get("amount", 0.0)), 45.0, 0.01, "NPC deve usar a parcela anual fixa do ativo, igual ao jogador")

func test_monthly_cycle_processor_player_generates_pending_bills_and_income():
	var participant := Participant.create_player(1000.0, 250.0, 1000.0)
	var tax_rules := {
		"property_tax_rate": {"id": "property_tax_rate", "description": "IPTU mensal", "value": 0.0003},
		"income_tax_rate": {"id": "income_tax_rate", "description": "IR", "value": 0.10},
		"tax_free_threshold": {"id": "tax_free_threshold", "description": "Limite isencao", "value": 5000.0}
	}

	var result := MonthlyCycleProcessor.process_player_monthly_cycle(
		participant,
		250.0,
		0.0,
		1000.0,
		tax_rules,
		2,
		1,
		"Ano 1, Mês 2, Dia 1"
	)
	var updated_participant: Dictionary = result.get("participant", {})

	assert_almost_eq(float(result.get("monthly_result", 0.0)), 250.0, 0.01)
	assert_almost_eq(float(result.get("income_received", 0.0)), 250.0, 0.01)
	assert_almost_eq(float(updated_participant.get("cash", 0.0)), 1250.0, 0.01)
	assert_eq(result.get("new_bills", []).size(), 1, "1 conta gerada (custo de vida)")
	assert_almost_eq(float(result.get("pending_total", 0.0)), 1621.0, 0.01)

func test_monthly_cycle_can_exclude_daily_sales_from_monthly_cash_entry():
	var participant := Participant.create_player(1000.0, 900.0, 1000.0)
	var tax_rules := {
		"property_tax_rate": {"id": "property_tax_rate", "description": "IPTU mensal", "value": 0.0003},
		"income_tax_rate": {"id": "income_tax_rate", "description": "IR", "value": 0.10},
		"tax_free_threshold": {"id": "tax_free_threshold", "description": "Limite isencao", "value": 5000.0}
	}

	var result := MonthlyCycleProcessor.process_player_monthly_cycle(
		participant,
		900.0,
		0.0,
		1000.0,
		tax_rules,
		2,
		1,
		"Ano 1, Mês 2, Dia 1",
		0.0
	)
	var updated_participant: Dictionary = result.get("participant", {})

	assert_almost_eq(float(result.get("monthly_result", 0.0)), 0.0, 0.01)
	assert_almost_eq(float(result.get("income_received", 0.0)), 0.0, 0.01)
	assert_almost_eq(float(updated_participant.get("cash", 0.0)), 1000.0, 0.01)
	assert_eq(result.get("new_bills", []).size(), 1, "Ainda gera custo de vida no fechamento")

func test_governance_fines_become_pending_bills_without_auto_cash_discount():
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	participant = Participant.add_pending_bill(participant, {
		"type": "utility",
		"amount": 1000.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_name": "Concessionaria"
	})
	var rules := {
		"late_bill_fine_rate": {"value": 0.15},
		"late_bill_days_grace": {"value": 30},
		"reputation_penalty_late_bill": {"value": -5.0},
		"reputation_bonus_clean_record": {"value": 2.0},
		"legal_state_escalation_regular_to_notice": {"value": 3},
		"legal_state_escalation_notice_to_restricted": {"value": 5},
		"missing_professional_fine_base": {"value": 5000.0},
		"missing_professional_fine_per_missing": {"value": 2000.0}
	}

	var grace_result := GovernanceProcessor.process_monthly_governance(participant, [], rules, 2, 1)
	var grace_participant: Dictionary = grace_result.get("player", {}).get("participant", {})
	assert_almost_eq(float(grace_participant.get("cash", 0.0)), 10000.0, 0.01, "Carencia nao desconta caixa")
	assert_eq((grace_result.get("player", {}).get("fines", []) as Array).size(), 0, "Carencia de 30 dias nao multa no primeiro mes")

	var fine_result := GovernanceProcessor.process_monthly_governance(participant, [], rules, 3, 1)
	var fined_participant: Dictionary = fine_result.get("player", {}).get("participant", {})
	var pending_total: Dictionary = Participant.get_pending_bills_total(fined_participant)

	assert_almost_eq(float(fined_participant.get("cash", 0.0)), 10000.0, 0.01, "Multa nao deve sair automaticamente do caixa")
	assert_almost_eq(float(pending_total.get("by_type", {}).get("governance_fine", 0.0)), 20.0, 0.01, "Multa entra como conta pendente")
	assert_almost_eq(float(pending_total.get("total_unpaid", 0.0)), 1020.0, 0.01, "Conta original + multa ficam pendentes")

func test_governance_late_bill_fine_respects_two_percent_cap():
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	participant = Participant.add_pending_bill(participant, {
		"type": "utility",
		"amount": 1000.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_name": "Concessionaria"
	})
	var rules := {
		"late_bill_fine_rate": {"value": 0.15},
		"late_bill_fine_max_rate": {"value": 0.02},
		"late_bill_days_grace": {"value": 30},
		"reputation_penalty_late_bill": {"value": -5.0},
		"reputation_bonus_clean_record": {"value": 2.0},
		"legal_state_escalation_regular_to_notice": {"value": 3},
		"legal_state_escalation_notice_to_restricted": {"value": 5},
		"missing_professional_fine_base": {"value": 5000.0},
		"missing_professional_fine_per_missing": {"value": 2000.0}
	}

	var result := GovernanceProcessor.process_monthly_governance(participant, [], rules, 3, 1)
	var updated: Dictionary = result.get("player", {}).get("participant", {})
	var pending_total: Dictionary = Participant.get_pending_bills_total(updated)

	assert_almost_eq(float(updated.get("cash", 0.0)), 10000.0, 0.01)
	assert_almost_eq(float(pending_total.get("by_type", {}).get("governance_fine", 0.0)), 20.0, 0.01, "Multa por atraso fica limitada a 2% da divida")

func test_governance_processes_npc_legal_escalation_from_late_bills():
	var player := Participant.create_player(10000.0, 0.0, 10000.0)
	var npc := Participant.create_npc("npc_late_bills", "NPC Em Atraso", 20000.0, "conservador")
	npc = Participant.set_legal_state(npc, Participant.LEGAL_UNDER_NOTICE)
	npc["governance_infraction_count"] = 4
	npc = Participant.add_pending_bill(npc, {
		"type": "utility",
		"amount": 1000.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_name": "Concessionaria"
	})
	var rules := {
		"late_bill_fine_rate": {"value": 0.02},
		"late_bill_fine_max_rate": {"value": 0.02},
		"late_bill_days_grace": {"value": 30},
		"reputation_penalty_late_bill": {"value": -5.0},
		"reputation_bonus_clean_record": {"value": 0.0},
		"legal_state_escalation_regular_to_notice": {"value": 3},
		"legal_state_escalation_notice_to_restricted": {"value": 5},
		"missing_professional_fine_base": {"value": 5000.0},
		"missing_professional_fine_per_missing": {"value": 2000.0}
	}

	var result := GovernanceProcessor.process_monthly_governance(player, [npc], rules, 3, 1)
	var npc_results: Array = result.get("npcs", [])
	var updated_npc: Dictionary = npc_results[0].get("participant", {})
	var pending_total: Dictionary = Participant.get_pending_bills_total(updated_npc)

	assert_eq(npc_results.size(), 1)
	assert_true(bool(npc_results[0].get("legal_state_changed", false)), "Governanca deve escalar estado legal de NPC")
	assert_eq(str(updated_npc.get("type", "")), Participant.TYPE_NPC)
	assert_eq(str(updated_npc.get("legal_state", "")), Participant.LEGAL_RESTRICTED)
	assert_true((updated_npc.get("restrictions", []) as Array).has(Participant.RESTRICTION_CREDIT))
	assert_almost_eq(float(pending_total.get("by_type", {}).get("governance_fine", 0.0)), 20.0, 0.01)

func test_governance_regularizes_after_all_pending_bills_are_paid():
	var participant := Participant.create_player(5000.0, 0.0, 5000.0)
	participant = Participant.set_legal_state(participant, Participant.LEGAL_RESTRICTED)
	participant["governance_infraction_count"] = 5
	participant = Participant.add_pending_bill(participant, {
		"type": "utility",
		"amount": 500.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_name": "Concessionaria"
	})
	participant = Participant.add_pending_bill(participant, {
		"type": "governance_fine",
		"amount": 20.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_name": "Governanca do Imperio"
	})
	var rules := {
		"late_bill_fine_rate": {"value": 0.02},
		"late_bill_days_grace": {"value": 30},
		"missing_professional_fine_base": {"value": 5000.0},
		"missing_professional_fine_per_missing": {"value": 2000.0}
	}

	var payment_result := Participant.pay_pending_bills(participant)
	var regularization_result := GovernanceProcessor.try_regularize_participant(
		payment_result.get("participant", {}),
		rules
	)
	var updated: Dictionary = regularization_result.get("participant", {})

	assert_true(bool(regularization_result.get("regularized", false)), "Quitar tudo deve regularizar restricao comum")
	assert_eq(str(updated.get("legal_state", "")), Participant.LEGAL_REGULAR)
	assert_eq(int(updated.get("governance_infraction_count", -1)), 0)
	assert_false((updated.get("restrictions", []) as Array).has(Participant.RESTRICTION_CREDIT))
	assert_false((updated.get("restrictions", []) as Array).has(Participant.RESTRICTION_CONCESSIONS))

func test_game_state_payment_regularizes_player_restriction():
	var original_player := GameState.player.duplicate(true)
	GameState.player = Participant.create_player(5000.0, 0.0, 5000.0)
	GameState.player = Participant.set_legal_state(GameState.player, Participant.LEGAL_RESTRICTED)
	GameState.player["governance_infraction_count"] = 5
	GameState.player = Participant.add_pending_bill(GameState.player, {
		"type": "utility",
		"amount": 500.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_name": "Concessionaria"
	})

	var result := GameState.pay_player_pending_bills()
	var regularization: Dictionary = result.get("regularization_result", {})
	var player_snapshot := GameState.get_player_participant_snapshot()

	assert_true(bool(regularization.get("regularized", false)), "Pagamento pelo GameState deve tentar regularizacao")
	assert_eq(str(player_snapshot.get("legal_state", "")), Participant.LEGAL_REGULAR)
	assert_eq(int(player_snapshot.get("governance_infraction_count", -1)), 0)

	GameState.player = original_player

func test_governance_professional_fine_depends_on_assets_and_respects_asset_cap():
	var participant := Participant.create_player(50000.0, 0.0, 100000.0)
	participant = Participant.add_asset(participant, {
		"id": "casa_n1",
		"type": "building",
		"asset_level": 1,
		"requires_accountant": false,
		"market_value": 85000.0
	})
	var rules := {
		"late_bill_fine_rate": {"value": 0.02},
		"late_bill_days_grace": {"value": 30},
		"reputation_bonus_clean_record": {"value": 0.0},
		"missing_professional_fine_base": {"value": 5000.0},
		"missing_professional_fine_per_missing": {"value": 2000.0},
		"missing_professional_fine_max_asset_rate": {"value": 0.10}
	}

	var level_one_result := GovernanceProcessor.process_monthly_governance(participant, [], rules, 2, 1)
	var level_one_fines: Array = level_one_result.get("player", {}).get("fines", [])
	assert_eq(level_one_fines.size(), 0, "Construcao nivel 1 sem exigencia nao deve multar profissional")

	participant = Participant.add_asset(participant, {
		"id": "negocio_n2",
		"type": "building",
		"asset_level": 2,
		"requires_accountant": true,
		"market_value": 50000.0
	})
	var fine_result := GovernanceProcessor.process_monthly_governance(participant, [], rules, 3, 1)
	var updated: Dictionary = fine_result.get("player", {}).get("participant", {})
	var pending_total: Dictionary = Participant.get_pending_bills_total(updated)

	assert_almost_eq(float(updated.get("cash", 0.0)), 50000.0, 0.01, "Multa de profissional nao desconta caixa")
	assert_almost_eq(float(pending_total.get("by_type", {}).get("governance_fine", 0.0)), 5000.0, 0.01, "Multa fica limitada a 10% do imovel afetado")

func test_annual_cycle_processor_builds_structural_summary():
	var player := Participant.create_player(10000.0, 500.0, 25000.0)
	player = Participant.add_pending_bill(player, {"type": "living_cost", "amount": 1000.0, "paid": false})
	player = Participant.add_asset(player, {
		"id": "concession_test",
		"type": "concession",
		"concession_id": "energia_urbana",
		"name": "Concessao Teste",
		"term_years": 1,
		"remaining_months": 12,
		"monthly_revenue": 1200.0,
		"monthly_cost": 400.0,
		"monthly_income": 800.0,
		"status": "active"
	})
	var npcs: Array[Dictionary] = [
		Participant.create_npc("npc_low", "NPC Baixo", 5000.0, "conservador"),
		Participant.create_npc("npc_high", "NPC Alto", 50000.0, "empresarial")
	]
	var map_summary := {"lot_count": 10, "available_lots": 3, "owned_lots": 2}
	var pending_total := Participant.get_pending_bills_total(player)
	var governance_rules := {"late_bill_fine_rate": {"id": "late_bill_fine_rate", "value": 0.02}}

	var result := AnnualCycleProcessor.process_annual_cycle(
		player,
		npcs,
		map_summary,
		pending_total,
		1,
		2,
		"Ano 2, Mês 1, Dia 1",
		[],
		[],
		[],
		governance_rules
	)
	var player_summary: Dictionary = result.get("player", {})
	var npc_summary: Dictionary = result.get("npcs", {})
	var audit_summary: Dictionary = result.get("audit", {})
	var seasonality_summary: Dictionary = result.get("seasonality", {})
	var annual_obligations: Dictionary = result.get("annual_obligations", {})
	var concessions: Dictionary = result.get("concessions", {})
	var leader: Dictionary = npc_summary.get("leader", {})
	var updated_player: Dictionary = result.get("updated_player", {})
	var updated_assets: Array = updated_player.get("assets", [])
	var concession_asset: Dictionary = updated_assets[0]

	assert_eq(result.get("previous_year", 0), 1)
	assert_eq(result.get("year", 0), 2)
	assert_true(result.has("audit"))
	assert_true(result.has("seasonality"))
	assert_almost_eq(float(player_summary.get("cash", 0.0)), 10000.0, 0.01)
	assert_almost_eq(float(player_summary.get("pending_bills_total", 0.0)), 1020.0, 0.01)
	assert_eq(int(npc_summary.get("count", 0)), 2)
	assert_eq(str(leader.get("id", "")), "npc_high")
	assert_eq(str(audit_summary.get("player", {}).get("risk_level", "")), "medio")
	assert_eq(int(annual_obligations.get("total_count", 0)), 1)
	assert_almost_eq(float(annual_obligations.get("total_amount", 0.0)), 20.0, 0.01)
	assert_eq(str(((annual_obligations.get("player", []) as Array)[0] as Dictionary).get("source_module", "")), "annual_audit")
	assert_eq(int(concessions.get("reviewed_count", 0)), 1)
	assert_eq(int(concessions.get("expired_count", 0)), 1)
	assert_eq(str(concession_asset.get("status", "")), "expired")
	assert_eq(int(concession_asset.get("remaining_months", -1)), 0)
	assert_almost_eq(float(seasonality_summary.get("average_occupancy_factor", 0.0)), 0.5, 0.01)
	assert_eq(int(seasonality_summary.get("high_season_months", 0)), 4)
	assert_true((result.get("annual_events", []) as Array).size() >= 4)

func test_game_state_pending_bills_after_month_cycle():
	# Testa o fluxo completo: receita bruta entra, contas viram pending_bills
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year

	# Limpa contas pendentes de testes anteriores
	GameState.pay_player_pending_bills()
	GameState.player = Participant.create_player(10000.0, 3000.0, 10000.0)

	GameState.current_day = 30
	GameState.current_month = 1
	GameState.current_year = 1

	var result := GameState.advance_day()

	assert_true(result["month_changed"])
	assert_almost_eq(result["monthly_result"], 3000.0, 0.01, "Receita bruta de 3000")
	assert_almost_eq(result["income_received"], 3000.0, 0.01, "Receita recebida = 3000")
	assert_almost_eq(result["expense_paid"], 0.0, 0.01, "Nenhuma despesa auto-deduzida")
	assert_almost_eq(GameState.player_cash, 13000.0, 0.01, "Caixa = 10000 + 3000 = 13000")

	# Sem ativos tributáveis: não gera IPTU; gera custo de vida.
	var bills_total := GameState.get_player_pending_bills_total()
	assert_almost_eq(bills_total.get("total_unpaid", 0.0), 1621.0, 0.01, "Custo de vida pendente")
	assert_almost_eq(bills_total.get("by_type", {}).get("property_tax", 0.0), 0.0, 0.01, "Sem IPTU sem imóvel")

	# Paga as contas
	var pay_result := GameState.pay_player_pending_bills()
	assert_almost_eq(pay_result.get("total_paid", 0.0), 1621.0, 0.01, "Pagou custo de vida")
	assert_almost_eq(GameState.player_cash, 11379.0, 0.01, "Caixa apos pagar = 13000 - 1621")

	# Verifica que nao ha mais contas pendentes
	bills_total = GameState.get_player_pending_bills_total()
	assert_almost_eq(bills_total.get("total_unpaid", 0.0), 0.0, 0.01, "Nenhuma conta pendente apos pagamento")

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player

func test_game_state_month_cycle_emits_event_and_adds_gross_income():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year

	# Limpa contas pendentes de testes anteriores
	GameState.pay_player_pending_bills()
	GameState.player = Participant.create_player(1000.0, 250.0, 1000.0)

	_last_month_event = {}
	EventBus.subscribe("month_processed", _on_month_processed)

	GameState.current_day = 30
	GameState.current_month = 1
	GameState.current_year = 1

	var result := GameState.advance_day()

	assert_true(result["month_changed"])
	# NOVO FLUXO: player_monthly_income=250 (revenue - costs)
	# gross_monthly_revenue = 250 (sem ativos, o manual_monthly_revenue = monthly_income)
	# Receita bruta de 250 vai para income_sources
	# Nenhuma despesa auto-deduzida (virou pending_bills)
	# net_result = 250, income_received = 250
	assert_almost_eq(result["monthly_result"], 250.0, 0.01)
	assert_almost_eq(result["income_received"], 250.0, 0.01)
	assert_almost_eq(GameState.player_cash, 1250.0, 0.01)

	assert_almost_eq(_last_month_event.get("pending_bills_total", 0.0), 1621.0, 0.01)
	assert_eq(_last_month_event.get("pending_bills_generated", 0), 1, "1 conta gerada (custo de vida)")

	EventBus.unsubscribe("month_processed", _on_month_processed)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player

func test_game_state_month_cycle_charges_negative_monthly_result():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year

	# Limpa contas pendentes de testes anteriores
	GameState.pay_player_pending_bills()
	GameState.player = Participant.create_player(1000.0, -150.0, 1000.0)

	_last_month_event = {}
	EventBus.subscribe("month_processed", _on_month_processed)

	GameState.current_day = 30
	GameState.current_month = 1
	GameState.current_year = 1

	var result := GameState.advance_day()

	assert_true(result["month_changed"])
	# NOVO FLUXO: player_monthly_income=-150 => gross_monthly_revenue = -150
	# Como receita bruta negativa, expense_sources["negative_asset_revenue"] = 150
	# net_result = -150, expense_paid = 150
	assert_almost_eq(result["monthly_result"], -150.0, 0.01)
	assert_almost_eq(result["income_received"], 0.0, 0.01)
	assert_almost_eq(result["expense_paid"], 150.0, 0.01)
	assert_almost_eq(GameState.player_cash, 850.0, 0.01)

	# Pending bills: custo de vida pessoal, sem IPTU porque nao ha ativo tributavel.
	var bills_total := GameState.get_player_pending_bills_total()
	assert_almost_eq(bills_total.get("total_unpaid", 0.0), 1621.0, 0.01, "Custo de vida pendente")
	assert_almost_eq(bills_total.get("by_type", {}).get("property_tax", 0.0), 0.0, 0.01)

	EventBus.unsubscribe("month_processed", _on_month_processed)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player

func test_game_state_year_cycle_emits_event_and_keeps_monthly_processing():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year

	# Limpa contas pendentes de testes anteriores
	GameState.pay_player_pending_bills()
	GameState.player = Participant.create_player(1000.0, 300.0, 1000.0)

	_last_month_event = {}
	_last_year_event = {}
	EventBus.subscribe("month_processed", _on_month_processed)
	EventBus.subscribe("year_started", _on_year_started)

	GameState.current_day = 30
	GameState.current_month = 12
	GameState.current_year = 1

	var result := GameState.advance_day()

	assert_true(result["month_changed"])
	assert_true(result["year_changed"])
	# NOVO FLUXO: receita bruta de 300, sem auto-deducao
	assert_almost_eq(result["monthly_result"], 300.0, 0.01)
	assert_true(GameState.current_day == 1)
	assert_true(GameState.current_month == 1)
	assert_true(GameState.current_year == 2)
	assert_almost_eq(GameState.player_cash, 1300.0, 0.01)
	assert_true(_last_month_event.get("date") == "Ano 2, Mês 1, Dia 1 00:00")
	assert_almost_eq(_last_month_event.get("monthly_result"), 300.0, 0.01)
	assert_true(_last_year_event.get("date") == "Ano 2, Mês 1, Dia 1 00:00")
	assert_true(_last_year_event.get("year") == 2)
	assert_true(_last_year_event.has("previous_year"))
	assert_true(_last_year_event.has("player"))
	assert_true(_last_year_event.has("npcs"))
	assert_true(_last_year_event.has("audit"))
	assert_true(_last_year_event.has("seasonality"))
	assert_true(_last_year_event.has("annual_obligations"))
	assert_true(_last_year_event.has("concessions"))
	assert_false(_last_year_event.has("updated_player"), "Evento publico nao deve expor participante interno inteiro")
	assert_false(_last_year_event.has("updated_npcs"), "Evento publico nao deve expor lista interna inteira")
	assert_true((_last_year_event.get("annual_events", []) as Array).size() >= 1)
	assert_true((result.get("annual_result", {}) as Dictionary).has("player"))

	assert_almost_eq(_last_month_event.get("pending_bills_total", 0.0), 1621.0, 0.01)

	EventBus.unsubscribe("month_processed", _on_month_processed)
	EventBus.unsubscribe("year_started", _on_year_started)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player

func test_game_state_year_turn_reassesses_iptu_before_january_bill():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_autosave := GameState.autosave_enabled

	GameState.autosave_enabled = false
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()
	GameState.pay_player_pending_bills()

	var lot_id := "Lot_00_00"
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "casa_simples").get("ok")))

	var stale_monthly_property_tax := 1.0
	var assets: Array = GameState.player.get("assets", [])
	for index in range(assets.size()):
		if typeof(assets[index]) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = (assets[index] as Dictionary).duplicate(true)
		if str(asset.get("landplot_id", "")) != lot_id:
			continue
		asset["monthly_property_tax"] = stale_monthly_property_tax
		asset["property_tax_year"] = 1
		asset["annual_property_tax_base_value"] = 1000.0
		asset["annual_property_tax_amount"] = stale_monthly_property_tax * 12.0
		assets[index] = asset
	GameState.player["assets"] = assets
	GameState.player = Participant.refresh_financials(GameState.player)
	var stale_lot: Dictionary = GameState.get_lot_state(lot_id).duplicate(true)
	stale_lot["monthly_property_tax"] = stale_monthly_property_tax
	stale_lot["property_tax_year"] = 1
	stale_lot["annual_property_tax_base_value"] = 1000.0
	stale_lot["annual_property_tax_amount"] = stale_monthly_property_tax * 12.0
	GameState.map_lots[lot_id] = stale_lot

	GameState.current_day = 30
	GameState.current_month = 12
	GameState.current_year = 1
	var result := GameState.advance_day()
	var updated_lot := GameState.get_lot_state(lot_id)
	var reassessed_monthly_property_tax := float(updated_lot.get("monthly_property_tax", 0.0))
	var bills_total := GameState.get_player_pending_bills_total()

	assert_true(bool(result.get("month_changed", false)))
	assert_true(bool(result.get("year_changed", false)))
	assert_true(reassessed_monthly_property_tax > stale_monthly_property_tax, "Virada anual deve recalcular IPTU antes da conta de janeiro")
	assert_eq(int(updated_lot.get("property_tax_year", 0)), 2)
	assert_almost_eq(float(bills_total.get("by_type", {}).get("property_tax", 0.0)), reassessed_monthly_property_tax, 0.01, "Conta de janeiro deve usar IPTU reavaliado do novo ano")

	GameState.autosave_enabled = original_autosave
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_game_state_snapshot_and_save_load_roundtrip():
	var path := "user://test_core_save.json"
	var original_cash := GameState.player_cash
	var original_net_worth := GameState.player_net_worth
	var original_income := GameState.player_monthly_income
	var original_civic_landmarks := GameState.get_civic_landmarks_snapshot()

	GameState.player_cash = 12345.0
	GameState.player_net_worth = 67890.0
	GameState.player_monthly_income = 321.0
	GameState.civic_landmarks_built = {
		"nova_esperanca": {
			"biblical_monument": {
				"id": "nova_esperanca_biblical_monument",
				"landmark_id": "biblical_monument",
				"region_id": "nova_esperanca",
				"kind": "biblical_monument",
				"name": "Monumento da Biblia Sagrada"
			}
		}
	}

	assert_true(GameState.save_game(path))

	GameState.player_cash = 1.0
	GameState.player_net_worth = 1.0
	GameState.player_monthly_income = 1.0
	GameState.civic_landmarks_built = {}

	assert_true(GameState.load_game(path))
	assert_true(GameState.player_cash == 12345.0)
	assert_true(GameState.player_net_worth == 67890.0)
	assert_true(GameState.player_monthly_income == 321.0)
	assert_true(GameState.get_civic_landmarks_snapshot().has("nova_esperanca"))

	GameState.player_cash = original_cash
	GameState.player_net_worth = original_net_worth
	GameState.player_monthly_income = original_income
	GameState.civic_landmarks_built = original_civic_landmarks

func test_game_state_creates_civic_landmarks_for_populous_region() -> void:
	var original_population := GameState.get_regional_population_snapshot()
	var original_civic_landmarks := GameState.get_civic_landmarks_snapshot()

	GameState.regional_population = {
		"nova_esperanca": {
			"neighborhood_id": "nova_esperanca",
			"neighborhood_name": "Nova Esperanca",
			"population": 5000
		}
	}
	GameState.civic_landmarks_built = {}

	var result: Dictionary = GameState.call("_sync_civic_landmarks_from_population", "test_civic")
	var created: Array = result.get("created", [])
	var snapshot: Dictionary = GameState.get_civic_landmarks_snapshot()

	assert_eq(created.size(), 3, "Bairro com 5000 habitantes deve receber 3 marcos civicos")
	assert_true(snapshot.has("nova_esperanca"), "Snapshot deve agrupar marcos por bairro")
	assert_true((snapshot["nova_esperanca"] as Dictionary).has("biblical_monument"), "Deve criar monumento biblico")
	assert_true((snapshot["nova_esperanca"] as Dictionary).has("christian_church"), "Deve criar igreja crista")
	assert_true((snapshot["nova_esperanca"] as Dictionary).has("imperial_police_station"), "Deve criar delegacia imperial")
	var biblical_landmark: Dictionary = (snapshot["nova_esperanca"] as Dictionary).get("biblical_monument", {})
	assert_true(str(biblical_landmark.get("construction_history", "")).contains("5.000 habitantes"), "Monumento deve guardar historia de construcao")
	assert_true(str(biblical_landmark.get("city_function", "")).contains("Marco cultural"), "Monumento deve guardar funcao no bairro")
	assert_true(str(biblical_landmark.get("neighborhood_effect", "")).contains("turismo cultural"), "Monumento deve guardar efeito territorial")

	GameState.regional_population = original_population
	GameState.civic_landmarks_built = original_civic_landmarks

func test_event_bus_avoids_duplicate_subscription_and_tracks_history():
	_event_bus_call_count = 0
	EventBus.clear_event_history()
	EventBus.subscribe(EventCatalog.DAY_ENDED, _on_test_event_bus_event)
	EventBus.subscribe(EventCatalog.DAY_ENDED, _on_test_event_bus_event)

	EventBus.emit(EventCatalog.DAY_ENDED, {"value": 7})

	assert_true(_event_bus_call_count == 1)
	assert_true(EventBus.get_event_history().size() == 1)
	assert_true(EventBus.get_event_history()[0].get("name") == EventCatalog.DAY_ENDED)

	EventBus.unsubscribe(EventCatalog.DAY_ENDED, _on_test_event_bus_event)
	EventBus.clear_event_history()

func _on_month_processed(data: Dictionary) -> void:
	_last_month_event = data

func _on_year_started(data: Dictionary) -> void:
	_last_year_event = data

func _on_test_event_bus_event(_data: Dictionary) -> void:
	_event_bus_call_count += 1
