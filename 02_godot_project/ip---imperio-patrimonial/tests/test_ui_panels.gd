## Testes de UI — Painéis do Módulo 22
##
## BillsPanel, FinancialStatementPanel, PortfolioPanel, VentureReturnsPanel, NotificationManager
##
## Dependências: GameState (autoload), EventBus (autoload)

extends GutTest

# ─── Preloads ──────────────────────────────────────────────

const BillsPanel := preload("res://scripts/ui/bills_panel.gd")
const BillsManagementDialog := preload("res://scripts/ui/bills_management_dialog.gd")
const FinancialStatementPanel := preload("res://scripts/ui/financial_statement_panel.gd")
const PortfolioPanel := preload("res://scripts/ui/portfolio_panel.gd")
const VentureReturnsPanel := preload("res://scripts/ui/venture_returns_panel.gd")
const LotInfoPanel := preload("res://scripts/ui/lot_info_panel.gd")
const RegionalInfoPanel := preload("res://scripts/ui/regional_info_panel.gd")
const NPCPanel := preload("res://scripts/ui/npc_panel.gd")
const NPCDetailDialog := preload("res://scripts/ui/npc_detail_dialog.gd")
const AuctionsPanel := preload("res://scripts/ui/auctions_panel.gd")
const AuctionDetailDialog := preload("res://scripts/ui/auction_detail_dialog.gd")
const InvestmentMarketDialog := preload("res://scripts/ui/investment_market_dialog.gd")
const GovernanceDetailDialog := preload("res://scripts/ui/governance_detail_dialog.gd")
const StrategicLandmarkDetailDialog := preload("res://scripts/ui/strategic_landmark_detail_dialog.gd")
const ManagementCenterDialog := preload("res://scripts/ui/management_center_dialog.gd")
const ManagementLauncherPanel := preload("res://scripts/ui/management_launcher_panel.gd")
const BackendModulePanelScript := preload("res://scripts/ui/backend_module_panel.gd")
const ProfessionalDetailDialog := preload("res://scripts/ui/professional_detail_dialog.gd")
const NotificationManager := preload("res://scripts/ui/notification_manager.gd")
const BasePanelViewModelScript := preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")
const LotPanelViewModelScript := preload("res://scripts/ui/viewmodels/lot_panel_view_model.gd")
const NPCPanelViewModelScript := preload("res://scripts/ui/viewmodels/npc_panel_view_model.gd")
const Participant := preload("res://scripts/participants/participant.gd")

class FakeLotForInfoPanel:
	extends Node
	var lot_id := ""
	var monthly_cost := 511.21
	var monthly_property_tax := 64.92

func _event_history_has(event_name: String) -> bool:
	for event: Dictionary in EventBus.get_event_history():
		if str(event.get("name", "")) == event_name:
			return true
	return false

func _collect_label_text(root: Node) -> String:
	var result := ""
	if root is Label:
		result += (root as Label).text + "\n"
	for child: Node in root.get_children():
		result += _collect_label_text(child)
	return result

func _find_child_by_name(root: Node, target_name: String) -> Node:
	if root.name == target_name:
		return root
	for child: Node in root.get_children():
		var found := _find_child_by_name(child, target_name)
		if found != null:
			return found
	return null

func _find_button_by_text(root: Node, target_text: String) -> Button:
	if root is Button and (root as Button).text == target_text:
		return root as Button
	for child: Node in root.get_children():
		var found := _find_button_by_text(child, target_text)
		if found != null:
			return found
	return null

func _free_ui_manager_auction_detail_dialog() -> void:
	var auction_dialog: Variant = UIManager.get("_auction_detail_dialog")
	if is_instance_valid(auction_dialog) and auction_dialog is Node:
		(auction_dialog as Node).free()
	UIManager.set("_auction_detail_dialog", null)

func _install_ui_manager_layout_stubs() -> void:
	var top_stub := Control.new()
	var left_stub := Control.new()
	var right_stub := Control.new()
	var bottom_stub := Control.new()
	var toast_stub := CanvasLayer.new()
	var modal_stub := CanvasLayer.new()
	add_child_autofree(top_stub)
	add_child_autofree(left_stub)
	add_child_autofree(right_stub)
	add_child_autofree(bottom_stub)
	add_child_autofree(toast_stub)
	add_child_autofree(modal_stub)
	UIManager.set_layout_references(top_stub, left_stub, right_stub, bottom_stub, toast_stub, modal_stub)

func _assert_dialog_content_fills_window(dialog: Window, label: String) -> void:
	var root := dialog.get_child(0) as Control
	assert_not_null(root, "%s deve ter container raiz" % label)
	if root == null:
		return
	assert_almost_eq(root.anchor_right, 1.0, 0.001, "%s deve ocupar a largura da popup" % label)
	assert_almost_eq(root.anchor_bottom, 1.0, 0.001, "%s deve ocupar a altura da popup" % label)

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

# ====================================================================
# BILLSPANEL
# ====================================================================

func test_bills_panel_script_loads() -> void:
	assert_not_null(BillsPanel, "BillsPanel.gd deve ser carregável")
	var panel := BillsPanel.new()
	add_child_autofree(panel)
	assert_eq(panel.panel_type, "CONTAS", "panel_type deve ser CONTAS")
	assert_eq(panel.panel_title, "Pendentes", "panel_title deve ser Pendentes")

func test_bills_panel_constants() -> void:
	assert_eq(BillsPanel.PANEL_WIDTH, 430, "Largura responsiva 430")
	assert_eq(BillsPanel.PANEL_HEIGHT, 500, "Altura padrão 500")
	assert_eq(BillsPanel.ITEM_MARGIN, 8, "Margem padrão 8")

func test_bills_panel_type_icons() -> void:
	assert_has(BillsPanel.TYPE_ICONS, "utility", "Deve ter utility")
	assert_has(BillsPanel.TYPE_ICONS, "property_tax", "Deve ter property_tax")
	assert_has(BillsPanel.TYPE_ICONS, "income_tax", "Deve ter income_tax")
	assert_eq(BillsPanel.TYPE_LABELS.get("utility", ""), "Utilidades")
	assert_eq(BillsPanel.TYPE_LABELS.get("property_tax", ""), "IPTU")
	assert_eq(BillsPanel.TYPE_LABELS.get("income_tax", ""), "Imposto de Renda")

func test_bills_panel_initializes_ui_nodes() -> void:
	var panel := BillsPanel.new()
	add_child_autofree(panel)

	# Força o _ready() (chamado pelo add_child)
	await get_tree().process_frame

	assert_not_null(panel.get("_title_label"), "_title_label deve existir")
	assert_not_null(panel.get("_summary_label"), "_summary_label deve existir")
	assert_not_null(panel.get("_auto_label"), "_auto_label deve existir")
	assert_not_null(panel.get("_open_dialog_button"), "_open_dialog_button deve existir")

func test_bills_panel_shows_empty_when_no_bills() -> void:
	var original_bills := GameState.get_player_pending_bills().duplicate(true)
	var original_cash := GameState.player_cash
	GameState.pay_player_pending_bills()  # limpa contas
	GameState.player_cash = 0.0

	var panel := BillsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var summary_label: Label = panel.get("_summary_label")
	var open_button: Button = panel.get("_open_dialog_button")
	assert_true(summary_label.text.contains("Nenhuma conta pendente"), "Resumo deve indicar ausência de contas")
	assert_false(open_button.disabled, "Botão de gestão deve continuar disponível")

	# Restaura
	GameState.player_cash = original_cash
	# Re-adiciona contas
	for b in original_bills:
		if not b.get("paid", false):
			GameState.player = Participant.add_pending_bill(GameState.player, b)

func test_bills_panel_shows_pending_bills() -> void:
	# Cria participante com contas
	var original_cash := GameState.player_cash
	var original_pending := GameState.get_player_pending_bills().duplicate(true)

	GameState.pay_player_pending_bills()
	GameState.player_cash = 10000.0

	# Adiciona contas manuais
	var bill1 := {"type": "utility", "amount": 1500.0, "month": 1, "year": 1, "paid": false, "recipient_id": "util_co", "recipient_name": "Concessionária", "description": "Conta de luz"}
	var bill2 := {"type": "property_tax", "amount": 300.0, "month": 1, "year": 1, "paid": false, "recipient_id": "pref", "recipient_name": "Prefeitura", "description": "IPTU mensal"}
	GameState.player = Participant.add_pending_bill(GameState.player, bill1)
	GameState.player = Participant.add_pending_bill(GameState.player, bill2)

	var panel := BillsPanel.new()
	add_child(panel)
	await get_tree().process_frame

	var summary_label: Label = panel.get("_summary_label")
	var open_button: Button = panel.get("_open_dialog_button")
	assert_true(summary_label.text.contains("R$ 1800.00"), "Resumo deve mostrar total de R$ 1800.00")
	assert_true(summary_label.text.contains("Utilidades"), "Resumo deve mostrar agrupamento por tipo")
	assert_true(summary_label.text.contains("IPTU"), "Resumo deve mostrar agrupamento por tipo")
	assert_false(open_button.disabled, "Botão do popup deve estar disponível")

	# Restaura
	GameState.player_cash = original_cash
	panel.free()
	await get_tree().process_frame
	GameState.pay_player_pending_bills()
	for b in original_pending:
		if not b.get("paid", false):
			GameState.player = Participant.add_pending_bill(GameState.player, b)

func test_bills_panel_pay_all() -> void:
	var original_cash := GameState.player_cash
	var original_pending := GameState.get_player_pending_bills().duplicate(true)

	GameState.pay_player_pending_bills()
	GameState.player_cash = 10000.0

	# Adiciona 1 conta
	var single_bill := {"type": "utility", "amount": 500.0, "month": 1, "year": 1, "paid": false, "recipient_id": "util", "recipient_name": "Util", "description": "Conta"}
	GameState.player = Participant.add_pending_bill(GameState.player, single_bill)

	var dialog := BillsManagementDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.show_management()
	await get_tree().process_frame

	dialog.get("_pay_all_button").emit_signal("pressed")
	await get_tree().process_frame

	# Verifica que o saldo foi deduzido
	assert_almost_eq(GameState.player_cash, 9500.0, 0.01, "Caixa deve ser 9500 após pagar 500")

	# Restaura
	GameState.player_cash = original_cash
	GameState.pay_player_pending_bills()
	for b in original_pending:
		if not b.get("paid", false):
			GameState.player = Participant.add_pending_bill(GameState.player, b)

func test_management_center_dialog_switches_pages() -> void:
	var dialog := ManagementCenterDialog.new()
	add_child(dialog)
	await get_tree().process_frame

	dialog.show_management("portfolio")
	await get_tree().process_frame
	assert_eq(dialog.get_active_page_id(), "portfolio", "Central deve abrir na página de carteira")
	_assert_dialog_content_fills_window(dialog, "Central")

	dialog.show_management("bills")
	await get_tree().process_frame
	assert_eq(dialog.get_active_page_id(), "bills", "Central deve alternar para contas")

	dialog.show_management("npc_panel")
	await get_tree().process_frame
	assert_eq(dialog.get_active_page_id(), "npc_panel", "Central deve alternar para NPCs")
	var npc_panel := dialog.call("get_page_instance", "npc_panel") as Control
	assert_not_null(npc_panel, "Central deve hospedar o painel de NPCs")
	assert_not_null(npc_panel.get_parent(), "Página de NPCs deve estar anexada ao conteúdo da Central")
	assert_eq(npc_panel.size_flags_horizontal, Control.SIZE_EXPAND_FILL, "Página de NPCs deve expandir horizontalmente na Central")
	assert_eq(npc_panel.size_flags_vertical, Control.SIZE_EXPAND_FILL, "Página de NPCs deve expandir verticalmente na Central")
	dialog.call("dispose_page_cache")
	dialog.free()

func test_window_dialog_content_roots_fill_popups() -> void:
	var bills_dialog := BillsManagementDialog.new()
	add_child_autofree(bills_dialog)
	await get_tree().process_frame
	bills_dialog.show_management()
	await get_tree().process_frame
	_assert_dialog_content_fills_window(bills_dialog, "Gestão de Contas")

	var market_dialog := InvestmentMarketDialog.new()
	add_child_autofree(market_dialog)
	await get_tree().process_frame
	market_dialog.show_market()
	await get_tree().process_frame
	_assert_dialog_content_fills_window(market_dialog, "Bolsa Imperial")

	var governance_dialog := GovernanceDetailDialog.new()
	add_child_autofree(governance_dialog)
	await get_tree().process_frame
	governance_dialog.show_governance({
		"kind": "governance_local",
		"organ_name": "Rede do Governo Imperial",
		"region_name": "Painel Gov."
	})
	await get_tree().process_frame
	_assert_dialog_content_fills_window(governance_dialog, "Rede do Governo Imperial")

	var landmark_dialog := StrategicLandmarkDetailDialog.new()
	add_child_autofree(landmark_dialog)
	await get_tree().process_frame
	landmark_dialog.show_landmark({
		"kind": "port",
		"landmark_name": "Porto Azul",
		"region_name": "Porto Azul"
	})
	await get_tree().process_frame
	_assert_dialog_content_fills_window(landmark_dialog, "Marco estratégico")

	var auction_dialog := AuctionDetailDialog.new()
	add_child_autofree(auction_dialog)
	await get_tree().process_frame
	auction_dialog.show_auction_data({
		"id": "auction_popup_layout",
		"type": "concession",
		"status": "active",
		"concession_id": "bolsa_imperial",
		"concession_name": "Bolsa Imperial",
		"service_type": "financeiro",
		"minimum_bid": 450000.0,
		"current_bid": 0.0,
		"minimum_increment": 1.0,
		"days_remaining": 1,
		"duration_days": 1,
		"appraisal_value": 900000.0,
		"term_years": 5,
		"highest_bidder_id": "",
		"bids": []
	})
	await get_tree().process_frame
	_assert_dialog_content_fills_window(auction_dialog, "Detalhes do leilão")

