## Testes do Módulo 22A — UIManager, PanelRegistry e docks.

extends GutTest

const PanelRegistry := preload("res://scripts/ui/core/panel_registry.gd")
const MainScene: PackedScene = preload("res://scenes/main/Main.tscn")
const LeftDockScene: PackedScene = preload("res://scenes/ui/layout/left_dock.tscn")
const RightDockScene: PackedScene = preload("res://scenes/ui/layout/right_dock.tscn")
const ToastLayerScene: PackedScene = preload("res://scenes/ui/layout/toast_layer.tscn")
const TopBarScene: PackedScene = preload("res://scenes/ui/layout/top_bar.tscn")
const BottomStatusBarScene: PackedScene = preload("res://scenes/ui/layout/bottom_status_bar.tscn")
const MapModeSelectorScene: PackedScene = preload("res://scenes/ui/layout/map_mode_selector.tscn")
const DashboardPanel := preload("res://scripts/ui/dashboard_panel.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")

var _ui_root: CanvasLayer = null
var _left_dock: Control = null
var _right_dock: Control = null
var _top_bar: Control = null
var _bottom_bar: Control = null
var _toast_layer: CanvasLayer = null
var _modal_layer: CanvasLayer = null
var _saved_current_day: int = -1
var _saved_current_month: int = 1
var _saved_current_year: int = 1
var _saved_current_hour: int = 8
var _saved_current_minute: int = 0
var _saved_current_second: int = 0
var _saved_autosave_enabled: bool = true
var _saved_realtime_clock_enabled: bool = true

func before_each() -> void:
	_snapshot_game_clock()
	GameState.realtime_clock_enabled = false
	_reset_ui_manager()

	_ui_root = CanvasLayer.new()
	add_child_autofree(_ui_root)

	_top_bar = Control.new()
	_top_bar.name = "TopBar"
	_ui_root.add_child(_top_bar)

	_left_dock = LeftDockScene.instantiate()
	_ui_root.add_child(_left_dock)

	_right_dock = RightDockScene.instantiate()
	_ui_root.add_child(_right_dock)

	_bottom_bar = Control.new()
	_bottom_bar.name = "BottomStatusBar"
	_ui_root.add_child(_bottom_bar)

	_toast_layer = CanvasLayer.new()
	_modal_layer = CanvasLayer.new()
	add_child_autofree(_toast_layer)
	add_child_autofree(_modal_layer)

	await get_tree().process_frame

	UIManager.set_layout_references(
		_top_bar,
		_left_dock,
		_right_dock,
		_bottom_bar,
		_toast_layer,
		_modal_layer
	)

func after_each() -> void:
	_restore_game_clock()
	_reset_ui_manager()

func test_panel_registry_registered_scenes_exist() -> void:
	for panel_id: String in PanelRegistry.PANELS.keys():
		var panel_data: Dictionary = PanelRegistry.get_panel(panel_id)
		var scene_path: String = str(panel_data.get("scene", ""))
		if scene_path.is_empty():
			continue

		assert_true(ResourceLoader.exists(scene_path), "Cena registrada deve existir: %s" % scene_path)
		var packed: PackedScene = load(scene_path) as PackedScene
		assert_not_null(packed, "Cena registrada deve carregar: %s" % panel_id)
		var instance: Node = packed.instantiate()
		add_child_autofree(instance)
		assert_true(instance is Control, "Cena registrada deve instanciar Control: %s" % panel_id)
		assert_not_null(instance.get_script(), "Cena registrada deve ter script no nó raiz: %s" % panel_id)

func test_ui_manager_opens_left_panel_through_left_dock() -> void:
	UIManager.open_left_panel("dashboard")
	await get_tree().process_frame

	assert_eq(UIManager.get_active_panel_in_dock("left"), "dashboard", "Dashboard deve abrir no dock esquerdo")
	assert_eq(_left_dock.call("get_current_panel_id"), "dashboard", "LeftDock deve marcar a aba Resumo como ativa")

	var left_container: Node = _left_dock.get_node("PanelContainer")
	assert_eq(left_container.get_child_count(), 1, "LeftDock deve receber exatamente o Dashboard")
	assert_true(left_container.get_child(0) is DashboardPanel, "Painel instanciado deve ser DashboardPanel")

