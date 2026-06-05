extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const PortraitFactory := preload("res://scripts/ui/portrait_factory.gd")

const POPUP_SIZE := Vector2i(900, 560)
const TITLE_FONT_SIZE := 14
const SECTION_FONT_SIZE := 13
const BODY_FONT_SIZE := 14

var _built := false
var _title_label: Label = null
var _summary_label: Label = null
var _portrait_rect: TextureRect = null
var _content: VBoxContainer = null

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	hide()

func show_npc(npc: Dictionary, rank: int = 0, personality_focus: String = "") -> void:
	_ensure_ui()
	var data := build_detail_data(npc, rank, personality_focus)
	_title_label.text = str(data.get("title", "NPC"))
	_summary_label.text = str(data.get("summary", ""))
	_portrait_rect.texture = PortraitFactory.make_portrait_texture(str(data.get("portrait_seed", _title_label.text)), 128)
	_clear_content()
	for section_value in data.get("sections", []):
		if typeof(section_value) != TYPE_DICTIONARY:
			continue
		_add_section(section_value)
	popup_centered(POPUP_SIZE)

static func build_detail_data(npc: Dictionary, rank: int = 0, personality_focus: String = "") -> Dictionary:
	var npc_name := str(npc.get("name", "NPC Desconhecido"))
	var npc_id := str(npc.get("id", ""))
	var personality_id := str(npc.get("personality_id", ""))
	var level := int(npc.get("level", 1))
	var cash := float(npc.get("cash", 0.0))
	var net_worth := float(npc.get("net_worth", 0.0))
	var monthly_income := float(npc.get("monthly_income", 0.0))
	var legal_state := str(npc.get("legal_state", "regular")).capitalize()
	var reputation: Dictionary = npc.get("reputation", {})
	var assets_value: Variant = npc.get("assets", [])
	var assets_count := 0
	if typeof(assets_value) == TYPE_ARRAY:
		assets_count = (assets_value as Array).size()
	var professionals_value: Variant = npc.get("professionals", [])
	var professionals_count := 0
	if typeof(professionals_value) == TYPE_ARRAY:
		professionals_count = (professionals_value as Array).size()

	var rank_text := "#%d" % rank if rank > 0 else "sem ranking"
	var focus_text := personality_focus if not personality_focus.is_empty() else "Estratégia ainda não detalhada."
	return {
		"title": "%s | %s" % [npc_name, rank_text],
		"summary": "NPC %s | nível %d | perfil %s" % [npc_id, level, _humanize_id(personality_id)],
		"portrait_seed": "%s:%s" % [npc_id, npc_name],
		"sections": [
			{
				"title": "Identidade e estratégia",
				"rows": [
					{"label": "Nome", "value": npc_name},
					{"label": "Identificador", "value": npc_id},
					{"label": "Perfil", "value": _humanize_id(personality_id)},
					{"label": "Foco estratégico", "value": focus_text},
				],
			},
			{
				"title": "Capacidade econômica",
				"rows": [
					{"label": "Caixa", "value": _format_money(cash)},
					{"label": "Patrimônio", "value": _format_money(net_worth)},
					{"label": "Renda mensal", "value": _format_money(monthly_income)},
					{"label": "Ativos", "value": "%d" % assets_count},
				],
			},
			{
				"title": "Risco, reputação e operação",
				"rows": [
					{"label": "Estado legal", "value": legal_state},
					{"label": "Reputação institucional", "value": "%.0f" % float(reputation.get("institutional", 0.0))},
					{"label": "Reputação social", "value": "%.0f" % float(reputation.get("social", 0.0))},
					{"label": "Reputação empresarial", "value": "%.0f" % float(reputation.get("business", 0.0))},
					{"label": "Profissionais", "value": "%d" % professionals_count},
				],
			},
		],
	}

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(780, 500)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Ficha do NPC"

	var root_panel := PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.96))
	add_child(root_panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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

	_portrait_rect = PortraitFactory.make_portrait_card("npc", 128)
	portrait_margin.add_child(_portrait_rect)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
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
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	margin.add_child(box)

	var title_label := Label.new()
	title_label.text = str(section.get("title", "Seção"))
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, SECTION_FONT_SIZE)
	box.add_child(title_label)

	for row_value in section.get("rows", []):
		if typeof(row_value) != TYPE_DICTIONARY:
			continue
		_add_row(box, row_value)

func _add_row(parent: VBoxContainer, row_data: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var label := Label.new()
	label.text = str(row_data.get("label", ""))
	label.custom_minimum_size = Vector2(190, 0)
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

static func _humanize_id(value: String) -> String:
	if value.is_empty():
		return "-"
	return value.replace("_", " ").capitalize()

static func _format_money(value: float) -> String:
	return "R$ %.2f" % value