func test_management_center_tabs_and_popup_buttons_flow() -> void:
	var original_player := GameState.player.duplicate(true)
	var original_auctions := GameState.get_auctions_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	_free_ui_manager_auction_detail_dialog()
	_install_ui_manager_layout_stubs()

	GameState.player = Participant.create_player(100000.0, 0.0, 100000.0)
	GameState.player = Participant.add_pending_bill(GameState.player, {
		"type": "utility",
		"amount": 250.0,
		"month": 1,
		"year": 1,
		"paid": false,
		"recipient_id": "ui_fluxo",
		"recipient_name": "Concessionaria",
		"description": "Conta para teste da Central"
	})
	GameState.map_lots = {
		"Lot_UI_Flow": {
			"lot_id": "Lot_UI_Flow",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"zone": "oeste",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0,
			"price": 32000.0
		}
	}
	GameState.auctions = {
		"auction_ui_flow": {
			"id": "auction_ui_flow",
			"type": "public_land",
			"status": "active",
			"lot_id": "Lot_UI_Flow",
			"minimum_bid": 22400.0,
			"current_bid": 0.0,
			"minimum_increment": 1.0,
			"days_remaining": 1,
			"duration_days": 1,
			"appraisal_value": 32000.0,
			"highest_bidder_id": "",
			"bids": []
		}
	}

	var dialog := ManagementCenterDialog.new()
	add_child(dialog)
	await get_tree().process_frame

	var expected_pages := [
		"bills",
		"auctions",
		"bank",
		"portfolio",
		"venture_returns",
		"professionals",
		"governance",
		"region_info",
		"npc_panel",
	]

	for page_id in expected_pages:
		dialog.show_management(page_id)
		await get_tree().process_frame
		await get_tree().process_frame
		assert_eq(dialog.get_active_page_id(), page_id, "Central deve ativar aba %s" % page_id)
		var page := dialog.call("get_page_instance", page_id) as Control
		assert_not_null(page, "Central deve instanciar página %s" % page_id)
		assert_not_null(page.get_parent(), "Página %s deve ficar anexada ao conteúdo" % page_id)
		assert_true(page.visible, "Página %s deve ficar visível quando ativa" % page_id)
		assert_eq(page.size_flags_horizontal, Control.SIZE_EXPAND_FILL, "Página %s deve expandir horizontalmente" % page_id)
		assert_eq(page.size_flags_vertical, Control.SIZE_EXPAND_FILL, "Página %s deve expandir verticalmente" % page_id)
		assert_true(_collect_label_text(page).strip_edges().length() > 0, "Página %s deve renderizar texto" % page_id)

	dialog.show_management("bills")
	await get_tree().process_frame
	var bills_page := dialog.call("get_page_instance", "bills") as Control
	var open_bills_button := _find_button_by_text(bills_page, "Abrir Gestão de Contas")
	assert_not_null(open_bills_button, "Aba Contas deve ter botão para popup de gestão")
	open_bills_button.emit_signal("pressed")
	await get_tree().process_frame
	assert_not_null(dialog.get("_bills_dialog"), "Botão Contas deve criar popup de gestão de contas")
	assert_true(is_instance_valid(dialog.get("_bills_dialog")), "Popup de contas deve permanecer válido")
	var refresh_bills_button := _find_button_by_text(bills_page, "Atualizar resumo")
	assert_not_null(refresh_bills_button, "Aba Contas deve ter botão de atualizar resumo")
	refresh_bills_button.emit_signal("pressed")
	await get_tree().process_frame

	dialog.show_management("bank")
	await get_tree().process_frame
	await get_tree().process_frame
	var bank_page := dialog.call("get_page_instance", "bank") as BackendModulePanelScript
	var bank_dashboard_button := bank_page.get("_dashboard_button") as Button
	assert_not_null(bank_dashboard_button, "Aba Banco deve expor botão Resumo")
	assert_true(bank_dashboard_button.visible, "Botão Resumo do Banco deve estar visível")
	bank_dashboard_button.emit_signal("pressed")
	await get_tree().process_frame

	dialog.show_management("portfolio")
	await get_tree().process_frame
	var portfolio_page := dialog.call("get_page_instance", "portfolio") as Control
	var market_button := portfolio_page.get("_market_button") as Button
	assert_not_null(market_button, "Aba Carteira deve expor botão da Bolsa Imperial")
	market_button.emit_signal("pressed")
	await get_tree().process_frame
	var market_dialog := portfolio_page.get("_market_dialog") as Window
	assert_not_null(market_dialog, "Botão da Bolsa deve manter popup de mercado")
	assert_true(is_instance_valid(market_dialog), "Popup da Bolsa deve permanecer válido")

	dialog.show_management("professionals")
	await get_tree().process_frame
	await get_tree().process_frame
	var professionals_page := dialog.call("get_page_instance", "professionals") as BackendModulePanelScript
	var professional_details_button := _find_child_by_name(professionals_page, "DetailsButton_contador_n1") as Button
	assert_not_null(professional_details_button, "Aba Equipe deve expor Detalhes do profissional")
	professional_details_button.emit_signal("pressed")
	await get_tree().process_frame
	assert_not_null(professionals_page.get("_professional_detail_dialog"), "Detalhes da Equipe deve abrir ficha do profissional")

	dialog.show_management("governance")
	await get_tree().process_frame
	await get_tree().process_frame
	var governance_page := dialog.call("get_page_instance", "governance") as BackendModulePanelScript
	var governance_details_button := governance_page.get("_details_button") as Button
	assert_not_null(governance_details_button, "Aba Governo deve ter botão Detalhes")
	assert_true(governance_details_button.visible, "Botão Detalhes do Governo deve estar visível")
	governance_details_button.emit_signal("pressed")
	await get_tree().process_frame
	assert_not_null(governance_page.get("_governance_detail_dialog"), "Detalhes do Governo deve abrir popup institucional")

	dialog.show_management("npc_panel")
	await get_tree().process_frame
	await get_tree().process_frame
	var npc_page := dialog.call("get_page_instance", "npc_panel") as Control
	var npc_details_button := _find_child_by_name(npc_page, "NPCDetailsButton") as Button
	assert_not_null(npc_details_button, "Aba NPCs deve expor botão Detalhes")
	npc_details_button.emit_signal("pressed")
	await get_tree().process_frame
	assert_not_null(npc_page.get("_npc_detail_dialog"), "Detalhes de NPC deve abrir ficha do NPC")

	dialog.show_management("auctions")
	await get_tree().process_frame
	await get_tree().process_frame
	var auctions_page := dialog.call("get_page_instance", "auctions") as Control
	var auction_details_button := _find_button_by_text(auctions_page, "Detalhes")
	assert_not_null(auction_details_button, "Aba Leilões deve expor Detalhes para leilão ativo")
	auction_details_button.emit_signal("pressed")
	await get_tree().process_frame
	assert_not_null(UIManager.get("_auction_detail_dialog"), "Detalhes do leilão deve abrir popup global")
	var filter_buttons: Array = auctions_page.get("_filter_buttons")
	assert_eq(filter_buttons.size(), 3, "Aba Leilões deve manter três filtros")
	for filter_index in range(filter_buttons.size()):
		var filter_button := filter_buttons[filter_index] as Button
		assert_not_null(filter_button, "Filtro %d de Leilões deve ser botão" % filter_index)
		filter_button.emit_signal("pressed")
		await get_tree().process_frame
		assert_eq(int(auctions_page.get("_current_filter")), filter_index, "Filtro %d de Leilões deve atualizar o estado ativo" % filter_index)

	var concession_button := auctions_page.get("_concession_button") as Button
	assert_not_null(concession_button, "Aba Leilões deve expor ação de concessão")
	assert_true(concession_button.disabled or concession_button.text.length() > 0, "Botão de concessão deve informar disponibilidade")

	var region_page := dialog.call("get_page_instance", "region_info") as Control
	assert_not_null(region_page, "Aba Região deve estar disponível no cache da Central")
	assert_not_null(_find_child_by_name(region_page, "RegionUnlockProjects"), "Aba Região deve renderizar área de expansão territorial")

	dialog.call("dispose_page_cache")
	dialog.free()
	_free_ui_manager_auction_detail_dialog()
	GameState.player = original_player
	GameState.auctions = original_auctions
	GameState.map_lots = original_map_lots

func test_professionals_page_hires_and_fires_from_management() -> void:
	var original_player := GameState.player.duplicate(true)
	GameState.player = Participant.create_player(100000.0, 0.0, 100000.0)

	var panel := BackendModulePanelScript.new()
	panel.module_id = "professionals"
	add_child_autofree(panel)
	await get_tree().process_frame

	var hire_button := _find_child_by_name(panel, "HireButton_contador_n1") as Button
	assert_not_null(hire_button, "Aba Equipe deve expor botao de contratar contador")
	var available_details_button := _find_child_by_name(panel, "DetailsButton_contador_n1") as Button
	assert_not_null(available_details_button, "Aba Equipe deve expor botao de detalhes do profissional disponivel")
	available_details_button.emit_signal("pressed")
	await get_tree().process_frame
	assert_not_null(panel.get("_professional_detail_dialog"), "Botao Detalhes deve abrir ficha do profissional")

	hire_button.emit_signal("pressed")
	await get_tree().process_frame

	var professionals: Array = GameState.get_player_professionals()
	assert_eq(professionals.size(), 1, "Contratacao pela aba Equipe deve alterar GameState")
	assert_eq(professionals[0].get("type_id", ""), "contador_n1")

	var fire_button := _find_child_by_name(panel, "FireButton_contador_n1") as Button
	assert_not_null(fire_button, "Aba Equipe deve expor botao de demitir contratado")
	fire_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_eq(GameState.get_player_professionals().size(), 0, "Demissao pela aba Equipe deve alterar GameState")
	GameState.player = original_player

func test_bank_page_requests_loan_and_financing_from_management() -> void:
	var original_player := GameState.player.duplicate(true)
	GameState.player = Participant.create_player(500000.0, 350000.0, 3500000.0)

	var panel := BackendModulePanelScript.new()
	panel.module_id = "bank"
	add_child_autofree(panel)
	await get_tree().process_frame

	var loan_amount := _find_child_by_name(panel, "LoanAmountSpin") as SpinBox
	var loan_term := _find_child_by_name(panel, "LoanTermSpin") as SpinBox
	var loan_button := _find_child_by_name(panel, "RequestLoanButton") as Button
	assert_not_null(loan_amount, "Aba Banco deve expor campo de valor do emprestimo")
	assert_not_null(loan_term, "Aba Banco deve expor campo de prazo do emprestimo")
	assert_not_null(loan_button, "Aba Banco deve expor botao de solicitar emprestimo")

	loan_amount.value = 50000.0
	loan_term.value = 12.0
	loan_button.emit_signal("pressed")
	await get_tree().process_frame
	await get_tree().process_frame

	var after_loan := GameState.get_player_participant_snapshot()
	assert_eq(after_loan.get("debts", []).size(), 1, "Solicitar emprestimo pela aba Banco deve criar contrato")
	assert_eq(float(after_loan.get("cash", 0.0)), 550000.0, "Emprestimo aprovado deve entrar no caixa")
	assert_not_null(_find_child_by_name(panel, "BankStatusLabel"), "Aba Banco deve exibir retorno da operacao")

	var financing_total := _find_child_by_name(panel, "FinancingTotalSpin") as SpinBox
	var financing_down := _find_child_by_name(panel, "FinancingDownSpin") as SpinBox
	var financing_term := _find_child_by_name(panel, "FinancingTermSpin") as SpinBox
	var financing_button := _find_child_by_name(panel, "RequestFinancingButton") as Button
	assert_not_null(financing_total, "Aba Banco deve expor campo de total financiado")
	assert_not_null(financing_down, "Aba Banco deve expor campo de entrada")
	assert_not_null(financing_term, "Aba Banco deve expor campo de prazo do financiamento")
	assert_not_null(financing_button, "Aba Banco deve expor botao de solicitar financiamento")

	financing_total.value = 200000.0
	financing_down.value = 50000.0
	financing_term.value = 60.0
	financing_button.emit_signal("pressed")
	await get_tree().process_frame
	await get_tree().process_frame

	var after_financing := GameState.get_player_participant_snapshot()
	assert_eq(after_financing.get("debts", []).size(), 2, "Solicitar financiamento pela aba Banco deve criar contrato")
	assert_eq(float(after_financing.get("cash", 0.0)), 500000.0, "Financiamento aprovado deve descontar a entrada")

	GameState.player = original_player

