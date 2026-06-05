extends GutTest

const Participant := preload("res://scripts/participants/participant.gd")

func test_annual_cycle_exercises_core_map_finance_npc_and_persistence() -> void:
	var original_state := _capture_game_state()
	var save_path := "user://test_annual_cycle_save.json"

	_prepare_annual_cycle_state()

	var setup_metrics := _exercise_initial_player_actions()
	var region_project_started := _try_start_region_unlock_project()

	var month_changes := 0
	var year_changes := 0
	var completed_constructions := 0
	var finalized_auctions := 0
	var completed_region_unlocks := 0
	var npc_actions := 0
	var paid_single_bill := false
	var paid_all_bills := false
	var monthly_income_seen := false

	for day_index in range(365):
		var result := GameState.advance_day()
		if bool(result.get("month_changed", false)):
			month_changes += 1
			var monthly_result := float(result.get("monthly_result", 0.0))
			monthly_income_seen = monthly_income_seen or monthly_result != 0.0
			if month_changes == 2:
				paid_single_bill = _try_pay_one_pending_bill()
			elif month_changes == 4:
				paid_all_bills = _try_pay_all_pending_bills()
		if bool(result.get("year_changed", false)):
			year_changes += 1
		completed_constructions += result.get("completed_constructions", []).size()
		finalized_auctions += result.get("finalized_auctions", []).size()
		completed_region_unlocks += result.get("completed_region_unlocks", []).size()
		npc_actions += result.get("npc_actions", []).size()

	var final_snapshot := GameState.get_state_snapshot()
	var final_map_summary := GameState.get_map_upt_summary()
	var final_region_projects := GameState.get_region_unlock_projects_snapshot()
	var final_pending_total := GameState.get_player_pending_bills_total()
	var final_npcs := GameState.get_npc_participants_snapshot()
	var final_active_lots := GameState.get_monthly_active_map_lots()
	var save_ok := GameState.save_game(save_path)
	var load_ok := GameState.load_game(save_path)
	DirAccess.remove_absolute(save_path)

	_restore_game_state(original_state)

	assert_true(bool(setup_metrics.get("owned_player_lots", 0) >= 3), "Setup deve comprar lotes do jogador")
	assert_true(bool(setup_metrics.get("started_player_constructions", 0) >= 2), "Setup deve iniciar obras do jogador")
	assert_true(bool(setup_metrics.get("fast_track_used", false)), "Setup deve usar aceleracao paga de obra")
	assert_true(bool(setup_metrics.get("auction_started", false)), "Setup deve abrir leilao publico")
	assert_true(bool(setup_metrics.get("auction_bid_placed", false)), "Setup deve registrar lance em leilao")
	assert_true(region_project_started, "Ciclo anual deve iniciar ao menos um projeto de expansao territorial")

	assert_eq(month_changes, 12, "365 dias devem processar 12 viradas de mes")
	assert_eq(year_changes, 1, "365 dias devem processar 1 virada de ano")
	assert_eq(int(final_snapshot.get("year", 0)), 2, "Ano final deve ser 2 depois de 365 dias")
	assert_eq(int(final_snapshot.get("month", 0)), 1, "Mes final deve voltar para 1 depois da virada anual")
	assert_eq(int(final_snapshot.get("day", 0)), 6, "Dia final esperado com meses de 30 dias")

	assert_true(completed_constructions >= 1, "Ciclo anual deve concluir obras iniciadas")
	assert_true(finalized_auctions >= 1, "Ciclo anual deve finalizar leiloes")
	assert_true(
		completed_region_unlocks >= 1 or _has_completed_region_unlock(final_region_projects),
		"Ciclo anual deve concluir expansao territorial iniciada"
	)
	assert_true(npc_actions >= 1, "NPCs devem executar ao menos uma acao no ano")
	assert_true(paid_single_bill, "Pagamento individual de conta deve funcionar no ciclo")
	assert_true(paid_all_bills, "Pagamento geral de contas deve funcionar no ciclo")
	assert_true(monthly_income_seen or paid_single_bill or paid_all_bills, "Fechamento mensal deve gerar fluxo financeiro ou contas pagas")

	assert_true(int(final_map_summary.get("lot_count", 0)) > 0, "Mapa deve manter lotes apos ciclo anual")
	assert_true(int(final_map_summary.get("available_lots", 0)) > 0, "Mapa deve manter lotes disponiveis/desbloqueados")
	assert_true(final_active_lots.size() > 0, "Mapa mensal ativo deve filtrar lotes processaveis")
	assert_true(float(final_pending_total.get("total", 0.0)) >= 0.0, "Total de contas pendentes deve ser valido")
	assert_true(final_npcs.size() >= 3, "Snapshot final deve preservar NPCs")
	assert_true(save_ok, "Save anual deve gravar snapshot")
	assert_true(load_ok, "Load anual deve reabrir snapshot gravado")