func test_dashboard_panel_is_registered_and_opens_on_left_dock() -> void:
	assert_true(PanelRegistry.is_registered("dashboard"), "Dashboard deve estar registrado no PanelRegistry")

	UIManager.open_left_panel("dashboard")
	await get_tree().process_frame

	assert_eq(UIManager.get_active_panel_in_dock("left"), "dashboard", "Dashboard deve abrir no LeftDock pelo UIManager")
	assert_eq(_left_dock.call("get_current_panel_id"), "dashboard", "LeftDock deve ativar a aba Resumo")

	var panel_container: Node = _left_dock.get_node("PanelContainer")
	assert_eq(panel_container.get_child_count(), 1, "Dashboard deve ocupar o container do dock esquerdo")
	assert_true(panel_container.get_child(0) is DashboardPanel, "Painel instanciado deve ser DashboardPanel")

func test_ui_manager_opens_right_panel_through_right_dock() -> void:
	UIManager.open_right_panel("gazeta")
	await get_tree().process_frame

	assert_eq(UIManager.get_active_panel_in_dock("right"), "gazeta", "UIManager deve registrar o painel ativo no dock direito")
	assert_eq(_right_dock.call("get_current_panel_id"), "gazeta", "RightDock deve marcar a aba ativa")

	var panel_container: Node = _right_dock.get_node("PanelContainer")
	assert_eq(panel_container.get_child_count(), 1, "RightDock deve receber exatamente um painel")
	assert_true(panel_container.get_child(0) is Control, "Painel instanciado deve ser Control")

func test_ui_manager_reuses_global_auction_detail_popup() -> void:
	var original_auctions := GameState.get_auctions_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	GameState.map_lots = {
		"Lot_UI_A": {
			"lot_id": "Lot_UI_A",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"zone": "oeste",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0,
			"price": 32000.0
		},
		"Lot_UI_B": {
			"lot_id": "Lot_UI_B",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"zone": "oeste",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0,
			"price": 33000.0
		}
	}
	GameState.auctions = {
		"auction_ui_a": {
			"id": "auction_ui_a",
			"type": "public_land",
			"status": "active",
			"lot_id": "Lot_UI_A",
			"minimum_bid": 22400.0,
			"current_bid": 0.0,
			"minimum_increment": 1.0,
			"days_remaining": 1,
			"duration_days": 1,
			"appraisal_value": 32000.0,
			"highest_bidder_id": "",
			"bids": []
		},
		"auction_ui_b": {
			"id": "auction_ui_b",
			"type": "public_land",
			"status": "active",
			"lot_id": "Lot_UI_B",
			"minimum_bid": 23100.0,
			"current_bid": 0.0,
			"minimum_increment": 1.0,
			"days_remaining": 1,
			"duration_days": 1,
			"appraisal_value": 33000.0,
			"highest_bidder_id": "",
			"bids": []
		}
	}

	UIManager.open_auction_detail("auction_ui_a")
	await get_tree().process_frame
	var first_dialog: Window = UIManager.get("_auction_detail_dialog")
	assert_not_null(first_dialog, "UIManager deve criar o popup global de detalhe do leilão")

	UIManager.open_auction_detail("auction_ui_b")
	await get_tree().process_frame
	var second_dialog: Window = UIManager.get("_auction_detail_dialog")

	assert_eq(second_dialog, first_dialog, "Botões diferentes devem reutilizar o mesmo popup global")
	assert_true(str(second_dialog.title).contains("Detalhes do leilao"), "Popup global deve exibir detalhes do leilão")

	GameState.auctions = original_auctions
	GameState.map_lots = original_map_lots

func test_right_dock_opens_all_strategic_backend_panels() -> void:
	var expected_panels: Array[String] = [
		"lot_info",
		"bills",
		"financial_stmt",
		"portfolio",
		"venture_returns",
		"region_info",
		"gazeta",
		"npc_panel",
		"auctions",
		"bank",
		"professionals",
		"governance",
	]

	for panel_id: String in expected_panels:
		UIManager.open_right_panel(panel_id)
		await get_tree().process_frame

		assert_eq(UIManager.get_active_panel_in_dock("right"), panel_id, "RightDock deve abrir %s" % panel_id)
		assert_eq(_right_dock.call("get_current_panel_id"), panel_id, "RightDock deve ativar aba %s" % panel_id)

		var panel_container: Node = _right_dock.get_node("PanelContainer")
		var visible_panels := 0
		for child: Node in panel_container.get_children():
			if child is Control and (child as Control).visible:
				visible_panels += 1
		assert_eq(visible_panels, 1, "RightDock deve manter um painel visivel por vez")
		assert_true(panel_container.get_child(panel_container.get_child_count() - 1) is Control, "Painel %s deve instanciar Control" % panel_id)