func test_professional_detail_dialog_builds_capacity_sections() -> void:
	var available: Array[Dictionary] = GameState.get_available_professionals()
	var contador := {}
	for prof in available:
		if str(prof.get("id", "")) == "contador_n1":
			contador = prof
			break

	var data: Dictionary = ProfessionalDetailDialog.build_detail_data(contador, false)
	var text := str(data.get("title", "")) + "\n" + str(data.get("summary", ""))
	for section_value in data.get("sections", []):
		var section: Dictionary = section_value
		text += "\n" + str(section.get("title", ""))
		for row_value in section.get("rows", []):
			var row: Dictionary = row_value
			text += "\n" + str(row.get("label", "")) + " " + str(row.get("value", ""))

	assert_true(text.contains("Contador"), "Ficha deve mostrar nome/função do profissional")
	assert_true(text.contains("Capacidade"), "Ficha deve ter secao de capacidade")
	assert_true(text.contains("Pode fazer"), "Ficha deve explicar o que o profissional faz")
	assert_true(text.contains("contador"), "Ficha deve explicar cobertura de contador")
	assert_false(str(data.get("title", "")).contains("Contador Nível 1"), "Titulo da ficha deve ser nome pessoal, nao apenas cargo")

	var dialog := ProfessionalDetailDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.call("show_professional", contador, false)
	await get_tree().process_frame
	var root_panel := dialog.get_child(0) as Control
	assert_not_null(root_panel, "Ficha deve ter painel raiz")
	assert_almost_eq(root_panel.anchor_right, 1.0, 0.001, "Painel raiz deve ocupar a largura da popup")
	assert_almost_eq(root_panel.anchor_bottom, 1.0, 0.001, "Painel raiz deve ocupar a altura da popup")
	var portrait := dialog.find_child("PortraitImage", true, false) as TextureRect
	assert_not_null(portrait, "Ficha deve exibir imagem do profissional")
	assert_not_null(portrait.texture, "Imagem do profissional deve ter textura")
	dialog.hide()

func test_management_launcher_panel_loads_buttons() -> void:
	var panel := ManagementLauncherPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame
	var labels := _collect_label_text(panel)
	assert_true(labels.contains("Central de Gestão"), "Painel deve identificar Central de Gestão")
	assert_true(panel.has_method("show_panel"), "Painel deve expor show_panel")
	assert_true(panel.has_method("close_panel"), "Painel deve expor close_panel")

func test_bills_panel_pay_single_keeps_other_bills_pending() -> void:
	var original_player := GameState.player.duplicate(true)

	GameState.player = Participant.create_player(3000.0, 0.0, 3000.0)
	var bill1 := {"type": "utility", "amount": 900.0, "month": 1, "year": 1, "paid": false, "recipient_id": "util", "recipient_name": "Util", "description": "Utilidades"}
	var bill2 := {"type": "property_tax", "amount": 400.0, "month": 1, "year": 1, "paid": false, "recipient_id": "pref", "recipient_name": "Prefeitura", "description": "IPTU"}
	GameState.player = Participant.add_pending_bill(GameState.player, bill1)
	GameState.player = Participant.add_pending_bill(GameState.player, bill2)

	var dialog := BillsManagementDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.show_management()
	await get_tree().process_frame

	var widgets_before: Dictionary = dialog.get("_bill_widgets")
	assert_true(widgets_before.has(1), "Widget da segunda conta deve existir antes do pagamento")

	dialog.call("_on_pay_single_pressed", 0)
	await get_tree().process_frame

	var bills: Array = GameState.get_player_pending_bills()
	var widgets_after: Dictionary = dialog.get("_bill_widgets")
	assert_almost_eq(GameState.player_cash, 2100.0, 0.01, "Caixa deduz apenas a conta selecionada")
	assert_true(bool(bills[0].get("paid", false)), "Conta selecionada fica paga")
	assert_false(bool(bills[1].get("paid", false)), "Outra conta continua pendente")
	assert_almost_eq(GameState.get_player_pending_bills_total().get("total_unpaid", 0.0), 400.0, 0.01, "Total pendente restante fica so da segunda conta")
	assert_false(widgets_after.has(0), "Widget da conta paga deve sair da lista")
	assert_true(widgets_after.has(1), "Widget da conta pendente deve permanecer visivel")

	GameState.player = original_player

func test_bills_dialog_pay_single_many_bills_updates_summary() -> void:
	var original_player := GameState.player.duplicate(true)

	GameState.player = Participant.create_player(10000.0, 0.0, 10000.0)
	for i in range(80):
		var bill := {
			"type": "utility" if i % 2 == 0 else "property_tax",
			"amount": 10.0,
			"month": 1 + floori(float(i) / 20.0),
			"year": 1,
			"paid": false,
			"recipient_id": "bulk_%d" % i,
			"recipient_name": "Conta %d" % i,
			"description": "Conta acumulada %d" % i
		}
		GameState.player = Participant.add_pending_bill(GameState.player, bill)

	var dialog := BillsManagementDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.show_management()
	await get_tree().process_frame

	dialog.call("_on_pay_single_pressed", 0)
	await get_tree().process_frame

	var widgets_after: Dictionary = dialog.get("_bill_widgets")
	assert_eq(widgets_after.size(), 79, "Pagamento unitário em lista grande remove só um widget")
	assert_false(widgets_after.has(0), "Widget pago deve sair da lista grande")
	assert_almost_eq(float(dialog.get("_cached_total_unpaid")), 790.0, 0.01, "Resumo do popup deve subtrair só a conta paga")
	assert_almost_eq(GameState.player_cash, 9990.0, 0.01, "Caixa deduz apenas uma conta na lista grande")

	GameState.player = original_player

func test_bills_dialog_auto_payment_settings_save_selected_types() -> void:
	var original_player := GameState.player.duplicate(true)

	GameState.player = Participant.create_player(5000.0, 0.0, 5000.0)
	var dialog := BillsManagementDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.show_management()
	await get_tree().process_frame

	var enabled_checkbox: CheckBox = dialog.get("_auto_enabled_checkbox")
	var all_checkbox: CheckBox = dialog.get("_auto_all_checkbox")
	var type_checkboxes: Dictionary = dialog.get("_auto_type_checkboxes")
	var utility_checkbox: CheckBox = type_checkboxes["utility"]
	var tax_checkbox: CheckBox = type_checkboxes["property_tax"]

	assert_false(enabled_checkbox.disabled, "Ativacao automatica deve ser clicavel")
	assert_false(all_checkbox.disabled, "Todas categorias deve ser configuravel mesmo com automatico desligado")
	assert_false(utility_checkbox.disabled, "Categoria de utilidades deve ser configuravel mesmo com automatico desligado")
	assert_false(tax_checkbox.disabled, "Categoria de IPTU deve ser configuravel mesmo com automatico desligado")

	enabled_checkbox.button_pressed = true
	enabled_checkbox.emit_signal("toggled", true)
	all_checkbox.button_pressed = false
	all_checkbox.emit_signal("toggled", false)
	utility_checkbox.button_pressed = true
	utility_checkbox.emit_signal("toggled", true)
	tax_checkbox.button_pressed = true
	tax_checkbox.emit_signal("toggled", true)
	await get_tree().process_frame

	var settings := GameState.get_player_bill_payment_settings()
	assert_true(bool(settings.get("enabled", false)), "Automático deve ficar ligado")
	assert_false(bool(settings.get("all_types", true)), "Todas categorias deve ficar desligado")
	assert_true((settings.get("types", []) as Array).has("utility"), "Utilidades deve ficar selecionado")
	assert_true((settings.get("types", []) as Array).has("property_tax"), "IPTU deve ficar selecionado")

	GameState.player = original_player

func test_bills_panel_event_subscriptions() -> void:
	# Verifica que o painel se inscreve nos eventos corretos
	var panel := BillsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	# Emite bills_paid - não deve crashar
	EventBus.emit("bills_paid", {"total_paid": 100.0})
	await get_tree().process_frame

	# Emite month_processed - não deve crashar
	EventBus.emit("month_processed", {"monthly_result": 500.0, "month": 2, "year": 1})
	await get_tree().process_frame

	# Se chegou aqui sem erro, subscriptions funcionam
	assert_true(true, "Event subscriptions ativas sem erro")

func test_lot_view_model_uses_current_building_financials_over_selected_build_option() -> void:
	var casa := GameState.get_building_data("casa_simples")
	var loja := GameState.get_building_data("loja_pequena")
	var lot_data := {
		"lot_id": "Lot_00_02",
		"price": 32198.0,
		"status": "owned",
		"owner_id": "player",
		"neighborhood_name": "Nova Esperanca",
		"location_class": "D",
		"regional_vocation": "residencial_inicial",
		"zone": "oeste",
		"lot_type_id": "lot_micro",
		"upt_capacity": 1,
		"upt_occupied": 1,
		"visual_state": "ativo_concluido",
		"building_type": "casa_simples",
		"monthly_revenue": casa.get("monthly_revenue"),
		"monthly_cost": casa.get("monthly_cost"),
		"monthly_property_tax": casa.get("monthly_property_tax"),
		"monthly_income": casa.get("monthly_income"),
		"residential_capacity": 6.0,
		"residential_occupied_people": 4.0,
		"residential_occupancy_rate": 4.0 / 6.0,
		"salary_rent_total_units": 1.0,
		"salary_rent_occupied_units": 0.67,
		"salary_rent_occupied_people": 4.0
	}
	var lot_node_data := {
		"building_text": "Casa Simples",
		"visual_state_text": "Ativo concluído",
		"can_build": false
	}

	var view_model: Dictionary = LotPanelViewModelScript.build(lot_data, loja, lot_node_data, {"cash": 10000.0, "cash_text": "R$ 10.000,00"})
	var income_text := str(view_model.get("income_label", ""))

	var expected_casa_cost: float = float(casa.get("monthly_cost", 0.0)) + float(casa.get("monthly_property_tax", 0.0))
	assert_true(income_text.contains("Bruto: %s" % BasePanelViewModelScript.format_money(float(casa.get("monthly_revenue", 0.0)))), "Lote construido deve exibir bruto da Casa Simples atual")
	assert_true(income_text.contains("Custo: %s" % BasePanelViewModelScript.format_money(expected_casa_cost)), "Custo deve somar utilidades + IPTU da Casa Simples")
	assert_true(income_text.contains("Líquido: %s/mês" % BasePanelViewModelScript.format_money(float(casa.get("monthly_income", 0.0)))), "Liquido deve ser o aluguel-caixa da Casa Simples")
	assert_true(income_text.contains("Ocupação: 4/6 pessoas morando"), "Casa simples deve exibir pessoas morando")
	assert_false(income_text.contains("unidades ocupadas"), "Casa simples nao deve cair no texto generico de unidades")
	assert_false(income_text.contains("R$ 1.530,00"), "Dropdown Loja Pequena não deve contaminar lote ja construido")

func test_lot_view_model_shows_residential_occupancy_details() -> void:
	var kitnet := GameState.get_building_data("kitnet_simples")
	var lot_data := {
		"lot_id": "Lot_KIT_UI",
		"price": 50000.0,
		"status": "owned",
		"owner_id": "player",
		"neighborhood_name": "Nova Esperança",
		"location_class": "D",
		"regional_vocation": "residencial_inicial",
		"zone": "oeste",
		"lot_type_id": "lot_micro",
		"upt_capacity": 1,
		"upt_occupied": 1,
		"visual_state": "ativo_concluido",
		"building_type": "kitnet_simples",
		"monthly_revenue": 1334.34,
		"monthly_cost": 459.0,
		"monthly_property_tax": 0.0,
		"monthly_income": 875.34,
		"kitnet_total_units": 6.0,
		"kitnet_occupied_units": 2.0,
		"kitnet_occupied_people": 4.0,
	}
	var lot_node_data := {
		"building_text": "Kitnet Simples",
		"visual_state_text": "Ativo concluído",
		"can_build": false
	}

	var view_model: Dictionary = LotPanelViewModelScript.build(lot_data, kitnet, lot_node_data, {"cash": 10000.0, "cash_text": "R$ 10.000,00"})
	var income_text := str(view_model.get("income_label", ""))
	assert_true(income_text.contains("Ocupação: 2/6 quartos alugados | 4 pessoas"), "Painel do lote deve mostrar quartos alugados e pessoas")