func _capture_game_state() -> Dictionary:
	return {
		"day": GameState.current_day,
		"month": GameState.current_month,
		"year": GameState.current_year,
		"player": GameState.get_player_participant_snapshot(),
		"npcs": GameState.get_npc_participants_snapshot(),
		"map_lots": GameState.get_map_lots_snapshot(),
		"auctions": GameState.get_auctions_snapshot(),
		"regional_population": GameState.get_regional_population_snapshot(),
		"region_unlock_projects": GameState.get_region_unlock_projects_snapshot(),
		"autosave_enabled": GameState.autosave_enabled
	}


func _restore_game_state(state: Dictionary) -> void:
	GameState.current_day = int(state.get("day", 1))
	GameState.current_month = int(state.get("month", 1))
	GameState.current_year = int(state.get("year", 1))
	GameState.player = (state.get("player", {}) as Dictionary).duplicate(true)
	GameState.npcs = (state.get("npcs", []) as Array).duplicate(true)
	GameState.map_lots = (state.get("map_lots", {}) as Dictionary).duplicate(true)
	GameState.auctions = (state.get("auctions", {}) as Dictionary).duplicate(true)
	GameState.regional_population = (state.get("regional_population", {}) as Dictionary).duplicate(true)
	GameState.region_unlock_projects = (state.get("region_unlock_projects", {}) as Dictionary).duplicate(true)
	GameState.autosave_enabled = bool(state.get("autosave_enabled", true))
	EventBus.clear_event_history()


func _prepare_annual_cycle_state() -> void:
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(2000000.0, 0.0, 2000000.0)
	GameState.npcs = [
		Participant.create_npc("npc_001", "Antônio Valença", 600000.0, "imobiliario_patrimonialista"),
		Participant.create_npc("npc_002", "Beatriz Monteiro", 650000.0, "empresarial"),
		Participant.create_npc("npc_006", "Roberto Leiloeiro", 500000.0, "agressivo_leiloes")
	]
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.regional_population = {}
	GameState.region_unlock_projects = {}
	GameState.autosave_enabled = false
	EventBus.clear_event_history()
	GameState.ensure_map_lots_initialized()


