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
const ProfessionalDetailDialog := preload("res://scripts/ui/professional_detail_dialog.gd")

@export_enum("bank", "professionals", "governance") var module_id: String = "bank"

var panel_type: String = "SISTEMA"
var panel_title: String = "Modulo"

var _title_label: Label = null
var _summary_label: Label = null
var _content: VBoxContainer = null
var _dashboard_button: Button = null
var _details_button: Button = null
var _governance_detail_dialog: Window = null
var _professional_detail_dialog: Window = null
var _loan_amount_spin: SpinBox = null
var _loan_term_spin: SpinBox = null
var _financing_total_spin: SpinBox = null
var _financing_down_spin: SpinBox = null
var _financing_term_spin: SpinBox = null
var _bank_status_message: String = ""
var _bank_status_ok: bool = true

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
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, 14)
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

	var loan_section := _add_section("Emprestimo")
	_loan_amount_spin = _add_spin_row(loan_section, "Valor", "LoanAmountSpin", 5000.0, 5000000.0, 5000.0, 50000.0, true)
	_loan_term_spin = _add_spin_row(loan_section, "Prazo", "LoanTermSpin", 1.0, 36.0, 1.0, 12.0, false)
	var loan_button := Button.new()
	loan_button.name = "RequestLoanButton"
	loan_button.text = "Solicitar emprestimo"
	loan_button.pressed.connect(_on_request_loan_pressed)
	_UIStyle.style_button(loan_button, 11)
	loan_section.add_child(loan_button)

	var financing_section := _add_section("Financiamento")
	_financing_total_spin = _add_spin_row(financing_section, "Total", "FinancingTotalSpin", 10000.0, 10000000.0, 10000.0, 200000.0, true)
	_financing_down_spin = _add_spin_row(financing_section, "Entrada", "FinancingDownSpin", 0.0, 5000000.0, 5000.0, 50000.0, true)
	_financing_term_spin = _add_spin_row(financing_section, "Prazo", "FinancingTermSpin", 1.0, 120.0, 1.0, 60.0, false)
	var financing_button := Button.new()
	financing_button.name = "RequestFinancingButton"
	financing_button.text = "Solicitar financiamento"
	financing_button.pressed.connect(_on_request_financing_pressed)
	_UIStyle.style_button(financing_button, 11)
	financing_section.add_child(financing_button)

	if not _bank_status_message.is_empty():
		var status := _add_section("Retorno")
		var status_label := Label.new()
		status_label.name = "BankStatusLabel"
		status_label.text = _bank_status_message
		status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_UIStyle.style_label(status_label, _UIStyle.GREEN if _bank_status_ok else _UIStyle.RED, 11)
		status.add_child(status_label)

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

func _on_request_loan_pressed() -> void:
	if GameState == null or not GameState.has_method("request_loan"):
		_set_bank_status(false, "Banco indisponivel.")
		return
	var result: Dictionary = GameState.request_loan(
		float(_loan_amount_spin.value),
		int(_loan_term_spin.value)
	)
	if bool(result.get("ok", false)):
		var contract: Dictionary = result.get("contract", {})
		_set_bank_status(true, "Emprestimo aprovado: %s em %d meses." % [
			_BaseVM.format_money(float(contract.get("original_amount", result.get("amount", 0.0)))),
			int(contract.get("term_months", int(_loan_term_spin.value)))
		])
	else:
		_set_bank_status(false, "Emprestimo recusado: %s" % str(result.get("reason", "operacao recusada")))

func _on_request_financing_pressed() -> void:
	if GameState == null or not GameState.has_method("request_financing"):
		_set_bank_status(false, "Banco indisponivel.")
		return
	var total_amount := float(_financing_total_spin.value)
	var collateral := {
		"id": "bank_financing_target",
		"type": "real_estate_financing",
		"market_value": total_amount
	}
	var result: Dictionary = GameState.request_financing(
		total_amount,
		float(_financing_down_spin.value),
		int(_financing_term_spin.value),
		collateral
	)
	if bool(result.get("ok", false)):
		var contract: Dictionary = result.get("contract", {})
		_set_bank_status(true, "Financiamento aprovado: %s em %d meses." % [
			_BaseVM.format_money(float(contract.get("original_amount", 0.0))),
			int(contract.get("term_months", int(_financing_term_spin.value)))
		])
	else:
		_set_bank_status(false, "Financiamento recusado: %s" % str(result.get("reason", "operacao recusada")))