func test_drawers_collapse_without_destroying_active_content() -> void:
	UIManager.open_left_panel("dashboard")
	UIManager.open_right_panel("lot_info")
	await get_tree().process_frame

	var left_container: Node = _left_dock.get_node("PanelContainer")
	var right_container: Node = _right_dock.get_node("PanelContainer")
	assert_eq(left_container.get_child_count(), 1, "LeftDock deve ter Dashboard antes de recolher")
	assert_eq(right_container.get_child_count(), 1, "RightDock deve ter conteúdo antes de recolher")

	_left_dock.call("collapse_drawer")
	_right_dock.call("collapse_drawer")
	await get_tree().process_frame

	assert_true(bool(_left_dock.get("is_left_drawer_collapsed")), "LeftDock deve marcar estado recolhido")
	assert_true(bool(_right_dock.get("is_right_drawer_collapsed")), "RightDock deve marcar estado recolhido")
	assert_eq(left_container.get_child_count(), 1, "Recolher LeftDock não deve destruir Dashboard")
	assert_eq(right_container.get_child_count(), 1, "Recolher RightDock não deve destruir conteúdo")
	assert_false(left_container.visible, "Conteúdo esquerdo deve ficar oculto")
	assert_false(right_container.visible, "Conteúdo direito deve ficar oculto")
	assert_false(_left_dock.get_node("Background").visible, "LeftDock recolhido não deve desenhar película lateral")
	assert_false(_right_dock.get_node("Background").visible, "RightDock recolhido não deve desenhar película lateral")

	UIManager.open_right_panel("lot_info")
	await get_tree().process_frame

	assert_false(bool(_right_dock.get("is_right_drawer_collapsed")), "Abrir painel ativo deve expandir RightDock")
	assert_true(right_container.visible, "Conteúdo direito deve voltar a ficar visível")
	assert_true(_right_dock.get_node("Background").visible, "RightDock expandido deve redesenhar fundo do painel")

func test_open_lot_panel_uses_registry_instance_without_panel_manager_bridge() -> void:
	var lot: Node = _create_test_lot()
	add_child_autofree(lot)

	UIManager.open_lot_panel(lot)
	await get_tree().process_frame

	assert_eq(UIManager.get_active_panel_in_dock("right"), "lot_info", "Lote selecionado deve abrir lot_info no RightDock")
	assert_eq(_right_dock.call("get_current_panel_id"), "lot_info", "RightDock deve ativar a aba de lote")

	var panel_container: Node = _right_dock.get_node("PanelContainer")
	assert_eq(panel_container.get_child_count(), 1, "LotInfoPanel deve ser instanciado pelo UIManager")

	var panel: Node = panel_container.get_child(0)
	var selected_lot: Node = panel.get("selected_lot")
	assert_eq(selected_lot.get_instance_id(), lot.get_instance_id(), "LotInfoPanel deve receber o lote selecionado")
	assert_null(panel.get("panel_manager_ref"), "LotInfoPanel não deve depender de PanelManager no fluxo 22A")

	var identity_header: Label = panel.find_child("SectionIdentityLabel", true, false) as Label
	var situation_header: Label = panel.find_child("SectionSituationLabel", true, false) as Label
	var vocation_header: Label = panel.find_child("SectionVocationLabel", true, false) as Label
	var actions_header: Label = panel.find_child("SectionActionsLabel", true, false) as Label
	var action_hint_label: Label = panel.find_child("ActionHintLabel", true, false) as Label
	assert_not_null(identity_header, "LotInfoPanel deve separar bloco de identificação")
	assert_not_null(situation_header, "LotInfoPanel deve separar bloco de situação")
	assert_not_null(vocation_header, "LotInfoPanel deve separar bloco de vocação")
	assert_not_null(actions_header, "LotInfoPanel deve separar bloco de ações")
	assert_not_null(action_hint_label, "LotInfoPanel deve orientar ação sugerida")
	assert_true(action_hint_label.text.begins_with("Ação sugerida:"), "Ação sugerida deve ficar legível no painel de lote")

