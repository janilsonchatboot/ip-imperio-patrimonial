extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const _BaseVM = preload("res://scripts/ui/viewmodels/base_panel_view_model.gd")

const POPUP_SIZE := Vector2i(1040, 620)
const SECTION_MIN_WIDTH := 300
const TITLE_FONT_SIZE := 14
const SECTION_TITLE_FONT_SIZE := 13
const BODY_FONT_SIZE := 14

var _built := false
var _title_label: Label
var _subtitle_label: Label
var _organ_rows: VBoxContainer
var _player_rows: VBoxContainer
var _function_list: VBoxContainer
var _summary_label: Label

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	hide()

func show_governance(context: Dictionary = {}) -> void:
	_ensure_ui()
	var details := build_detail_data(context)
	_title_label.text = str(details.get("title", "Governanca Imperial"))
	_subtitle_label.text = str(details.get("subtitle", ""))
	_summary_label.text = str(details.get("summary", ""))
	_fill_rows(_organ_rows, details.get("organ_rows", []))
	_fill_rows(_player_rows, details.get("player_rows", []))
	_fill_list(_function_list, details.get("function_rows", []))
	title = _title_label.text
	popup_centered(POPUP_SIZE)

static func build_detail_data(context: Dictionary = {}) -> Dictionary:
	var kind := str(context.get("kind", "governance_local"))
	var organ_name := str(context.get("organ_name", _organ_name_for_kind(kind)))
	var region_name := str(context.get("region_name", _humanize(str(context.get("region_id", "rede_institucional")))))
	var player: Dictionary = GameState.get_player_participant_snapshot()
	var pending_total: Dictionary = GameState.get_player_pending_bills_total()
	var reputation: Dictionary = player.get("reputation", {})
	var restrictions: Array = player.get("restrictions", [])
	var legal_state := str(player.get("legal_state", "regular"))

	return {
		"title": organ_name,
		"subtitle": "%s | Governo Imperial" % region_name,
		"organ_rows": [
			{"label": "Orgao", "value": organ_name},
			{"label": "Bairro", "value": region_name},
			{"label": "Tipo", "value": _organ_type_for_kind(kind)},
			{"label": "Funcao central", "value": _primary_function_for_kind(kind)},
			{"label": "Status", "value": "Atendimento ativo"},
			{"label": "Escopo", "value": _scope_for_kind(kind)}
		],
		"player_rows": [
			{"label": "Estado legal", "value": legal_state.capitalize()},
			{"label": "Restricoes", "value": "%d" % restrictions.size()},
			{"label": "Contas pendentes", "value": "%d | %s" % [
				int(pending_total.get("count_unpaid", 0)),
				_BaseVM.format_money(float(pending_total.get("total_unpaid", 0.0)))
			]},
			{"label": "Reputacao institucional", "value": "%.0f" % float(reputation.get("institutional", 0.0))},
			{"label": "Reputacao empresarial", "value": "%.0f" % float(reputation.get("business", 0.0))},
			{"label": "Reputacao social", "value": "%.0f" % float(reputation.get("social", 0.0))}
		],
		"function_rows": _functions_for_kind(kind),
		"summary": "Este predio representa a presenca fisica do Imperio no territorio. Use-o como ponto de leitura institucional: regularidade, pendencias, concessoes, registros e riscos passam por esta rede de orgaos."
	}

static func _organ_name_for_kind(kind: String) -> String:
	match kind:
		"governance_local":
			return "Posto do Governo Imperial"
		"governance_district":
			return "Unidade Distrital do Imperio"
		"governance_registry":
			return "Cartorio e Registro de Imoveis"
		"governance_regularization":
			return "Junta de Regularizacao Patrimonial"
		"governance_inspection":
			return "Fiscalizacao Empresarial"
		"governance_tax":
			return "Agencia Tributaria Imperial"
		"governance_concessions":
			return "Agencia de Concessoes"
		"governance_court":
			return "Tribunal Patrimonial"
		"governance_mediation":
			return "Centro de Mediacao e Acordos"
		"governance_titles":
			return "Camara de Titulos e Merito Social"
		"governance_execution":
			return "Execucao e Leiloes Forcados"
	return "Orgao do Governo Imperial"

