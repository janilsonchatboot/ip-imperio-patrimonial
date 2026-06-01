extends GutTest

const Participant := preload("res://scripts/participants/participant.gd")

func test_player_six_month_cycle_with_taxes():
	"""Exibe a evolução financeira do jogador mês a mês com impostos."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()

	# Reset para estado controlado
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	# Compra lote 00 e constrói casa_simples
	var lot_id := "Lot_00_00"
	var purchase := GameState.purchase_lot(lot_id)
	assert_true(bool(purchase.get("ok")), "Compra do lote deve OK")
	var construction := GameState.construct_on_lot(lot_id, "casa_simples")
	assert_true(bool(construction.get("ok")), "Construção deve OK")

	var cash_values := []
	var nw_values := []
	var income_values := []
	var month_labels := []

	# Avança 180 dias coletando dados
	for i in range(180):
		GameState.advance_day()
		# Captura no início de cada novo mês (após processamento mensal)
		if GameState.current_day == 1 and i > 0:
			month_labels.append("Mes %d/%d" % [GameState.current_month, GameState.current_year])
			cash_values.append(GameState.player_cash)
			nw_values.append(GameState.player_net_worth)
			income_values.append(GameState.player_monthly_income)

	# Exibe resultado final
	var final_cash = GameState.player_cash
	var final_nw = GameState.player_net_worth
	var final_income = GameState.player_monthly_income
	var diff_cash = final_cash - 500000.0

	print("\n")
	print("═══════════════════════════════════════════════════════")
	print("   CICLO DE 6 MESES — JOGADOR (R$)")
	print("═══════════════════════════════════════════════════════")
	print("  Periodo         Caixa       Patrimonio    Renda Mensal")

	for idx in cash_values.size():
		var label = month_labels[idx]
		var cash = cash_values[idx]
		var nw = nw_values[idx]
		var inc = income_values[idx]
		print("  %s  %9.2f  %12.2f  %12.2f" % [label, cash, nw, inc])

	print("───────────────────────────────────────────────────────")
	print("  Caixa inicial:     R$ 500000.00")
	print("  Caixa final:       R$ %.2f" % final_cash)
	print("  Variacao caixa:    R$ %.2f" % diff_cash)
	print("  Patrimonio final:  R$ %.2f" % final_nw)
	print("  Renda mensal:      R$ %.2f" % final_income)

	# Estima IPTU acumulado pelo valor mensal dos ativos tributáveis.
	var estimated_property_tax := Participant.calculate_monthly_property_tax(GameState.player) * cash_values.size()
	var estimated_income_tax := 0.0
	for idx in nw_values.size():
		var inc = income_values[idx]
		if inc > 5000.0:
			estimated_income_tax += (inc - 5000.0) * 0.10

	print("  IPTU estimado:     R$ %.2f" % estimated_property_tax)
	if estimated_income_tax > 0.0:
		print("  IR estimado:        R$ %.2f" % estimated_income_tax)
	print("  Total impostos:     R$ %.2f" % (estimated_property_tax + estimated_income_tax))
	print("═══════════════════════════════════════════════════════\n")

	# Verificações
	assert_true(final_cash > 300000, "Jogador deve ter caixa > 300k apos 6 meses (investiu ~135k em lote+construcao)")
	assert_true(final_income >= 0, "Jogador deve ter renda >= 0 apos 6 meses")
	
	# NOVO FLUXO: O IPTU agora e pending_bill (nao deduzido do caixa)
	# diff_cash e negativo porque o investimento inicial supera a renda de 6 meses
	# Verificamos que o fluxo de pending_bills funciona corretamente
	var pending_bills_info: Dictionary = GameState.get_player_pending_bills_total()
	var total_pending: float = float(pending_bills_info.get("total_unpaid", 0.0))
	print("  Contas pendentes:   R$ %.2f" % total_pending)
	print("  Caixa + Pendentes:  R$ %.2f" % (final_cash + total_pending))
	assert_true(total_pending > 0, "Deve haver contas pendentes acumuladas (IPTU + utilidades)")
	assert_true(total_pending < final_cash, "Contas pendentes devem ser menores que o caixa")
	
	# Paga contas ao final para testar fluxo completo
	var pay_result: Dictionary = GameState.pay_player_pending_bills()
	print("  Contas pagas:       R$ %.2f" % float(pay_result.get("total_paid", 0.0)))
	print("  Caixa apos pagar:   R$ %.2f" % GameState.player_cash)
	assert_true(GameState.player_cash > 300000, "Caixa apos pagar contas deve ser > 300k")

	# Restaura estado
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player
	GameState.map_lots = original_map_lots