func test_main_scene_runtime_uses_new_ui_without_legacy_panel_manager() -> void:
	var main: Node = MainScene.instantiate()
	add_child_autofree(main)
	assert_not_null(main.get_node_or_null("StartupLoadingLayer"), "Main deve mostrar imagem de carregamento antes do bootstrap visual")
	var city_preview := main.get_node_or_null("StartupLoadingLayer/StartupLoadingOverlay/CityPreview") as TextureRect
	assert_not_null(city_preview, "Tela de carregamento deve carregar imagem por recurso Godot")
	assert_not_null(city_preview.texture, "Imagem de carregamento deve ter textura importada")
	await _wait_for_main_startup_bootstrap(main)

	assert_not_null(main.get_node_or_null("NewUI"), "Main deve criar a camada NewUI")
	assert_null(main.get_node_or_null("StartupLoadingLayer"), "Tela de carregamento deve sair quando o mapa assumir")
	assert_null(main.get_node_or_null("UI/PanelManager"), "Main não deve instanciar PanelManager legado")
	assert_null(main.get_node_or_null("UI/MainHUD"), "Main não deve instanciar MainHUD legado")

	var new_ui: Node = main.get_node("NewUI")
	assert_not_null(new_ui.get_node_or_null("LeftDock"), "NewUI deve conter LeftDock")
	assert_not_null(new_ui.get_node_or_null("RightDock"), "NewUI deve conter RightDock")
	assert_not_null(new_ui.get_node_or_null("MapModeSelector"), "NewUI deve conter seletor de modo do mapa")
	assert_null(new_ui.get_node_or_null("MapLegend"), "Main não deve exibir legenda fixa do mapa sem correspondência visual clara")
	assert_not_null(main.get_node_or_null("ToastLayer"), "Main deve conter ToastLayer oficial")
	assert_not_null(UIManager.get("_toast_layer"), "UIManager deve receber referência do ToastLayer")
	assert_null(NotificationManager.get_node_or_null("NotificationToastLayer"), "NotificationManager não deve criar camada toast paralela")
	assert_eq(UIManager.get_active_panel_in_dock("left"), "dashboard", "Main deve abrir o dashboard no painel esquerdo como primeira leitura operacional")

	var map: Node = main.get_node_or_null("Map")
	var selector: Control = new_ui.get_node("MapModeSelector") as Control
	assert_not_null(map, "Main deve criar o mapa")
	assert_eq(map.call("get_visual_mode"), "ownership", "Mapa deve iniciar em Propriedade")
	assert_null(selector.find_child("ExpansionButton", true, false), "Barra principal não deve expor Expansão como filtro técnico pesado")

	var valuation_button: Button = selector.find_child("ValuationButton", true, false) as Button
	assert_not_null(valuation_button, "Seletor deve expor botão Valor")
	valuation_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_eq(map.call("get_visual_mode"), "valuation", "Botão Valor deve mudar mapa para heatmap de valorização")

	var activity_button: Button = selector.find_child("ActivityButton", true, false) as Button
	assert_not_null(activity_button, "Seletor deve expor botão Obras")
	activity_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_eq(map.call("get_visual_mode"), "activity", "Botão Obras deve mudar modo visual do mapa")

