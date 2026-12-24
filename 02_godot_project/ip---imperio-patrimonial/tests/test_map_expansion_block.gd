## Regressão do fechamento do bloco do mapa (Módulo 3).
##
## Cobre estados visuais territoriais, histórico persistente de
## desbloqueios (inclusive derivação em saves antigos), painel regional
## ligado ao estado territorial real e dica de controles do mapa.

extends GutTest

const Participant := preload("res://scripts/participants/participant.gd")
const RegionUnlockProcessor := preload("res://scripts/map/region_unlock_processor.gd")
const RegionUnlockFlowProcessor := preload("res://scripts/map/region_unlock_flow_processor.gd")
const GameStateSnapshotProcessor := preload("res://scripts/core/game_state_snapshot_processor.gd")
const RegionalInfoPanel := preload("res://scripts/ui/regional_info_panel.gd")
const MainScript := preload("res://scripts/main/main.gd")

func _make_summary(available: int, owned: int, blocked: int, upt_occupied: int = 0) -> Dictionary:
	return {
		"neighborhood_name": "Bairro",
		"upt_total": 100,
		"upt_occupied": upt_occupied,
		"available_lots": available,
		"owned_lots": owned,
		"blocked_lots": blocked
	}

func _make_rule(rule_id: String, source_id: String, target_id: String) -> Dictionary:
	return {
		"id": rule_id,
		"region_id": source_id,
		"unlock_target": target_id,
		"requirement_type": "maturity",
		"requirement_id": "upt_occupied_percent",
		"required_value": 0.25,
		"cost": 0.0,
		"duration_days": 0,
		"project_type": "natural_growth",
		"area_release_percent": 0.25
	}

func test_visual_states_cover_every_release_stage() -> void:
	var rules := {
		"unlock_r1_r2": _make_rule("unlock_r1_r2", "r1", "r2"),
		"unlock_r2_r3": _make_rule("unlock_r2_r3", "r2", "r3")
	}
	var adjacency_rows: Array[Dictionary] = [
		{"from_region": "r1", "to_region": "r2", "access_type": "land_growth", "blocked_by": "initial_maturity", "priority": 1},
		{"from_region": "r2", "to_region": "r3", "access_type": "land_growth", "blocked_by": "initial_maturity", "priority": 2}
	]
	var summaries := {
		"r1": _make_summary(3, 1, 6, 10),
		"r2": _make_summary(0, 0, 10),
		"r3": _make_summary(0, 0, 10),
		"r4": _make_summary(5, 5, 0, 80),
		"r5": _make_summary(2, 2, 6, 30),
		"r6": _make_summary(0, 0, 0)
	}
	var participant := Participant.create_player(1000.0, 0.0, 1000.0)

	var states := RegionUnlockProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, {})
	assert_eq(str(states.get("r1")), "partial", "Bairro com lotes liberados e bloqueados é liberação parcial")
	assert_eq(str(states.get("r2")), "preview", "Alvo adjacente ainda bloqueado fica em prévia")
	assert_eq(str(states.get("r3")), "blocked", "Bairro sem presença da origem fica bloqueado")
	assert_eq(str(states.get("r4")), "unlocked", "Bairro sem lotes bloqueados está liberado")
	assert_eq(str(states.get("r5")), "mature", "UPT ocupada acima do limiar marca bairro maduro")
	assert_eq(str(states.get("r6")), "none", "Bairro sem lotes não tem estado territorial")

	summaries["r1"]["upt_occupied"] = 25
	states = RegionUnlockProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, {})
	assert_eq(str(states.get("r1")), "project_source", "Origem com projeto disponível é marcada como origem")
	assert_eq(str(states.get("r2")), "project_available", "Alvo com projeto disponível é marcado como disponível")

	var active_projects := {
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"unlock_target": "r2",
			"status": "active"
		}
	}
	states = RegionUnlockProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, active_projects)
	assert_eq(str(states.get("r2")), "project_active", "Alvo com projeto em andamento é marcado como ativo")

	var completed_projects := {
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"unlock_target": "r2",
			"status": "completed"
		}
	}
	states = RegionUnlockProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, completed_projects)
	assert_eq(str(states.get("r2")), "project_available", "Alvo concluído mas ainda com lotes bloqueados oferece a próxima leva de 25%")

	summaries["r2"] = _make_summary(10, 0, 0)
	states = RegionUnlockProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, completed_projects)
	assert_eq(str(states.get("r2")), "unlocked", "Alvo de projeto concluído sem lotes bloqueados aparece liberado")

