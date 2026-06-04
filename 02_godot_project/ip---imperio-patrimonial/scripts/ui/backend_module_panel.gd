## BackendModulePanel — Painel generico para modulos ja existentes no backend.
##
## Usado por Banco/Credito, Profissionais e Governanca ate cada area ganhar
## uma tela propria mais profunda. O objetivo e nao deixar funcionalidade
## implementada escondida do jogador.

extends PanelContainer
class_name BackendModulePanel

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const _BaseVM = preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")
const GovernanceDetailDialog := preload("res://scripts/ui/governance_detail_dialog.gd")

@export_enum("bank", "professionals", "governance") var module_id: String = "bank"

var panel_type: String = "SISTEMA"
var panel_title: String = "Modulo"

var _title_label: Label = null
var _summary_label: Label = null
var _content: VBoxContainer = null
var _dashboard_button: Button = null
var _details_button: Button = null
var _governance_detail_dialog: Window = null

func _ready() -> void:
	custom_minimum_size = Vector2(430, 560)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.76))
	_build_ui()
	_subscribe_events()
	refresh()

func _exit_tree() -> void:
	_unsubscribe_events()

func refresh() -> void:
	if _content == null:
		return
	for child: Node in _content.get_children():
		child.queue_free()
	if _details_button != null:
		_details_button.visible = false
	if _dashboard_button != null:
		_dashboard_button.visible = module_id != "governance"
	match module_id:
		"bank":
			_render_bank()
		"professionals":
			_render_professionals()
		"governance":
			_render_governance()
		_:
			_title_label.text = "Modulo"
			_summary_label.text = "Modulo desconhecido."

func set_context(_context: Dictionary) -> void:
	refresh()

func apply_context(_context: Dictionary) -> void:
	refresh()

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	_title_label = Label.new()
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, 16)
	root.add_child(_title_label)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, 12)
	root.add_child(_summary_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	root.add_child(row)

	var refresh_button := Button.new()
	refresh_button.text = "Atualizar"
	refresh_button.pressed.connect(refresh)
	_UIStyle.style_button(refresh_button, 11)
	row.add_child(refresh_button)

	_dashboard_button = Button.new()
	_dashboard_button.text = "Resumo"
	_dashboard_button.pressed.connect(_open_dashboard)
	_UIStyle.style_button(_dashboard_button, 11)
	row.add_child(_dashboard_button)

	_details_button = Button.new()
	_details_button.text = "Detalhes"
	_details_button.visible = false
	_details_button.pressed.connect(_open_module_details)
	_UIStyle.style_button(_details_button, 11)
	row.add_child(_details_button)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 470)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 8)
	scroll.add_child(_content)

func _render_bank() -> void:
	panel_type = "BANCO"
	panel_title = "Credito"
	_title_label.text = "Banco e Credito"

	var summary: Dictionary = GameState.get_player_complete_financial_summary()
	var loans: Array = GameState.get_player_active_loans()
	var credit: Dictionary = GameState.analyze_credit() if GameState.has_method("analyze_credit") else {}
	var score: float = float(summary.get("credit_score", credit.get("score", 0.0)))
	var total_debt: float = float(summary.get("total_debt", 0.0))
	_summary_label.text = "Score %.0f | %d contrato(s) | Divida %s" % [
		score,
		loans.size(),
		_BaseVM.format_money(total_debt)
	]

	var metrics := _add_section("Estado bancario")
	_add_metric(metrics, "Score de credito", "%.0f" % score, _color_for_score(score))
	_add_metric(metrics, "Risco", str(credit.get("risk_band", credit.get("risk", "-"))).capitalize(), _UIStyle.PARCHMENT)
	_add_metric(metrics, "Divida total", _BaseVM.format_money(total_debt), _UIStyle.RED if total_debt > 0.0 else _UIStyle.GREEN)
	_add_metric(metrics, "Contratos ativos", "%d" % loans.size(), _UIStyle.PARCHMENT)
	_add_metric(metrics, "Renda mensal", _BaseVM.format_money(float(summary.get("monthly_income", 0.0))), _color_for_number(float(summary.get("monthly_income", 0.0))))
	_add_metric(metrics, "Patrimonio", _BaseVM.format_money(float(summary.get("net_worth", 0.0))), _UIStyle.PARCHMENT)

	var list := _add_section("Contratos")
	if loans.is_empty():
		_add_note(list, "Nenhum contrato ativo.")
	else:
		for loan_value in loans:
			if typeof(loan_value) != TYPE_DICTIONARY:
				continue
			var loan: Dictionary = loan_value
			_add_note(list, "%s | saldo %s | parcela %s | %d/%d meses" % [
				str(loan.get("contract_id", loan.get("id", "contrato"))),
				_BaseVM.format_money(float(loan.get("balance", 0.0))),
				_BaseVM.format_money(float(loan.get("monthly_payment", loan.get("installment", 0.0)))),
				int(loan.get("paid_months", 0)),
				int(loan.get("term_months", loan.get("total_months", 0))),
			])