func test_main_scene_map_navigation_changes_camera_state() -> void:
	var main: Node = MainScene.instantiate()
	add_child_autofree(main)
	await _wait_for_main_startup_bootstrap(main)

	assert_true(main.has_method("get_map_navigation_state"), "Main deve expor estado de navegação do mapa")
	assert_true(main.has_method("pan_map_navigation"), "Main deve permitir pan programático do mapa")
	assert_true(main.has_method("zoom_map_navigation"), "Main deve permitir zoom programático do mapa")
	assert_true(main.has_method("rotate_map_navigation"), "Main deve permitir rotação programática do mapa")
	assert_true(main.has_method("focus_map_on_selected_lot"), "Main deve permitir foco no lote selecionado")
	assert_true(main.has_method("focus_map_on_region"), "Main deve permitir foco programático em bairro")

	var initial_state: Dictionary = main.call("get_map_navigation_state")
	var initial_focus: Vector3 = initial_state.get("focus")
	var initial_distance := float(initial_state.get("distance"))
	var initial_yaw := float(initial_state.get("yaw"))
	assert_eq(str(initial_state.get("mode", "")), "strategic", "Mapa deve iniciar em navegação estratégica")

	main.call("pan_map_navigation", Vector2(80.0, -40.0))
	var panned_state: Dictionary = main.call("get_map_navigation_state")
	assert_ne(panned_state.get("focus"), initial_focus, "Pan deve mudar o foco da câmera no mapa")

	main.call("zoom_map_navigation", -5.0)
	var zoomed_state: Dictionary = main.call("get_map_navigation_state")
	assert_true(float(zoomed_state.get("distance")) < initial_distance, "Zoom in deve reduzir distância da câmera")
	main.call("zoom_map_navigation", -100.0)
	var close_zoom_state: Dictionary = main.call("get_map_navigation_state")
	assert_true(float(close_zoom_state.get("distance")) <= 5.0, "Zoom máximo deve permitir inspecionar lote/construção de perto")
	assert_eq(str(close_zoom_state.get("mode", "")), "street_inspection", "Zoom máximo deve entrar no modo de inspeção próxima")
	assert_true(abs(rad_to_deg(float(close_zoom_state.get("pitch"))) - -14.0) < 0.5, "Inspeção próxima deve baixar a câmera para leitura de rua")

	main.call("rotate_map_navigation", 0.25)
	var rotated_state: Dictionary = main.call("get_map_navigation_state")
	assert_true(abs(float(rotated_state.get("yaw")) - initial_yaw) > 0.01, "Rotação deve alterar yaw da câmera")

	var map: Node = main.get_node_or_null("Map")
	assert_not_null(map, "Main deve criar mapa para foco em lote")
	var lot: Node = map.get_node_or_null("Lot_00_00")
	assert_not_null(lot, "Mapa deve criar lote inicial")
	map.call("select_lot", lot)
	await get_tree().process_frame
	main.call("focus_map_on_selected_lot")
	var focused_state: Dictionary = main.call("get_map_navigation_state")
	var focused_position: Vector3 = focused_state.get("focus")
	assert_true(focused_position.distance_to(lot.global_position) < 0.1, "Foco deve centralizar o lote selecionado")
	assert_eq(str(focused_state.get("mode", "")), "street_inspection", "Foco em lote deve entrar em inspeção próxima")

	var region_id := str(lot.call("get_lot_state").get("neighborhood_id", ""))
	var region_focused := bool(main.call("focus_map_on_region", region_id))
	var region_state: Dictionary = main.call("get_map_navigation_state")
	var region_focus: Vector3 = region_state.get("focus")
	var region_center: Vector3 = map.call("get_region_center", region_id)
	assert_true(region_focused, "Foco em bairro existente deve retornar true")
	assert_eq(map.call("get_visual_mode"), "region", "Foco em bairro deve ativar modo visual Região")
	assert_true(region_focus.distance_to(region_center) < 0.1, "Foco em bairro deve centralizar o bairro no mapa")
	assert_eq(str(region_state.get("mode", "")), "neighborhood_inspection", "Foco em bairro deve entrar em inspeção de bairro")
	assert_almost_eq(float(region_state.get("distance", 0.0)), 16.0, 0.01, "Inspeção de bairro deve usar distância própria")

func test_dashboard_reflects_backend_modules_in_metrics() -> void:
	var dashboard := DashboardPanel.new()
	add_child_autofree(dashboard)
	await get_tree().process_frame

	var metric_labels: Dictionary = dashboard.get("_metric_labels")
	assert_has(metric_labels, "Caixa", "Dashboard deve refletir caixa do backend")
	assert_has(metric_labels, "Divida ativa", "Dashboard deve refletir bancos/credito")
	assert_has(metric_labels, "Profissionais", "Dashboard deve refletir profissionais")
	assert_has(metric_labels, "Estado legal", "Dashboard deve refletir governanca")
	assert_has(metric_labels, "Leiloes ativos", "Dashboard deve refletir leiloes")
	assert_has(metric_labels, "NPCs ativos", "Dashboard deve refletir concorrentes")
	assert_has(metric_labels, "Regioes monitoradas", "Dashboard deve refletir cidade/demanda")
	assert_has(metric_labels, "Bairros liberados", "Dashboard deve mostrar progresso de bairros carregados no gameplay")
	assert_has(metric_labels, "Gazeta", "Dashboard deve refletir jornal/eventos")
	assert_has(metric_labels, "Status contas", "Dashboard deve diferenciar dado neutro de alerta")
	assert_has(metric_labels, "Ação sugerida", "Dashboard deve orientar próximo passo do jogador")
	var region_progress_label: Label = metric_labels["Bairros liberados"] as Label
	assert_not_null(region_progress_label, "Métrica de bairros liberados deve ser um Label")
	assert_true(region_progress_label.text.contains("/"), "Bairros liberados deve usar formato progresso, como 01/22")

