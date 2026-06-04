extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const POPUP_SIZE := Vector2i(900, 520)
const TITLE_FONT_SIZE := 20
const SECTION_TITLE_FONT_SIZE := 15
const BODY_FONT_SIZE := 14
const LABEL_WIDTH := 130.0

var _built := false
var _title_label: Label
var _subtitle_label: Label
var _identity_rows: VBoxContainer
var _impact_rows: VBoxContainer
var _summary_label: Label

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	hide()

func show_landmark(context: Dictionary = {}) -> void:
	_ensure_ui()
	var details := build_detail_data(context)
	_title_label.text = str(details.get("title", "Marco estrategico"))
	_subtitle_label.text = str(details.get("subtitle", ""))
	_summary_label.text = str(details.get("summary", ""))
	_fill_rows(_identity_rows, details.get("identity_rows", []))
	_fill_rows(_impact_rows, details.get("impact_rows", []))
	title = _title_label.text
	popup_centered(POPUP_SIZE)

static func build_detail_data(context: Dictionary = {}) -> Dictionary:
	var kind := str(context.get("kind", "landmark"))
	var landmark_name := str(context.get("landmark_name", _landmark_name_for_kind(kind)))
	var region_name := str(context.get("region_name", _humanize(str(context.get("region_id", "territorio")))))
	return {
		"title": landmark_name,
		"subtitle": "%s | Leitura territorial" % region_name,
		"identity_rows": [
			{"label": "Marco", "value": landmark_name},
			{"label": "Bairro", "value": region_name},
			{"label": "Tipo", "value": _landmark_type_for_kind(kind)},
			{"label": "Papel", "value": _primary_role_for_kind(kind)}
		],
		"impact_rows": [
			{"label": "Uso no mapa", "value": _map_reading_for_kind(kind)},
			{"label": "Efeito atual", "value": "Referencia visual e territorial"},
			{"label": "Fase futura", "value": _future_rule_for_kind(kind)}
		],
		"summary": "Este bloco representa um ponto importante da cidade. Ele ajuda a entender vocacao, infraestrutura e direcao de expansao do territorio, sem consumir UPT nem funcionar como lote economico."
	}

static func _landmark_name_for_kind(kind: String) -> String:
	match kind:
		"port":
			return "Porto Azul"
		"center":
			return "Centro Imperial"
		"water":
			return "Lagoa Clara"
		"institutional":
			return "Alto do Farol"
		"nature":
			return "Parque dos Coqueiros"
		"tourism":
			return "Dunas do Sol"
		"transport":
			return "Recanto das Pontes"
		"community_plaza":
			return "Praca de Nova Esperanca"
		"community_service":
			return "Ponto de Servicos de Nova Esperanca"
	return "Marco estrategico"

static func _landmark_type_for_kind(kind: String) -> String:
	match kind:
		"port":
			return "Porto e logistica"
		"center":
			return "Centro urbano"
		"water":
			return "Agua, lazer e turismo leve"
		"institutional":
			return "Institucional e turistico"
		"nature":
			return "Area verde e qualidade urbana"
		"tourism":
			return "Turismo e ambiente"
		"transport":
			return "Conexao e infraestrutura"
		"community_plaza":
			return "Praca, area verde e convivencia"
		"community_service":
			return "Servico local de bairro"
	return "Territorial"

static func _primary_role_for_kind(kind: String) -> String:
	match kind:
		"port":
			return "Sinalizar eixo portuario, logistica e concessoes futuras."
		"center":
			return "Representar o nucleo de maior densidade economica da cidade."
		"water":
			return "Marcar lazer, turismo leve, entorno valorizavel e agua urbana."
		"institutional":
			return "Representar presenca institucional e ponto turistico de alto valor."
		"nature":
			return "Indicar area verde que melhora leitura urbana e vocacao residencial."
		"tourism":
			return "Marcar zona ambiental/turistica com potencial sazonal."
		"transport":
			return "Sinalizar ponte, acesso e fluxo entre bairros."
		"community_plaza":
			return "Dar identidade ao bairro inicial e separar area publica de lotes economicos."
		"community_service":
			return "Representar atendimento local e suporte basico ao bairro inicial."
	return "Ajudar a leitura territorial."

static func _map_reading_for_kind(kind: String) -> String:
	match kind:
		"port":
			return "Ajuda a identificar onde atividades logisticas e concessoes podem ganhar peso."
		"center":
			return "Ajuda a ler centralidade, densidade e possivel valorizacao urbana."
		"water":
			return "Ajuda a entender areas com influencia de agua, lazer e turismo."
		"institutional":
			return "Ajuda a identificar polo nobre/institucional."
		"nature":
			return "Ajuda a diferenciar bairros verdes e residenciais."
		"tourism":
			return "Ajuda a localizar turismo, sazonalidade futura e restricao ambiental."
		"transport":
			return "Ajuda a visualizar gargalos, ponte e acesso territorial."
		"community_plaza":
			return "Ajuda a ler o bairro como lugar habitavel, nao apenas grade de lotes."
		"community_service":
			return "Ajuda a identificar apoio urbano basico dentro do setor inicial."
	return "Ajuda a orientar o jogador no mapa."

static func _future_rule_for_kind(kind: String) -> String:
	match kind:
		"port":
			return "Concessoes, fluxo logistico, importacao/exportacao e demanda industrial."
		"center":
			return "Densidade urbana, servicos, reputacao e ativos premium."
		"water":
			return "Lazer, turismo leve, drenagem, agua e valorizacao por entorno."
		"institutional":
			return "Servicos publicos, turismo, governanca e valor simbolico."
		"nature":
			return "Qualidade de vida, demanda residencial e limites ambientais."
		"tourism":
			return "Hotelaria, temporada, eventos e restricao ambiental."
		"transport":
			return "Desbloqueio territorial, ponte, acesso viario e fluxo economico."
		"community_plaza":
			return "Qualidade urbana, reputacao local e apoio a demanda residencial."
		"community_service":
			return "Atendimento publico local, notificacoes e pequenas funcoes urbanas."
	return "Regras futuras de mapa e expansao."

static func _humanize(value: String) -> String:
	return value.replace("_", " ").capitalize()

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(760, 440)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Marco estrategico"

	var root_panel := PanelContainer.new()
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.95))
	add_child(root_panel)

	var margin := MarginContainer.new()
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

	_identity_rows = _create_section(sections, "Identificacao")
	_impact_rows = _create_section(sections, "Funcao territorial")

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	root.add_child(_summary_label)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(actions)

	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.pressed.connect(hide)
	_UIStyle.style_button(close_button, BODY_FONT_SIZE)
	actions.add_child(close_button)

func _create_section(parent: HBoxContainer, header_text: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(330, 0)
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

	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 8)
	box.add_child(rows)
	return rows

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
		line.add_theme_constant_override("separation", 10)
		container.add_child(line)

		var label := Label.new()
		label.text = str(row.get("label", ""))
		label.custom_minimum_size = Vector2(LABEL_WIDTH, 0)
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