func test_lot_info_panel_prefers_backend_lot_financials_over_visual_node() -> void:
	var original_map_lots := GameState.get_map_lots_snapshot()
	var lot_id := "Lot_PANEL_BACKEND"
	GameState.map_lots[lot_id] = {
		"lot_id": lot_id,
		"monthly_cost": 229.96,
		"monthly_property_tax": 64.92,
		"monthly_income": 438.55,
	}
	var fake_lot := FakeLotForInfoPanel.new()
	fake_lot.lot_id = lot_id
	var panel := LotInfoPanel.new()
	panel.selected_lot = fake_lot

	assert_almost_eq(float(panel.call("_get_lot_float", "monthly_cost", 0.0)), 229.96, 0.01)
	assert_almost_eq(float(panel.call("_get_lot_float", "monthly_property_tax", 0.0)), 64.92, 0.01)
	assert_almost_eq(float(panel.call("_get_lot_float", "monthly_income", 0.0)), 438.55, 0.01)

	fake_lot.free()
	panel.free()
	GameState.map_lots = original_map_lots

# ====================================================================
# FINANCIAL STATEMENT PANEL
# ====================================================================

func test_financial_panel_script_loads() -> void:
	assert_not_null(FinancialStatementPanel, "FinancialStatementPanel.gd deve ser carregável")
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)
	assert_eq(panel.panel_type, "EXTRATO", "panel_type deve ser EXTRATO")
	assert_eq(panel.panel_title, "Financeiro", "panel_title deve ser Financeiro")

func test_financial_panel_constants() -> void:
	assert_eq(FinancialStatementPanel.PANEL_WIDTH, 430, "Largura responsiva 430")
	assert_eq(FinancialStatementPanel.PANEL_HEIGHT, 520, "Altura padrão 520")
	assert_eq(FinancialStatementPanel.SUMMARY_HEIGHT, 150, "Altura do resumo responsivo 150")

func test_financial_panel_filter_enum() -> void:
	assert_eq(FinancialStatementPanel.Filter.TODOS, 0, "TODOS deve ser 0")
	assert_eq(FinancialStatementPanel.Filter.RECEITAS, 1, "RECEITAS deve ser 1")
	assert_eq(FinancialStatementPanel.Filter.DESPESAS, 2, "DESPESAS deve ser 2")
	assert_eq(FinancialStatementPanel.Filter.MENSALIDADES, 3, "MENSALIDADES deve ser 3")
	assert_eq(FinancialStatementPanel.Filter.CONTAS, 4, "CONTAS deve ser 4")
	assert_eq(FinancialStatementPanel.Filter.LEILOES, 5, "LEILOES deve ser 5")
	assert_eq(FinancialStatementPanel.Filter.CONSTRUCOES, 6, "CONSTRUCOES deve ser 6")

func test_financial_panel_category_config() -> void:
	var config = FinancialStatementPanel.CATEGORY_CONFIG
	assert_has(config, "monthly_income", "Deve ter monthly_income")
	assert_has(config, "bill_payment", "Deve ter bill_payment")
	assert_has(config, "land_purchase", "Deve ter land_purchase")
	assert_has(config, "construction", "Deve ter construction")
	assert_has(config, "auction_land_purchase", "Deve ter auction_land_purchase")
	assert_eq(config["monthly_income"]["type"], "income", "monthly_income deve ser income")
	assert_eq(config["bill_payment"]["type"], "expense", "bill_payment deve ser expense")

func test_financial_panel_initializes_ui_nodes() -> void:
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_not_null(panel.get("_title_label"), "_title_label deve existir")
	assert_not_null(panel.get("_summary_panel"), "_summary_panel deve existir")
	assert_not_null(panel.get("_summary_label"), "_summary_label deve existir")
	assert_not_null(panel.get("_filter_buttons"), "_filter_buttons deve existir")
	assert_not_null(panel.get("_scroll_container"), "_scroll_container deve existir")
	assert_not_null(panel.get("_entries_container"), "_entries_container deve existir")
	assert_not_null(panel.get("_empty_label"), "_empty_label deve existir")
	assert_true(panel.get("_filter_buttons") is GridContainer, "Filtros do Extrato devem quebrar em grade responsiva")
	assert_eq(
		panel.get("_scroll_container").mouse_filter,
		Control.MOUSE_FILTER_STOP,
		"Scroll do Extrato deve capturar roda do mouse sem acionar zoom do mapa"
	)

func test_financial_panel_shows_summary() -> void:
	var original_player := GameState.player.duplicate(true)
	GameState.player = Participant.create_player(50000.0, 5000.0, 200000.0)

	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var summary_text: String = panel.get("_summary_label").text
	assert_true(summary_text.length() > 0, "Texto do resumo não deve estar vazio")
	assert_true(summary_text.contains("R$"), "Resumo deve conter valores em R$")
	assert_true(summary_text.contains("Caixa"), "Resumo deve conter Caixa")
	assert_true(summary_text.contains("Patrimônio"), "Resumo deve conter Patrimônio")

	GameState.player = original_player

func test_financial_panel_has_filter_buttons() -> void:
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var filter_box = panel.get("_filter_buttons")
	assert_true(filter_box.get_child_count() >= 7, "Deve ter 7 botões de filtro")

	var btn_texts := []
	for child in filter_box.get_children():
		if child is Button:
			btn_texts.append(child.text)
	assert_true("Todos" in btn_texts, "Botão 'Todos' deve existir")
	assert_true("Receitas" in btn_texts, "Botão 'Receitas' deve existir")
	assert_true("Desp." in btn_texts, "Botão 'Desp.' deve existir")
	assert_true("Mensal" in btn_texts, "Botão 'Mensal' deve existir")
	assert_true("Contas" in btn_texts, "Botão 'Contas' deve existir")
	assert_true("Leilões" in btn_texts, "Botão 'Leilões' deve existir")
	assert_true("Obras" in btn_texts, "Botão 'Obras' deve existir")

func test_financial_panel_filter_by_flow() -> void:
	# Testa o método _filter_by_flow diretamente
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)

	var entries := [
		{"flow_type": "income", "amount": 1000.0, "category": "monthly_income"},
		{"flow_type": "expense", "amount": -500.0, "category": "bill_payment"},
		{"flow_type": "income", "amount": 200.0, "category": "monthly_income"},
	]

	var income_result = panel._filter_by_flow(entries, "income")
	var expense_result = panel._filter_by_flow(entries, "expense")

	assert_eq(income_result.size(), 2, "2 entradas de receita")
	assert_eq(expense_result.size(), 1, "1 entrada de despesa")

func test_financial_panel_filter_by_category() -> void:
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)

	var entries := [
		{"category": "monthly_income", "amount": 1000.0},
		{"category": "monthly_expense", "amount": -300.0},
		{"category": "bill_payment", "amount": -500.0},
		{"category": "land_purchase", "amount": -2000.0},
	]

	var prefix_result = panel._filter_by_category_prefix(entries, "monthly")
	assert_eq(prefix_result.size(), 2, "2 entradas mensais (income + expense)")

	var exact_result = panel._filter_by_category(entries, "bill_payment")
	assert_eq(exact_result.size(), 1, "1 pagamento de conta")

	var source_result = panel._filter_by_source(entries, "land")
	# land_purchase tem source_module = "land" em transações reais
	assert_eq(source_result.size(), 0, "Nenhuma com source_module='land' (category filter diferente)")

func test_financial_panel_filter_by_source() -> void:
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)

	var entries := [
		{"category": "monthly_income", "source_module": "core", "amount": 1000.0},
		{"category": "auction_land_purchase", "source_module": "auction", "amount": -5000.0},
		{"category": "construction", "source_module": "construction", "amount": -3000.0},
		{"category": "land_purchase", "source_module": "land", "amount": -2000.0},
	]

	var auction_result = panel._filter_by_source(entries, "auction")
	assert_eq(auction_result.size(), 1, "1 entrada de leilão")

	var construction_result = panel._filter_by_source(entries, "construction")
	assert_eq(construction_result.size(), 1, "1 entrada de construção")

func test_financial_panel_event_subscriptions() -> void:
	var panel := FinancialStatementPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	# Emite eventos - não deve crashar
	EventBus.emit("month_processed", {"monthly_result": 1000.0})
	EventBus.emit("bills_paid", {"total_paid": 500.0})
	EventBus.emit("lot_purchased", {"lot_id": "Lot_00_00", "participant_id": "player"})
	EventBus.emit("building_constructed", {"lot_id": "Lot_00_00", "building_id": "casa"})
	EventBus.emit("auction_finalized", {"lot_id": "Lot_00_00", "winner_id": "player"})
	await get_tree().process_frame

	assert_true(true, "5 event subscriptions ativas sem erro")

# ====================================================================
# PORTFOLIO PANEL
# ====================================================================

func test_portfolio_panel_script_loads() -> void:
	assert_not_null(PortfolioPanel, "PortfolioPanel.gd deve ser carregável")
	var panel := PortfolioPanel.new()
	add_child_autofree(panel)
	assert_eq(panel.panel_type, "CARTEIRA", "panel_type deve ser CARTEIRA")
	assert_eq(panel.panel_title, "Papéis", "panel_title deve ser Papéis")

func test_portfolio_panel_constants() -> void:
	assert_eq(PortfolioPanel.PANEL_WIDTH, 430, "Largura responsiva 430")
	assert_eq(PortfolioPanel.PANEL_HEIGHT, 540, "Altura padrão 540")
	assert_eq(PortfolioPanel.SUMMARY_HEIGHT, 92, "Altura do resumo 92")

func test_portfolio_panel_stock_asset_types() -> void:
	assert_true(PortfolioPanel.STOCK_ASSET_TYPES.has("stock"), "Carteira deve aceitar asset type stock")
	assert_true(PortfolioPanel.STOCK_ASSET_TYPES.has("share"), "Carteira deve aceitar asset type share")
	assert_true(PortfolioPanel.STOCK_ASSET_TYPES.has("equity"), "Carteira deve aceitar asset type equity")

func test_portfolio_panel_initializes_ui_nodes() -> void:
	var panel := PortfolioPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_not_null(panel.get("_title_label"), "_title_label deve existir")
	assert_not_null(panel.get("_market_button"), "_market_button deve existir")
	assert_not_null(panel.get("_market_dialog"), "_market_dialog deve existir")
	assert_not_null(panel.get("_summary_label"), "_summary_label deve existir")
	assert_not_null(panel.get("_scroll_container"), "_scroll_container deve existir")
	assert_not_null(panel.get("_content_container"), "_content_container deve existir")
	assert_not_null(panel.get("_empty_label"), "_empty_label deve existir")

func test_investment_market_dialog_builds_stock_analysis() -> void:
	var analysis := InvestmentMarketDialog.build_stock_analysis(
		{
			"ticker": "ENIP3",
			"name": "Energia Imperial",
			"sector": "energia",
			"initial_price": 32.0,
			"annual_dividend_yield": 0.08,
			"risk": "low_medium",
			"volatility": 0.14,
		},
		{
			"ticker": "ENIP3",
			"quantity": 100,
			"average_price": 30.0,
			"market_value": 3200.0,
			"monthly_dividend": 21.3333,
		},
		50
	)

	assert_true(str(analysis.get("title", "")).contains("ENIP3"), "Análise deve identificar ticker")
	assert_true(str(analysis.get("order", "")).contains("50 papeis"), "Análise deve simular ordem")
	assert_eq((analysis.get("rows", []) as Array).size(), 7, "Análise deve incluir preço médio quando há posição")
	assert_eq((analysis.get("holding_rows", []) as Array).size(), 4, "Posição deve incluir preço médio de compra")
	assert_true(str(analysis.get("rows", [])).contains("Preco medio compra"), "Análise deve mostrar o preço médio comprado")
	assert_true(str(analysis.get("holding_rows", [])).contains("R$ 30.00"), "Posição deve mostrar valor médio pago")