func test_history_entry_records_source_target_date_and_percent() -> void:
	var project := {
		"id": "unlock_r1_r2",
		"region_id": "r1",
		"region_name": "Origem",
		"unlock_target": "r2",
		"target_name": "Destino",
		"project_type": "natural_growth",
		"participant_id": "player",
		"area_release_percent": 0.25,
		"completed_at": "Ano 2, Mês 3, Dia 4 08:00"
	}
	var entry := RegionUnlockProcessor.build_unlock_history_entry(
		project,
		["Lot_01", "Lot_02"],
		"Ano 2, Mês 3, Dia 4 08:00",
		4,
		3,
		2,
		0.4
	)
	assert_eq(str(entry.get("project_id")), "unlock_r1_r2")
	assert_eq(str(entry.get("region_id")), "r1")
	assert_eq(str(entry.get("unlock_target")), "r2")
	assert_eq(int(entry.get("day")), 4)
	assert_eq(int(entry.get("month")), 3)
	assert_eq(int(entry.get("year")), 2)
	assert_eq(int(entry.get("unlocked_lot_count")), 2)
	assert_almost_eq(float(entry.get("area_release_percent")), 0.25, 0.001)
	assert_almost_eq(float(entry.get("target_released_percent")), 0.4, 0.001)
	assert_eq(str(entry.get("status")), "completed")

func test_history_is_derived_from_completed_projects_in_old_saves() -> void:
	var projects := {
		"unlock_r2_r3": {
			"id": "unlock_r2_r3",
			"region_id": "r2",
			"region_name": "Meio",
			"unlock_target": "r3",
			"target_name": "Fim",
			"status": "completed",
			"completed_at": "Ano 1, Mês 6, Dia 10 08:00",
			"unlocked_lots": ["Lot_10"],
			"area_release_percent": 0.25
		},
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"region_name": "Origem",
			"unlock_target": "r2",
			"target_name": "Meio",
			"status": "completed",
			"completed_at": "Ano 1, Mês 2, Dia 3 08:00",
			"unlocked_lots": ["Lot_01", "Lot_02"],
			"area_release_percent": 0.25
		},
		"unlock_r3_r4": {
			"id": "unlock_r3_r4",
			"region_id": "r3",
			"unlock_target": "r4",
			"status": "active",
			"started_at": "Ano 1, Mês 7, Dia 1 08:00"
		}
	}
	var derived := RegionUnlockProcessor.derive_unlock_history(projects)
	assert_eq(derived.size(), 2, "Só projetos concluídos viram histórico")
	assert_eq(str(derived[0].get("project_id")), "unlock_r1_r2", "Histórico derivado vem em ordem cronológica")
	assert_eq(int(derived[0].get("month")), 2)
	assert_eq(int(derived[0].get("year")), 1)
	assert_eq(int(derived[1].get("unlocked_lot_count")), 1)

	var merged := RegionUnlockProcessor.merge_unlock_history(derived, projects)
	assert_eq(merged.size(), 2, "Mesclar histórico salvo com derivado não duplica entradas")