func _set_bank_status(ok: bool, message: String) -> void:
	_bank_status_ok = ok
	_bank_status_message = message
	_push_module_toast(message, "success" if ok else "warning")
	refresh()

func _render_professionals() -> void:
	panel_type = "PROFISSIONAIS"
	panel_title = "Equipe"
	_title_label.text = "Profissionais"

	var hired: Array = GameState.get_player_professionals()
	var available: Array[Dictionary] = GameState.get_available_professionals()
	var limits: Dictionary = GameState.get_player_operational_limits()
	var total_cost := _get_professional_monthly_cost_total(hired)
	var requirement_summary := _get_professional_requirement_summary()
	_summary_label.text = "%d contratado(s) | custo %s/mes | limite leilao %d" % [
		hired.size(),
		_BaseVM.format_money(total_cost),
		int(limits.get("active_purchase_auctions", 0))
	]

	var status := _add_section("Estado da equipe")
	_add_metric(status, "Disponiveis", "%d" % available.size(), _UIStyle.PARCHMENT)
	_add_metric(status, "Custo mensal", _BaseVM.format_money(total_cost), _UIStyle.RED if total_cost > 0.0 else _UIStyle.PARCHMENT)
	_add_metric(status, "Requisitos", str(requirement_summary.get("summary", "Sem exigencia operacional.")), _UIStyle.GREEN if bool(requirement_summary.get("covered", true)) else _UIStyle.RED)

	var hired_section := _add_section("Contratados")
	if hired.is_empty():
		_add_note(hired_section, "Nenhum profissional contratado.")
	else:
		for prof_value in hired:
			if typeof(prof_value) != TYPE_DICTIONARY:
				continue
			var prof: Dictionary = prof_value
			_add_hired_professional_row(hired_section, prof)

	var available_section := _add_section("Disponiveis")
	var hired_ids := _get_hired_professional_ids(hired)
	for prof in available:
		_add_available_professional_row(available_section, prof, hired_ids)

	var impact := _add_section("Impacto nos limites")
	_add_metric(impact, "Leiloes de compra", "%d" % int(limits.get("active_purchase_auctions", 0)), _UIStyle.PARCHMENT)
	_add_metric(impact, "Leiloes de venda", "%d" % int(limits.get("active_sale_auctions", 0)), _UIStyle.PARCHMENT)
	_add_metric(impact, "Papeis", "%d" % int(limits.get("stock_quantity", 0)), _UIStyle.PARCHMENT)
	_add_metric(impact, "Concessoes", "%d" % int(limits.get("concessions", 0)), _UIStyle.PARCHMENT)

	if not bool(requirement_summary.get("covered", true)):
		var warnings := _add_section("Alertas operacionais")
		for warning_text in requirement_summary.get("warnings", []):
			_add_note(warnings, str(warning_text))