func test_investment_market_dialog_summary_lists_player_papers_and_dividends() -> void:
	var original_player: Dictionary = GameState.player.duplicate(true)
	var original_stock_types: Dictionary = GameState.stock_types.duplicate(true)
	GameState.stock_types = {
		"AGUA3": {
			"ticker": "AGUA3",
			"name": "Aguas do Reino",
			"sector": "saneamento",
			"current_price": 25.0,
			"initial_price": 25.0,
			"annual_dividend_yield": 0.0533,
			"risk": "low",
			"volatility": 0.10,
		},
		"ENIP3": {
			"ticker": "ENIP3",
			"name": "Energia Imperial",
			"sector": "energia",
			"current_price": 32.0,
			"initial_price": 32.0,
			"annual_dividend_yield": 0.08,
			"risk": "medium",
			"volatility": 0.14,
		}
	}
	GameState.player = Participant.create_player(10000.0, 0.0, 10000.0)
	GameState.player["assets"] = [
		{
			"type": "stock",
			"ticker": "ENIP3",
			"name": "Energia Imperial",
			"quantity": 100,
			"average_price": 30.0,
			"current_price": 32.0,
			"market_value": 3200.0,
			"annual_dividend_yield": 0.08,
			"monthly_dividend": 21.3333,
		},
		{
			"type": "stock",
			"ticker": "AGUA3",
			"name": "Aguas do Reino",
			"quantity": 200,
			"average_price": 22.0,
			"current_price": 25.0,
			"market_value": 5000.0,
			"annual_dividend_yield": 0.0533,
			"monthly_dividend": 22.2083,
		}
	]
	for index in range(10):
		var ticker := "PAP%02d" % index
		var price := 10.0 + float(index)
		var quantity := 10 + index
		var market_value := price * float(quantity)
		GameState.stock_types[ticker] = {
			"ticker": ticker,
			"name": "Papel Teste %02d" % index,
			"sector": "teste",
			"current_price": price,
			"initial_price": price,
			"annual_dividend_yield": 0.06,
			"risk": "low",
			"volatility": 0.10,
		}
		(GameState.player["assets"] as Array).append({
			"type": "stock",
			"ticker": ticker,
			"name": "Papel Teste %02d" % index,
			"quantity": quantity,
			"average_price": price,
			"current_price": price,
			"market_value": market_value,
			"annual_dividend_yield": 0.06,
			"monthly_dividend": market_value * 0.06 / 12.0,
		})

	var dialog := InvestmentMarketDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.call("_ensure_ui")
	dialog.call("_refresh_stock_selector")
	dialog.call("_refresh")

	var summary_text := _collect_label_text(dialog.get("_portfolio_rows"))
	assert_true(summary_text.contains("AGUA3"), "Resumo superior deve listar papel AGUA3 da carteira")
	assert_true(summary_text.contains("ENIP3"), "Resumo superior deve listar papel ENIP3 da carteira")
	assert_eq((dialog.get("_portfolio_rows") as VBoxContainer).get_child_count(), 12, "Tabela deve listar os 12 papéis em linhas separadas")
	assert_true(dialog.get("_portfolio_scroll") is ScrollContainer, "Lista de papéis deve ficar dentro de uma área com rolagem")
	assert_true(_collect_label_text(dialog).contains("Valor atual"), "Cabeçalho deve organizar a coluna de valor")
	assert_true(_collect_label_text(dialog).contains("Dividendos/mês"), "Cabeçalho deve organizar a coluna de dividendos")
	assert_true(str(dialog.get("_summary_label").text).contains("Valor em papeis"), "Resumo deve manter soma do valor dos papeis")
	assert_true(str(dialog.get("_summary_label").text).contains("Dividendos/mês"), "Resumo deve manter soma dos dividendos")

	GameState.player = original_player
	GameState.stock_types = original_stock_types

func test_investment_market_dialog_buy_reports_insufficient_cash() -> void:
	var original_player: Dictionary = GameState.player.duplicate(true)
	var original_stock_types: Dictionary = GameState.stock_types.duplicate(true)
	GameState.stock_types = {
		"TEST3": {
			"ticker": "TEST3",
			"name": "Teste Imperial",
			"sector": "teste",
			"current_price": 100.0,
			"initial_price": 100.0,
			"annual_dividend_yield": 0.06,
			"risk": "low",
			"volatility": 0.10,
		}
	}
	GameState.player = Participant.create_player(50.0, 0.0, 50.0)

	var dialog := InvestmentMarketDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.call("_ensure_ui")
	dialog.call("_refresh_stock_selector")
	dialog.get("_quantity_spin").value = 1
	dialog.call("_refresh")

	var quantity_spin: SpinBox = dialog.get("_quantity_spin")
	assert_eq(int(quantity_spin.min_value), 0, "Quantidade deve aceitar zero como ordem neutra")
	assert_eq(int(quantity_spin.max_value), 1000, "Quantidade deve limitar compra/venda a 1000 papeis por empresa")

	var buy_button: Button = dialog.get("_buy_button")
	assert_false(buy_button.disabled, "Comprar deve aceitar clique e mostrar motivo quando caixa nao cobre")
	assert_true(str(dialog.get("_message_label").text).contains("Caixa insuficiente"), "Janela deve explicar caixa insuficiente antes do clique")

	buy_button.pressed.emit()
	await get_tree().process_frame
	assert_true(str(dialog.get("_message_label").text).contains("Caixa insuficiente"), "Clique deve retornar motivo do backend")
	assert_eq((GameState.player.get("assets", []) as Array).size(), 0, "Compra rejeitada nao deve criar papel")

	GameState.player = original_player
	GameState.stock_types = original_stock_types

func test_investment_market_dialog_buy_button_executes_purchase() -> void:
	var original_player: Dictionary = GameState.player.duplicate(true)
	var original_stock_types: Dictionary = GameState.stock_types.duplicate(true)
	GameState.stock_types = {
		"TEST3": {
			"ticker": "TEST3",
			"name": "Teste Imperial",
			"sector": "teste",
			"current_price": 100.0,
			"initial_price": 100.0,
			"annual_dividend_yield": 0.06,
			"risk": "low",
			"volatility": 0.10,
		}
	}
	GameState.player = Participant.create_player(500.0, 0.0, 500.0)

	var dialog := InvestmentMarketDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.call("_ensure_ui")
	dialog.call("_refresh_stock_selector")
	dialog.get("_quantity_spin").value = 2
	dialog.call("_refresh")

	var buy_button: Button = dialog.get("_buy_button")
	assert_false(buy_button.disabled, "Comprar deve ficar clicavel para ordem coberta pelo caixa")
	buy_button.pressed.emit()
	await get_tree().process_frame

	assert_true(str(dialog.get("_message_label").text).contains("Compra realizada"), "Clique deve executar compra e exibir sucesso")
	assert_eq(int((GameState.player.get("assets", []) as Array)[0].get("quantity", 0)), 2, "Compra deve criar posicao em papeis")
	assert_almost_eq(float(GameState.player.get("cash", 0.0)), 300.0, 0.01, "Compra deve descontar caixa")

	GameState.player = original_player
	GameState.stock_types = original_stock_types

func test_investment_market_dialog_zero_quantity_keeps_buy_disabled() -> void:
	var original_player: Dictionary = GameState.player.duplicate(true)
	var original_stock_types: Dictionary = GameState.stock_types.duplicate(true)
	GameState.stock_types = {
		"TEST3": {
			"ticker": "TEST3",
			"name": "Teste Imperial",
			"sector": "teste",
			"current_price": 100.0,
			"initial_price": 100.0,
			"annual_dividend_yield": 0.06,
			"risk": "low",
			"volatility": 0.10,
		}
	}
	GameState.player = Participant.create_player(500.0, 0.0, 500.0)

	var dialog := InvestmentMarketDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.call("_ensure_ui")
	dialog.call("_refresh_stock_selector")
	dialog.get("_quantity_spin").value = 0
	dialog.call("_refresh")

	assert_true(dialog.get("_buy_button").disabled, "Comprar deve ficar desabilitado para quantidade zero")
	assert_true(str(dialog.get("_message_label").text).contains("1 a 1000"), "Janela deve orientar intervalo valido")

	GameState.player = original_player
	GameState.stock_types = original_stock_types

func test_portfolio_panel_shows_empty_when_no_papers() -> void:
	var original_assets = GameState.player.get("assets", []).duplicate(true)
	GameState.player["assets"] = []

	var panel := PortfolioPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_true(panel.get("_empty_label").visible, "Label vazio deve estar visível sem papéis")
	assert_true(str(panel.get("_summary_label").text).contains("Papéis na carteira: 0"), "Resumo deve indicar zero papéis")
	assert_true(_collect_label_text(panel).contains("Papéis disponíveis"), "Carteira vazia deve mostrar catálogo disponível")

	GameState.player["assets"] = original_assets

func test_portfolio_panel_lists_stock_holdings_and_dividends() -> void:
	var original_assets = GameState.player.get("assets", []).duplicate(true)
	GameState.player["assets"] = [
		{
			"id": "ENIP3",
			"type": "stock",
			"ticker": "ENIP3",
			"quantity": 100,
			"market_value": 3200.0,
		},
	]

	var panel := PortfolioPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_false(panel.get("_empty_label").visible, "Label vazio deve estar escondido quando há papéis")

	var summary_text: String = panel.get("_summary_label").text
	assert_true(summary_text.contains("Papéis na carteira: 1"), "Resumo deve contar papéis")
	assert_true(summary_text.contains("Valor em papéis: R$ 3.200,00"), "Resumo deve mostrar valor em papéis")
	assert_true(summary_text.contains("Dividendos/mês: R$"), "Resumo deve calcular dividendos mensais")
	assert_false(summary_text.contains("Dividendos/mês: R$ 0,00"), "Resumo não deve zerar dividendos de papel válido")

	var content_text := _collect_label_text(panel)
	assert_true(content_text.contains("ENIP3"), "Lista deve exibir ticker ENIP3")
	assert_true(content_text.contains("Energia Imperial"), "Lista deve exibir nome da ação")
	assert_true(content_text.contains("100 papéis"), "Lista deve exibir quantidade")
	assert_true(content_text.contains("Dividendos/mês: R$"), "Lista deve exibir dividendo mensal individual")

	GameState.player["assets"] = original_assets

func test_portfolio_panel_event_subscriptions() -> void:
	var panel := PortfolioPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	EventBus.emit("month_processed", {"monthly_result": 1000.0})
	EventBus.emit("stock_purchased", {"ticker": "ENIP3", "quantity": 10})
	EventBus.emit("stock_sold", {"ticker": "ENIP3", "quantity": 5})
	await get_tree().process_frame

	assert_true(true, "3 event subscriptions ativas sem erro")

# ====================================================================
# VENTURE RETURNS PANEL
# ====================================================================

func test_venture_returns_panel_script_loads() -> void:
	assert_not_null(VentureReturnsPanel, "VentureReturnsPanel.gd deve ser carregável")
	var panel := VentureReturnsPanel.new()
	add_child_autofree(panel)
	assert_eq(panel.panel_type, "EMPREENDIMENTOS", "panel_type deve ser EMPREENDIMENTOS")
	assert_eq(panel.panel_title, "Imóveis e negócios", "panel_title deve ser Imóveis e negócios")

func test_venture_returns_panel_initializes_ui_nodes() -> void:
	var panel := VentureReturnsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_not_null(panel.get("_title_label"), "_title_label deve existir")
	assert_not_null(panel.get("_summary_label"), "_summary_label deve existir")
	assert_not_null(panel.get("_scroll_container"), "_scroll_container deve existir")
	assert_not_null(panel.get("_content_container"), "_content_container deve existir")
	assert_not_null(panel.get("_empty_label"), "_empty_label deve existir")

func test_venture_returns_panel_shows_empty_when_no_buildings() -> void:
	var original_assets = GameState.player.get("assets", []).duplicate(true)
	GameState.player["assets"] = []

	var panel := VentureReturnsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_true(panel.get("_empty_label").visible, "Label vazio deve estar visível sem empreendimentos")
	assert_true(str(panel.get("_summary_label").text).contains("Empreendimentos: 0"), "Resumo deve indicar zero empreendimentos")

	GameState.player["assets"] = original_assets

func test_venture_returns_panel_lists_monthly_return_by_asset() -> void:
	var original_assets = GameState.player.get("assets", []).duplicate(true)
	var casa := GameState.get_building_data("casa_simples")
	var loja := GameState.get_building_data("loja_pequena")
	GameState.player["assets"] = [
		{
			"id": "Lot_00_00_casa",
			"type": "building",
			"building_type": "casa_simples",
			"category": "residential",
			"landplot_id": "Lot_00_00",
			"neighborhood_id": "nova_esperanca",
			"market_value": casa.get("cost", 85000.0),
			"monthly_revenue": casa.get("monthly_revenue"),
			"monthly_cost": casa.get("monthly_cost"),
			"monthly_property_tax": casa.get("monthly_property_tax"),
			"monthly_income": casa.get("monthly_income"),
			"residential_capacity": 6.0,
			"residential_occupied_people": 4.0,
			"residential_occupancy_rate": 4.0 / 6.0,
			"salary_rent_total_units": 1.0,
			"salary_rent_occupied_units": 0.67,
			"salary_rent_occupied_people": 4.0,
		},
		{
			"id": "Lot_00_02_kitnet",
			"type": "building",
			"building_type": "kitnet_simples",
			"category": "residential",
			"landplot_id": "Lot_00_02",
			"neighborhood_id": "nova_esperanca",
			"market_value": 150000.0,
			"monthly_revenue": 1334.34,
			"monthly_cost": 459.0,
			"monthly_property_tax": 0.0,
			"monthly_income": 875.34,
			"kitnet_total_units": 6.0,
			"kitnet_occupied_units": 2.0,
			"kitnet_occupied_people": 4.0,
		},
		{
			"id": "Lot_00_01_loja",
			"type": "building",
			"building_type": "loja_pequena",
			"category": "commercial",
			"landplot_id": "Lot_00_01",
			"neighborhood_id": "nova_esperanca",
			"market_value": loja.get("cost", 90000.0),
			"monthly_revenue": loja.get("monthly_revenue"),
			"monthly_cost": loja.get("monthly_cost"),
			"monthly_property_tax": loja.get("monthly_property_tax"),
			"monthly_income": loja.get("monthly_income"),
			"operational_risk_score": 0.18,
			"operational_status_label": "Estável",
			"operational_professional_status_label": "sem exigência",
			"operational_reason_label": "operação estável",
		},
	]

	var panel := VentureReturnsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var summary_text := str(panel.get("_summary_label").text)
	assert_false(panel.get("_empty_label").visible, "Label vazio deve ficar escondido com empreendimentos")
	assert_true(summary_text.contains("Empreendimentos: 3"), "Resumo deve contar três empreendimentos")
	var total_gross: float = float(casa.get("monthly_revenue", 0.0)) + 1334.34 + float(loja.get("monthly_revenue", 0.0))
	var total_cost: float = (
		float(casa.get("monthly_cost", 0.0))
		+ float(casa.get("monthly_property_tax", 0.0))
		+ 459.0
		+ float(loja.get("monthly_cost", 0.0))
		+ float(loja.get("monthly_property_tax", 0.0))
	)
	var total_net: float = float(casa.get("monthly_income", 0.0)) + 875.34 + float(loja.get("monthly_income", 0.0))
	assert_true(summary_text.contains("Bruto mensal: %s" % BasePanelViewModelScript.format_money(total_gross)), "Resumo deve somar bruto mensal")
	assert_true(summary_text.contains("Custos: %s" % BasePanelViewModelScript.format_money(total_cost)), "Resumo deve somar utilidades + IPTU")
	assert_true(summary_text.contains("Líquido mensal: %s" % BasePanelViewModelScript.format_money(total_net)), "Resumo deve somar líquido mensal")

	var content_text := _collect_label_text(panel)
	assert_true(content_text.contains("Casa Simples"), "Lista deve exibir Casa Simples")
	assert_true(content_text.contains("Kitnet Simples"), "Lista deve exibir Kitnet Simples")
	assert_true(content_text.contains("Loja Pequena"), "Lista deve exibir Loja Pequena")
	assert_true(content_text.contains("Ocupação: 4/6 pessoas morando"), "Empreendimentos deve exibir pessoas morando em casas")
	assert_false(content_text.contains("0.67/1 unidades ocupadas"), "Empreendimentos nao deve usar texto generico para casas")
	assert_true(content_text.contains("Ocupação: 2/6 quartos alugados | 4 pessoas"), "Empreendimentos deve exibir ocupação residencial")
	assert_true(content_text.contains("Líquido R$ 900,00"), "Lista deve exibir líquido individual da Loja Pequena")
	assert_true(content_text.contains("Risco 18%"), "Lista deve exibir risco operacional")
	assert_true(content_text.contains("Operação Estável"), "Lista deve exibir status operacional")

	GameState.player["assets"] = original_assets