func test_complete_projects_releases_lots_and_builds_history_entry() -> void:
	var map_lots := {}
	for index in range(8):
		var lot_id := "Lot_%02d" % index
		map_lots[lot_id] = {
			"lot_id": lot_id,
			"neighborhood_id": "r2",
			"status": "blocked",
			"location_class": "D",
			"price": 1000.0 + float(index),
			"grid_x": index,
			"grid_z": 0,
			"upt_capacity": 10,
			"building_type": "",
			"planned_building_type": ""
		}
	var project := {
		"id": "unlock_r1_r2",
		"region_id": "r1",
		"region_name": "Origem",
		"unlock_target": "r2",
		"target_name": "Destino",
		"project_type": "natural_growth",
		"participant_id": "player",
		"area_release_percent": 0.25,
		"status": "completed",
		"completed_at": "Ano 1, Mês 5, Dia 2 08:00"
	}
	var result := RegionUnlockFlowProcessor.complete_projects(
		[project],
		map_lots,
		{"unlock_r1_r2": project.duplicate(true)},
		"Ano 1, Mês 5, Dia 2 08:00",
		2,
		5,
		1
	)
	assert_true(bool(result.get("ok")))
	var completed: Array = result.get("completed", [])
	assert_eq(completed.size(), 1)
	var unlocked_lots: Array = completed[0].get("unlocked_lots", [])
	assert_true(unlocked_lots.size() > 0, "Conclusão libera lotes do bairro alvo")
	for lot_id in unlocked_lots:
		assert_eq(str(map_lots[str(lot_id)].get("status")), "available")
	var history_entries: Array = result.get("history_entries", [])
	assert_eq(history_entries.size(), 1, "Conclusão gera entrada de histórico")
	var entry: Dictionary = history_entries[0]
	assert_eq(str(entry.get("region_id")), "r1")
	assert_eq(str(entry.get("unlock_target")), "r2")
	assert_eq(int(entry.get("month")), 5)
	assert_eq(int(entry.get("year")), 1)
	assert_eq(int(entry.get("unlocked_lot_count")), unlocked_lots.size())
	assert_true(float(entry.get("target_released_percent")) > 0.0, "Percentual liberado do alvo é calculado após a liberação")

func test_snapshot_persists_and_hydrates_unlock_history() -> void:
	var projects := {
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"region_name": "Origem",
			"unlock_target": "r2",
			"target_name": "Destino",
			"status": "completed",
			"completed_at": "Ano 1, Mês 4, Dia 1 08:00",
			"unlocked_lots": ["Lot_01"],
			"area_release_percent": 0.25
		}
	}
	var snapshot := GameStateSnapshotProcessor.build_snapshot(
		"Ano 1, Mês 4, Dia 1 08:00",
		1, 4, 1, 8, 0, 0,
		Participant.create_player(1000.0, 0.0, 1000.0),
		[],
		{},
		{},
		projects,
		{},
		{},
		[],
		{},
		[],
		[]
	)
	var map_data: Dictionary = snapshot.get("map", {})
	assert_true(map_data.has("region_unlock_history"), "Save grava map.region_unlock_history")
	var saved_history: Array = map_data.get("region_unlock_history", [])
	assert_eq(saved_history.size(), 1, "Histórico é derivado mesmo sem entrada prévia")

	var old_save := {
		"day": 1,
		"month": 4,
		"year": 1,
		"player": Participant.create_player(1000.0, 0.0, 1000.0),
		"map": {
			"lots": {},
			"regional_population": {},
			"region_unlock_projects": projects
		}
	}
	var hydrated := GameStateSnapshotProcessor.hydrate_snapshot(old_save, 1, 1, 1, 8, 0, 0, 1000.0, 0.0, 1000.0)
	assert_true(bool(hydrated.get("ok")))
	var hydrated_history: Array = hydrated.get("region_unlock_history", [])
	assert_eq(hydrated_history.size(), 1, "Save antigo sem histórico deriva dos projetos concluídos")
	assert_eq(str(hydrated_history[0].get("project_id")), "unlock_r1_r2")