func _add_hired_professional_row(parent: VBoxContainer, prof: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var label := Label.new()
	label.text = "%s | %s | %s/mes | op. +%d | inv. +%d" % [
		str(prof.get("person_name", "Profissional")),
		str(prof.get("name", prof.get("type_id", "Cargo"))),
		_BaseVM.format_money(float(prof.get("monthly_cost", 0.0))),
		int(prof.get("operational_bonus", 0)),
		int(prof.get("investment_bonus", 0)),
	]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_label(label, _UIStyle.PARCHMENT, 11)
	row.add_child(label)

	var type_id := str(prof.get("type_id", ""))
	var details_button := Button.new()
	details_button.name = "DetailsButton_%s" % type_id
	details_button.text = "Detalhes"
	details_button.custom_minimum_size = Vector2(84, 30)
	details_button.disabled = type_id.is_empty()
	details_button.pressed.connect(_on_professional_details_pressed.bind(prof.duplicate(true), true))
	_UIStyle.style_button(details_button, 11)
	row.add_child(details_button)

	var fire_button := Button.new()
	fire_button.name = "FireButton_%s" % type_id
	fire_button.text = "Demitir"
	fire_button.custom_minimum_size = Vector2(84, 30)
	fire_button.disabled = type_id.is_empty()
	fire_button.pressed.connect(_on_fire_professional_pressed.bind(type_id))
	_UIStyle.style_button(fire_button, 11)
	row.add_child(fire_button)

func _add_available_professional_row(parent: VBoxContainer, prof: Dictionary, hired_ids: Array[String]) -> void:
	var row := VBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 3)
	parent.add_child(row)

	var top := HBoxContainer.new()
	top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_theme_constant_override("separation", 8)
	row.add_child(top)

	var type_id := str(prof.get("id", ""))
	var already_hired := hired_ids.has(type_id)
	var label := Label.new()
	label.text = "%s | %s | %s/mes | nivel %d | op. +%d | inv. +%d" % [
		str(prof.get("person_name", "Profissional")),
		str(prof.get("name", type_id)),
		_BaseVM.format_money(float(prof.get("monthly_cost", 0.0))),
		int(prof.get("required_player_level", 1)),
		int(prof.get("operational_bonus", 0)),
		int(prof.get("investment_bonus", 0)),
	]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_label(label, _UIStyle.PARCHMENT, 11)
	top.add_child(label)

	var hire_button := Button.new()
	hire_button.name = "HireButton_%s" % type_id
	hire_button.text = "Contratar" if not already_hired else "Contratado"
	hire_button.custom_minimum_size = Vector2(96, 30)
	hire_button.disabled = already_hired or type_id.is_empty()
	hire_button.pressed.connect(_on_hire_professional_pressed.bind(type_id))
	_UIStyle.style_button(hire_button, 11)
	top.add_child(hire_button)

	var details_button := Button.new()
	details_button.name = "DetailsButton_%s" % type_id
	details_button.text = "Detalhes"
	details_button.custom_minimum_size = Vector2(88, 30)
	details_button.disabled = type_id.is_empty()
	details_button.pressed.connect(_on_professional_details_pressed.bind(prof.duplicate(true), already_hired))
	_UIStyle.style_button(details_button, 11)
	top.add_child(details_button)

	var description := str(prof.get("description", ""))
	if not description.is_empty():
		_add_note(row, description)

func _on_hire_professional_pressed(type_id: String) -> void:
	var result: Dictionary = GameState.hire_professional(type_id, "player")
	var ok := bool(result.get("ok", false))
	var hired_professional: Dictionary = result.get("professional", {})
	_push_professional_toast(
		"Profissional contratado: %s" % str(hired_professional.get("person_name", hired_professional.get("name", type_id))) if ok else str(result.get("reason", "Contratacao nao permitida.")),
		"success" if ok else "warning"
	)
	refresh()

func _on_fire_professional_pressed(type_id: String) -> void:
	var result: Dictionary = GameState.fire_professional(type_id, "player")
	var ok := bool(result.get("ok", false))
	_push_professional_toast(
		"Profissional demitido: %s" % str(result.get("professional_name", type_id)) if ok else str(result.get("reason", "Demissao nao permitida.")),
		"success" if ok else "warning"
	)
	refresh()

func _on_professional_details_pressed(professional: Dictionary, is_hired: bool) -> void:
	if _professional_detail_dialog == null or not is_instance_valid(_professional_detail_dialog):
		_professional_detail_dialog = ProfessionalDetailDialog.new()
		add_child(_professional_detail_dialog)
	var details := _enrich_professional_detail(professional)
	_professional_detail_dialog.call("show_professional", details, is_hired)

func _enrich_professional_detail(professional: Dictionary) -> Dictionary:
	var result := professional.duplicate(true)
	var type_id := str(result.get("id", result.get("type_id", "")))
	for available in GameState.get_available_professionals():
		if str(available.get("id", "")) == type_id:
			var merged: Dictionary = available.duplicate(true)
			for key in result.keys():
				merged[key] = result[key]
			return merged
	return result

func _push_professional_toast(message: String, toast_type: String) -> void:
	_push_module_toast(message, toast_type)