# ====================================================================
# AUCTIONS PANEL
# ====================================================================

func test_auctions_panel_script_loads() -> void:
	assert_not_null(AuctionsPanel, "AuctionsPanel.gd deve ser carregável")
	var panel := AuctionsPanel.new()
	add_child_autofree(panel)
	assert_eq(panel.panel_type, "LEILÕES", "panel_type deve ser LEILÕES")
	assert_eq(panel.panel_title, "Ativos", "panel_title deve ser Ativos")

func test_auctions_panel_initializes_ui_nodes() -> void:
	var panel := AuctionsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	assert_not_null(panel.get("_title_label"), "_title_label deve existir")
	assert_not_null(panel.get("_summary_label"), "_summary_label deve existir")
	assert_not_null(panel.get("_scroll_container"), "_scroll_container deve existir")
	assert_not_null(panel.get("_auctions_container"), "_auctions_container deve existir")
	assert_not_null(panel.get("_empty_label"), "_empty_label deve existir")

	var filter_buttons: Array = panel.get("_filter_buttons")
	assert_eq(filter_buttons.size(), 3, "Painel deve ter 3 filtros")
	assert_eq((filter_buttons[0] as Button).button_group, (filter_buttons[1] as Button).button_group, "Filtros devem compartilhar ButtonGroup")

func test_auctions_panel_lists_only_active_auctions() -> void:
	var original_auctions := GameState.get_auctions_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	GameState.map_lots = {
		"Lot_A": {
			"lot_id": "Lot_A",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D"
		},
		"Lot_B": {
			"lot_id": "Lot_B",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D"
		}
	}
	GameState.auctions = {
		"auction_active": {
			"id": "auction_active",
			"lot_id": "Lot_A",
			"status": "active",
			"minimum_bid": 1000.0,
			"current_bid": 0.0,
			"minimum_increment": 1.0,
			"days_remaining": 1,
			"duration_days": 1,
			"requested_by": "player",
			"bids": []
		},
		"auction_closed": {
			"id": "auction_closed",
			"lot_id": "Lot_B",
			"status": "closed",
			"minimum_bid": 2000.0,
			"current_bid": 2000.0,
			"winner_id": "npc_001",
			"bids": []
		}
	}

	var panel := AuctionsPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var panel_text := _collect_label_text(panel)
	assert_true(panel_text.contains("Lot_A"), "Leilão ativo deve aparecer")
	assert_false(panel_text.contains("Lot_B"), "Leilão fechado não deve aparecer na aba de ativos")
	assert_true(str(panel.get("_summary_label").text).contains("Ativos: 1"), "Resumo deve contar apenas leilões ativos")

	GameState.auctions = original_auctions
	GameState.map_lots = original_map_lots

func test_auction_detail_dialog_builds_land_projection() -> void:
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_hour := GameState.current_hour
	var original_minute := GameState.current_minute
	var original_second := GameState.current_second
	var original_realtime_clock_enabled := GameState.realtime_clock_enabled
	GameState.realtime_clock_enabled = false
	GameState.current_hour = 8
	GameState.current_minute = 0
	GameState.current_second = 0
	GameState.map_lots = {
		"Lot_Detail": {
			"lot_id": "Lot_Detail",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"zone": "oeste",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0,
			"price": 32000.0
		}
	}
	var auction := {
		"id": "auction_detail_land",
		"type": "public_land",
		"status": "active",
		"lot_id": "Lot_Detail",
		"minimum_bid": 22400.0,
		"current_bid": 0.0,
		"minimum_increment": 1.0,
		"days_remaining": 1,
		"duration_days": 1,
		"appraisal_value": 32000.0,
		"highest_bidder_id": "",
		"bids": []
	}

	var detail: Dictionary = AuctionDetailDialog.build_detail_data(auction)
	var detail_text := str(detail.get("title", "")) + "\n"
	for row: Dictionary in detail.get("auction_rows", []):
		detail_text += str(row.get("label", "")) + " " + str(row.get("value", "")) + "\n"
	for row: Dictionary in detail.get("financial_rows", []):
		detail_text += str(row.get("label", "")) + " " + str(row.get("value", "")) + "\n"

	assert_true(str(detail.get("subtitle", "")).contains("Lot_Detail"), "Popup deve identificar o lote")
	assert_true(detail_text.contains("Contador"), "Leilao publico deve mostrar contador regressivo")
	assert_true(detail_text.contains("Encerra em 16h 00min 00s"), "Contador deve mostrar horas, minutos e segundos restantes do leilao publico")
	assert_true(detail_text.contains("Lucro bruto mensal"), "Popup deve calcular bruto mensal projetado")
	assert_true(detail_text.contains("Lucro liquido mensal"), "Popup deve calcular liquido mensal projetado")
	assert_true(detail_text.contains("Investimento inicial"), "Popup deve mostrar entrada total estimada")

	GameState.map_lots = original_map_lots
	GameState.current_hour = original_hour
	GameState.current_minute = original_minute
	GameState.current_second = original_second
	GameState.realtime_clock_enabled = original_realtime_clock_enabled

func test_auction_detail_dialog_private_sale_shows_countdown_and_seller_decision_buttons() -> void:
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_hour := GameState.current_hour
	var original_minute := GameState.current_minute
	var original_second := GameState.current_second
	var original_realtime_clock_enabled := GameState.realtime_clock_enabled
	GameState.realtime_clock_enabled = false
	GameState.current_hour = 8
	GameState.current_minute = 0
	GameState.current_second = 0
	GameState.map_lots = {
		"Lot_Private_Detail": {
			"lot_id": "Lot_Private_Detail",
			"owner_id": "player",
			"status": "in_auction",
			"neighborhood_name": "Nova Esperança",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"zone": "oeste",
			"upt_capacity": 1,
			"upt_occupied": 0,
			"price": 33000.0,
			"monthly_revenue": 0.0,
			"monthly_cost": 0.0,
			"monthly_property_tax": 0.0,
			"monthly_income": 0.0
		}
	}
	var active_auction := {
		"id": "auction_private_detail",
		"type": "private_sale",
		"status": "active",
		"seller_id": "player",
		"lot_id": "Lot_Private_Detail",
		"asking_price": 33000.0,
		"minimum_bid": 26400.0,
		"current_bid": 27723.16,
		"minimum_increment": 1.0,
		"highest_bidder_id": "npc_002",
		"days_remaining": 1,
		"duration_days": 1,
		"appraisal_value": 33000.0,
		"bids": []
	}

	var dialog := AuctionDetailDialog.new()
	add_child_autofree(dialog)
	await get_tree().process_frame
	dialog.show_auction_data(active_auction)

	assert_true(_collect_label_text(dialog).contains("Contador"), "Venda privada deve mostrar contador regressivo")
	assert_true(_collect_label_text(dialog).contains("16h 00min 00s para aceitar ou recusar"), "Contador deve mostrar prazo de decisao em horas, minutos e segundos")
	var accept_button: Button = dialog.get("_accept_private_sale_button")
	var reject_button: Button = dialog.get("_reject_private_sale_button")
	assert_true(accept_button.visible, "Vendedor deve ver a ação de aceitar lance")
	assert_false(accept_button.disabled, "Aceite deve ficar disponivel antes do prazo vencer")
	assert_true(reject_button.visible, "Vendedor deve ver a ação de recusar venda")
	assert_false(reject_button.disabled, "Recusa deve ficar disponivel antes do prazo vencer")

	var expired_auction := active_auction.duplicate(true)
	expired_auction["status"] = "expired"
	expired_auction["days_remaining"] = 0
	dialog.show_auction_data(expired_auction)
	assert_false(accept_button.visible, "Aceite nao deve ficar disponivel depois do prazo")
	assert_false(reject_button.visible, "Recusa nao deve ficar disponivel depois do prazo")
	assert_true(_collect_label_text(dialog).contains("Prazo encerrado sem venda"), "Contador deve mostrar expiracao sem transferencia")

	GameState.map_lots = original_map_lots
	GameState.current_hour = original_hour
	GameState.current_minute = original_minute
	GameState.current_second = original_second
	GameState.realtime_clock_enabled = original_realtime_clock_enabled

func test_auction_detail_dialog_builds_concession_projection() -> void:
	var original_hour := GameState.current_hour
	var original_minute := GameState.current_minute
	var original_second := GameState.current_second
	GameState.current_hour = 8
	GameState.current_minute = 0
	GameState.current_second = 0
	var auction := {
		"id": "auction_detail_concession",
		"type": "concession",
		"status": "active",
		"concession_id": "energia_urbana",
		"concession_name": "Concessao de Energia Urbana",
		"service_type": "energia",
		"minimum_bid": 450000.0,
		"current_bid": 0.0,
		"minimum_increment": 1.0,
		"days_remaining": 1,
		"duration_days": 1,
		"appraisal_value": 900000.0,
		"term_years": 5,
		"highest_bidder_id": "",
		"bids": []
	}

	var detail: Dictionary = AuctionDetailDialog.build_detail_data(auction)
	var detail_text := str(detail.get("subtitle", "")) + "\n"
	for row: Dictionary in detail.get("auction_rows", []):
		detail_text += str(row.get("label", "")) + " " + str(row.get("value", "")) + "\n"
	for row: Dictionary in detail.get("financial_rows", []):
		detail_text += str(row.get("label", "")) + " " + str(row.get("value", "")) + "\n"

	assert_true(str(detail.get("title", "")).contains("concessao"), "Popup deve diferenciar concessao")
	assert_true(detail_text.contains("Contador"), "Leilao de concessao deve mostrar contador regressivo")
	assert_true(detail_text.contains("Encerra em 16h 00min 00s"), "Contador deve mostrar horas, minutos e segundos restantes da concessao")
	assert_true(detail_text.contains("Lucro liquido mensal"), "Concessao deve mostrar liquido mensal")
	assert_true(detail_text.contains("Lucro no contrato"), "Concessao deve mostrar resultado do contrato")
	assert_true(detail_text.contains("R$ 450000.00"), "Concessao deve exibir entrada por lance")
	GameState.current_hour = original_hour
	GameState.current_minute = original_minute
	GameState.current_second = original_second

func test_governance_detail_dialog_builds_institutional_context() -> void:
	var detail: Dictionary = GovernanceDetailDialog.build_detail_data({
		"kind": "governance_local",
		"organ_name": "Posto do Governo Imperial",
		"region_name": "Nova Esperanca"
	})
	var function_rows: Array = detail.get("function_rows", [])
	var player_rows: Array = detail.get("player_rows", [])
	var organ_rows: Array = detail.get("organ_rows", [])

	assert_true(str(detail.get("title", "")).contains("Governo Imperial"), "Popup deve identificar o orgao institucional")
	assert_true(str(detail.get("subtitle", "")).contains("Nova Esperanca"), "Popup deve identificar o bairro do orgao")
	assert_true(function_rows.size() >= 3, "Popup deve listar funcoes institucionais")
	assert_true(player_rows.size() >= 4, "Popup deve listar situacao do participante")
	assert_true(organ_rows.size() >= 4, "Popup deve listar dados do orgao")