static func _organ_type_for_kind(kind: String) -> String:
	match kind:
		"governance_local", "governance_district":
			return "Atendimento territorial"
		"governance_tax":
			return "Tributario"
		"governance_concessions":
			return "Regulatorio"
		"governance_court", "governance_mediation", "governance_execution":
			return "Juridico-institucional"
		"governance_registry", "governance_regularization":
			return "Patrimonial"
	return "Governanca"

static func _primary_function_for_kind(kind: String) -> String:
	match kind:
		"governance_local":
			return "Atendimento, notificacoes e protocolo inicial"
		"governance_district":
			return "Suporte local e triagem de pendencias"
		"governance_registry":
			return "Registro de titularidade e transferencia"
		"governance_regularization":
			return "Regularizacao de obras e ativos"
		"governance_inspection":
			return "Fiscalizacao de empresas e profissionais"
		"governance_tax":
			return "IPTU, multas e dividas tributarias"
		"governance_concessions":
			return "Concessoes e servicos essenciais"
		"governance_court":
			return "Processos, bloqueios e recursos"
		"governance_mediation":
			return "Acordos e negociacao assistida"
		"governance_titles":
			return "Titulos, reputacao e merito social"
		"governance_execution":
			return "Cobranca, execucao e leilao forcado"
	return "Governanca patrimonial"

static func _scope_for_kind(kind: String) -> String:
	if kind == "governance_local" or kind == "governance_district":
		return "Bairro e expansao imediata"
	return "Cidade e rede imperial"

static func _functions_for_kind(kind: String) -> Array[String]:
	match kind:
		"governance_local":
			return [
				"Consultar estado legal e pendencias do participante.",
				"Receber alertas de risco, notificacoes e comunicados do Imperio.",
				"Abrir o painel Gov. para leitura completa de reputacao e restricoes.",
			]
		"governance_district":
			return [
				"Representar a presenca do Imperio no bairro.",
				"Encaminhar protocolo, pendencias locais e suporte de expansao.",
				"Servir como ponto visual para futuras missoes e atendimentos locais.",
			]
		"governance_registry":
			return [
				"Registrar compra, venda, titularidade e anexacao de lotes.",
				"Dar suporte futuro para reformas, demolicoes e transferencia formal.",
				"Conectar ativo fisico a historico patrimonial.",
			]
		"governance_regularization":
			return [
				"Tratar regularizacao de obra, alvara e adequacao de empreendimento.",
				"Indicar risco de interdicao ou pendencia tecnica.",
				"Preparar fluxo futuro de legalizacao assistida.",
			]
		"governance_inspection":
			return [
				"Fiscalizar exigencia de contador, gerente e requisitos operacionais.",
				"Aplicar alertas antes de penalidades maiores.",
				"Relacionar reputacao empresarial com risco de vistoria.",
			]
		"governance_tax":
			return [
				"Consolidar IPTU, multas e dividas tributarias.",
				"Encaminhar acordos ou parcelamentos futuros.",
				"Mostrar impacto fiscal no estado legal.",
			]
		"governance_concessions":
			return [
				"Centralizar concessoes de energia, agua, saneamento e telecom.",
				"Abrir disputas reguladas por prazo, reputacao e caixa.",
				"Exibir risco e retorno de servicos essenciais.",
			]
		"governance_court":
			return [
				"Tratar recursos, bloqueios, processos e disputas patrimoniais.",
				"Conectar reincidencia a restricoes legais.",
				"Preparar fluxo futuro de decisao judicial.",
			]
		"governance_mediation":
			return [
				"Permitir acordos com governo, banco, NPCs e fornecedores.",
				"Reduzir dano reputacional quando houver negociacao.",
				"Servir como alternativa antes de execucao forcada.",
			]
		"governance_titles":
			return [
				"Registrar titulos, reputacao social e reconhecimento publico.",
				"Relacionar filantropia e merito a beneficios institucionais.",
				"Desbloquear leitura futura de prestigio e influencia.",
			]
		"governance_execution":
			return [
				"Conduzir execucao, cobranca e leiloes forcados.",
				"Transformar divida critica em perda patrimonial quando as regras permitirem.",
				"Expor risco extremo de crise financeira.",
			]
	return [
		"Ler estado institucional.",
		"Acompanhar riscos, reputacao e pendencias.",
		"Conectar mapa, painel Gov. e fluxo do Imperio.",
	]

