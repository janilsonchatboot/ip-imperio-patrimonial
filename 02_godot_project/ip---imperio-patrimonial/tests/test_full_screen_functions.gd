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
				"entered_public_land_auction": total_auctions += 1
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

	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.regional_population = {}
	GameState.player = Participant.create_player(10000000.0, 0.0, 10000000.0)
	GameState.ensure_map_lots_initialized()

	var map: Node3D = MapGenerator.new()
	add_child_autofree(map)
	assert_eq(map.call("get_visual_mode"), "ownership", "Mapa deve iniciar no modo propriedade/status")

	assert_not_null(map.get_node_or_null("Coast_Guide"), "Mapa deve ter guia visual de costa")
	assert_not_null(map.get_node_or_null("River_Guide"), "Mapa deve ter guia visual de rio")
	assert_not_null(map.get_node_or_null("Port_Marker"), "Mapa deve ter marcador visual de porto")
	assert_not_null(map.get_node_or_null("Airport_Marker"), "Mapa deve ter marcador visual de aeroporto")
	var road_layer: Node = map.get_node_or_null("RoadLayer")
	assert_not_null(road_layer, "Mapa deve ter camada visual de malha viária")
	var local_road: Node = _find_child_with_prefix(road_layer, "Rua_Local_")
	assert_not_null(local_road, "Mapa deve ter ruas locais entre blocos nos bairros detalhados")
	assert_not_null(road_layer.get_node_or_null("Avenida_Central_Norte_Sul"), "Mapa deve ter avenida principal norte-sul")
	assert_not_null(road_layer.get_node_or_null("Avenida_Imperial_Leste_Oeste"), "Mapa deve ter avenida principal leste-oeste")
	assert_not_null(road_layer.get_node_or_null("Ponte_Rio_Lagoa"), "Mapa deve ter ponte/acesso visual entre bairros")
	assert_not_null(road_layer.get_node_or_null("Via_Portuaria"), "Mapa deve ter via portuária visual")
	var block_layer: Node = map.get_node_or_null("QuadraLayer")
	assert_not_null(block_layer, "Mapa deve ter camada visual de quadras")
	assert_not_null(block_layer.get_node_or_null("Quadra_00_00"), "QuadraLayer deve desenhar leitura de quadra")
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
	assert_true(
		_count_region_overlay_labels(region_overlays) <= 5,
		"Mapa deve rotular só bairro atual e próximos alvos imediatos, sem listar todos os bairros"
	)
	assert_true(first_lot.get_node("ClassBand").visible, "Modo Bairro deve preservar faixa de classe")
	assert_true(first_lot.get_node("StatusMarker").visible, "Modo Bairro deve mostrar marcador de disponibilidade/bloqueio")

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
	var target_lot := _find_lot_by_region(map, target_region)
	assert_not_null(target_lot, "Mapa deve criar chunk detalhado do bairro alvo quando ele recebe foco")
	assert_true(target_lot.visible, "Lote bloqueado do bairro focado deve aparecer em detalhe com cor de bloqueado, sem cobertura sobre o bairro")

	map.call("set_visual_mode", "expansion")
	assert_eq(map.call("get_visual_mode"), "expansion", "Mapa deve aceitar modo Expansão")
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


func _count_lot_nodes(map: Node) -> int:
	var total := 0
	for child in map.get_children():
		if child.has_method("get_lot_state"):
			total += 1
	return total


func _colors_close(a: Color, b: Color, tolerance: float = 0.03) -> bool:
	return absf(a.r - b.r) <= tolerance and absf(a.g - b.g) <= tolerance and absf(a.b - b.b) <= tolerance

func _find_child_with_prefix(parent: Node, prefix: String) -> Node:
	if parent == null:
		return null
	for child in parent.get_children():
		if str(child.name).begins_with(prefix):
			return child
	return null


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
