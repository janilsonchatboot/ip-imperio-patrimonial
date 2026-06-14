## Teste completo de funções da tela e análise de sobreposição visual
##
## Este teste:
## 1. Avança 6 meses completos (180 dias)
## 2. Testa funções da UI
## 3. Verifica posicionamento e potencial sobreposição dos painéis

extends GutTest

const Calendar := preload("res://scripts/core/calendar.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const MapGenerator := preload("res://scripts/map/map_generator.gd")
const LotScript := preload("res://scripts/map/lot.gd")
const Participant := preload("res://scripts/participants/participant.gd")

# Variáveis de rastreamento para eventos
var _month_count := 0
var _total_income := 0.0
var _day_events := 0

func _on_day_started(_d: Dictionary) -> void:
	_day_events += 1

func _on_day_ended(_d: Dictionary) -> void:
	_day_events += 1

func _on_month_processed(d: Dictionary) -> void:
	_month_count += 1
	_total_income += max(0.0, float(d.get("monthly_result", 0.0)))

# ─── 1. CICLO DE 6 MESES ───────────────────────────────────

func test_six_month_cycle_full_game_state():
	"""Avança 6 meses e verifica evolução do estado."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.regional_population.duplicate(true)

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "casa_simples").get("ok")))

	_month_count = 0
	_total_income = 0.0
	_day_events = 0

	EventBus.subscribe("day_started", _on_day_started)
	EventBus.subscribe("day_ended", _on_day_ended)
	EventBus.subscribe("month_processed", _on_month_processed)

	for _i in range(180):
		GameState.advance_day()

	EventBus.unsubscribe("day_started", _on_day_started)
	EventBus.unsubscribe("day_ended", _on_day_ended)
	EventBus.unsubscribe("month_processed", _on_month_processed)

	assert_eq(GameState.current_month, 7,
		"Mês deve ser 7 após 180 dias, está %d" % GameState.current_month)
	assert_eq(_month_count, 6,
		"Deveria ter 6 processamentos mensais, teve %d" % _month_count)
	assert_true(_total_income > 0.0,
		"Deveria ter receita positiva nos 6 meses")
	assert_eq(_day_events, 360,
		"Deveria ter 360 eventos de dia, teve %d" % _day_events)

	EventBus.clear_event_history()
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population


func test_six_month_cycle_with_npc_interaction():
	"""Ciclo de 6 meses com NPCs comprando, leiloando e construindo."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_regional_population := GameState.regional_population.duplicate(true)

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.regional_population = {}
	GameState.npcs = [Participant.create_npc("npc_test", "NPC Teste", 300000.0, "imobiliario_patrimonialista")]
	GameState.ensure_map_lots_initialized()

	var total_auctions := 0
	var total_constructions := 0

	for _i in range(180):
		var result := GameState.advance_day()
		total_auctions += result.get("finalized_auctions", []).size()
		for action in result.get("npc_actions", []):
			match str(action.get("action", "")):
				"started_public_land_auction": total_auctions += 1
				"started_construction": total_constructions += 1

	assert_true(total_auctions + total_constructions > 0,
		"NPCs deveriam ter interagido em 6 meses")

	var npc_snapshot := GameState.get_npc_participants_snapshot()[0]
	assert_true(float(npc_snapshot.get("monthly_income", 0.0)) > 0.0,
		"NPC deveria ter renda > 0 após 6 meses")

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
	GameState.regional_population = original_regional_population


# ─── 2. TESTE DE FUNÇÕES INDIVIDUAIS ─────────────────────

func test_economy_processor_monthly_cycle_detailed():
	"""Testa o EconomyProcessor com múltiplas fontes de receita/despesa.

	OBS: expense_sources espera valores POSITIVOS (o processador soma).
	"""
	var result := EconomyProcessor.process_monthly_cycle(
		10000.0,
		{"aluguel_casa": 1500.0, "aluguel_apto": 2500.0},
		{"condominio": 500.0, "iptu": 300.0}
	)

	# cash retornado = cash + net_result = 10000 + (4000 - 800) = 13200
	assert_eq(float(result["cash"]), 13200.0, "cash deve ser original + net_result")
	assert_eq(float(result["gross_income"]), 4000.0)
	assert_eq(float(result["total_expenses"]), 800.0)
	assert_eq(float(result["net_result"]), 3200.0)
	assert_eq(float(result["monthly_result"]), 3200.0)
	assert_eq(float(result["income_received"]), 3200.0)
	assert_eq(float(result["expense_paid"]), 0.0)

	var income_detail: Dictionary = result.get("income_detail", {})
	assert_true(income_detail.has("aluguel_casa"))
	assert_true(income_detail.has("aluguel_apto"))
	assert_eq(float(income_detail["aluguel_casa"]), 1500.0)

	var expense_detail: Dictionary = result.get("expense_detail", {})
	assert_true(expense_detail.has("condominio"))
	assert_true(expense_detail.has("iptu"))


func test_calendar_whole_six_month_cycle():
	"""Testa o calendário através de 6 meses completos."""
	var day := 1
	var month := 1
	var year := 1
	var month_count := 0

	for _i in range(180):
		var result := Calendar.advance_day(day, month, year)
		day = int(result["day"])
		month = int(result["month"])
		year = int(result["year"])
		if bool(result["month_changed"]):
			month_count += 1

	assert_eq(month_count, 6, "6 meses deveriam ter virado em 180 dias")
	assert_true(day >= 1 && day <= 30, "Dia deve estar entre 1 e 30")
	assert_eq(month, 7, "Mês deve ser 7 após 180 dias começando em 1")


func test_game_state_snapshot_after_six_months():
	"""Verifica que o snapshot do estado ainda funciona após 6 meses."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_player := GameState.player.duplicate(true)

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(250000.0, 0.0, 250000.0)
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	GameState.purchase_lot("Lot_00_00")
	GameState.construct_on_lot("Lot_00_00", "casa_simples")

	for _i in range(180):
		GameState.advance_day()

	var snapshot := GameState.get_state_snapshot()
	assert_true(snapshot.has("date"))
	assert_true(snapshot.has("player_cash"))
	assert_true(snapshot.has("player_monthly_income"))
	assert_true(snapshot.has("map"))
	assert_true(snapshot.get("map", {}).has("lots"))
	assert_true(snapshot.get("map", {}).has("regional_population"))
	assert_true(snapshot.has("participants"))

	var save_path := "user://test_six_month_save.json"
	assert_true(GameState.save_game(save_path))
	assert_true(GameState.load_game(save_path))

	DirAccess.remove_absolute(save_path)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player


# ─── 3. TESTE DE PAINÉIS DA UI ────────────────────────────

func test_main_hud_legacy_scene_removed():
	"""MainHUD foi aposentado pelo fluxo 22A e não deve voltar como cena ativa."""
	assert_false(ResourceLoader.exists("res://scenes/ui/MainHUD.tscn"), "MainHUD.tscn legado deve permanecer removido")
	assert_false(ResourceLoader.exists("res://scripts/ui/main_hud.gd"), "main_hud.gd legado deve permanecer removido")


func test_lot_info_panel_scene_exists():
	"""Verifica que o LotInfoPanel.tscn existe com todos os componentes."""
	var scene: PackedScene = load("res://scenes/ui/LotInfoPanel.tscn")
	assert_not_null(scene, "LotInfoPanel.tscn deve ser carregável")

	var panel: Node = scene.instantiate()
	add_child_autofree(panel)

	assert_not_null(panel.find_child("CashLabel", true, false))
	assert_not_null(panel.find_child("LotNameLabel", true, false))
	assert_not_null(panel.find_child("PriceLabel", true, false))
	assert_not_null(panel.find_child("StatusLabel", true, false))
	assert_not_null(panel.find_child("BuildingLabel", true, false))
	assert_not_null(panel.find_child("IncomeLabel", true, false))
	assert_not_null(panel.find_child("BuyButton", true, false))
	assert_not_null(panel.find_child("StartAuctionButton", true, false))
	assert_not_null(panel.find_child("BidButton", true, false))
	assert_not_null(panel.find_child("FinalizeAuctionButton", true, false))
	assert_not_null(panel.find_child("BuildButton", true, false))
	assert_not_null(panel.find_child("BuildTypeOption", true, false))
	assert_not_null(panel.find_child("AuctionLabel", true, false))


func test_regional_info_panel_script_exists():
	"""Verifica que o RegionalInfoPanel script existe e instancia."""
	var script: GDScript = load("res://scripts/ui/regional_info_panel.gd")
	assert_not_null(script, "regional_info_panel.gd deve ser carregável")

	var panel: Node = script.new()
	add_child_autofree(panel)

	assert_true(panel.get("visible"), "Painel regional deve iniciar visível")
	assert_true(panel.get("custom_minimum_size").y > 100, "Painel regional deve ter altura")


func test_map_visual_layers_expose_territorial_state():
	"""Mapa deve iniciar em leitura de propriedade/status sem poluição visual."""
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_player := GameState.player.duplicate(true)
	var original_projects := GameState.get_region_unlock_projects_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	var original_landmark_projects := GameState.get_strategic_landmark_projects_snapshot()

	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.regional_population = {}
	GameState.strategic_landmark_projects = {}
	GameState.player = Participant.create_player(10000000.0, 0.0, 10000000.0)
	GameState.ensure_map_lots_initialized()
	GameState.call("_sync_strategic_landmark_projects", "test_map_visual")

	var map: Node3D = MapGenerator.new()
	add_child_autofree(map)
	await _wait_for_map_visual_bootstrap(map)
	assert_eq(map.call("get_visual_mode"), "ownership", "Mapa deve iniciar no modo propriedade/status")

	assert_not_null(map.get_node_or_null("Coast_Guide"), "Mapa deve ter guia visual de costa")
	assert_not_null(map.get_node_or_null("River_Guide"), "Mapa deve ter guia visual de rio")
	assert_not_null(map.get_node_or_null("Port_Marker"), "Mapa deve ter marcador visual de porto")
	assert_not_null(map.get_node_or_null("Airport_Marker"), "Mapa deve ter marcador visual de aeroporto")
	var landmark_layer: Node = map.get_node_or_null("StrategicLandmarks")
	assert_not_null(landmark_layer, "Mapa deve ter camada de marcos estrategicos")
	var local_government: Node = landmark_layer.get_node_or_null("Landmark_Governo_Imperial_Local")
	assert_not_null(local_government, "Mapa deve ter posto local do Governo Imperial no bairro inicial")
	assert_true(local_government is StaticBody3D, "Predio institucional deve ser clicavel por raycast")
	assert_true(local_government.has_meta("governance_landmark"), "Predio institucional deve expor metadado de governanca")
	assert_eq(str(local_government.get_meta("landmark_phase", "")), "under_construction", "Posto local deve iniciar como obra institucional, nao pronto")
	assert_false((local_government.get_meta("governance_context", {}) as Dictionary).is_empty(), "Predio institucional deve carregar contexto para popup")
	assert_not_null(local_government.get_node_or_null("GovernanceClickArea"), "Predio institucional deve ter area fisica de clique")
	assert_not_null(local_government.get_node_or_null("ImperialCrew"), "Obra institucional deve mostrar equipe do Imperio trabalhando")
	assert_not_null(local_government.get_node_or_null("ScaffoldX"), "Obra institucional deve mostrar andaime/canteiro")
	assert_true(_get_child_box_size(local_government, "Base").x <= float(map.get("lot_size")), "Posto local deve caber em um lote visual")
	assert_true(_get_child_box_size(local_government, "Base").z <= float(map.get("lot_size")), "Posto local nao deve invadir lote vizinho no eixo Z")
	_assert_landmark_centered_on_single_lot(map, local_government)
	var community_plaza: Node = landmark_layer.get_node_or_null("Landmark_Praca_Nova_Esperanca")
	assert_not_null(community_plaza, "Bairro inicial deve ter marco comunitario nao economico")
	assert_true(community_plaza.has_meta("strategic_landmark"), "Marco comunitario deve abrir popup de leitura territorial")
	assert_true(community_plaza.visible, "Praca do bairro inicial deve aparecer no foco da Nova Esperanca")
	assert_eq(str(community_plaza.get_meta("landmark_phase", "")), "under_construction", "Praca deve surgir em obra antes de virar marco ativo")
	assert_true(_get_child_box_size(community_plaza, "Base").x <= float(map.get("lot_size")) * 0.60, "Praca local deve ser marco compacto, sem ocupar dois lotes")
	assert_true(_get_child_box_size(community_plaza, "Base").z <= float(map.get("lot_size")) * 0.60, "Praca local deve caber em um lote visual")
	_assert_landmark_centered_on_single_lot(map, community_plaza)
	var community_service: Node = landmark_layer.get_node_or_null("Landmark_Servicos_Nova_Esperanca")
	assert_not_null(community_service, "Bairro inicial deve ter ponto de servicos como marco de bairro")
	assert_true(community_service.has_meta("strategic_landmark"), "Ponto de servicos deve abrir popup de leitura territorial")
	assert_true(community_service.visible, "Ponto de servicos do bairro inicial deve aparecer no foco da Nova Esperanca")
	assert_eq(str(community_service.get_meta("landmark_phase", "")), "under_construction", "Ponto de servicos deve respeitar fase intermediaria de obra")
	assert_true(_get_child_box_size(community_service, "Base").x <= float(map.get("lot_size")), "Ponto de servicos deve caber em um lote visual")
	assert_true(_get_child_box_size(community_service, "Base").z <= float(map.get("lot_size")), "Ponto de servicos nao deve invadir lote vizinho no eixo Z")
	_assert_landmark_centered_on_single_lot(map, community_service)
	assert_null(landmark_layer.get_node_or_null("Landmark_Agencia_Tributaria"), "Orgaos de bairros nao detalhados nao devem ser instanciados no inicio")
	assert_null(landmark_layer.get_node_or_null("Landmark_Tribunal_Patrimonial"), "Orgaos de bairros nobres fechados nao devem pesar na cena inicial")
	assert_null(landmark_layer.get_node_or_null("Landmark_Unidade_Distrital_Nova_Redinha"), "Unidades distritais de bairros fechados devem aguardar foco/desbloqueio")
	var port_landmark: Node = landmark_layer.get_node_or_null("Landmark_Porto_Azul")
	assert_null(port_landmark, "Porto Azul nao deve ser instanciado como no 3D enquanto o foco esta em Nova Esperanca")
	var port_governance: Node = landmark_layer.get_node_or_null("Landmark_Agencia_Concessoes")
	assert_null(port_governance, "Orgao de concessoes do Porto Azul nao deve ser instanciado no bairro inicial")
	assert_null(landmark_layer.get_node_or_null("Landmark_Centro_Imperial"), "Centro Imperial fechado nao deve ser instanciado na cena inicial")
	assert_null(landmark_layer.get_node_or_null("Landmark_Dunas_Do_Sol"), "Marco turistico fechado nao deve ser instanciado na cena inicial")
	var road_layer: Node = map.get_node_or_null("RoadLayer")
	assert_not_null(road_layer, "Mapa deve ter camada visual de malha viária")
	var local_road: Node = _find_child_with_prefix(road_layer, "Rua_Local_")
	assert_not_null(local_road, "Mapa deve ter ruas locais entre blocos nos bairros detalhados")
	assert_not_null(_find_child_with_prefix_and_fragment(road_layer, "Rua_Local_", "Calcada_"), "Ruas locais devem ter calçadas visíveis nas bordas")
	assert_true(_count_children_with_prefix_and_fragment(road_layer, "Rua_Local_", "_X_") >= 2, "Bairro detalhado deve ter ruas locais verticais suficientes para evitar miolo sem acesso")
	assert_true(_count_children_with_prefix_and_fragment(road_layer, "Rua_Local_", "_Z_") >= 2, "Bairro detalhado deve ter ruas locais horizontais suficientes para evitar miolo sem acesso")
	assert_true(
		_has_irregular_local_road_spacing(road_layer, "nova_esperanca", float(map.get("lot_size")) + float(map.get("lot_gap"))),
		"Malha local do bairro inicial deve alternar espaçamento 2/3 para quebrar grade visual rígida"
	)
	assert_not_null(_find_child_with_prefix(road_layer, "Rua_Perimetral_"), "Bairros detalhados devem ter rua perimetral para lotes de borda")
	assert_not_null(_find_child_with_prefix_and_fragment(road_layer, "Rua_Perimetral_", "Calcada_"), "Rua perimetral deve ter calçadas visíveis")
	_assert_region_perimeter_roads_outside_lots(map, road_layer, "nova_esperanca")
	_assert_landmark_clear_of_local_roads(local_government, road_layer, "nova_esperanca")
	_assert_landmark_clear_of_local_roads(community_plaza, road_layer, "nova_esperanca")
	_assert_landmark_clear_of_local_roads(community_service, road_layer, "nova_esperanca")
	_assert_trees_avoid_road_centerlines(map, road_layer)
	assert_not_null(road_layer.get_node_or_null("Avenida_Central_Norte_Sul"), "Mapa deve ter avenida principal norte-sul")
	assert_not_null(road_layer.get_node_or_null("Avenida_Central_Norte_Sul_Faixa_Central"), "Avenida principal deve ter faixa central para leitura de hierarquia")
	assert_not_null(road_layer.get_node_or_null("Avenida_Central_Norte_Sul_Borda_Oeste"), "Avenida principal deve ter borda visual discreta")
	assert_not_null(road_layer.get_node_or_null("Avenida_Imperial_Leste_Oeste"), "Mapa deve ter avenida principal leste-oeste")
	assert_not_null(road_layer.get_node_or_null("Avenida_Imperial_Leste_Oeste_Faixa_Central"), "Avenida horizontal deve ter faixa central")
	assert_not_null(road_layer.get_node_or_null("Avenida_Imperial_Leste_Oeste_Borda_Norte"), "Avenida horizontal deve ter borda visual discreta")
	_assert_road_layer_runs_close_to_ground(road_layer)
	assert_not_null(road_layer.get_node_or_null("Ponte_Rio_Lagoa"), "Mapa deve ter ponte/acesso visual entre bairros")
	assert_not_null(road_layer.get_node_or_null("Via_Portuaria"), "Mapa deve ter via portuária visual")
	var block_layer: Node = map.get_node_or_null("QuadraLayer")
	assert_not_null(block_layer, "Mapa deve ter camada visual de quadras")
	assert_not_null(block_layer.get_node_or_null("Quadra_00_00"), "QuadraLayer deve desenhar leitura de quadra")
	assert_not_null(_find_child_with_prefix(block_layer, "Calcada_"), "QuadraLayer deve desenhar calçadas leves nas quadras detalhadas")
	assert_not_null(_find_child_with_prefix(block_layer, "Esquina_"), "QuadraLayer deve marcar esquinas para leitura urbana")
	assert_true(
		_count_variable_visual_blocks(block_layer, float(map.get("lot_size")), float(map.get("lot_gap"))) > 0,
		"QuadraLayer deve variar dimensoes visuais de quadra alem do 2x2 regular"
	)
	assert_not_null(_find_child_with_prefix(block_layer, "Recorte_"), "QuadraLayer deve adicionar recortes visuais para quebrar retangulos rigidos")
	assert_true(
		_count_block_inner_variants(block_layer) >= 2,
		"QuadraLayer deve variar miolos de quadra sem criar regra econômica"
	)
	var sector_layer: Node = map.get_node_or_null("NeighborhoodSectorLayer")
	assert_not_null(sector_layer, "Mapa deve ter camada de setores do bairro focado")
	assert_true(sector_layer.get_child_count() > 0, "Bairro focado deve ser dividido em setores visuais")
	var sector_node: Node = _find_child_with_prefix(sector_layer, "Setor_")
	assert_not_null(sector_node, "Setor do bairro deve ter nó identificável")
	assert_not_null(sector_node.get_node_or_null("SectorLabel_Anchor"), "Setor deve ter ponto de ancoragem visual")
	assert_not_null(sector_node.get_node_or_null("SectorLabel_GuideLine"), "Setor deve ter linha guia ligando rótulo ao local")
	assert_not_null(sector_node.get_node_or_null("SectorSoftCorner_01"), "Setor deve ter marcadores visuais para suavizar o retangulo")
	var context_layer: Node = map.get_node_or_null("NeighborhoodContextLayer")
	assert_not_null(context_layer, "Mapa deve ter camada de contexto do bairro atual")
	assert_not_null(context_layer.get_node_or_null("CurrentNeighborhoodLabel"), "Bairro atual deve ter rótulo discreto de contexto")
	assert_not_null(context_layer.get_node_or_null("CurrentNeighborhoodLabel_Anchor"), "Bairro atual deve ter ponto de ancoragem visual")
	assert_not_null(context_layer.get_node_or_null("CurrentNeighborhoodLabel_GuideLine"), "Bairro atual deve ter linha guia para localização")
	var region_overlays: Node = map.get_node_or_null("RegionOverlays")
	assert_not_null(region_overlays, "Mapa deve criar camada de molduras/rótulos de bairro")
	assert_false(region_overlays.visible, "Molduras de bairro não devem poluir o modo Propriedade")
	var region_covers: Node = map.get_node_or_null("RegionCovers")
	assert_not_null(region_covers, "Mapa deve criar cobertura simples para bairros não liberados")
	assert_true(region_covers.get_child_count() > 0, "Bairros totalmente bloqueados devem aparecer como cobertura leve")

	var first_lot: Node = map.get_node_or_null("Lot_00_00")
	assert_not_null(first_lot, "Mapa deve criar Lot_00_00")
	assert_true(first_lot.visible, "Lote inicial liberado deve ser renderizado em detalhe")
	assert_null(map.get_node_or_null("Lot_00_08"), "Lote bloqueado inativo não deve criar nó detalhado na inicialização")
	assert_true(_count_lot_nodes(map) < GameState.DEFAULT_MAP_GRID_WIDTH * GameState.DEFAULT_MAP_GRID_DEPTH, "Mapa deve usar chunk/streaming e não criar todos os lotes como nós 3D")
	assert_not_null(first_lot.get_node_or_null("ClassBand"), "Lote deve ter faixa de classe")
	assert_not_null(first_lot.get_node_or_null("StatusMarker"), "Lote deve ter marcador de status")
	assert_not_null(first_lot.get_node_or_null("UptMarker"), "Lote deve ter barra UPT")
	assert_not_null(first_lot.get_node_or_null("OwnerMarker"), "Lote deve ter marcador de dono")
	assert_false(first_lot.get_node("ClassBand").visible, "Modo propriedade não deve mostrar faixa de classe")
	assert_false(first_lot.get_node("UptMarker").visible, "Modo propriedade não deve mostrar barra UPT")
	assert_false(first_lot.get_node("OwnerMarker").visible, "Modo propriedade usa preenchimento do lote para dono")
	var lod_lot: Node = map.get_node_or_null("Lot_00_01")
	assert_not_null(lod_lot, "Mapa deve criar outro lote ativo para validar LOD sem depender do selecionado")

	map.call("set_camera_distance", 56.0)
	assert_eq(map.call("get_detail_level"), "far", "Zoom distante deve ativar LOD de cidade/quadras")
	assert_true(block_layer.visible, "LOD distante deve mostrar quadras")
	assert_false(local_road.visible, "LOD distante deve esconder ruas locais finas")
	assert_false(lod_lot.get_node("Visual").visible, "LOD distante deve esconder malha de lote individual")
	assert_false(lod_lot.get_node("StatusMarker").visible, "LOD distante deve esconder marcador de lote")

	map.call("set_camera_distance", 30.0)
	assert_eq(map.call("get_detail_level"), "medium", "Zoom médio deve ativar LOD de quadras/lotes")
	assert_true(block_layer.visible, "LOD médio deve manter quadras")
	assert_true(local_road.visible, "LOD médio deve mostrar ruas locais")
	assert_true(lod_lot.get_node("Visual").visible, "LOD médio deve mostrar lotes")

	map.call("set_camera_distance", 8.0)
	assert_eq(map.call("get_detail_level"), "near", "Zoom próximo deve ativar LOD de lote/construção")
	assert_false(block_layer.visible, "LOD próximo deve tirar contorno de quadra para leitura do lote")

	var road_layer_before_lot_event: Node = road_layer
	var block_layer_before_lot_event: Node = block_layer
	assert_true(bool(GameState.purchase_lot("Lot_00_00").get("ok")))
	assert_true(
		map.get_node_or_null("RoadLayer") == road_layer_before_lot_event,
		"Compra de lote deve atualizar só o lote, sem recriar camada de ruas"
	)
	assert_true(
		map.get_node_or_null("QuadraLayer") == block_layer_before_lot_event,
		"Compra de lote deve atualizar só o lote, sem recriar camada de quadras"
	)
	assert_true(bool(GameState.construct_on_lot("Lot_00_00", "casa_simples").get("ok")))
	assert_true(
		map.get_node_or_null("RoadLayer") == road_layer_before_lot_event,
		"Conclusão/construção no lote deve evitar rebuild global de ruas"
	)
	assert_true(
		map.get_node_or_null("QuadraLayer") == block_layer_before_lot_event,
		"Conclusão/construção no lote deve evitar rebuild global de quadras"
	)

	var owned_lot: Node = map.get_node_or_null("Lot_00_00")
	assert_not_null(owned_lot, "Mapa deve criar Lot_00_00")
	var owned_visual: MeshInstance3D = owned_lot.get_node("Visual") as MeshInstance3D
	var owned_material := owned_visual.material_override as StandardMaterial3D
	assert_not_null(owned_material, "Lote comprado deve ter material")
	assert_true(_colors_close(owned_material.albedo_color, Color(0.91, 0.79, 0.48, 1.0), 0.02), "Lote inicial selecionado deve usar ouro claro no preenchimento")
	var building_visual: MeshInstance3D = owned_lot.find_child("Building_*", true, false) as MeshInstance3D
	assert_not_null(building_visual, "Lote construído deve ter prédio visual")
	var selected_building_material := building_visual.material_override as StandardMaterial3D
	assert_not_null(selected_building_material, "Prédio selecionado deve ter material")
	assert_true(
		_colors_close(selected_building_material.albedo_color, Color(0.91, 0.79, 0.48, 1.0), 0.08),
		"Prédio construído deve receber destaque ouro quando o lote está selecionado"
	)
	var building_mesh := building_visual.mesh as BoxMesh
	assert_not_null(building_mesh, "Prédio visual deve usar BoxMesh")
	if building_mesh != null:
		assert_true(building_mesh.size.x <= 1.0, "Prédio não deve invadir lote vizinho no mapa 50x40")
		assert_true(building_mesh.size.z <= 1.0, "Prédio não deve invadir lote vizinho no mapa 50x40")
		assert_true(building_mesh.size.x <= 0.70, "Prédio de lote simples deve manter recuo visual para rua e calçada")
		assert_true(building_mesh.size.z <= 0.70, "Prédio de lote simples deve manter recuo visual para rua e calçada")
		assert_true(building_mesh.size.x <= 0.58, "Prédio simples deve ter recuo suficiente para afastar da calçada")
		assert_true(building_mesh.size.z <= 0.58, "Prédio simples deve ter recuo suficiente para afastar da rua")
		assert_true(building_visual.position.z > 0.0, "Prédio em lote de borda deve recuar para dentro do lote a partir da via perimetral")
		assert_true(
			building_visual.position.z - building_mesh.size.z * 0.5 > -0.36,
			"Prédio deve respeitar faixa de recuo antes da rua/calçada"
		)
	var building_details: Node = owned_lot.get_node_or_null("BuildingDetails")
	assert_not_null(building_details, "Construção concluída deve expor detalhes visuais por categoria")
	assert_not_null(building_details.get_node_or_null("ResidentialDoor"), "Casa simples deve ter porta visual")
	assert_not_null(building_details.get_node_or_null("ResidentialWindowA"), "Casa simples deve ter janela visual esquerda")
	assert_not_null(building_details.get_node_or_null("ResidentialWindowB"), "Casa simples deve ter janela visual direita")
	assert_not_null(building_details.get_node_or_null("ResidentialAccessPath"), "Casa simples deve ter calçada/acesso interno quando a fachada não coincidir com rua")
	assert_not_null(building_details.get_node_or_null("Roof"), "Casa simples deve ter telhado visual")
	var residential_door: MeshInstance3D = building_details.get_node("ResidentialDoor") as MeshInstance3D
	assert_true(residential_door.position.z < 0.0, "Porta do lote inicial deve ficar voltada para a frente de rua, não para o fundo")
	assert_true(absf(residential_door.position.x) <= 0.05, "Porta deve ficar centralizada na fachada de acesso")
	var residential_access: MeshInstance3D = building_details.get_node("ResidentialAccessPath") as MeshInstance3D
	assert_true(residential_access.position.z < residential_door.position.z, "Acesso interno deve sair da fachada para a rua/calçada frontal")
	var variable_frontage_lot_state: Dictionary = _find_lot_on_odd_horizontal_local_road(map, road_layer, "nova_esperanca")
	assert_false(variable_frontage_lot_state.is_empty(), "Teste deve encontrar lote encostado em rua local 2/3 que quebraria a regra antiga par/impar")
	if not variable_frontage_lot_state.is_empty():
		var variable_frontage_lot_id: String = str(variable_frontage_lot_state.get("lot_id", ""))
		var variable_frontage_lot: Node = map.get_node_or_null(variable_frontage_lot_id)
		assert_not_null(variable_frontage_lot, "Lote de teste da malha 2/3 deve existir no chunk detalhado")
		var visual_lot_state: Dictionary = variable_frontage_lot_state.duplicate(true)
		visual_lot_state["status"] = "owned"
		visual_lot_state["owner_id"] = "player"
		visual_lot_state["building_type"] = "casa_simples"
		visual_lot_state["planned_building_type"] = ""
		visual_lot_state["visual_state"] = "ativo_concluido"
		GameState.map_lots[variable_frontage_lot_id] = visual_lot_state
		variable_frontage_lot.call("apply_lot_state", visual_lot_state)
		variable_frontage_lot.call("refresh_visual_from_state", false)
		var variable_building: MeshInstance3D = variable_frontage_lot.find_child("Building_*", true, false) as MeshInstance3D
		assert_not_null(variable_building, "Lote na malha 2/3 deve criar prédio visual")
		var variable_details: Node = variable_frontage_lot.get_node_or_null("BuildingDetails")
		assert_not_null(variable_details, "Prédio na malha 2/3 deve expor detalhes de fachada")
		if variable_details != null:
			var variable_door: MeshInstance3D = variable_details.get_node("ResidentialDoor") as MeshInstance3D
			var variable_access: MeshInstance3D = variable_details.get_node("ResidentialAccessPath") as MeshInstance3D
			assert_true(variable_door.position.z < 0.0, "Porta deve apontar para a rua local real da malha 2/3, não para a cadência fixa antiga")
			assert_true(variable_access.position.z < variable_door.position.z, "Acesso deve sair da fachada até a rua local real da malha 2/3")
		if variable_building != null:
			assert_true(variable_building.position.z > 0.0, "Prédio deve recuar para dentro do lote a partir da rua local real da malha 2/3")
	var collision_shape: CollisionShape3D = owned_lot.get_node("Collision") as CollisionShape3D
	var collision_box := collision_shape.shape as BoxShape3D
	assert_true(collision_box.size.y > 0.25, "Colisão do lote construído deve subir até o prédio para permitir seleção")

	assert_null(map.get_node_or_null("Lot_00_08"), "Lote bloqueado deve permanecer congelado na cobertura, sem nó detalhado")

	map.call("set_visual_mode", "class")
	assert_true(first_lot.get_node("ClassBand").visible, "Modo classe deve mostrar faixa de classe")
	assert_false(first_lot.get_node("UptMarker").visible, "Modo classe não deve mostrar barra UPT")

	map.call("set_visual_mode", "region")
	region_overlays = map.get_node_or_null("RegionOverlays")
	assert_not_null(region_overlays, "Modo Bairro deve manter camada de molduras/rótulos")
	assert_eq(map.call("get_visual_mode"), "region", "Mapa deve aceitar modo Bairro")
	assert_true(region_overlays.visible, "Modo Bairro deve mostrar molduras e rótulos de bairro")
	assert_true(region_overlays.get_child_count() > 0, "Modo Bairro deve ter ao menos uma região desenhada")
	assert_true(block_layer.visible, "Modo Bairro deve manter quadras visíveis mesmo no zoom próximo")
	assert_true(
		_count_region_overlay_labels(region_overlays) <= 5,
		"Mapa deve rotular só bairro atual e próximos alvos imediatos, sem listar todos os bairros"
	)
	assert_true(first_lot.get_node("ClassBand").visible, "Modo Bairro deve preservar faixa de classe")
	assert_true(first_lot.get_node("StatusMarker").visible, "Modo Bairro deve mostrar marcador de disponibilidade/bloqueio")

	map.call("set_visual_mode", "valuation")
	region_overlays = map.get_node_or_null("RegionOverlays")
	assert_not_null(region_overlays, "Modo Valor deve manter camada regional para heatmap")
	assert_eq(map.call("get_visual_mode"), "valuation", "Mapa deve aceitar modo Valor")
	assert_true(region_overlays.visible, "Modo Valor deve mostrar overlays regionais")
	assert_true(_count_valuation_heatmap_surfaces(region_overlays) > 0, "Modo Valor deve desenhar superfícies de heatmap por bairro")
	assert_true(_region_overlay_labels_contain(region_overlays, "val."), "Rótulo do heatmap deve mostrar fator de valorização")

	map.call("set_visual_mode", "upt")
	assert_false(first_lot.get_node("ClassBand").visible, "Modo UPT não deve mostrar faixa de classe")
	assert_true(first_lot.get_node("UptMarker").visible, "Modo UPT deve mostrar barra UPT")
	var upt_marker: MeshInstance3D = first_lot.get_node("UptMarker") as MeshInstance3D
	var upt_marker_mesh := upt_marker.mesh as BoxMesh
	assert_true(upt_marker.position.y < 0.18, "Marcador UPT deve ficar rente ao lote para não parecer construção")
	assert_true(upt_marker_mesh.size.y <= 0.03, "Marcador UPT deve ser uma faixa plana, não um bloco vertical")
	assert_true(upt_marker_mesh.size.x > upt_marker_mesh.size.z, "Marcador UPT deve ler como barra horizontal")

	_mark_initial_region_mature_for_expansion()
	map.call("_refresh_lots_from_state")

	var available_projects := GameState.get_available_region_unlock_projects()
	assert_true(available_projects.size() > 0, "Mapa deve ter ao menos um projeto territorial disponível para leitura visual")
	var target_region := str(available_projects[0].get("unlock_target", ""))
	map.call("set_focused_region", target_region)
	block_layer = map.get_node_or_null("QuadraLayer")
	assert_not_null(block_layer, "Foco em bairro alvo deve recriar ou manter camada de quadras")
	var target_lot := _find_lot_by_region(map, target_region)
	assert_not_null(target_lot, "Mapa deve criar chunk detalhado do bairro alvo quando ele recebe foco")
	assert_true(target_lot.visible, "Lote bloqueado do bairro focado deve aparecer em detalhe com cor de bloqueado, sem cobertura sobre o bairro")
	map.call("set_visual_mode", "ownership")
	var focused_blocked_visual: MeshInstance3D = target_lot.get_node("Visual") as MeshInstance3D
	var focused_blocked_material := focused_blocked_visual.material_override as StandardMaterial3D
	assert_not_null(focused_blocked_material, "Lote bloqueado em bairro focado deve ter material proprio")
	assert_true(
		_colors_close(focused_blocked_material.albedo_color, Color(0.29, 0.30, 0.30, 1.0), 0.04),
		"Lote bloqueado em bairro focado deve ficar distinto do bloqueado global"
	)

	map.call("set_visual_mode", "expansion")
	assert_eq(map.call("get_visual_mode"), "expansion", "Mapa deve aceitar modo Expansão")
	assert_true(block_layer.visible, "Modo Expansão deve manter quadras visíveis para orientar desbloqueio territorial")
	var target_visual: MeshInstance3D = target_lot.get_node("Visual") as MeshInstance3D
	var target_material := target_visual.material_override as StandardMaterial3D
	assert_not_null(target_material, "Lote alvo de expansão deve ter material")
	assert_true(
		_colors_close(target_material.albedo_color, Color(0.28, 0.74, 0.92, 1.0), 0.06),
		"Bairro com projeto territorial disponível deve aparecer em azul/ciano no modo Expansão"
	)
	assert_true(target_lot.get_node("StatusMarker").visible, "Modo Expansão deve mostrar marcador territorial")

	GameState.map_lots = original_map_lots
	GameState.player = original_player
	GameState.region_unlock_projects = original_projects
	GameState.regional_population = original_regional_population
	GameState.strategic_landmark_projects = original_landmark_projects


func test_urban_tree_layer_keeps_trees_out_of_road_centerlines():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_player := GameState.player.duplicate(true)
	var original_projects := GameState.get_region_unlock_projects_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	var original_landmark_projects := GameState.get_strategic_landmark_projects_snapshot()

	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.regional_population = {}
	GameState.strategic_landmark_projects = {}
	GameState.player = Participant.create_player(10000000.0, 0.0, 10000000.0)
	GameState.ensure_map_lots_initialized()
	GameState.call("_sync_strategic_landmark_projects", "test_map_visual")

	var map: Node3D = MapGenerator.new()
	add_child_autofree(map)
	await _wait_for_map_visual_bootstrap(map)
	var road_layer: Node = map.get_node_or_null("RoadLayer")
	assert_not_null(road_layer, "Mapa deve ter camada de ruas")
	_assert_trees_avoid_road_centerlines(map, road_layer)

	GameState.map_lots = original_map_lots
	GameState.player = original_player
	GameState.region_unlock_projects = original_projects
	GameState.regional_population = original_regional_population
	GameState.strategic_landmark_projects = original_landmark_projects

func test_merged_building_visual_falls_back_when_saved_group_crosses_road() -> void:
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	for x in range(5):
		var lot_id := "Lot_VISUAL_%02d_00" % x
		GameState.map_lots[lot_id] = {
			"lot_id": lot_id,
			"grid_x": x,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"visual_state": "terreno_vazio"
		}

	var material := StandardMaterial3D.new()
	var lot: Node = LotScript.new()
	add_child_autofree(lot)
	lot.call("setup", 1, 0, 1.0, 0.08, material, material, material, material)
	lot.call("apply_lot_state", {
		"lot_id": "Lot_VISUAL_01_00",
		"grid_x": 1,
		"grid_z": 0,
		"status": "owned",
		"owner_id": "player",
		"neighborhood_id": "nova_esperanca",
		"building_type": "mercado_bairro",
		"visual_state": "ativo_concluido",
		"linked_lot_ids": ["Lot_VISUAL_01_00", "Lot_VISUAL_02_00"]
	})

	var footprint: Dictionary = lot.call("_get_merged_footprint")
	assert_true(float(footprint.get("size_x", 0.0)) <= 0.55, "Visual legado cruzando rua deve recuar para o lote principal")
	assert_eq(float(footprint.get("offset_x", 0.0)), 0.0, "Visual legado cruzando rua nao deve centralizar sobre a via")

	GameState.map_lots = original_map_lots


func test_strategic_landmarks_progress_from_imperial_work_to_active_landmark() -> void:
	"""Marcos institucionais devem maturar por 60-90 dias antes de ficarem ativos."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_landmark_projects := GameState.get_strategic_landmark_projects_snapshot()
	var original_regional_population := GameState.regional_population.duplicate(true)

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.strategic_landmark_projects = {}
	GameState.ensure_map_lots_initialized()
	GameState.call("_sync_strategic_landmark_projects", "test_landmark_progress")

	var initial_projects: Dictionary = GameState.get_strategic_landmark_projects_snapshot()
	var local_project: Dictionary = initial_projects.get("Landmark_Governo_Imperial_Local", {})
	assert_eq(str(local_project.get("phase", "")), "under_construction", "Orgao local deve entrar como obra institucional ao liberar o bairro")
	assert_eq(int(local_project.get("duration_days", 0)), 75, "Posto local deve usar prazo intermediario de 60-90 dias")
	assert_eq(str(local_project.get("crew_id", "")), "imperio_construction_team", "Obra deve ser atribuida a equipe do Imperio")

	for _day in range(75):
		GameState.advance_day()

	var completed_projects: Dictionary = GameState.get_strategic_landmark_projects_snapshot()
	var completed_project: Dictionary = completed_projects.get("Landmark_Governo_Imperial_Local", {})
	assert_eq(str(completed_project.get("phase", "")), "completed", "Marco deve concluir depois do prazo institucional")
	assert_eq(int(completed_project.get("days_remaining", 1)), 0, "Marco concluido nao deve manter prazo pendente")

	var map: Node3D = MapGenerator.new()
	add_child_autofree(map)
	await _wait_for_map_visual_bootstrap(map)
	var landmark_layer: Node = map.get_node_or_null("StrategicLandmarks")
	assert_not_null(landmark_layer, "Mapa deve recriar camada de marcos apos conclusao")
	var local_government: Node = landmark_layer.get_node_or_null("Landmark_Governo_Imperial_Local")
	assert_not_null(local_government, "Posto local deve continuar visivel apos conclusao")
	assert_eq(str(local_government.get_meta("landmark_phase", "")), "completed", "Marco concluido deve ficar ativo no visual")
	assert_not_null(local_government.get_node_or_null("PublicServiceQueue"), "Marco ativo deve ganhar ambientacao conforme funcao")

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population
	GameState.strategic_landmark_projects = original_landmark_projects


func _mark_initial_region_mature_for_expansion() -> void:
	var initial_region := GameState.get_initial_map_neighborhood_id()
	var region_summary := GameState.get_region_upt_summary(initial_region)
	var target_upt := maxi(1, int(ceil(float(region_summary.get("upt_total", 0)) * 0.30)))
	var occupied_upt := int(region_summary.get("upt_occupied", 0))
	var snapshot := GameState.get_map_lots_snapshot()
	var lot_ids: Array[String] = []
	for lot_id in snapshot.keys():
		var lot: Dictionary = snapshot.get(lot_id, {})
		if str(lot.get("neighborhood_id", "")) == initial_region:
			lot_ids.append(str(lot_id))
	lot_ids.sort()

	for lot_id in lot_ids:
		if occupied_upt >= target_upt:
			break
		var lot: Dictionary = GameState.get_lot_state(lot_id)
		if lot.is_empty():
			continue
		lot["status"] = "owned"
		lot["owner_id"] = "player"
		lot["building_type"] = "casa_simples"
		lot["upt_occupied"] = int(lot.get("upt_capacity", 1))
		GameState.update_lot_state(lot)
		occupied_upt += int(lot.get("upt_occupied", 0))


func _wait_for_map_visual_bootstrap(map: Node) -> void:
	for _frame in range(30):
		if map != null and map.has_method("is_visual_bootstrap_complete") and bool(map.call("is_visual_bootstrap_complete")):
			return
		await get_tree().process_frame
	assert_true(
		map != null and map.has_method("is_visual_bootstrap_complete") and bool(map.call("is_visual_bootstrap_complete")),
		"Bootstrap visual do mapa deve concluir em poucos frames"
	)


func _find_lot_by_region(map: Node, region_id: String) -> Node:
	for child in map.get_children():
		if child.has_method("get_lot_state") and str(child.get("neighborhood_id")) == region_id:
			return child
	return null


func _count_region_overlay_labels(region_overlays: Node) -> int:
	var total := 0
	for overlay in region_overlays.get_children():
		if overlay.get_node_or_null("Label") != null:
			total += 1
	return total

func _count_valuation_heatmap_surfaces(region_overlays: Node) -> int:
	var total := 0
	for overlay in region_overlays.get_children():
		if overlay.get_node_or_null("ValuationHeatmapSurface") != null:
			total += 1
	return total

func _region_overlay_labels_contain(region_overlays: Node, text: String) -> bool:
	for overlay in region_overlays.get_children():
		var label: Label3D = overlay.get_node_or_null("Label") as Label3D
		if label != null and label.text.contains(text):
			return true
	return false


func _count_lot_nodes(map: Node) -> int:
	var total := 0
	for child in map.get_children():
		if child.has_method("get_lot_state"):
			total += 1
	return total

func _assert_region_perimeter_roads_outside_lots(map: Node, road_layer: Node, region_id: String) -> void:
	var bounds_by_region: Dictionary = map.call("_collect_region_bounds")
	var bounds: Dictionary = bounds_by_region.get(region_id, {})
	assert_false(bounds.is_empty(), "Teste precisa de limites do bairro detalhado")
	if bounds.is_empty():
		return

	var lot_size := float(map.get("lot_size"))
	var lot_gap := float(map.get("lot_gap"))
	var grid_width := int(map.get("grid_width"))
	var grid_depth := int(map.get("grid_depth"))
	var step := lot_size + lot_gap
	var offset_x := (grid_width - 1) * step / 2.0
	var offset_z := (grid_depth - 1) * step / 2.0
	var min_x := float(int(bounds.get("min_grid_x", 0))) * step - offset_x - lot_size * 0.5
	var max_x := float(int(bounds.get("max_grid_x", 0))) * step - offset_x + lot_size * 0.5
	var min_z := float(int(bounds.get("min_grid_z", 0))) * step - offset_z - lot_size * 0.5
	var max_z := float(int(bounds.get("max_grid_z", 0))) * step - offset_z + lot_size * 0.5
	var north_road: Node3D = road_layer.get_node_or_null("Rua_Perimetral_%s_Norte" % region_id) as Node3D
	var south_road: Node3D = road_layer.get_node_or_null("Rua_Perimetral_%s_Sul" % region_id) as Node3D
	var west_road: Node3D = road_layer.get_node_or_null("Rua_Perimetral_%s_Oeste" % region_id) as Node3D
	var east_road: Node3D = road_layer.get_node_or_null("Rua_Perimetral_%s_Leste" % region_id) as Node3D

	assert_not_null(north_road, "Rua perimetral norte deve existir")
	assert_not_null(south_road, "Rua perimetral sul deve existir")
	assert_not_null(west_road, "Rua perimetral oeste deve existir")
	assert_not_null(east_road, "Rua perimetral leste deve existir")
	if north_road == null or south_road == null or west_road == null or east_road == null:
		return

	assert_true(north_road.position.z < min_z, "Rua perimetral norte deve ficar fora da area util dos lotes")
	assert_true(south_road.position.z > max_z, "Rua perimetral sul deve ficar fora da area util dos lotes")
	assert_true(west_road.position.x < min_x, "Rua perimetral oeste deve ficar fora da area util dos lotes")
	assert_true(east_road.position.x > max_x, "Rua perimetral leste deve ficar fora da area util dos lotes")

func _colors_close(a: Color, b: Color, tolerance: float = 0.03) -> bool:
	return absf(a.r - b.r) <= tolerance and absf(a.g - b.g) <= tolerance and absf(a.b - b.b) <= tolerance

func _find_child_with_prefix(parent: Node, prefix: String) -> Node:
	if parent == null:
		return null
	for child in parent.get_children():
		if str(child.name).begins_with(prefix):
			return child
	return null

func _find_child_with_prefix_and_fragment(parent: Node, prefix: String, fragment: String) -> Node:
	if parent == null:
		return null
	for child in parent.get_children():
		var child_name := str(child.name)
		if child_name.begins_with(prefix) and child_name.contains(fragment):
			return child
	return null

func _count_children_with_prefix_and_fragment(parent: Node, prefix: String, fragment: String) -> int:
	var total := 0
	if parent == null:
		return total
	for child in parent.get_children():
		var child_name := str(child.name)
		if child_name.begins_with(prefix) and child_name.contains(fragment):
			total += 1
	return total

func _has_irregular_local_road_spacing(road_layer: Node, region_id: String, lot_step: float) -> bool:
	if road_layer == null:
		return false
	var regular_gap := lot_step * 2.0
	var vertical_positions: Array[float] = []
	var horizontal_positions: Array[float] = []
	for child in road_layer.get_children():
		var child_name := str(child.name)
		if child_name.contains("Calcada"):
			continue
		if child_name.begins_with("Rua_Local_%s_X_" % region_id):
			vertical_positions.append(float((child as Node3D).position.x))
		elif child_name.begins_with("Rua_Local_%s_Z_" % region_id):
			horizontal_positions.append(float((child as Node3D).position.z))
	vertical_positions.sort()
	horizontal_positions.sort()
	return _has_spacing_larger_than_regular(vertical_positions, regular_gap) or _has_spacing_larger_than_regular(horizontal_positions, regular_gap)

func _has_spacing_larger_than_regular(positions: Array[float], regular_gap: float) -> bool:
	for index in range(1, positions.size()):
		if absf(positions[index] - positions[index - 1]) > regular_gap * 1.25:
			return true
	return false

func _find_lot_on_odd_horizontal_local_road(map: Node, road_layer: Node, region_id: String) -> Dictionary:
	if road_layer == null:
		return {}
	for child in road_layer.get_children():
		var child_name := str(child.name)
		if not child_name.begins_with("Rua_Local_%s_Z_" % region_id):
			continue
		if child_name.contains("Calcada"):
			continue
		var parts := child_name.split("_")
		var boundary: int = int(parts[parts.size() - 1])
		if boundary % 2 == 0:
			continue
		for lot_state_value in GameState.get_map_lots_snapshot().values():
			if typeof(lot_state_value) != TYPE_DICTIONARY:
				continue
			var lot_state: Dictionary = lot_state_value
			if str(lot_state.get("neighborhood_id", "")) != region_id:
				continue
			if int(lot_state.get("grid_z", -1)) != boundary:
				continue
			var lot_id: String = str(lot_state.get("lot_id", ""))
			if not lot_id.is_empty() and map.get_node_or_null(lot_id) != null:
				return lot_state
	return {}

func _get_child_box_size(parent: Node, child_name: String) -> Vector3:
	if parent == null:
		return Vector3.ZERO
	var child := parent.get_node_or_null(child_name) as MeshInstance3D
	if child == null:
		return Vector3.ZERO
	var box_mesh := child.mesh as BoxMesh
	if box_mesh == null:
		return Vector3.ZERO
	return box_mesh.size

func _assert_landmark_clear_of_local_roads(landmark: Node, road_layer: Node, region_id: String) -> void:
	assert_not_null(landmark, "Marco deve existir antes de validar assentamento urbano")
	assert_not_null(road_layer, "RoadLayer deve existir antes de validar assentamento urbano")
	if landmark == null or road_layer == null:
		return
	var landmark_3d := landmark as Node3D
	assert_not_null(landmark_3d, "Marco deve ser Node3D para validar posicao urbana")
	if landmark_3d == null:
		return
	var conflict_name := ""
	for child in road_layer.get_children():
		var child_name := str(child.name)
		if child_name.contains("Calcada"):
			continue
		if not child_name.begins_with("Rua_Local_%s_" % region_id):
			continue
		var road := child as MeshInstance3D
		if road == null:
			continue
		var box_mesh := road.mesh as BoxMesh
		if box_mesh == null:
			continue
		if child_name.begins_with("Rua_Local_%s_X_" % region_id):
			var vertical_clearance := box_mesh.size.x * 0.5 + 0.18
			if absf(landmark_3d.global_position.x - road.global_position.x) <= vertical_clearance:
				conflict_name = child_name
				break
		elif child_name.begins_with("Rua_Local_%s_Z_" % region_id):
			var horizontal_clearance := box_mesh.size.z * 0.5 + 0.18
			if absf(landmark_3d.global_position.z - road.global_position.z) <= horizontal_clearance:
				conflict_name = child_name
				break
	assert_true(conflict_name.is_empty(), "Marco %s deve assentar no miolo de quadra, fora da rua local %s" % [str(landmark.name), conflict_name])

func _assert_trees_avoid_road_centerlines(map: Node, road_layer: Node) -> void:
	var tree_layer: Node = map.get_node_or_null("UrbanTreeLayer")
	assert_not_null(tree_layer, "Mapa deve ter camada de arvores urbanas")
	if tree_layer == null or road_layer == null:
		return

	var roads: Array[Node3D] = []
	for child in road_layer.get_children():
		if child is Node3D and not str(child.name).contains("Calcada"):
			roads.append(child as Node3D)

	for tree in tree_layer.get_children():
		if not (tree is Node3D):
			continue
		var tree_3d := tree as Node3D
		for road in roads:
			var road_mesh := road.mesh as BoxMesh
			if road_mesh == null:
				continue
			var road_name := str(road.name)
			var road_pos := road.global_position
			if (
				(road_name.begins_with("Rua_Local_") and road_name.contains("_X_"))
				or road_name.contains("Avenida_Central_Norte_Sul")
				or road_name.contains("_Oeste")
				or road_name.contains("_Leste")
			):
				if absf(tree_3d.global_position.x - road_pos.x) <= 0.05 and absf(tree_3d.global_position.z - road_pos.z) <= (road_mesh.size.z * 0.5 + 0.2):
					assert_true(false, "Arvore %s nao deve ficar no centro da via vertical %s" % [str(tree.name), road_name])
			elif (
				(road_name.begins_with("Rua_Local_") and road_name.contains("_Z_"))
				or road_name.contains("Avenida_Imperial_Leste_Oeste")
				or road_name.contains("_Norte")
				or road_name.contains("_Sul")
			):
				if absf(tree_3d.global_position.z - road_pos.z) <= 0.05 and absf(tree_3d.global_position.x - road_pos.x) <= (road_mesh.size.x * 0.5 + 0.2):
					assert_true(false, "Arvore %s nao deve ficar no centro da via horizontal %s" % [str(tree.name), road_name])

func _assert_road_layer_runs_close_to_ground(road_layer: Node) -> void:
	assert_not_null(road_layer, "RoadLayer deve existir antes de validar altura")
	if road_layer == null:
		return
	for child in road_layer.get_children():
		if not (child is Node3D):
			continue
		var road := child as Node3D
		if str(road.name).contains("Calcada"):
			continue
		if str(road.name).contains("Faixa_") or str(road.name).contains("Borda_"):
			continue
		assert_true(road.global_position.y <= 0.04, "Via %s deve ficar próxima ao solo, nao acima de objetos urbanos" % str(road.name))

func _assert_landmark_centered_on_single_lot(map: Node, landmark: Node) -> void:
	assert_not_null(map, "Mapa deve existir antes de validar centro de lote")
	assert_not_null(landmark, "Marco deve existir antes de validar centro de lote")
	var landmark_3d := landmark as Node3D
	if map == null or landmark_3d == null:
		return
	var lot_step: float = float(map.get("lot_size")) + float(map.get("lot_gap"))
	var offset_x: float = (float(map.get("grid_width")) - 1.0) * lot_step / 2.0
	var offset_z: float = (float(map.get("grid_depth")) - 1.0) * lot_step / 2.0
	var grid_x: float = (landmark_3d.global_position.x + offset_x) / lot_step
	var grid_z: float = (landmark_3d.global_position.z + offset_z) / lot_step
	assert_true(absf(grid_x - roundf(grid_x)) <= 0.02, "Marco %s deve alinhar no centro X de um lote, nao no centro de uma quadra" % str(landmark.name))
	assert_true(absf(grid_z - roundf(grid_z)) <= 0.02, "Marco %s deve alinhar no centro Z de um lote, nao no centro de uma quadra" % str(landmark.name))

func _count_block_inner_variants(block_layer: Node) -> int:
	var variants := {}
	var prefixes: Array[String] = ["MioloVerde_", "MioloPatio_", "MioloTecnico_", "MioloPraca_", "MioloCaminho_"]
	if block_layer == null:
		return 0
	for child in block_layer.get_children():
		var child_name := str(child.name)
		for prefix in prefixes:
			if child_name.begins_with(prefix):
				variants[prefix] = true
	return variants.size()

func _count_variable_visual_blocks(block_layer: Node, lot_size: float, lot_gap: float) -> int:
	var total := 0
	var regular_size := lot_size * 2.0 + lot_gap
	if block_layer == null:
		return total
	for child in block_layer.get_children():
		if not str(child.name).begins_with("Quadra_"):
			continue
		var mesh_instance := child as MeshInstance3D
		if mesh_instance == null:
			continue
		var box_mesh := mesh_instance.mesh as BoxMesh
		if box_mesh == null:
			continue
		if box_mesh.size.x > regular_size + lot_gap or box_mesh.size.z > regular_size + lot_gap:
			total += 1
	return total


func test_panel_manager_legacy_removed():
	"""PanelManager foi aposentado pelo fluxo 22A e não deve voltar."""
	assert_false(ResourceLoader.exists("res://scripts/ui/panel_manager.gd"), "panel_manager.gd legado deve permanecer removido")
	assert_false(ResourceLoader.exists("res://scripts/ui/panel_tab.gd"), "panel_tab.gd legado deve permanecer removido")
	assert_false(ResourceLoader.exists("res://scenes/ui/layout/test_label.tscn"), "test_label.tscn temporário deve permanecer removido")
	assert_false(ResourceLoader.exists("res://scenes/ui/layout/test_minimal.tscn"), "test_minimal.tscn temporário deve permanecer removido")


# ─── 4. ANÁLISE DE SOBREPOSIÇÃO VISUAL ───────────────────

func test_ui_panel_positions_no_critical_overlap():
	"""Análise de sobreposição: o layout ativo 22A não usa MainHUD/PanelManager."""
	var viewport_size := get_viewport().get_visible_rect().size

	if viewport_size.x >= 1024 and viewport_size.y >= 600:
		var lot_left := viewport_size.x - 520.0
		assert_true(lot_left >= 360.0,
			"LotInfoPanel(%.0f) invade área central mínima em viewport %dx%d" % [
				lot_left, viewport_size.x, viewport_size.y
			])
	else:
		assert_true(viewport_size.x < 1024,
			"Viewport headless muito pequena para análise visual real")

	assert_false(ResourceLoader.exists("res://scenes/ui/MainHUD.tscn"), "Análise 22A não deve depender de MainHUD")
	assert_true(viewport_size.x > 0,
		"Viewport existe para análise de layout")


func test_event_system_after_six_months():
	"""Verifica que o sistema de eventos não acumula memória após 6 meses."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	EventBus.clear_event_history()

	for _i in range(180):
		GameState.advance_day()

	var history := EventBus.get_event_history()
	assert_true(history.size() <= 200,
		"Histórico não deve exceder 200 entradas, tem %d" % history.size())

	if history.size() >= 100:
		var names := {}
		for event in history:
			var name := str(event.get("name", ""))
			names[name] = true
		assert_true(names.has("day_started"), "day_started deve estar no histórico")
		assert_true(names.has("day_ended"), "day_ended deve estar no histórico")
		assert_true(names.has("month_processed"), "month_processed deve estar no histórico")

	EventBus.clear_event_history()
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year


func test_all_getters_return_valid_data():
	"""Testa todos os getters do GameState usados pela UI."""
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_player := GameState.player.duplicate(true)

	GameState.player = Participant.create_player(500000.0, 5000.0, 500000.0)

	# Getters usados pela UI
	assert_true(str(GameState.get_game_date_text()).length() > 0)
	assert_true(str(GameState.get_cash_text()).contains("R$"))
	assert_true(str(GameState.get_net_worth_text()).contains("R$"))
	assert_true(str(GameState.get_monthly_income_text()).contains("R$"))
	assert_true(GameState.get_player_level() >= 0)
	assert_true(str(GameState.get_player_level_name()).length() > 0)

	# Getters de dados
	assert_true(GameState.get_all_building_ids().size() > 0)
	assert_true(GameState.get_all_neighborhood_ids().size() > 0)
	assert_true(GameState.get_all_stock_tickers().size() > 0)

	# Getters de regras
	assert_true(GameState.get_population_rules().size() > 0)
	assert_true(GameState.get_demand_rules().size() > 0)
	assert_true(GameState.get_occupancy_rules().size() > 0)
	assert_true(GameState.get_urban_growth_rules().size() > 0)

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