func _exercise_initial_player_actions() -> Dictionary:
	var metrics := {
		"owned_player_lots": 0,
		"started_player_constructions": 0,
		"fast_track_used": false,
		"auction_started": false,
		"auction_bid_placed": false
	}

	for lot_id in ["Lot_00_00", "Lot_00_01", "Lot_00_02"]:
		var purchase_result := GameState.purchase_lot(str(lot_id))
		if bool(purchase_result.get("ok", false)):
			metrics["owned_player_lots"] = int(metrics["owned_player_lots"]) + 1

	var annexed_construction := GameState.start_construction_on_lot("Lot_00_00", "casa_media")
	if bool(annexed_construction.get("ok", false)):
		metrics["started_player_constructions"] = int(metrics["started_player_constructions"]) + 1

	var simple_construction := GameState.start_construction_on_lot("Lot_00_02", "kitnet_simples")
	if bool(simple_construction.get("ok", false)):
		metrics["started_player_constructions"] = int(metrics["started_player_constructions"]) + 1
		var fast_track_result := GameState.fast_track_construction_on_lot("Lot_00_02")
		metrics["fast_track_used"] = bool(fast_track_result.get("ok", false))

	var auction_result := GameState.start_public_land_auction("Lot_00_03")
	if bool(auction_result.get("ok", false)):
		metrics["auction_started"] = true
		var auction: Dictionary = auction_result.get("auction", {})
		var auction_id := str(auction.get("id", ""))
		var minimum_bid := float(auction.get("current_bid", auction.get("minimum_bid", 0.0)))
		var required_bid: float = max(minimum_bid, float(auction.get("minimum_bid", 0.0)))
		var bid_result := GameState.place_auction_bid(auction_id, "player", required_bid)
		metrics["auction_bid_placed"] = bool(bid_result.get("ok", false))

	return metrics


func _try_start_region_unlock_project() -> bool:
	_force_initial_region_ready_for_expansion()
	var available_projects := GameState.get_available_region_unlock_projects()
	if available_projects.is_empty():
		return false
	var project_id := str((available_projects[0] as Dictionary).get("id", ""))
	if project_id.is_empty():
		return false
	var result := GameState.start_region_unlock_project(project_id)
	if not bool(result.get("ok", false)):
		return false
	_force_region_project_to_finish_during_annual_cycle(project_id)
	return true


func _has_completed_region_unlock(projects: Dictionary) -> bool:
	for project_data in projects.values():
		if typeof(project_data) != TYPE_DICTIONARY:
			continue
		var project: Dictionary = project_data
		if str(project.get("status", "")) != "completed":
			continue
		if (project.get("unlocked_lots", []) as Array).is_empty():
			continue
		return true
	return false


func _force_region_project_to_finish_during_annual_cycle(project_id: String) -> void:
	if not GameState.region_unlock_projects.has(project_id):
		return
	var project: Dictionary = GameState.region_unlock_projects[project_id].duplicate(true)
	project["days_remaining"] = mini(10, int(project.get("days_remaining", 10)))
	GameState.region_unlock_projects[project_id] = project


func _force_initial_region_ready_for_expansion() -> void:
	var initial_region_id := GameState.get_initial_map_neighborhood_id()
	var region_summary := GameState.get_region_upt_summary(initial_region_id)
	var target_upt := maxi(1, int(ceil(float(region_summary.get("upt_total", 0)) * 0.35)))
	var occupied_upt := int(region_summary.get("upt_occupied", 0))

	for lot_id in GameState.map_lots.keys():
		if occupied_upt >= target_upt:
			break
		var lot: Dictionary = GameState.map_lots[lot_id].duplicate(true)
		if str(lot.get("neighborhood_id", "")) != initial_region_id:
			continue
		if str(lot.get("status", "")) == "under_construction":
			continue
		var capacity := maxi(1, int(lot.get("upt_capacity", 1)))
		lot["status"] = "owned"
		lot["owner_id"] = "player"
		lot["upt_occupied"] = capacity
		GameState.update_lot_state(lot)
		occupied_upt += capacity

	GameState.recalculate_regional_population_demand("annual_cycle_expansion_setup")


func _try_pay_one_pending_bill() -> bool:
	var bills := GameState.get_player_pending_bills()
	if bills.is_empty():
		return false
	var result := GameState.pay_player_pending_bill(0)
	return bool(result.get("ok", false)) and float(result.get("total_paid", 0.0)) > 0.0


func _try_pay_all_pending_bills() -> bool:
	var bills := GameState.get_player_pending_bills()
	if bills.is_empty():
		return false
	var result := GameState.pay_player_pending_bills()
	return float(result.get("total_paid", 0.0)) > 0.0
