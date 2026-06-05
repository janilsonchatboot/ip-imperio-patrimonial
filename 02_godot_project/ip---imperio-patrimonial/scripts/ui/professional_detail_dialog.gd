extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const PortraitFactory := preload("res://scripts/ui/portrait_factory.gd")

const POPUP_SIZE := Vector2i(820, 540)
const TITLE_FONT_SIZE := 14
const SECTION_FONT_SIZE := 13
const BODY_FONT_SIZE := 12

var _built := false
var _title_label: Label = null
var _summary_label: Label = null
var _portrait_rect: TextureRect = null
var _content: VBoxContainer = null

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	hide()

func show_professional(professional: Dictionary, is_hired: bool = false) -> void:
	_ensure_ui()
	var data := build_detail_data(professional, is_hired)
	_title_label.text = str(data.get("title", "Profissional"))
	_summary_label.text = str(data.get("summary", ""))
	_portrait_rect.texture = PortraitFactory.make_portrait_texture(str(data.get("portrait_seed", _title_label.text)), 128)
	_clear_content()
	for section_value in data.get("sections", []):
		if typeof(section_value) == TYPE_DICTIONARY:
			_add_section(section_value)
	popup_centered(POPUP_SIZE)

static func build_detail_data(professional: Dictionary, is_hired: bool = false) -> Dictionary:
	var type_id := _get_type_id(professional)
	var role_name := str(professional.get("name", type_id))
	var person_name := str(professional.get("person_name", _person_name_for_type(type_id)))
	var category := str(professional.get("category", ""))
	var level := int(professional.get("level", 1))
	var required_level := int(professional.get("required_player_level", professional.get("required_level", 1)))
	var monthly_cost := float(professional.get("monthly_cost", 0.0))
	var operational_bonus := int(professional.get("operational_bonus", 0))
	var investment_bonus := int(professional.get("investment_bonus", 0))
	var description := str(professional.get("description", ""))
	var status := "Contratado" if is_hired else "Disponível"

	return {
		"title": person_name,
		"summary": "%s | %s | %s/mês" % [role_name, status, _format_money(monthly_cost)],
		"portrait_seed": "%s:%s" % [type_id, person_name],
		"sections": [
			{
				"title": "Identidade",
				"rows": [
					{"label": "Nome", "value": person_name},
					{"label": "Função", "value": role_name},
					{"label": "Categoria", "value": _humanize_id(category)},
					{"label": "Tipo", "value": type_id},
					{"label": "Situação", "value": status},
				],
			},
			{
				"title": "Capacidade",
				"rows": [
					{"label": "Nível técnico", "value": "%d" % level},
					{"label": "Nível exigido", "value": "%d" % required_level},
					{"label": "Custo mensal", "value": _format_money(monthly_cost)},
					{"label": "Cobertura", "value": _coverage_text(category, type_id)},
				],
			},
			{
				"title": "Efeito no jogo",
				"rows": [
					{"label": "Operação", "value": "+%d limite operacional" % operational_bonus},
					{"label": "Investimentos", "value": "+%d limite de papéis" % investment_bonus},
					{"label": "Pode fazer", "value": _capability_text(category, type_id, description)},
				],
			},
		],
	}

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(720, 460)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Ficha do Profissional"

	var root_panel := PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.96))
	add_child(root_panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	root_panel.add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 14)
	root.add_child(header)

	var header_text := VBoxContainer.new()
	header_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_text.add_theme_constant_override("separation", 5)
	header.add_child(header_text)

	_title_label = Label.new()
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, TITLE_FONT_SIZE)
	header_text.add_child(_title_label)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	header_text.add_child(_summary_label)

	var portrait_frame := PanelContainer.new()
	portrait_frame.name = "PortraitFrame"
	portrait_frame.custom_minimum_size = Vector2(140, 140)
	portrait_frame.size_flags_horizontal = Control.SIZE_SHRINK_END
	portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	portrait_frame.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.86))
	header.add_child(portrait_frame)

	var portrait_margin := MarginContainer.new()
	portrait_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	portrait_margin.add_theme_constant_override("margin_left", 6)
	portrait_margin.add_theme_constant_override("margin_top", 6)
	portrait_margin.add_theme_constant_override("margin_right", 6)
	portrait_margin.add_theme_constant_override("margin_bottom", 6)
	portrait_frame.add_child(portrait_margin)

	_portrait_rect = PortraitFactory.make_portrait_card("professional", 128)
	portrait_margin.add_child(_portrait_rect)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 8)
	scroll.add_child(_content)

