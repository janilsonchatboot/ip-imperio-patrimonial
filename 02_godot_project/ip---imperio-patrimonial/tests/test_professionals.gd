extends GutTest

const ProfessionalProcessor := preload("res://scripts/professionals/professional_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

# ═══════════════════════════════════════════════════════════
# Testes do Catálogo de Profissionais
# ═══════════════════════════════════════════════════════════

func test_professional_types_loaded_from_csv():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	assert_true(not types.is_empty(), "Catálogo de profissionais deve ser carregado")
	assert_true(types.has("contador_n1"), "Deve conter contador_n1")
	assert_true(types.has("gerente_n1"), "Deve conter gerente_n1")
	assert_true(types.has("consultor_leiloes"), "Deve conter consultor_leiloes")

func test_professional_type_has_required_fields():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var contador: Dictionary = types.get("contador_n1", {})
	assert_eq(contador.get("id", ""), "contador_n1")
	assert_eq(contador.get("category", ""), "contador")
	assert_eq(contador.get("level", 0), 1)
	assert_true(float(contador.get("monthly_cost", 0)) > 0, "Contador deve ter custo mensal > 0")

func test_professional_cost_ladder_matches_market_ranges():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var expected_costs := {
		"contador_n1": 300.0,
		"contador_n2": 3000.0,
		"contador_n3": 9000.0,
		"escritorio_contabilidade": 18000.0,
		"gerente_n1": 3500.0,
		"gerente_n2": 7000.0,
		"gerente_n3": 12000.0,
		"consultor_leiloes": 3000.0,
		"gestor_patrimonial": 7000.0,
		"advogado_n1": 3000.0,
		"advogado_n2": 9000.0,
		"auditor": 6000.0,
		"diretor_executivo": 16000.0,
		"gestor_investimentos": 9500.0,
		"especialista_credito": 4500.0,
		"especialista_tributario": 5500.0,
	}
	for professional_id in expected_costs.keys():
		assert_almost_eq(
			float(types.get(professional_id, {}).get("monthly_cost", 0.0)),
			float(expected_costs[professional_id]),
			0.01,
			"Custo mensal deve seguir faixa de mercado para %s" % professional_id
		)

func test_accountant_required_level_ladder_matches_progression_docs():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var expected_required_levels := {
		"contador_n1": 1,
		"contador_n2": 3,
		"contador_n3": 5,
		"escritorio_contabilidade": 5,
	}
	for professional_id in expected_required_levels.keys():
		assert_eq(
			int(types.get(professional_id, {}).get("required_player_level", 0)),
			int(expected_required_levels[professional_id]),
			"Nivel exigido deve preservar progressao de contador para %s" % professional_id
		)

func test_get_professional_type_returns_specific():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var ptype: Dictionary = ProfessionalProcessor.get_professional_type(types, "contador_n1")
	assert_eq(ptype.get("id", ""), "contador_n1")
	
	var empty := ProfessionalProcessor.get_professional_type(types, "inexistente")
	assert_true(empty.is_empty(), "Tipo inexistente deve retornar dicionario vazio")

# ═══════════════════════════════════════════════════════════
# Testes de Contratação
# ═══════════════════════════════════════════════════════════

func test_can_hire_professional_allows_valid_hire():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var contador: Dictionary = types.get("contador_n1", {})
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	var result: Dictionary = ProfessionalProcessor.can_hire_professional(participant, contador, types)
	assert_true(result.get("allowed", false), "Deve permitir contratacao de contador N1")

func test_can_hire_professional_blocks_duplicate():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var contador: Dictionary = types.get("contador_n1", {})
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	# Já contratou contador
	var hired: Dictionary = ProfessionalProcessor.create_hired_professional(contador)
	participant = Participant.add_professional(participant, hired)
	
	var result: Dictionary = ProfessionalProcessor.can_hire_professional(participant, contador, types)
	assert_false(result.get("allowed", true), "Nao deve permitir contratacao duplicada")
	assert_true(result.get("reason", "").contains("ja contratado"), "Motivo deve mencionar contratacao duplicada")

func test_can_hire_professional_blocks_low_level():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	
	# Nível 1 (Aprendiz) não pode contratar gerente_n1 que requer nível 2
	var gerente: Dictionary = types.get("gerente_n1", {})
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 9000.0)
	
	var result: Dictionary = ProfessionalProcessor.can_hire_professional(participant, gerente, types)
	assert_false(result.get("allowed", true), "Nivel 1 nao deve contratar profissional que requer nivel 2")
	assert_true(result.get("reason", "").contains("Nivel insuficiente"), "Motivo deve mencionar nivel insuficiente")