func test_game_state_completion_registers_history() -> void:
	var original_player := GameState.player.duplicate(true)
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	var original_projects: Dictionary = GameState.get_region_unlock_projects_snapshot()
	var original_history: Array = GameState.get_region_unlock_history_snapshot()
	var original_regional_population: Dictionary = GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.region_unlock_history = []
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()
	var updated_player := GameState.player.duplicate(true)
	updated_player["reputation"] = updated_player.get("reputation", {}).duplicate(true)
	updated_player["reputation"]["institutional"] = 70
	GameState.player = updated_player

	var result := GameState.start_region_unlock_project("unlock_centro_farol")
	assert_true(bool(result.get("ok")))
	var history: Array = GameState.get_region_unlock_history_snapshot()
	assert_eq(history.size(), 1, "Conclusão pelo GameState registra histórico")
	if history.size() == 1:
		assert_eq(str(history[0].get("project_id")), "unlock_centro_farol")
		assert_true(int(history[0].get("unlocked_lot_count")) > 0)
		assert_true(float(history[0].get("target_released_percent")) > 0.0)
	var snapshot_map: Dictionary = GameState.get_state_snapshot().get("map", {})
	assert_eq((snapshot_map.get("region_unlock_history", []) as Array).size(), 1, "Snapshot do jogo carrega o histórico")

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.region_unlock_projects = original_projects
	GameState.region_unlock_history = original_history
	GameState.regional_population = original_regional_population

func test_regional_panel_shows_territorial_state_and_history() -> void:
	var original_history: Array = GameState.get_region_unlock_history_snapshot()
	GameState.region_unlock_history = [{
		"id": "unlock_teste@Ano 1, Mês 2, Dia 1 08:00",
		"project_id": "unlock_teste",
		"region_id": "nova_esperanca",
		"region_name": "Nova Esperança",
		"unlock_target": "parque_dos_coqueiros",
		"target_name": "Parque dos Coqueiros",
		"status": "completed",
		"completed_at": "Ano 1, Mês 2, Dia 1 08:00",
		"day": 1,
		"month": 2,
		"year": 1,
		"unlocked_lots": ["Lot_01"],
		"unlocked_lot_count": 1,
		"area_release_percent": 0.25,
		"target_released_percent": 0.25
	}]

	var panel := RegionalInfoPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_not_null(panel.find_child("RegionUnlockHistoryTitle", true, false), "Painel regional exibe título do histórico")
	assert_not_null(panel.find_child("RegionUnlockHistoryEntry", true, false), "Painel regional exibe entrada do histórico")
	var territorial_label := panel.find_child("TerritorialStateLabel", true, false) as Label
	assert_not_null(territorial_label, "Linha do bairro exibe estado territorial")
	if territorial_label != null:
		assert_true(territorial_label.text.contains("Expansão:"), "Linha mostra estado de expansão")
		assert_true(territorial_label.text.contains("liberado"), "Linha mostra percentual liberado")

	GameState.region_unlock_history = original_history

func test_map_controls_hint_is_discreet_and_ignores_mouse() -> void:
	var hint_text := MainScript.get_map_controls_hint_text()
	assert_true(hint_text.contains("WASD"), "Dica menciona WASD")
	assert_true(hint_text.contains("roda do mouse"), "Dica menciona zoom pela roda")
	assert_true(hint_text.contains("Q/E"), "Dica menciona girar com Q/E")
	assert_true(hint_text.contains("Home"), "Dica menciona Home para o centro")

	var main_instance = MainScript.new()
	var hint: Label = main_instance._create_map_controls_hint()
	assert_eq(hint.name, "MapControlsHint")
	assert_eq(hint.mouse_filter, Control.MOUSE_FILTER_IGNORE, "Dica não captura o mouse")
	assert_eq(hint.text, hint_text)
	hint.free()
	main_instance.free()