func _push_module_toast(message: String, toast_type: String) -> void:
	if UIManager != null and UIManager.has_method("push_toast"):
		UIManager.push_toast({
			"message": message,
			"type": toast_type,
			"duration": 4.0
		})

func _get_hired_professional_ids(hired: Array) -> Array[String]:
	var ids: Array[String] = []
	for prof_value in hired:
		if typeof(prof_value) != TYPE_DICTIONARY:
			continue
		var type_id := str((prof_value as Dictionary).get("type_id", ""))
		if not type_id.is_empty():
			ids.append(type_id)
	return ids

func _get_professional_monthly_cost_total(hired: Array) -> float:
	var total := 0.0
	for prof_value in hired:
		if typeof(prof_value) != TYPE_DICTIONARY:
			continue
		total += float((prof_value as Dictionary).get("monthly_cost", 0.0))
	return total

func _get_professional_requirement_summary() -> Dictionary:
	var player: Dictionary = GameState.get_player_participant_snapshot()
	var assets: Array = player.get("assets", [])
	var requires_accountant := false
	var requires_manager := false
	var required_types: Array[String] = []
	for asset_value in assets:
		if typeof(asset_value) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_value
		if bool(asset.get("requires_accountant", false)):
			requires_accountant = true
		if bool(asset.get("requires_manager", false)):
			requires_manager = true
		var required_type := str(asset.get("required_professional", ""))
		if not required_type.is_empty() and not required_types.has(required_type):
			required_types.append(required_type)

	var hired_categories := _get_hired_professional_categories(player.get("professionals", []))
	var hired_ids := _get_hired_professional_ids(player.get("professionals", []))
	var warnings: Array[String] = []
	if requires_accountant and not hired_categories.has("contador"):
		warnings.append("Há empreendimento exigindo contador.")
	if requires_manager and not hired_categories.has("gerente"):
		warnings.append("Há empreendimento exigindo gerente.")
	for required_type in required_types:
		if not hired_ids.has(required_type):
			warnings.append("Há empreendimento exigindo %s." % required_type)

	var covered := warnings.is_empty()
	var summary := "Sem exigencia operacional."
	if not requires_accountant and not requires_manager and required_types.is_empty():
		summary = "Sem exigencia operacional."
	elif covered:
		summary = "Exigencias cobertas."
	else:
		summary = "%d pendencia(s)." % warnings.size()

	return {
		"covered": covered,
		"summary": summary,
		"warnings": warnings
	}

func _get_hired_professional_categories(hired: Array) -> Array[String]:
	var categories: Array[String] = []
	for prof_value in hired:
		if typeof(prof_value) != TYPE_DICTIONARY:
			continue
		var category := str((prof_value as Dictionary).get("category", ""))
		if not category.is_empty() and not categories.has(category):
			categories.append(category)
	return categories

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

func _add_spin_row(
	parent: VBoxContainer,
	label_text: String,
	spin_name: String,
	minimum_value: float,
	maximum_value: float,
	step_value: float,
	default_value: float,
	money_value: bool
) -> SpinBox:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(92, 0)
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, 12)
	row.add_child(label)

	var spin := SpinBox.new()
	spin.name = spin_name
	spin.min_value = minimum_value
	spin.max_value = maximum_value
	spin.step = step_value
	spin.value = default_value
	spin.rounded = true
	spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if money_value:
		spin.prefix = "R$ "
	_style_spin_box(spin)
	row.add_child(spin)
	return spin

func _style_spin_box(spin: SpinBox) -> void:
	if spin == null:
		return
	spin.add_theme_color_override("font_color", _UIStyle.PARCHMENT)
	spin.add_theme_color_override("font_focus_color", _UIStyle.GOLD_LIGHT)
	spin.add_theme_color_override("font_hover_color", _UIStyle.GOLD_LIGHT)
	spin.add_theme_color_override("font_pressed_color", _UIStyle.GOLD_LIGHT)
	spin.add_theme_color_override("font_outline_color", _UIStyle.OUTLINE)
	spin.add_theme_font_size_override("font_size", 11)
	spin.add_theme_constant_override("outline_size", _UIStyle.OUTLINE_SIZE)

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