# ═══════════════════════════════════════════════════════════
# Testes de Profissionais Disponíveis por Nível
# ═══════════════════════════════════════════════════════════

func test_get_professionals_for_level_aprendiz():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var available: Array[Dictionary] = ProfessionalProcessor.get_professionals_for_level(types, 1)
	
	var ids: Array[String] = _get_ids(available)
	assert_true(ids.has("contador_n1"), "Aprendiz deve poder contratar contador_n1")
	assert_false(ids.has("gerente_n1"), "Aprendiz nao deve contratar gerente_n1 (requer nivel 2)")

func test_get_professionals_for_level_bronze():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var available: Array[Dictionary] = ProfessionalProcessor.get_professionals_for_level(types, 2)
	
	var ids: Array[String] = _get_ids(available)
	assert_true(ids.has("contador_n1"), "Bronze deve contratar contador_n1")
	assert_false(ids.has("contador_n2"), "Bronze ainda nao deve contratar contador_n2")
	assert_false(ids.has("contador_n3"), "Bronze ainda nao deve contratar contador_n3")
	assert_true(ids.has("gerente_n1"), "Bronze deve contratar gerente_n1")
	assert_true(ids.has("consultor_leiloes"), "Bronze deve contratar consultor_leiloes")

func test_get_professionals_for_level_silver():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var available: Array[Dictionary] = ProfessionalProcessor.get_professionals_for_level(types, 3)
	
	var ids: Array[String] = _get_ids(available)
	assert_true(ids.has("contador_n2"), "Prata deve contratar contador_n2")
	assert_false(ids.has("contador_n3"), "Prata ainda nao deve contratar contador_n3")
	assert_false(ids.has("escritorio_contabilidade"), "Prata ainda nao deve contratar escritorio completo")
	assert_true(ids.has("gerente_n2"), "Prata deve contratar gerente_n2")
	assert_true(ids.has("gestor_patrimonial"), "Prata deve contratar gestor_patrimonial")
	assert_true(ids.has("auditor"), "Prata deve contratar auditor")
	assert_true(ids.has("gestor_investimentos"), "Prata deve contratar gestor_investimentos")

func test_get_professionals_for_level_gold_accounting_tier():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var available: Array[Dictionary] = ProfessionalProcessor.get_professionals_for_level(types, 5)

	var ids: Array[String] = _get_ids(available)
	assert_true(ids.has("contador_n3"), "Ouro/nivel 5 deve contratar contador_n3")
	assert_true(ids.has("escritorio_contabilidade"), "Ouro/nivel 5 deve contratar escritorio completo")

# ═══════════════════════════════════════════════════════════
# Testes de Criação e Integração com Participant
# ═══════════════════════════════════════════════════════════

func test_create_hired_professional_has_required_fields():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var contador: Dictionary = types.get("contador_n1", {})
	var hired: Dictionary = ProfessionalProcessor.create_hired_professional(contador)
	
	assert_eq(hired.get("type_id", ""), "contador_n1")
	assert_eq(hired.get("name", ""), "Contador Nível 1")
	assert_false(str(hired.get("person_name", "")).is_empty(), "Profissional contratado deve ter nome pessoal")
	assert_eq(hired.get("category", ""), "contador")
	assert_eq(hired.get("monthly_cost", 0.0), 300.0)
	assert_eq(hired.get("operational_bonus", 0), 0)
	assert_true(hired.get("active", false), "Profissional contratado deve iniciar ativo")

func test_add_professional_updates_participant_costs():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var contador: Dictionary = types.get("contador_n1", {})
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0)
	
	# Sem profissionais, monthly_costs = 0
	assert_eq(participant.get("monthly_costs", 0.0), 0.0, "Custo inicial = 0")
	
	var hired: Dictionary = ProfessionalProcessor.create_hired_professional(contador)
	participant = Participant.add_professional(participant, hired)
	
	# Com contador, monthly_costs = 300
	assert_almost_eq(float(participant.get("monthly_costs", 0.0)), 300.0, 0.01, "Custo mensal deve incluir salario do contador")

func test_has_accountant():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0)
	
	assert_false(ProfessionalProcessor.has_accountant(participant), "Sem contador ainda")
	
	var hired: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("contador_n1", {}))
	participant = Participant.add_professional(participant, hired)
	
	assert_true(ProfessionalProcessor.has_accountant(participant), "Agora tem contador")