func test_dashboard_summary_time_tracks_game_clock_events() -> void:
	GameState.current_day = 23
	GameState.current_month = 4
	GameState.current_year = 5
	GameState.current_hour = 0
	GameState.current_minute = 39
	GameState.current_second = 0

	var dashboard := DashboardPanel.new()
	add_child_autofree(dashboard)
	await get_tree().process_frame

	var summary_label: Label = dashboard.get("_summary_label") as Label
	assert_not_null(summary_label, "Dashboard deve expor linha de resumo")
	assert_true(summary_label.text.contains("00:39"), "Resumo deve iniciar com o horário atual do jogo")

	GameState.current_hour = 4
	GameState.current_minute = 34
	EventBus.emit(EventCatalog.TIME_ADVANCED, {
		"date": GameState.get_game_date_text(),
		"time": GameState.get_game_time_text(),
		"day": GameState.current_day,
		"month": GameState.current_month,
		"year": GameState.current_year,
		"hour": GameState.current_hour,
		"minute": GameState.current_minute,
		"second": GameState.current_second,
	})
	await get_tree().process_frame

	assert_true(summary_label.text.contains("04:34"), "Dashboard aberto deve acompanhar o relógio do jogo")
	assert_false(summary_label.text.contains("00:39"), "Dashboard não deve manter horário antigo no resumo")

func test_top_bar_exposes_core_day_cycle_control() -> void:
	_snapshot_game_clock()
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.current_hour = 8
	GameState.current_minute = 0
	GameState.current_second = 0
	GameState.autosave_enabled = false
	GameState.realtime_clock_enabled = false

	var top_bar: Control = TopBarScene.instantiate()
	add_child_autofree(top_bar)
	await get_tree().process_frame

	var advance_button: Button = top_bar.get_node_or_null("AdvanceDayButton") as Button
	var cash_label: Label = top_bar.get_node_or_null("CashValue") as Label
	var net_worth_label: Label = top_bar.get_node_or_null("NetWorthValue") as Label
	var income_label: Label = top_bar.get_node_or_null("IncomeValue") as Label
	var assets_label: Label = top_bar.get_node_or_null("ReputationValue") as Label
	var date_label: Label = top_bar.get_node_or_null("DateValue") as Label
	var clock_label: Label = top_bar.get_node_or_null("ClockValue") as Label
	assert_not_null(advance_button, "TopBar deve expor o comando Avancar Dia do Núcleo")
	assert_not_null(date_label, "TopBar deve expor calendário do jogo")
	assert_not_null(clock_label, "TopBar deve expor relógio do jogo")
	assert_not_null(cash_label, "TopBar deve expor caixa")
	assert_not_null(net_worth_label, "TopBar deve expor patrimônio")
	assert_not_null(income_label, "TopBar deve expor renda")
	assert_not_null(assets_label, "TopBar deve expor ativos")
	assert_eq(date_label.text, "📅 Ano 1, Mês 1, Dia 1", "TopBar deve mostrar ano, mês e dia com ícone de calendário")
	assert_eq(clock_label.text, "🕒 08:00", "TopBar deve mostrar só hora e minuto com ícone de relógio")
	assert_true(cash_label.text.begins_with("💰 R$"), "TopBar deve compactar caixa com ícone")
	assert_true(net_worth_label.text.begins_with("🏛 R$"), "TopBar deve compactar patrimônio com ícone")
	assert_true(income_label.text.begins_with("📈 R$"), "TopBar deve compactar renda com ícone")
	assert_true(assets_label.text.begins_with("📦"), "TopBar deve mostrar ativos no lugar de métrica opaca")

	advance_button.emit_signal("pressed")
	for _i in range(2):
		await get_tree().process_frame
	assert_true(GameState.current_hour != 8 or GameState.current_day != 1, "Relógio deve avançar por horas durante o processamento do dia")

	for _i in range(8):
		await get_tree().process_frame
	assert_eq(GameState.current_day, 2, "Botão Avancar Dia deve chamar GameState.advance_day()")
	assert_eq(date_label.text, "📅 Ano 1, Mês 1, Dia 2", "TopBar deve atualizar calendário pela data pós-processamento")
	assert_eq(clock_label.text, "🕒 08:00", "TopBar deve manter o relógio separado do calendário")

	for i in range(10):
		advance_button.emit_signal("pressed")
	for i in range(70):
		await get_tree().process_frame

	assert_eq(GameState.current_day, 12, "Cliques repetidos devem ser enfileirados sem travar o frame atual")
	assert_eq(date_label.text, "📅 Ano 1, Mês 1, Dia 12", "TopBar deve refletir a última data processada na fila")
	assert_eq(clock_label.text, "🕒 08:00", "TopBar deve refletir a hora final separada")
	assert_eq(advance_button.text, "Avançar Dia", "Botão deve voltar ao texto normal após consumir a fila")