func _render_professionals() -> void:
	panel_type = "PROFISSIONAIS"
	panel_title = "Equipe"
	_title_label.text = "Profissionais"

	var hired: Array = GameState.get_player_professionals()
	var available: Array[Dictionary] = GameState.get_available_professionals()
	var limits: Dictionary = GameState.get_player_operational_limits()
	_summary_label.text = "%d contratado(s) | %d disponiveis | limite leilao %d" % [
		hired.size(),
		available.size(),
		int(limits.get("active_purchase_auctions", 0))
	]

	var hired_section := _add_section("Contratados")
	if hired.is_empty():
		_add_note(hired_section, "Nenhum profissional contratado.")
	else:
		for prof_value in hired:
			if typeof(prof_value) != TYPE_DICTIONARY:
				continue
			var prof: Dictionary = prof_value
			_add_note(hired_section, "%s | %s/mes | bonus op. +%d | bonus inv. +%d" % [
				str(prof.get("name", prof.get("type_id", "Profissional"))),
				_BaseVM.format_money(float(prof.get("monthly_cost", 0.0))),
				int(prof.get("operational_bonus", 0)),
				int(prof.get("investment_bonus", 0)),
			])

	var available_section := _add_section("Disponiveis")
	for prof in available:
		_add_note(available_section, "%s | %s/mes | nivel %d | %s" % [
			str(prof.get("name", prof.get("id", "Profissional"))),
			_BaseVM.format_money(float(prof.get("monthly_cost", 0.0))),
			int(prof.get("required_player_level", 1)),
			str(prof.get("description", "")),
		])

	var impact := _add_section("Impacto nos limites")
	_add_metric(impact, "Leiloes de compra", "%d" % int(limits.get("active_purchase_auctions", 0)), _UIStyle.PARCHMENT)
	_add_metric(impact, "Leiloes de venda", "%d" % int(limits.get("active_sale_auctions", 0)), _UIStyle.PARCHMENT)
	_add_metric(impact, "Papeis", "%d" % int(limits.get("stock_quantity", 0)), _UIStyle.PARCHMENT)
	_add_metric(impact, "Concessoes", "%d" % int(limits.get("concessions", 0)), _UIStyle.PARCHMENT)