func test_has_manager():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0)
	
	assert_false(ProfessionalProcessor.has_manager(participant), "Sem gerente ainda")
	
	var hired: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("gerente_n1", {}))
	participant = Participant.add_professional(participant, hired)
	
	assert_true(ProfessionalProcessor.has_manager(participant), "Agora tem gerente")

# ═══════════════════════════════════════════════════════════
# Testes de Bônus Operacional
# ═══════════════════════════════════════════════════════════

func test_operational_bonus_from_professionals():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	# Sem profissionais, bonus = 0
	assert_eq(ProfessionalProcessor.calculate_operational_bonus(participant, types), 0)
	
	# Contrata consultor_leiloes (operational_bonus=1)
	var consultor: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("consultor_leiloes", {}))
	participant = Participant.add_professional(participant, consultor)
	assert_eq(ProfessionalProcessor.calculate_operational_bonus(participant, types), 1)
	
	# Contrata gestor_patrimonial (operational_bonus=2)
	var gestor := ProfessionalProcessor.create_hired_professional(types.get("gestor_patrimonial", {}))
	participant = Participant.add_professional(participant, gestor)
	assert_eq(ProfessionalProcessor.calculate_operational_bonus(participant, types), 3)

func test_investment_bonus_from_professionals():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	# Sem profissionais, bonus = 0
	assert_eq(ProfessionalProcessor.calculate_investment_bonus(participant, types), 0)
	
	# Contrata gestor_investimentos (investment_bonus=1)
	var gestor: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("gestor_investimentos", {}))
	participant = Participant.add_professional(participant, gestor)
	assert_eq(ProfessionalProcessor.calculate_investment_bonus(participant, types), 1)

func test_professional_bonus_integrates_with_operational_limits():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	# Nível Bronze (2) = 2 leilões
	var limits_before: Dictionary = Participant.get_operational_limits(participant)
	assert_eq(limits_before.get("active_purchase_auctions", 0), 2, "Bronze = 2 leiloes sem bonus")
	
	# Contrata consultor que dá +1
	var consultor: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("consultor_leiloes", {}))
	participant = Participant.add_professional(participant, consultor)
	
	var limits_after := Participant.get_operational_limits(participant)
	assert_eq(limits_after.get("active_purchase_auctions", 0), 3, "Com consultor = 3 leiloes")

# ═══════════════════════════════════════════════════════════
# Testes de Contratação via GameState
# ═══════════════════════════════════════════════════════════

func test_hire_professional_via_game_state():
	var result: Dictionary = GameState.hire_professional("contador_n1", "player")
	assert_true(result.get("ok", false), "Deve contratar contador_n1 com sucesso")
	assert_eq(result.get("professional_type", ""), "contador_n1")
	
	# Verifica que o profissional está no jogador
	var professionals := GameState.get_player_professionals()
	assert_eq(professionals.size(), 1, "Jogador deve ter 1 profissional")
	assert_eq(professionals[0].get("type_id", ""), "contador_n1")

func test_hire_duplicate_professional_fails():
	# Primeira contratação
	GameState.hire_professional("contador_n1", "player")
	
	# Segunda contratação do mesmo tipo
	var result: Dictionary = GameState.hire_professional("contador_n1", "player")
	assert_false(result.get("ok", true), "Nao deve contratar duplicata")
	assert_true(result.get("reason", "").contains("ja contratado"), "Motivo deve mencionar duplicata")

func test_fire_professional_via_game_state():
	GameState.hire_professional("contador_n1", "player")
	assert_eq(GameState.get_player_professionals().size(), 1, "Profissional contratado")
	
	var result: Dictionary = GameState.fire_professional("contador_n1", "player")
	assert_true(result.get("ok", false), "Deve demitir com sucesso")
	assert_eq(result.get("professional_type", ""), "contador_n1")
	
	# Verifica que foi removido
	assert_eq(GameState.get_player_professionals().size(), 0, "Profissional removido")

func test_fire_nonexistent_professional_fails():
	var result: Dictionary = GameState.fire_professional("inexistente", "player")
	assert_false(result.get("ok", true), "Nao deve demitir profissional inexistente")

# ═══════════════════════════════════════════════════════════
# Testes de NPCs contratando profissionais
# ═══════════════════════════════════════════════════════════