func test_bottom_status_bar_uses_readable_status_labels() -> void:
	var bottom_bar: Control = BottomStatusBarScene.instantiate()
	add_child_autofree(bottom_bar)
	await get_tree().process_frame

	var legal_status_label: Label = bottom_bar.get_node_or_null("LegalStatusValue") as Label
	var alerts_label: Label = bottom_bar.get_node_or_null("AlertsValue") as Label
	var npcs_label: Label = bottom_bar.get_node_or_null("NPCsValue") as Label
	var day_summary_label: Label = bottom_bar.get_node_or_null("DaySummaryValue") as Label

	assert_not_null(legal_status_label, "BottomStatusBar deve expor estado legal")
	assert_not_null(alerts_label, "BottomStatusBar deve expor alertas")
	assert_not_null(npcs_label, "BottomStatusBar deve expor NPCs")
	assert_not_null(day_summary_label, "BottomStatusBar deve expor resumo do dia")
	assert_true(legal_status_label.text.begins_with("⚖ "), "Estado legal deve ter rótulo visual")
	assert_true(alerts_label.text.begins_with("⚠ Alertas:"), "Alertas devem ter rótulo legível")
	assert_true(npcs_label.text.begins_with("🤝 NPCs:"), "NPCs devem ter rótulo legível")
	assert_true(day_summary_label.text.begins_with("📌 Dia"), "Resumo do dia deve ter rótulo legível")

func test_map_mode_selector_changes_visual_mode() -> void:
	var selector: Control = MapModeSelectorScene.instantiate()
	add_child_autofree(selector)
	var fake_map := _create_fake_map_with_visual_mode()
	add_child_autofree(fake_map)
	await get_tree().process_frame

	selector.call("set_map", fake_map)
	assert_eq(selector.call("get_mode"), "ownership", "Seletor deve iniciar em Propriedade")
	assert_eq(fake_map.get("visual_mode"), "ownership", "Set_map deve aplicar modo inicial no mapa")

	var valuation_button: Button = selector.find_child("ValuationButton", true, false) as Button
	assert_not_null(valuation_button, "Seletor deve expor botão Valor")
	valuation_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_eq(selector.call("get_mode"), "valuation", "Botão Valor deve ativar heatmap de valorização")
	assert_eq(fake_map.get("visual_mode"), "valuation", "Botão Valor deve chamar set_visual_mode no mapa")

	var activity_button: Button = selector.find_child("ActivityButton", true, false) as Button
	assert_not_null(activity_button, "Seletor deve expor botão Obras")
	activity_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_eq(selector.call("get_mode"), "activity", "Botão Obras deve atualizar modo ativo do seletor")
	assert_eq(fake_map.get("visual_mode"), "activity", "Botão Obras deve chamar set_visual_mode no mapa")
	assert_null(selector.find_child("ExpansionButton", true, false), "Seletor não deve expor Expansão na barra principal")
	assert_null(selector.find_child("UptButton", true, false), "Seletor não deve expor UPT na barra principal")

	var management_button: Button = selector.find_child("ManagementButton", true, false) as Button
	assert_not_null(management_button, "Seletor deve expor botão Gestão")
	management_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_eq(selector.call("get_mode"), "activity", "Botão Gestão não deve trocar o modo visual ativo")
	assert_eq(fake_map.get("visual_mode"), "activity", "Botão Gestão não deve chamar set_visual_mode")
	assert_not_null(UIManager.get("_management_center_dialog"), "Botão Gestão deve abrir a Central de Gestão em popup")