func _clear_content() -> void:
	for child in _content.get_children():
		child.queue_free()

func _add_section(section: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.70))
	_content.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 5)
	margin.add_child(box)

	var title_label := Label.new()
	title_label.text = str(section.get("title", "Seção"))
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, SECTION_FONT_SIZE)
	box.add_child(title_label)

	for row_value in section.get("rows", []):
		if typeof(row_value) == TYPE_DICTIONARY:
			_add_row(box, row_value)

func _add_row(parent: VBoxContainer, row_data: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var label := Label.new()
	label.text = str(row_data.get("label", ""))
	label.custom_minimum_size = Vector2(150, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	row.add_child(label)

	var value := Label.new()
	value.text = str(row_data.get("value", ""))
	value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_label(value, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	row.add_child(value)

static func _get_type_id(professional: Dictionary) -> String:
	return str(professional.get("id", professional.get("type_id", "")))

static func _role_for_category(category: String) -> String:
	match category:
		"contador":
			return "Regularização fiscal e obrigações contábeis."
		"gerente":
			return "Gestão operacional de empreendimentos."
		"consultor":
			return "Apoio tático para leilões e patrimônio."
		"advogado":
			return "Defesa jurídica, acordos e mitigação de penalidades."
		"auditor":
			return "Auditoria interna e controle de risco."
		"diretoria":
			return "Coordenação executiva de operações grandes."
		"investimentos":
			return "Análise e gestão de carteira financeira."
		"credito":
			return "Estruturação de crédito e financiamentos."
		"tributario":
			return "Planejamento tributário e redução de risco fiscal."
		_:
			return "Apoio operacional especializado."

static func _coverage_text(category: String, type_id: String) -> String:
	if category == "contador":
		return "Cobre exigência de contador em negócios que declaram `requires_accountant`."
	if category == "gerente" or type_id.begins_with("gerente_"):
		return "Cobre exigência de gerente em negócios que pedem gestão operacional."
	if not type_id.is_empty():
		return "Pode cobrir exigência específica `%s` quando um ativo solicitar esse profissional." % type_id
	return "Sem cobertura obrigatória específica."

static func _capability_text(category: String, type_id: String, description: String) -> String:
	var base := description
	if base.is_empty():
		base = _role_for_category(category)
	if category == "consultor" and type_id == "consultor_leiloes":
		return "%s Aumenta leitura e limite de disputas em leilão." % base
	if type_id == "gestor_patrimonial":
		return "%s Amplia capacidade de operação patrimonial." % base
	if category == "contador":
		return "%s Evita pendência operacional quando imóveis de negócio exigem contador." % base
	if category == "gerente":
		return "%s Mantém empreendimentos com exigência de gestão operacional cobertos." % base
	return base

static func _humanize_id(value: String) -> String:
	if value.is_empty():
		return "-"
	return value.replace("_", " ").capitalize()

static func _person_name_for_type(type_id: String) -> String:
	var first_names := ["Helena", "Otavio", "Livia", "Marcos", "Clara", "Rafael", "Beatriz", "Ana"]
	var last_names := ["Monteiro", "Vasconcelos", "Alencar", "Duarte", "Figueiredo", "Barros", "Cavalcanti", "Nogueira"]
	var seed := int(type_id.hash())
	if seed < 0:
		seed = -seed
	return "%s %s" % [
		first_names[seed % first_names.size()],
		last_names[int(seed / first_names.size()) % last_names.size()],
	]

static func _format_money(value: float) -> String:
	return "R$ %.2f" % value