func test_npc_hires_professional_during_process():
	var npc_original: Array[Dictionary] = GameState.npcs.duplicate(true)
	
	var npc: Dictionary = Participant.create_npc("npc_test_prof", "NPC Teste", 500000.0, "empresarial")
	npc = Participant.add_monthly_income(npc, 200000.0)
	GameState.npcs = [npc]
	
	var actions: Array = GameState.process_npc_simple_actions(0)
	
	var hired_actions: Array = []
	for action in actions:
		if action.get("action", "") == "hired_professional":
			hired_actions.append(action)
	
	assert_true(hired_actions.size() >= 1, "NPC deve contratar ao menos 1 profissional")
	assert_eq(hired_actions[0].get("professional_type", ""), "contador_n1", "NPC Bronze sem contador deve contratar contador_n1")
	
	var npc_professionals: Array = GameState.get_npc_professionals("npc_test_prof")
	assert_true(npc_professionals.size() >= 1, "NPC deve ter profissional contratado")
	assert_eq(npc_professionals[0].get("type_id", ""), "contador_n1")
	
	GameState.npcs = npc_original

func test_npc_without_cash_does_not_hire():
	var npc_original: Array[Dictionary] = GameState.npcs.duplicate(true)
	
	var npc: Dictionary = Participant.create_npc("npc_test_poor", "NPC Pobre", 100.0, "conservador")
	npc = Participant.add_monthly_income(npc, 200000.0)
	GameState.npcs = [npc]
	
	var actions: Array = GameState.process_npc_simple_actions(0)
	
	var hired_actions: Array = []
	for action in actions:
		if action.get("action", "") == "hired_professional":
			hired_actions.append(action)
	
	assert_eq(hired_actions.size(), 0, "NPC sem caixa nao deve contratar profissional")
	
	GameState.npcs = npc_original

# ═══════════════════════════════════════════════════════════
# Testes de Ciclo Mensal com Profissionais
# ═══════════════════════════════════════════════════════════

func test_professional_costs_applied_in_monthly_costs():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	var contador: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("contador_n1", {}))
	var gerente: Dictionary = ProfessionalProcessor.create_hired_professional(types.get("gerente_n1", {}))
	participant = Participant.add_professional(participant, contador)
	participant = Participant.add_professional(participant, gerente)
	
	var costs := Participant.calculate_monthly_costs(participant)
	assert_almost_eq(costs, 3800.0, 0.01, "Custo mensal = 300 (contador) + 3500 (gerente) = 3800")

func test_professional_cost_generates_monthly_operational_bill():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year

	GameState.player = Participant.create_player(100000.0, 0.0, 100000.0)
	GameState.current_day = 30
	GameState.current_month = 1
	GameState.current_year = 1

	var hire_result: Dictionary = GameState.hire_professional("contador_n1", "player")
	assert_true(bool(hire_result.get("ok", false)), "Contratacao inicial deve funcionar")
	assert_almost_eq(float(GameState.player.get("monthly_costs", 0.0)), 300.0, 0.01, "Custo mensal do contador deve entrar no participante")

	var day_result: Dictionary = GameState.advance_day()
	assert_true(bool(day_result.get("month_changed", false)), "Dia 30 deve virar mes")

	var utility_bill := {}
	for bill in GameState.get_player_pending_bills():
		if str(bill.get("type", "")) == "utility":
			utility_bill = bill
			break

	assert_false(utility_bill.is_empty(), "Fechamento mensal deve gerar boleto operacional da equipe")
	assert_almost_eq(float(utility_bill.get("amount", 0.0)), 300.0, 0.01, "Boleto operacional deve incluir custo mensal do contador")

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year

func test_get_hired_categories():
	var types: Dictionary = ProfessionalProcessor.load_professional_types()
	var participant: Dictionary = Participant.create_participant("test", "Teste", "player", 50000.0, 200000.0)
	
	# Sem profissionais
	assert_eq(ProfessionalProcessor.get_hired_categories(participant).size(), 0)
	
	# Contrata contador e gerente
	participant = Participant.add_professional(participant, ProfessionalProcessor.create_hired_professional(types.get("contador_n1", {})))
	participant = Participant.add_professional(participant, ProfessionalProcessor.create_hired_professional(types.get("gerente_n1", {})))
	
	var categories := ProfessionalProcessor.get_hired_categories(participant)
	assert_true(categories.has("contador"), "Deve conter categoria contador")
	assert_true(categories.has("gerente"), "Deve conter categoria gerente")
	assert_eq(categories.size(), 2)

# ═══════════════════════════════════════════════════════════
# Helpers
# ═══════════════════════════════════════════════════════════

func _get_ids(types: Array[Dictionary]) -> Array[String]:
	var ids: Array[String] = []
	for t in types:
		ids.append(str(t.get("id", "")))
	return ids

func after_each():
	var player_professionals: Array = GameState.get_player_professionals()
	if player_professionals.size() > 0:
		for prof in player_professionals:
			GameState.fire_professional(str(prof.get("type_id", "")), "player")
