extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const POPUP_SIZE := Vector2i(900, 520)
const TITLE_FONT_SIZE := 14
const SECTION_TITLE_FONT_SIZE := 13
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
	if _is_civic_kind(kind):
		return _build_civic_detail_data(context, kind, landmark_name, region_name)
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
		"summary": _summary_for_kind(kind)
	}

static func _build_civic_detail_data(
	context: Dictionary,
	kind: String,
	landmark_name: String,
	region_name: String
) -> Dictionary:
	var population_trigger := int(context.get("population_trigger", 5000))
	var population_at_creation := int(context.get("population_at_creation", population_trigger))
	var created_year := int(context.get("created_year", 0))
	var created_text := "Ano %d" % created_year if created_year > 0 else "Marco populacional"
	return {
		"title": landmark_name,
		"subtitle": "%s | Popup de local civico" % region_name,
		"identity_rows": [
			{"label": "Marco", "value": landmark_name},
			{"label": "Bairro", "value": region_name},
			{"label": "Tipo", "value": str(context.get("type_label", _landmark_type_for_kind(kind)))},
			{"label": "Gatilho", "value": "%d habitantes" % population_trigger},
			{"label": "Criado em", "value": "%s | populacao %d" % [created_text, population_at_creation]}
		],
		"impact_rows": [
			{"label": "Historia", "value": _context_or_default(context, "construction_history", _construction_history_for_kind(kind))},
			{"label": "Por que surgiu", "value": _context_or_default(context, "origin_reason", _origin_reason_for_kind(kind))},
			{"label": "Funcao", "value": _context_or_default(context, "city_function", _city_function_for_kind(kind))},
			{"label": "Efeito", "value": _context_or_default(context, "neighborhood_effect", _neighborhood_effect_for_kind(kind))},
			{"label": "Evento", "value": _context_or_default(context, "event_context", _event_context_for_kind(kind))}
		],
		"summary": _summary_for_kind(kind)
	}

static func _summary_for_kind(kind: String) -> String:
	match kind:
		"biblical_monument":
			return "O monumento registra a Biblia crista como obra historica escrita por mais de 40 autores ao longo de cerca de 1600 anos, atravessando diferentes contextos, povos e periodos. No IP, ele e um marco cultural e comunitario, sem funcao de gestao."
		"christian_church":
			return "Igreja crista local criada como marco comunitario. A cruz vazia aparece como simbolo de fe crista, pois Jesus ressuscitou. Este marco e informativo e cultural, sem consumir UPT economica."
		"imperial_police_station":
			return "Delegacia de policiamento imperial criada para representar ordem publica, atendimento local e presenca institucional em bairros que ja possuem populacao relevante."
	return "Este bloco representa um ponto importante da cidade. Ele ajuda a entender vocacao, infraestrutura e direcao de expansao do territorio, sem consumir UPT nem funcionar como lote economico."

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
		"biblical_monument":
			return "Monumento da Biblia Crista"
		"christian_church":
			return "Igreja Crista da Cruz Vazia"
		"imperial_police_station":
			return "Delegacia de Policiamento Imperial"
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
		"biblical_monument":
			return "Monumento historico e cultural"
		"christian_church":
			return "Igreja crista e marco comunitario"
		"imperial_police_station":
			return "Seguranca publica imperial"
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
		"biblical_monument":
			return "Registrar a memoria historica da Biblia crista como patrimonio cultural."
		"christian_church":
			return "Representar a presenca crista com cruz vazia, lembrando a ressurreicao de Jesus."
		"imperial_police_station":
			return "Representar policiamento, ordem publica e presenca institucional no bairro."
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
		"biblical_monument":
			return "Marco informativo: a Biblia crista foi escrita por mais de 40 autores ao longo de cerca de 1600 anos."
		"christian_church":
			return "Marco religioso e cultural: a cruz vazia comunica que Jesus ressuscitou."
		"imperial_police_station":
			return "Marco civico: indica presenca de seguranca e atendimento policial imperial."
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
		"biblical_monument":
			return "Educacao patrimonial, turismo cultural e eventos civicos informativos."
		"christian_church":
			return "Vida comunitaria, eventos locais e leitura cultural do bairro."
		"imperial_police_station":
			return "Seguranca, ordem urbana, risco regional e atendimento a ocorrencias."
	return "Regras futuras de mapa e expansao."

static func _is_civic_kind(kind: String) -> bool:
	return kind in ["biblical_monument", "christian_church", "imperial_police_station"]

static func _context_or_default(context: Dictionary, key: String, default_value: String) -> String:
	var value := str(context.get(key, ""))
	return default_value if value.is_empty() else value

static func _construction_history_for_kind(kind: String) -> String:
	match kind:
		"biblical_monument":
			return "Construido quando a cidade alcancou 5.000 habitantes, como simbolo de gratidao, fe e memoria cultural da comunidade."
		"christian_church":
			return "Primeira igreja crista do bairro, nascida junto ao crescimento da comunidade."
		"imperial_police_station":
			return "Instalada pelo Governo Imperial quando o crescimento populacional exigiu presenca publica de seguranca."
	return "Marco construido pelo Imperio como referencia publica do bairro."

static func _origin_reason_for_kind(kind: String) -> String:
	match kind:
		"biblical_monument":
			return "Surge quando o bairro ganha escala populacional e passa a receber marcos civicos de identidade."
		"christian_church":
			return "Surge quando moradores ja formam uma comunidade estavel e com vida local mais ativa."
		"imperial_police_station":
			return "Surge para reforcar ordem publica, atendimento local e protecao de moradores e comerciantes."
	return "Surge por crescimento urbano relevante."

static func _city_function_for_kind(kind: String) -> String:
	match kind:
		"biblical_monument":
			return "Marco cultural e comunitario; aumenta identidade local, atrai visitantes e fortalece a memoria publica."
		"christian_church":
			return "Espaco comunitario, eventos locais e leitura cultural do bairro; a cruz vazia representa que Jesus ressuscitou."
		"imperial_police_station":
			return "Base de policiamento, viaturas, atendimento a ocorrencias e estabilidade institucional."
	return "Apoiar leitura urbana e memoria territorial."

static func _neighborhood_effect_for_kind(kind: String) -> String:
	match kind:
		"biblical_monument":
			return "Referencia visual, turismo cultural leve e reputacao social positiva."
		"christian_church":
			return "Fortalece coesao social, reputacao comunitaria e identidade territorial."
		"imperial_police_station":
			return "Reduz risco urbano futuro e melhora a sensacao de ordem no bairro."
	return "Referencia visual e territorial."

static func _event_context_for_kind(kind: String) -> String:
	match kind:
		"biblical_monument":
			return "A Gazeta registra a chegada dos primeiros marcos civicos do bairro."
		"christian_church":
			return "Cultos e encontros comunitarios passam a movimentar o bairro."
		"imperial_police_station":
			return "Viaturas e policiais passam a compor a rotina urbana local."
	return "Evento civico local."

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