func _render_governance() -> void:
	panel_type = "GOVERNANCA"
	panel_title = "Legal"
	_title_label.text = "Governanca"
	if _details_button != null:
		_details_button.text = "Detalhes do Imperio"
		_details_button.visible = true

	var player: Dictionary = GameState.get_player_participant_snapshot()
	var legal_state: String = str(player.get("legal_state", "regular"))
	var restrictions: Array = player.get("restrictions", [])
	var reputation: Dictionary = player.get("reputation", {})
	var pending_total: Dictionary = GameState.get_player_pending_bills_total()
	_summary_label.text = "%s | %d restricao(oes) | contas %s" % [
		legal_state.capitalize(),
		restrictions.size(),
		_BaseVM.format_money(float(pending_total.get("total_unpaid", 0.0)))
	]

	var state := _add_section("Estado institucional")
	_add_metric(state, "Estado legal", legal_state.capitalize(), _color_for_legal(legal_state))
	_add_metric(state, "Restricoes", "%d" % restrictions.size(), _UIStyle.RED if restrictions.size() > 0 else _UIStyle.GREEN)
	_add_metric(state, "Contas pendentes", "%d | %s" % [
		int(pending_total.get("count_unpaid", 0)),
		_BaseVM.format_money(float(pending_total.get("total_unpaid", 0.0)))
	], _UIStyle.RED if int(pending_total.get("count_unpaid", 0)) > 0 else _UIStyle.GREEN)

	var rep := _add_section("Reputacao")
	_add_metric(rep, "Institucional", "%.0f" % float(reputation.get("institutional", 0.0)), _color_for_score(float(reputation.get("institutional", 0.0))))
	_add_metric(rep, "Social", "%.0f" % float(reputation.get("social", 0.0)), _color_for_score(float(reputation.get("social", 0.0))))
	_add_metric(rep, "Empresarial", "%.0f" % float(reputation.get("business", 0.0)), _color_for_score(float(reputation.get("business", 0.0))))

	var restrictions_section := _add_section("Restricoes ativas")
	if restrictions.is_empty():
		_add_note(restrictions_section, "Nenhuma restricao ativa.")
	else:
		for restriction_value in restrictions:
			_add_note(restrictions_section, str(restriction_value))

func _add_section(title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.58))
	_content.add_child(panel)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 7)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	margin.add_child(box)

	var header := Label.new()
	header.text = title
	_UIStyle.style_label(header, _UIStyle.GOLD_LIGHT, 13)
	box.add_child(header)
	return box

func _add_metric(parent: VBoxContainer, label_text: String, value_text: String, value_color: Color) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(118, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, 12)
	row.add_child(label)

	var value := Label.new()
	value.text = value_text
	value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	value.clip_text = false
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_label(value, value_color, 12)
	row.add_child(value)

func _add_note(parent: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(label, _UIStyle.PARCHMENT, 11)
	parent.add_child(label)

func _open_dashboard() -> void:
	if UIManager != null:
		UIManager.open_left_panel("dashboard")

func _open_module_details() -> void:
	if module_id != "governance":
		return
	if _governance_detail_dialog == null or not is_instance_valid(_governance_detail_dialog):
		_governance_detail_dialog = GovernanceDetailDialog.new()
		add_child(_governance_detail_dialog)
	_governance_detail_dialog.call("show_governance", {
		"kind": "governance_local",
		"organ_name": "Rede do Governo Imperial",
		"region_name": "Painel Gov."
	})

func _subscribe_events() -> void:
	var events: Array[String] = [
		"month_processed",
		"bills_paid",
		"governance_fine_applied",
		"governance_legal_state_changed",
		"professional_hired",
		"professional_fired",
		"loan_granted",
		"financing_granted",
		"loan_installment_paid",
		"loan_installment_missed",
		"monthly_collection_processed",
	]
	for event_name: String in events:
		EventBus.subscribe(event_name, _on_refresh_event)

func _unsubscribe_events() -> void:
	var events: Array[String] = [
		"month_processed",
		"bills_paid",
		"governance_fine_applied",
		"governance_legal_state_changed",
		"professional_hired",
		"professional_fired",
		"loan_granted",
		"financing_granted",
		"loan_installment_paid",
		"loan_installment_missed",
		"monthly_collection_processed",
	]
	for event_name: String in events:
		EventBus.unsubscribe(event_name, _on_refresh_event)

func _on_refresh_event(data: Variant) -> void:
	if typeof(data) == TYPE_DICTIONARY and str((data as Dictionary).get("payment_mode", "")) == "single":
		return
	refresh()

func _color_for_number(value: float) -> Color:
	return _UIStyle.GREEN if value >= 0.0 else _UIStyle.RED

func _color_for_score(value: float) -> Color:
	if value >= 70.0:
		return _UIStyle.GREEN
	if value >= 35.0:
		return _UIStyle.GOLD_LIGHT
	return _UIStyle.RED

func _color_for_legal(legal_state: String) -> Color:
	match legal_state:
		"regular":
			return _UIStyle.GREEN
		"notificado":
			return _UIStyle.GOLD_LIGHT
		"restrito", "bloqueado", "inadimplente":
			return _UIStyle.RED
		_:
			return _UIStyle.PARCHMENT