static func _humanize(value: String) -> String:
	return value.replace("_", " ").capitalize()

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(860, 520)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Governanca Imperial"

	var root_panel := PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.custom_minimum_size = Vector2.ZERO
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.95))
	add_child(root_panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	root_panel.add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	_title_label = Label.new()
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, TITLE_FONT_SIZE)
	root.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_subtitle_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	root.add_child(_subtitle_label)

	var sections := HBoxContainer.new()
	sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sections.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sections.add_theme_constant_override("separation", 12)
	root.add_child(sections)

	_organ_rows = _create_section(sections, "Orgao e territorio")
	_player_rows = _create_section(sections, "Situacao atual")
	_function_list = _create_list_section(sections, "Funcoes institucionais")

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	root.add_child(_summary_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 8)
	root.add_child(actions)

	var gov_button := Button.new()
	gov_button.text = "Abrir Gov."
	gov_button.pressed.connect(_open_governance_panel)
	_UIStyle.style_button(gov_button, BODY_FONT_SIZE)
	actions.add_child(gov_button)

	var bills_button := Button.new()
	bills_button.text = "Contas"
	bills_button.pressed.connect(_open_bills_panel)
	_UIStyle.style_button(bills_button, BODY_FONT_SIZE)
	actions.add_child(bills_button)

	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.pressed.connect(hide)
	_UIStyle.style_button(close_button, BODY_FONT_SIZE)
	actions.add_child(close_button)

func _create_section(parent: HBoxContainer, header_text: String) -> VBoxContainer:
	var box := _create_section_box(parent, header_text)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 8)
	box.add_child(rows)
	return rows

func _create_list_section(parent: HBoxContainer, header_text: String) -> VBoxContainer:
	var box := _create_section_box(parent, header_text)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	box.add_child(list)
	return list

func _create_section_box(parent: HBoxContainer, header_text: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(SECTION_MIN_WIDTH, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.76))
	parent.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 9)
	margin.add_child(box)

	var header := Label.new()
	header.text = header_text
	_UIStyle.style_label(header, _UIStyle.GOLD_LIGHT, SECTION_TITLE_FONT_SIZE)
	box.add_child(header)
	return box

func _fill_rows(container: VBoxContainer, rows_value: Variant) -> void:
	for child: Node in container.get_children():
		child.queue_free()
	if typeof(rows_value) != TYPE_ARRAY:
		return
	for row_value in rows_value:
		if typeof(row_value) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_value

		var line := HBoxContainer.new()
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_theme_constant_override("separation", 8)
		container.add_child(line)

		var label := Label.new()
		label.text = str(row.get("label", ""))
		label.custom_minimum_size = Vector2(118, 0)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
		line.add_child(label)

		var value := Label.new()
		value.text = str(row.get("value", ""))
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_UIStyle.style_label(value, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
		line.add_child(value)

func _fill_list(list: VBoxContainer, rows_value: Variant) -> void:
	for child: Node in list.get_children():
		child.queue_free()
	if typeof(rows_value) != TYPE_ARRAY:
		return
	for row_value in rows_value:
		var label := Label.new()
		label.text = "- %s" % str(row_value)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_UIStyle.style_label(label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
		list.add_child(label)

func _open_governance_panel() -> void:
	if UIManager != null:
		UIManager.open_right_panel("governance")

func _open_bills_panel() -> void:
	if UIManager != null:
		UIManager.open_right_panel("bills")