func test_toast_layer_expands_long_construction_notification() -> void:
	var toast_layer: CanvasLayer = ToastLayerScene.instantiate()
	add_child_autofree(toast_layer)
	await get_tree().process_frame

	var long_message := "Construção concluída! — Casa Simples finalizada no lote Lot_00_01 com obra registrada no painel patrimonial."
	toast_layer.call("push_toast", {
		"message": long_message,
		"type": "success",
		"duration": 10.0,
	})
	await get_tree().process_frame

	var container: VBoxContainer = toast_layer.get_node("ToastContainer") as VBoxContainer
	assert_eq(container.get_child_count(), 1, "ToastLayer deve exibir a notificação longa")

	var toast: Control = container.get_child(0) as Control
	var label: Label = toast.get_node("Panel/Label") as Label
	assert_gt(toast.custom_minimum_size.y, 36.0, "Toast longo deve crescer em altura")
	assert_false(label.clip_text, "Texto do toast não deve ser clipado")
	assert_eq(label.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART, "Toast deve quebrar linhas por palavra")

func _reset_ui_manager() -> void:
	var dock_manager = UIManager.get("_dock_manager")
	if dock_manager != null:
		dock_manager.clear_all()
	var management_dialog: Variant = UIManager.get("_management_center_dialog")
	if is_instance_valid(management_dialog) and management_dialog is Node:
		if management_dialog.has_method("dispose_page_cache"):
			management_dialog.call("dispose_page_cache")
		management_dialog.free()
	UIManager.set("_management_center_dialog", null)
	var auction_dialog: Variant = UIManager.get("_auction_detail_dialog")
	if is_instance_valid(auction_dialog) and auction_dialog is Node:
		auction_dialog.queue_free()
	UIManager.set("_auction_detail_dialog", null)
	UIManager.set_layout_references(null, null, null, null, null, null)

func _snapshot_game_clock() -> void:
	if _saved_current_day != -1:
		return
	_saved_current_day = GameState.current_day
	_saved_current_month = GameState.current_month
	_saved_current_year = GameState.current_year
	_saved_current_hour = GameState.current_hour
	_saved_current_minute = GameState.current_minute
	_saved_current_second = GameState.current_second
	_saved_autosave_enabled = GameState.autosave_enabled
	_saved_realtime_clock_enabled = GameState.realtime_clock_enabled

func _restore_game_clock() -> void:
	if _saved_current_day == -1:
		return
	GameState.current_day = _saved_current_day
	GameState.current_month = _saved_current_month
	GameState.current_year = _saved_current_year
	GameState.current_hour = _saved_current_hour
	GameState.current_minute = _saved_current_minute
	GameState.current_second = _saved_current_second
	GameState.autosave_enabled = _saved_autosave_enabled
	GameState.realtime_clock_enabled = _saved_realtime_clock_enabled
	_saved_current_day = -1

func _wait_for_main_startup_bootstrap(main: Node) -> void:
	for _frame in range(90):
		if main != null and main.has_method("is_startup_bootstrap_complete") and bool(main.call("is_startup_bootstrap_complete")):
			return
		await get_tree().process_frame
	assert_true(
		main != null and main.has_method("is_startup_bootstrap_complete") and bool(main.call("is_startup_bootstrap_complete")),
		"Main deve concluir bootstrap de UI/mapa em poucos frames"
	)

func _create_test_lot() -> Node:
	var script := GDScript.new()
	script.source_code = """
extends Node

var lot_id: String = "test_lot_001"
var neighborhood_name: String = "Bairro Teste"
var price: float = 100000.0
var upt_capacity: int = 10
var upt_occupied: int = 0
var status: String = "available"
var owner_id: String = ""
var location_class: String = "B"
var regional_vocation: String = "residencial"
var zone: String = "urbana"
var lot_type_id: String = "residential"
var visual_state: String = "terreno_vazio"

func get_building_text() -> String:
	return "Nenhuma"

func get_visual_state_text() -> String:
	return "Terreno vazio"

func can_build() -> bool:
	return true
"""
	var err: Error = script.reload()
	assert_eq(err, OK, "Script de lote auxiliar deve compilar")

	var lot := Node.new()
	lot.set_script(script)
	return lot

func _create_fake_map_with_visual_mode() -> Node:
	var script := GDScript.new()
	script.source_code = """
extends Node

var visual_mode := ""

func set_visual_mode(mode: String) -> void:
	visual_mode = mode

func get_visual_mode() -> String:
	return visual_mode
"""
	var err: Error = script.reload()
	assert_eq(err, OK, "Script de mapa auxiliar deve compilar")

	var fake_map := Node.new()
	fake_map.set_script(script)
	return fake_map