func test_strategic_landmark_detail_dialog_builds_map_context() -> void:
	var detail: Dictionary = StrategicLandmarkDetailDialog.build_detail_data({
		"kind": "port",
		"landmark_name": "Porto Azul",
		"region_name": "Porto Azul"
	})
	var identity_rows: Array = detail.get("identity_rows", [])
	var impact_rows: Array = detail.get("impact_rows", [])

	assert_true(str(detail.get("title", "")).contains("Porto Azul"), "Popup deve identificar o marco estrategico")
	assert_true(str(detail.get("subtitle", "")).contains("Leitura territorial"), "Popup deve explicar que e leitura territorial")
	assert_true(identity_rows.size() >= 4, "Popup deve listar identidade do marco")
	assert_true(impact_rows.size() >= 3, "Popup deve listar impacto territorial")

func test_strategic_landmark_detail_dialog_builds_biblical_monument_context() -> void:
	var detail: Dictionary = StrategicLandmarkDetailDialog.build_detail_data({
		"kind": "biblical_monument",
		"landmark_name": "Monumento da Biblia Crista",
		"region_name": "Nova Esperanca",
		"population_trigger": 5000,
		"population_at_creation": 5000,
		"created_year": 1,
		"construction_history": "Erguido quando a cidade alcancou 5.000 habitantes, como simbolo de gratidao, fe e memoria cultural da comunidade.",
		"origin_reason": "Aparece quando o bairro ganha escala populacional suficiente para receber seus primeiros marcos civicos.",
		"city_function": "Marco cultural e comunitario; aumenta identidade local, atrai visitantes e fortalece a memoria publica.",
		"neighborhood_effect": "Referencia visual, turismo cultural leve e reputacao social positiva.",
		"event_context": "A Gazeta registra a chegada dos primeiros marcos civicos do bairro."
	})
	var identity_rows: Array = detail.get("identity_rows", [])
	var impact_rows: Array = detail.get("impact_rows", [])
	var card_text := str(detail.get("summary", ""))
	for row: Dictionary in impact_rows:
		card_text += "\n%s %s" % [str(row.get("label", "")), str(row.get("value", ""))]

	assert_true(str(detail.get("title", "")).contains("Biblia"), "Popup deve identificar monumento biblico")
	assert_true(str(detail.get("summary", "")).contains("40 autores"), "Popup deve mencionar historia da Biblia")
	assert_true(str(detail.get("summary", "")).contains("1600 anos"), "Popup deve mencionar periodo historico")
	assert_true(identity_rows.size() >= 5, "Card do monumento deve mostrar gatilho populacional e criacao")
	assert_true(card_text.contains("Historia"), "Card deve separar historia da construcao")
	assert_true(card_text.contains("Por que surgiu"), "Card deve separar origem do marco")
	assert_true(card_text.contains("Marco cultural"), "Card deve explicar funcao do monumento")

# ====================================================================
# NOTIFICATION MANAGER
# ====================================================================

func test_notification_manager_script_loads() -> void:
	assert_not_null(NotificationManager, "NotificationManager.gd deve ser carregável")
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	assert_null(nm.get_node_or_null("NotificationToastLayer"), "NotificationManager não deve criar camada visual própria")
	assert_not_null(nm.get("_notification_history"), "_notification_history deve existir")

func test_notification_manager_notify_routes_to_ui_event() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	EventBus.clear_event_history()
	nm.notify("Teste", "Mensagem de teste", "info", 1.0)
	await get_tree().process_frame

	var history: Array[Dictionary] = nm.get_notification_history()
	assert_eq(history.size(), 1, "Deve registrar 1 notificação roteada")
	assert_eq(str(history[0].get("message", "")), "Teste — Mensagem de teste")
	assert_eq(str(history[0].get("type", "")), "info")
	assert_true(_event_history_has("notification_pushed"), "Deve emitir notification_pushed para o UIManager/ToastLayer")

func test_notification_manager_notify_different_types() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	nm.notify("Info", "", "info")
	nm.notify_success("Success", "")
	nm.notify_warning("Warning", "")
	nm.notify_important("Alert", "")
	await get_tree().process_frame

	var history: Array[Dictionary] = nm.get_notification_history()
	assert_eq(history.size(), 4, "Deve registrar 4 notificações roteadas")
	assert_eq(str(history[0].get("type", "")), "info")
	assert_eq(str(history[1].get("type", "")), "success")
	assert_eq(str(history[2].get("type", "")), "warning")
	assert_eq(str(history[3].get("type", "")), "error")

	nm.clear_all()
	await get_tree().process_frame
	assert_eq(nm.get_notification_history().size(), 0, "Deve ter 0 notificações após clear_all")

func test_notification_manager_history_limit() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame
	nm.max_history_entries = 5

	for i in range(7):
		nm.notify("Toast %d" % i, "", "info")
	await get_tree().process_frame

	assert_eq(nm.get_notification_history().size(), 5, "Deve manter histórico limitado")
	assert_eq(str(nm.get_notification_history()[0].get("message", "")), "Toast 2", "Histórico deve descartar entradas antigas")

	nm.clear_all()

func test_notification_manager_clear_all() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	nm.notify("Teste", "", "info")
	nm.notify("Teste 2", "", "warning")
	await get_tree().process_frame

	assert_eq(nm.get_notification_history().size(), 2, "Deve ter 2 notificações antes do clear")

	nm.clear_all()
	await get_tree().process_frame

	assert_eq(nm.get_notification_history().size(), 0, "Deve ter 0 notificações após clear_all")

func test_notification_manager_event_connections() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	# Emite cada evento que o NotificationManager escuta
	# Nenhum deve crashar

	EventBus.emit("gazeta_news_published", {"title": "Notícia", "importance": 2})
	EventBus.emit("lot_purchased", {"participant_id": "player", "lot_id": "Lot_00_00"})
	EventBus.emit("building_constructed", {"participant_id": "player", "lot_id": "Lot_00_00", "building_id": "casa"})
	EventBus.emit("public_land_auction_started", {"auction": {"lot_id": "Lot_00_00"}})
	EventBus.emit("auction_finalized", {"auction": {"lot_id": "Lot_00_00", "winner_id": "player"}})
	EventBus.emit("bills_paid", {"total_paid": 500.0})
	EventBus.emit("month_processed", {"monthly_result": 1000.0})
	EventBus.emit("stock_purchased", {"participant_id": "player", "ticker": "AGUA3", "quantity": 100, "amount": 2500.0})
	EventBus.emit("stock_sold", {"participant_id": "player", "ticker": "AGUA3", "quantity": 50, "amount": 1300.0})
	EventBus.emit("locked_lot_interest_registered", {"participant_id": "player", "lot_id": "Lot_10_10", "unlocked": true})
	await get_tree().process_frame

	# Se chegou aqui sem erro, as conexões funcionam
	assert_true(true, "10 event connections ativas sem erro")
	assert_true(nm.get_notification_history().size() > 0, "Eventos devem virar notificações roteadas")

func test_notification_manager_builds_market_signal_notifications() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	var notifications: Array[Dictionary] = nm._build_market_signal_notifications(
		{
			"total_market_value": 13000.0,
			"total_monthly_dividend": 660.0
		},
		{
			"total_market_value": 10000.0,
			"total_monthly_dividend": 500.0
		},
		{
			"AGUA3": {
				"name": "Aguas do Reino",
				"current_price": 13.0
			}
		},
		{
			"AGUA3": {
				"name": "Aguas do Reino",
				"current_price": 10.0
			}
		}
	)

	assert_true(notifications.size() >= 3, "Variação forte deve gerar sinais de valor, dividendos e papel")
	var joined := ""
	for market_notification in notifications:
		joined += str(market_notification.get("title", "")) + " " + str(market_notification.get("message", "")) + "\n"
	assert_true(joined.contains("Bolsa Imperial"), "Sinal deve incluir resumo de carteira")
	assert_true(joined.contains("Dividendos"), "Sinal deve incluir dividendos")
	assert_true(joined.contains("AGUA3"), "Sinal deve incluir papel individual")

	var quiet_notifications: Array[Dictionary] = nm._build_market_signal_notifications(
		{"total_market_value": 10400.0, "total_monthly_dividend": 520.0},
		{"total_market_value": 10000.0, "total_monthly_dividend": 500.0},
		{"AGUA3": {"name": "Aguas do Reino", "current_price": 10.4}},
		{"AGUA3": {"name": "Aguas do Reino", "current_price": 10.0}}
	)
	assert_eq(quiet_notifications.size(), 0, "Variações pequenas não devem gerar ruído de toast")

func test_notification_manager_does_not_toast_day_started() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame

	var before_count := nm.get_notification_history().size()
	EventBus.emit("day_started", {"day": 2, "month": 1, "year": 1})
	await get_tree().process_frame

	assert_eq(nm.get_notification_history().size(), before_count, "day_started não deve gerar toast de Novo dia")

	nm.clear_all()

func test_notification_manager_skips_silent_gazeta_news() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame
	nm.clear_all()

	EventBus.emit("gazeta_news_published", {
		"title": "Nova construção movimenta a cidade",
		"importance": 2,
		"source_module": "terrenos",
		"toast_visible": false
	})
	await get_tree().process_frame

	assert_eq(nm.get_notification_history().size(), 0, "Notícia silenciosa da Gazeta não deve gerar toast duplicado")

	EventBus.emit("building_constructed", {
		"participant_id": "player",
		"lot_id": "Lot_00_01",
		"building_id": "Casa Simples"
	})
	await get_tree().process_frame

	var history := nm.get_notification_history()
	assert_eq(history.size(), 1, "Evento direto de construção deve continuar gerando toast")
	assert_true(str(history[0].get("message", "")).contains("Lot_00_01"), "Toast específico deve manter o lote")
	nm.clear_all()

func test_notification_manager_filters_routine_auction_stock_and_unlock_noise() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame
	nm.clear_all()

	EventBus.emit("public_land_auction_started", {
		"auction": {"type": "public_land", "lot_id": "Lot_00_00"},
		"lot": {"lot_id": "Lot_00_00"}
	})
	EventBus.emit("auction_finalized", {
		"auction": {"type": "public_land", "lot_id": "Lot_00_00", "winner_id": "player"},
		"lot": {"lot_id": "Lot_00_00"}
	})
	EventBus.emit("stock_purchased", {"participant_id": "player", "ticker": "AGUA3", "quantity": 100, "amount": 2500.0})
	EventBus.emit("stock_sold", {"participant_id": "player", "ticker": "AGUA3", "quantity": 50, "amount": 1300.0})
	EventBus.emit("locked_lot_interest_registered", {"participant_id": "player", "lot_id": "Lot_10_10", "unlocked": true})
	await get_tree().process_frame

	assert_eq(nm.get_notification_history().size(), 0, "Leilão comum, transação de ação e lote liberado não devem gerar toast")

func test_notification_manager_toasts_concession_and_new_stock_availability() -> void:
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	await get_tree().process_frame
	nm.clear_all()

	EventBus.emit("concession_auction_started", {
		"auction": {
			"type": "concession",
			"concession_id": "energia_urbana",
			"concession_name": "Energia Imperial"
		}
	})
	await get_tree().process_frame

	var history := nm.get_notification_history()
	assert_eq(history.size(), 1, "Leilão de concessionária deve gerar toast")
	assert_true(str(history[0].get("message", "")).contains("Energia Imperial"), "Toast deve identificar a concessão")

	var availability_notifications: Array[Dictionary] = nm._build_new_stock_availability_notifications(
		{"ENIP3": true, "AGUA3": true},
		{"ENIP3": true}
	)
	assert_eq(availability_notifications.size(), 1, "Apenas papel novo deve gerar aviso de disponibilidade")
	assert_true(str(availability_notifications[0].get("message", "")).contains("AGUA3"), "Aviso deve citar o novo ticker")
	nm.clear_all()

func test_notification_manager_event_with_invalid_data() -> void:
	# Testa que handlers do NotificationManager rejeitam dados inválidos
	# sem crashar. Chamamos os métodos diretamente para não afetar
	# outros assinantes do EventBus (ex: Gazeta).
	var nm := NotificationManager.new()
	add_child_autofree(nm)
	# Não chama _ready() para evitar conectar EventBus
	# Manualmente testa a validação dos handlers

	# O método _validate retorna false para não-Dictionary
	assert_false(nm._validate("string"), "String deve ser rejeitada")
	assert_false(nm._validate(42), "Int deve ser rejeitado")
	assert_false(nm._validate(null), "null deve ser rejeitado")
	assert_true(nm._validate({}), "Dictionary vazio deve ser aceito")
	assert_true(nm._validate({"key": "value"}), "Dictionary com dados deve ser aceito")

# ====================================================================
# REGIONALINFOPANEL
# ====================================================================

func test_regional_info_panel_shows_region_unlock_projects() -> void:
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_projects := GameState.get_region_unlock_projects_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.regional_population = {}
	GameState.player = Participant.create_player(10000000.0, 0.0, 10000000.0)
	GameState.ensure_map_lots_initialized()
	assert_true(bool(GameState.purchase_lot("Lot_00_00").get("ok")))
	assert_true(bool(GameState.construct_on_lot("Lot_00_00", "casa_simples").get("ok")))
	_mark_initial_region_mature_for_expansion()

	var panel := RegionalInfoPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var projects_container: VBoxContainer = panel.get("_projects_container") as VBoxContainer
	assert_not_null(projects_container, "Painel regional deve ter seção de projetos")
	assert_true(projects_container.get_child_count() > 1, "Seção deve renderizar projetos ou estado vazio")
	assert_not_null(projects_container.find_child("StartRegionUnlockButton", true, false), "Projeto disponível deve exibir botão de início")

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.region_unlock_projects = original_projects
	GameState.regional_population = original_regional_population

func test_regional_info_panel_start_project_button_calls_backend() -> void:
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_projects := GameState.get_region_unlock_projects_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.regional_population = {}
	GameState.player = Participant.create_player(10000000.0, 0.0, 10000000.0)
	GameState.ensure_map_lots_initialized()
	assert_true(bool(GameState.purchase_lot("Lot_00_00").get("ok")))
	assert_true(bool(GameState.construct_on_lot("Lot_00_00", "casa_simples").get("ok")))
	_mark_initial_region_mature_for_expansion()
	EventBus.clear_event_history()

	var panel := RegionalInfoPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var projects_container: VBoxContainer = panel.get("_projects_container") as VBoxContainer
	var start_button := projects_container.find_child("StartRegionUnlockButton", true, false) as Button
	assert_not_null(start_button, "Projeto disponível deve ter botão")
	if start_button != null:
		start_button.emit_signal("pressed")
	await get_tree().process_frame

	assert_true(GameState.get_region_unlock_projects_snapshot().size() >= 1, "Clique deve iniciar projeto territorial")
	assert_true(_event_history_has("region_unlock_project_started"), "Clique deve emitir evento de projeto iniciado")

	EventBus.clear_event_history()
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.region_unlock_projects = original_projects
	GameState.regional_population = original_regional_population

func test_regional_info_panel_view_button_opens_detail_window() -> void:
	var original_regional_population := GameState.get_regional_population_snapshot()
	var original_interest_history: Array = GameState.get_lot_interest_history_snapshot()
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()
	GameState.recalculate_regional_population_demand("test_focus_region_button")
	GameState.lot_interest_history = [{
		"date": "Ano 1, Mês 1, Dia 1",
		"time": "08:00",
		"participant_id": "player",
		"lot_id": "Lot_hist_01",
		"neighborhood_id": GameState.get_initial_map_neighborhood_id(),
		"unlocked": true,
		"reason": "",
		"required_reputation": 0.0,
		"current_reputation": 12.0,
		"lot_status_after": "available"
	}]
	EventBus.clear_event_history()

	var panel := RegionalInfoPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var detail_button := panel.find_child("RegionDetailButton", true, false) as Button
	assert_not_null(detail_button, "Linha regional deve expor botão Ver para abrir detalhes")
	if detail_button != null:
		detail_button.emit_signal("pressed")
	await get_tree().process_frame

	var dialog := panel.find_child("RegionDetailDialog", true, false) as Window
	assert_not_null(dialog, "Botão Ver deve abrir uma window de detalhes regionais")
	if dialog != null:
		var detail_text := _collect_label_text(dialog)
		assert_true(detail_text.contains("População"), "Detalhes devem mostrar população")
		assert_true(detail_text.contains("Média salarial estimada"), "Detalhes devem mostrar média salarial estimada")
		assert_true(detail_text.contains("Empregos gerados"), "Detalhes devem mostrar empregos")
		assert_true(detail_text.contains("Demanda comercial"), "Detalhes devem mostrar demanda comercial")
		assert_true(detail_text.contains("UPT ocupada"), "Detalhes devem mostrar UPT")
		assert_true(detail_text.contains("Histórico territorial"), "Detalhes devem mostrar histórico territorial")
		assert_true(detail_text.contains("Lot_hist_01"), "Histórico territorial deve listar manifestações do bairro")
		var focus_button := dialog.find_child("FocusRegionButton", true, false) as Button
		assert_not_null(focus_button, "Window deve manter botão para focar o bairro no mapa")
		if focus_button != null:
			focus_button.emit_signal("pressed")
		await get_tree().process_frame

	assert_true(_event_history_has("region_navigation_requested"), "Botão interno deve pedir navegação para o mapa")

	EventBus.clear_event_history()
	GameState.regional_population = original_regional_population
	GameState.lot_interest_history = original_interest_history

func test_regional_info_panel_salary_estimate_uses_minimum_wage_and_annual_adjustment() -> void:
	var minimum_region := {
		"location_class": "D",
		"commercial_demand_index": 1.0,
		"service_demand_index": 1.0,
		"occupancy_rate": 0.6,
		"urban_growth_score": 0.0
	}
	var higher_income_region := minimum_region.duplicate(true)
	higher_income_region["location_class"] = "B"

	assert_eq(RegionalInfoPanel._estimate_average_salary(minimum_region, 1), 1621.0, "Renda mínima regional deve começar no salário mínimo vigente")
	assert_eq(RegionalInfoPanel._estimate_average_salary(minimum_region, 2), 1751.0, "Renda mínima deve reajustar 8% na virada anual")
	assert_eq(RegionalInfoPanel._estimate_average_salary(higher_income_region, 1), 3566.0, "Renda maior deve partir de múltiplo do salário mínimo")
	assert_eq(RegionalInfoPanel._estimate_average_salary(higher_income_region, 2), 3709.0, "Renda maior deve reajustar 4% na virada anual")

func test_regional_info_panel_orders_initial_region_first() -> void:
	var panel := RegionalInfoPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var regions: Array = panel.call("_get_all_regional_data")
	assert_true(regions.size() > 0, "Painel regional deve retornar bairros")
	if regions.size() > 0:
		assert_eq(
			str((regions[0] as Dictionary).get("neighborhood_id", "")),
			GameState.get_initial_map_neighborhood_id(),
			"Bairro inicial deve aparecer primeiro na ordem de início/expansão"
		)

# ====================================================================
# NPCPANEL
# ====================================================================

func test_npc_detail_dialog_builds_human_readable_snapshot() -> void:
	var npc := Participant.create_npc("npc_ui", "NPC de Teste", 123000.0, "empresarial")
	npc["monthly_income"] = 4500.0
	var data := NPCDetailDialog.build_detail_data(npc, 2, "Compra negócios operacionais")

	assert_eq(str(data.get("title", "")), "NPC de Teste | #2")
	assert_true(str(data.get("summary", "")).contains("nível"), "Resumo deve mostrar nível")
	assert_true((data.get("sections", []) as Array).size() >= 3, "Ficha deve ter seções principais")

func test_npc_panel_view_model_uses_gold_level_five_badge() -> void:
	var npc := Participant.create_npc("npc_gold_vm", "NPC Ouro", 500000.0, "empresarial")
	npc["level"] = Participant.LEVEL_GOLD
	var data := NPCPanelViewModelScript.build([npc])
	var npc_list: Array = data.get("npc_list", [])
	var row: Dictionary = npc_list[0]

	assert_eq(str(row.get("level_name", "")), "Ouro", "ViewModel deve mapear nível 5 para Ouro")
	assert_eq(row.get("level_color", Color.BLACK), Color(1.0, 0.8, 0.2), "ViewModel deve usar cor dourada no nível 5")

func test_npc_panel_renders_gold_level_five_badge() -> void:
	var original_npcs := GameState.get_npc_participants_snapshot()
	var npc := Participant.create_npc("npc_gold_panel", "NPC Ouro", 500000.0, "empresarial")
	npc["level"] = Participant.LEVEL_GOLD
	GameState.npcs = [npc]

	var panel := NPCPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var labels := _collect_label_text(panel)
	assert_true(labels.contains("Ouro"), "Painel de NPC deve renderizar badge Ouro no nível 5")
	assert_false(labels.contains("Desconhecido"), "Painel de NPC não deve cair em nível desconhecido para Ouro")

	GameState.npcs = original_npcs

func test_npc_panel_detail_button_opens_npc_popup() -> void:
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.npcs = [
		Participant.create_npc("npc_ui_detail", "NPC Detalhado", 250000.0, "empresarial")
	]

	var panel := NPCPanel.new()
	add_child_autofree(panel)
	await get_tree().process_frame

	var detail_button := panel.find_child("NPCDetailsButton", true, false) as Button
	assert_not_null(detail_button, "Cada snippet de NPC deve expor botão de detalhes")
	if detail_button != null:
		detail_button.emit_signal("pressed")
	await get_tree().process_frame

	var dialog: Window = panel.get("_npc_detail_dialog")
	assert_not_null(dialog, "Clique em Detalhes deve criar popup do NPC")
	if dialog != null:
		assert_true(dialog.visible, "Popup do NPC deve abrir visível")
		var root_panel := dialog.get_child(0) as Control
		assert_not_null(root_panel, "Ficha do NPC deve ter painel raiz")
		assert_almost_eq(root_panel.anchor_right, 1.0, 0.001, "Painel raiz do NPC deve ocupar a largura da popup")
		assert_almost_eq(root_panel.anchor_bottom, 1.0, 0.001, "Painel raiz do NPC deve ocupar a altura da popup")
		var portrait := dialog.find_child("PortraitImage", true, false) as TextureRect
		assert_not_null(portrait, "Ficha do NPC deve exibir imagem do NPC")
		assert_not_null(portrait.texture, "Imagem do NPC deve ter textura")
		dialog.hide()

	GameState.npcs = original_npcs

# ====================================================================
# TESTES DE INTEGRAÇÃO ENTRE PAINÉIS
# ====================================================================

func test_all_panels_have_correct_panel_type_and_title() -> void:
	# Verifica metadados e API mínima dos painéis do RightDock.
	var bills := BillsPanel.new()
	add_child_autofree(bills)
	assert_eq(bills.panel_type, "CONTAS")
	assert_eq(bills.panel_title, "Pendentes")
	assert_true(bills.has_method("show_panel"), "BillsPanel deve ter show_panel()")
	assert_true(bills.has_method("close_panel"), "BillsPanel deve ter close_panel()")

	var financial := FinancialStatementPanel.new()
	add_child_autofree(financial)
	assert_eq(financial.panel_type, "EXTRATO")
	assert_eq(financial.panel_title, "Financeiro")
	assert_true(financial.has_method("show_panel"))
	assert_true(financial.has_method("close_panel"))

	var portfolio := PortfolioPanel.new()
	add_child_autofree(portfolio)
	assert_eq(portfolio.panel_type, "CARTEIRA")
	assert_eq(portfolio.panel_title, "Papéis")
	assert_true(portfolio.has_method("show_panel"))
	assert_true(portfolio.has_method("close_panel"))

	var venture_returns := VentureReturnsPanel.new()
	add_child_autofree(venture_returns)
	assert_eq(venture_returns.panel_type, "EMPREENDIMENTOS")
	assert_eq(venture_returns.panel_title, "Imóveis e negócios")
	assert_true(venture_returns.has_method("show_panel"))
	assert_true(venture_returns.has_method("close_panel"))

	var auctions_panel := AuctionsPanel.new()
	add_child_autofree(auctions_panel)
	assert_eq(auctions_panel.panel_type, "LEILÕES")
	assert_eq(auctions_panel.panel_title, "Ativos")
	assert_true(auctions_panel.has_method("show_panel"))
	assert_true(auctions_panel.has_method("close_panel"))

func test_panel_show_and_close_cycle() -> void:
	# Verifica que show_panel() torna visível e close_panel() esconde
	var bills := BillsPanel.new()
	add_child(bills)
	bills.visible = false

	bills.show_panel()
	assert_true(bills.visible, "show_panel() deve tornar visível")

	bills.close_panel()
	assert_false(bills.visible, "close_panel() deve esconder")

	var financial := FinancialStatementPanel.new()
	add_child(financial)
	financial.visible = false

	financial.show_panel()
	assert_true(financial.visible, "show_panel() deve tornar visível")

	financial.close_panel()
	assert_false(financial.visible, "close_panel() deve esconder")

	var portfolio := PortfolioPanel.new()
	add_child(portfolio)
	portfolio.visible = false

	portfolio.show_panel()
	assert_true(portfolio.visible, "show_panel() deve tornar visível")

	portfolio.close_panel()
	assert_false(portfolio.visible, "close_panel() deve esconder")

	var venture_returns := VentureReturnsPanel.new()
	add_child(venture_returns)
	venture_returns.visible = false

	venture_returns.show_panel()
	assert_true(venture_returns.visible, "show_panel() deve tornar visível")

	venture_returns.close_panel()
	assert_false(venture_returns.visible, "close_panel() deve esconder")

	bills.free()
	financial.free()
	portfolio.free()
	venture_returns.free()
	await get_tree().process_frame
