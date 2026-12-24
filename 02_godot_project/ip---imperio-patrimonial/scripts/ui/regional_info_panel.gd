## RegionalInfoPanel — Painel de População, Demanda e Crescimento Urbano
##
## Exibe um resumo por bairro com:
##   - População atual vs capacidade
##   - Taxa de ocupação
##   - Empregos gerados, consumidos e saldo (Step D)
##   - Índices de demanda comercial e de serviços
##   - Score de crescimento urbano
##   - Score de degradação (Step E)
##
## Uso: aberto pelo UIManager/PanelRegistry no RightDock.
## Atualiza automaticamente quando o evento regional_population_updated é emitido.

extends PanelContainer

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const PANEL_WIDTH := 390
const PANEL_HEIGHT := 560
const TITLE_HEIGHT := 32
const HEADER_HEIGHT := 24
const ROW_HEIGHT := 22
const DETAIL_POPUP_SIZE := Vector2i(820, 520)
const MINIMUM_SALARY_BASE := 1621.0
const MINIMUM_SALARY_ANNUAL_GROWTH := 0.08
const HIGHER_INCOME_ANNUAL_GROWTH := 0.04

@onready var _title_label: Label = _create_title_label()
@onready var _projects_container: VBoxContainer = _create_projects_container()
@onready var _scroll_container: ScrollContainer = _create_scroll()
@onready var _table_container: VBoxContainer = _create_table()

# Metadados do painel.
var panel_type: String = "REGIÃO"
var panel_title: String = "Resumo"

var _header_title: Label
var _header_grid: GridContainer
var _detail_dialog: Window
var _visible_regions: Dictionary = {}

func _init() -> void:
	custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready() -> void:
	add_theme_constant_override("margin_left", 8)
	add_theme_constant_override("margin_top", 8)
	add_theme_constant_override("margin_right", 8)
	add_theme_constant_override("margin_bottom", 8)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	root.add_child(_title_label)

	var separator := HSeparator.new()
	separator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(separator)

	root.add_child(_projects_container)

	var project_separator := HSeparator.new()
	project_separator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(project_separator)

	_header_title = Label.new()
	_header_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_title.custom_minimum_size = Vector2(0, HEADER_HEIGHT)
	_header_title.add_theme_font_size_override("font_size", 12)
	_header_title.add_theme_color_override("font_color", Color(0.58, 0.60, 0.68))
	root.add_child(_header_title)

	_header_grid = GridContainer.new()
	_header_grid.columns = 7
	_header_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_grid.custom_minimum_size = Vector2(0, 38)
	_header_grid.add_theme_constant_override("h_separation", 4)
	_header_grid.add_theme_constant_override("v_separation", 0)
	root.add_child(_header_grid)

	var header_separator := HSeparator.new()
	header_separator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(header_separator)

	root.add_child(_scroll_container)

	EventBus.subscribe("regional_population_updated", _on_population_updated)
	EventBus.subscribe("region_unlock_project_started", _on_region_unlock_changed)
	EventBus.subscribe("region_unlocked", _on_region_unlock_changed)
	_refresh()

func _exit_tree() -> void:
	EventBus.unsubscribe("regional_population_updated", _on_population_updated)
	EventBus.unsubscribe("region_unlock_project_started", _on_region_unlock_changed)
	EventBus.unsubscribe("region_unlocked", _on_region_unlock_changed)

func show_panel() -> void:
	visible = true
	_refresh()

func close_panel() -> void:
	visible = false

func _on_population_updated(_data: Dictionary) -> void:
	_refresh()

func _on_region_unlock_changed(_data: Dictionary) -> void:
	_refresh()

func _create_title_label() -> Label:
	var label := Label.new()
	label.text = "📊 Informações Regionais"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(0.72, 0.74, 0.80))
	return label

func _create_scroll() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return scroll

func _create_projects_container() -> VBoxContainer:
	var container := VBoxContainer.new()
	container.name = "RegionUnlockProjects"
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_theme_constant_override("separation", 5)
	return container

func _create_table() -> VBoxContainer:
	var container := VBoxContainer.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	container.add_theme_constant_override("separation", 5)
	_scroll_container.add_child(container)
	return container

func _refresh() -> void:
	_refresh_projects()
	_clear_table()
	_add_table_header()

	var regions := _get_all_regional_data()
	if regions.is_empty():
		_add_no_data_row()
		return

	for region in regions:
		_add_region_row(region)

func _refresh_projects() -> void:
	for child in _projects_container.get_children():
		_projects_container.remove_child(child)
		child.queue_free()

	var title := Label.new()
	title.text = "🧭 Expansão territorial"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.88, 0.75, 0.38))
	_projects_container.add_child(title)

	var projects := GameState.get_available_region_unlock_projects("player")
	var active_projects: Dictionary = GameState.get_region_unlock_projects_snapshot()
	if projects.is_empty() and active_projects.is_empty():
		var empty := Label.new()
		empty.text = "Nenhum projeto de expansão disponível agora."
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty.add_theme_font_size_override("font_size", 11)
		empty.add_theme_color_override("font_color", Color(0.58, 0.60, 0.66))
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_projects_container.add_child(empty)

	var active_list: Array[Dictionary] = []
	for project in active_projects.values():
		if typeof(project) == TYPE_DICTIONARY:
			active_list.append(project)
	active_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	for project in active_list:
		_projects_container.add_child(_create_region_project_card(project, true))

	var max_visible: int = min(projects.size(), 3)
	for index in range(max_visible):
		_projects_container.add_child(_create_region_project_card(projects[index], false))

	_add_unlock_history_summary()

func _add_unlock_history_summary() -> void:
	var history_title := Label.new()
	history_title.name = "RegionUnlockHistoryTitle"
	history_title.text = "Histórico de desbloqueios"
	history_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_title.add_theme_font_size_override("font_size", 12)
	history_title.add_theme_color_override("font_color", Color(0.88, 0.75, 0.38))
	_projects_container.add_child(history_title)

	var history: Array = []
	if GameState.has_method("get_region_unlock_history_snapshot"):
		history = GameState.get_region_unlock_history_snapshot()
	if history.is_empty():
		var empty_history := Label.new()
		empty_history.name = "RegionUnlockHistoryEmpty"
		empty_history.text = "Nenhum desbloqueio concluído ainda."
		empty_history.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_history.add_theme_font_size_override("font_size", 11)
		empty_history.add_theme_color_override("font_color", Color(0.58, 0.60, 0.66))
		empty_history.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_projects_container.add_child(empty_history)
		return

	var shown := 0
	var index := history.size() - 1
	while index >= 0 and shown < 3:
		var entry_value = history[index]
		index -= 1
		if typeof(entry_value) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_value
		var line := Label.new()
		line.name = "RegionUnlockHistoryEntry"
		line.text = "%s | %s → %s | %d lotes | %.0f%% liberado" % [
			str(entry.get("completed_at", entry.get("date", ""))),
			str(entry.get("region_name", entry.get("region_id", ""))),
			str(entry.get("target_name", entry.get("unlock_target", ""))),
			int(entry.get("unlocked_lot_count", (entry.get("unlocked_lots", []) as Array).size())),
			float(entry.get("target_released_percent", entry.get("area_release_percent", 0.0))) * 100.0
		]
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_theme_font_size_override("font_size", 11)
		line.add_theme_color_override("font_color", Color(0.66, 0.68, 0.74))
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_projects_container.add_child(line)
		shown += 1

static func _expansion_state_label(state: String) -> String:
	match state:
		"blocked": return "bloqueado"
		"preview": return "em prévia"
		"partial": return "liberação parcial"
		"mature": return "maduro"
		"project_source": return "origem de projeto"
		"project_available": return "projeto disponível"
		"project_active": return "projeto ativo"
		"unlocked": return "liberado"
	return "sem estado territorial"

static func _expansion_state_color(state: String) -> Color:
	match state:
		"unlocked", "mature": return Color(0.55, 0.82, 0.54)
		"project_available", "project_active", "project_source": return Color(0.44, 0.68, 0.95)
		"partial", "preview": return Color(0.88, 0.75, 0.38)
		"blocked": return Color(0.72, 0.52, 0.52)
	return Color(0.58, 0.60, 0.66)

func _create_region_project_card(project: Dictionary, active: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 70)
	card.add_theme_color_override("panel", Color(0.09, 0.09, 0.11, 0.76))

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 6)
	card.add_child(margin)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 4)
	margin.add_child(body)

	var title_line := HBoxContainer.new()
	title_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_line.add_theme_constant_override("separation", 6)
	body.add_child(title_line)

	var name := Label.new()
	name.text = "%s → %s" % [str(project.get("region_name", project.get("region_id", ""))), str(project.get("target_name", project.get("unlock_target", "")))]
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.add_theme_font_size_override("font_size", 11)
	name.add_theme_color_override("font_color", Color(0.78, 0.80, 0.88))
	name.clip_text = true
	title_line.add_child(name)

	var status := Label.new()
	status.text = "em andamento" if active and str(project.get("status", "")) == "active" else _get_project_type_label(str(project.get("project_type", "")))
	status.custom_minimum_size = Vector2(92, 0)
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", Color(0.44, 0.68, 0.95) if active else Color(0.55, 0.76, 0.54))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title_line.add_child(status)

	var detail := Label.new()
	detail.text = "%s | custo R$ %.0f | %d dias | libera %.0f%% da UPT" % [
		_get_requirement_label(project),
		float(project.get("cost", 0.0)),
		int(project.get("days_remaining", project.get("duration_days", 0))),
		float(project.get("area_release_percent", 0.25)) * 100.0
	]
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_font_size_override("font_size", 11)
	detail.add_theme_color_override("font_color", Color(0.58, 0.60, 0.67))
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(detail)

	if not active:
		var action := Button.new()
		action.name = "StartRegionUnlockButton"
		action.text = "Iniciar projeto"
		action.custom_minimum_size = Vector2(0, 26)
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action.add_theme_font_size_override("font_size", 11)
		action.pressed.connect(_on_start_region_unlock_project.bind(str(project.get("id", ""))))
		body.add_child(action)

	return card

func _on_start_region_unlock_project(project_id: String) -> void:
	var result := GameState.start_region_unlock_project(project_id)
	if not bool(result.get("ok", false)):
		push_warning("Falha ao iniciar projeto territorial: %s" % str(result.get("reason", "")))
	_refresh()

func _clear_table() -> void:
	for child in _table_container.get_children():
		_table_container.remove_child(child)
		child.queue_free()

func _add_table_header() -> void:
	_header_title.text = "Bairros e indicadores"
	for child in _header_grid.get_children():
		_header_grid.remove_child(child)
		child.queue_free()

	_add_metric_header(_header_grid, "População")
	_add_metric_header(_header_grid, "Ocupação")
	_add_metric_header(_header_grid, "Empregos")
	_add_metric_header(_header_grid, "Demanda\nComercial")
	_add_metric_header(_header_grid, "Demanda\nServiços")
	_add_metric_header(_header_grid, "Crescimento")
	_add_metric_header(_header_grid, "Degradação")

	var separator := HSeparator.new()
	separator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_table_container.add_child(separator)

func _add_region_row(region: Dictionary) -> void:
	var row := PanelContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.custom_minimum_size = Vector2(0, 88)
	var row_index: int = _table_container.get_child_count()
	var row_color := Color(0.09, 0.09, 0.11, 0.42)
	if row_index % 2 == 0:
		row_color = Color(0.12, 0.12, 0.15, 0.42)
	row.add_theme_color_override("panel", row_color)

	var name_text := str(region.get("name", region.get("neighborhood_id", "")))
	var class_text := str(region.get("location_class", ""))
	var pop_capacity := int(region.get("population_capacity", 0))
	var population := int(region.get("population", 0))
	var occupancy := float(region.get("occupancy_rate", 0.0))
	var jobs_generated := int(region.get("jobs_generated", 0))
	var jobs_consumed := int(region.get("jobs_consumed", 0))
	var jobs_balance := int(region.get("jobs_balance", 0))
	var com_demand := float(region.get("commercial_demand_index", 0.0))
	var serv_demand := float(region.get("service_demand_index", 0.0))
	var growth := float(region.get("urban_growth_score", 0.0))
	var pop_label := "%d / %d" % [population, pop_capacity] if pop_capacity > 0 else "—"
	var occ_pct := "%.1f%%" % (occupancy * 100.0) if pop_capacity > 0 else "—"
	var jobs_label := _format_jobs_balance(jobs_generated, jobs_consumed, jobs_balance)
	var com_str := "%.2f" % com_demand
	var serv_str := "%.2f" % serv_demand
	var growth_str := "%.2f" % growth
	var decay_score := float(region.get("decay_score", 0.0))
	var decay_str := "%.0f%%" % (decay_score * 100.0)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 5)
	row.add_child(margin)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 5)
	margin.add_child(body)

	var main_line := HBoxContainer.new()
	main_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_line.add_theme_constant_override("separation", 8)
	body.add_child(main_line)

	_add_row_label(main_line, name_text, 0, Color(0.78, 0.78, 0.84), true)
	_add_row_label(main_line, "Classe %s" % class_text, 76, _class_color(class_text), false)
	var view_button := Button.new()
	view_button.name = "RegionDetailButton"
	view_button.text = "Ver"
	view_button.custom_minimum_size = Vector2(44, 24)
	view_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	view_button.add_theme_font_size_override("font_size", 11)
	view_button.pressed.connect(_on_view_region_pressed.bind(region.duplicate(true)))
	main_line.add_child(view_button)

	var territorial_state := str(region.get("territorial_state", "none"))
	var territorial_label := Label.new()
	territorial_label.name = "TerritorialStateLabel"
	territorial_label.text = "Expansão: %s | %.0f%% liberado (%d/%d lotes)" % [
		_expansion_state_label(territorial_state),
		float(region.get("released_percent", 0.0)) * 100.0,
		int(region.get("released_lot_count", 0)),
		int(region.get("territorial_lot_count", 0))
	]
	territorial_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	territorial_label.add_theme_font_size_override("font_size", 11)
	territorial_label.add_theme_color_override("font_color", _expansion_state_color(territorial_state))
	territorial_label.clip_text = true
	body.add_child(territorial_label)

	var metrics_grid := GridContainer.new()
	metrics_grid.columns = 7
	metrics_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	metrics_grid.add_theme_constant_override("h_separation", 4)
	metrics_grid.add_theme_constant_override("v_separation", 0)
	body.add_child(metrics_grid)

	_add_metric_value(metrics_grid, pop_label, Color(0.66, 0.68, 0.74))
	_add_metric_value(metrics_grid, occ_pct, _occupancy_color(occupancy))
	_add_metric_value(metrics_grid, jobs_label, _jobs_balance_color(jobs_balance))
	_add_metric_value(metrics_grid, com_str, Color(0.62, 0.67, 0.78))
	_add_metric_value(metrics_grid, serv_str, Color(0.62, 0.67, 0.78))
	_add_metric_value(metrics_grid, growth_str, _growth_color(growth))
	_add_metric_value(metrics_grid, decay_str, _decay_color(decay_score))

	_table_container.add_child(row)

func _add_row_label(
	parent: HBoxContainer,
	text: String,
	width: float,
	color: Color,
	expand: bool,
	font_size: int = 11
) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", maxi(_UIStyle.MIN_READABLE_FONT_SIZE, font_size))
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.clip_text = true
	if expand:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		label.custom_minimum_size = Vector2(width, 0)
		label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	parent.add_child(label)

func _add_metric_header(parent: GridContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.custom_minimum_size = Vector2(0, 34)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.50, 0.52, 0.60))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)

func _add_metric_value(parent: GridContainer, value_text: String, value_color: Color) -> void:
	var cell := Label.new()
	cell.text = value_text
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.custom_minimum_size = Vector2(0, 22)
	cell.add_theme_font_size_override("font_size", 11)
	cell.add_theme_color_override("font_color", value_color)
	cell.autowrap_mode = TextServer.AUTOWRAP_OFF
	cell.clip_text = true
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(cell)

func _add_no_data_row() -> void:
	var label := Label.new()
	label.text = "Nenhum dado regional disponível. Avance o tempo para calcular."
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 12)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_table_container.add_child(label)

func _get_all_regional_data() -> Array[Dictionary]:
	"""Obtém os dados regionais do GameState e retorna como array ordenado."""
	var raw: Dictionary = GameState.get_regional_population_snapshot()
	if raw.is_empty():
		return []
	var expansion_order := _get_region_expansion_order()
	var territorial_states: Dictionary = GameState.get_region_expansion_visual_states()
	var territorial_summaries: Dictionary = GameState.get_all_region_upt_summaries()

	var result: Array[Dictionary] = []
	for neighborhood_id in raw.keys():
		var summary: Dictionary = raw.get(neighborhood_id, {})
		if summary.is_empty():
			continue
		var region_summary: Dictionary = summary.duplicate(true)
		region_summary["neighborhood_id"] = str(neighborhood_id)
		var territorial: Dictionary = territorial_summaries.get(neighborhood_id, {})
		var territorial_lot_count := int(territorial.get("lot_count", 0))
		var released_lot_count := int(territorial.get("available_lots", 0)) + int(territorial.get("owned_lots", 0))
		region_summary["territorial_state"] = str(territorial_states.get(neighborhood_id, "none"))
		region_summary["territorial_lot_count"] = territorial_lot_count
		region_summary["released_lot_count"] = released_lot_count
		region_summary["blocked_lot_count"] = int(territorial.get("blocked_lots", 0))
		region_summary["released_percent"] = float(released_lot_count) / float(territorial_lot_count) if territorial_lot_count > 0 else 0.0
		result.append(region_summary)

	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_id := str(a.get("neighborhood_id", ""))
		var b_id := str(b.get("neighborhood_id", ""))
		var a_sequence := int(expansion_order.get(a_id, 1000))
		var b_sequence := int(expansion_order.get(b_id, 1000))
		if a_sequence != b_sequence:
			return a_sequence < b_sequence
		var a_class := str(a.get("location_class", "Z"))
		var b_class := str(b.get("location_class", "Z"))
		var class_order: Dictionary = {"S": 0, "A": 1, "B": 2, "C": 3, "D": 4, "": 5}
		var a_order: int = int(class_order.get(a_class, 5))
		var b_order: int = int(class_order.get(b_class, 5))
		if a_order != b_order:
			return a_order < b_order
		var a_growth := float(a.get("urban_growth_score", 0.0))
		var b_growth := float(b.get("urban_growth_score", 0.0))
		if not is_equal_approx(a_growth, b_growth):
			return a_growth > b_growth
		return str(a.get("name", a_id)) < str(b.get("name", b_id))
	)

	return result

func _get_region_expansion_order() -> Dictionary:
	var order: Dictionary = {}
	var next_index := 0
	var initial_region_id := GameState.get_initial_map_neighborhood_id()
	if not initial_region_id.is_empty():
		order[initial_region_id] = next_index
		next_index += 1

	var active_projects: Array[Dictionary] = []
	for project_value in GameState.get_region_unlock_projects_snapshot().values():
		if typeof(project_value) == TYPE_DICTIONARY:
			active_projects.append(project_value)
	active_projects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_status := str(a.get("status", ""))
		var b_status := str(b.get("status", ""))
		if a_status != b_status:
			return a_status < b_status
		var a_days := int(a.get("days_remaining", a.get("duration_days", 9999)))
		var b_days := int(b.get("days_remaining", b.get("duration_days", 9999)))
		if a_days != b_days:
			return a_days < b_days
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	for project in active_projects:
		var active_source_id := str(project.get("region_id", ""))
		var active_target_id := str(project.get("unlock_target", ""))
		if not active_source_id.is_empty() and not order.has(active_source_id):
			order[active_source_id] = next_index
			next_index += 1
		if not active_target_id.is_empty() and not order.has(active_target_id):
			order[active_target_id] = next_index
			next_index += 1

	var available_projects := GameState.get_available_region_unlock_projects("player")
	for project in available_projects:
		var available_source_id := str(project.get("region_id", ""))
		var available_target_id := str(project.get("unlock_target", ""))
		if not available_source_id.is_empty() and not order.has(available_source_id):
			order[available_source_id] = next_index
			next_index += 1
		if not available_target_id.is_empty() and not order.has(available_target_id):
			order[available_target_id] = next_index
			next_index += 1
	return order

func _on_view_region_pressed(region: Dictionary) -> void:
	_show_region_detail(region)

func _show_region_detail(region: Dictionary) -> void:
	_ensure_region_detail_dialog()
	for child in _detail_dialog.get_children():
		_detail_dialog.remove_child(child)
		child.queue_free()

	var region_id := str(region.get("neighborhood_id", ""))
	var region_name := str(region.get("name", region_id))
	var region_upt := GameState.get_region_upt_summary(region_id)
	_detail_dialog.title = "%s — detalhes regionais" % region_name

	var root := PanelContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_color_override("panel", Color(0.06, 0.06, 0.08, 0.98))
	_detail_dialog.add_child(root)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 14)
	root.add_child(margin)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	margin.add_child(body)

	var title_label := Label.new()
	title_label.text = region_name
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size", 14)
	title_label.add_theme_color_override("font_color", Color(0.88, 0.75, 0.38))
	body.add_child(title_label)

	var subtitle := Label.new()
	subtitle.text = "Classe %s | %s | %s" % [
		str(region.get("location_class", region_upt.get("location_class", ""))),
		_humanize(str(region_upt.get("regional_vocation", "vocacao_nao_definida"))),
		_humanize(str(region_upt.get("zone", "zona_nao_definida")))
	]
	subtitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color(0.68, 0.70, 0.78))
	body.add_child(subtitle)

	var detail_scroll := ScrollContainer.new()
	detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(detail_scroll)

	var detail_body := VBoxContainer.new()
	detail_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_body.add_theme_constant_override("separation", 10)
	detail_scroll.add_child(detail_body)

	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	columns.add_theme_constant_override("separation", 10)
	detail_body.add_child(columns)

	columns.add_child(_create_detail_section("População e renda", [
		{"label": "População", "value": "%d moradores" % int(region.get("population", 0))},
		{"label": "Capacidade", "value": "%d moradores" % int(region.get("population_capacity", 0))},
		{"label": "Ocupação", "value": _percent(float(region.get("occupancy_rate", 0.0)))},
		{"label": "Média salarial estimada", "value": _money(_estimate_average_salary(region, GameState.current_year))},
		{"label": "Faixa econômica", "value": _salary_band(_estimate_average_salary(region, GameState.current_year))}
	]))

	columns.add_child(_create_detail_section("Trabalho e demanda", [
		{"label": "Empregos gerados", "value": "%d" % int(region.get("jobs_generated", 0))},
		{"label": "Empregos consumidos", "value": "%d" % int(region.get("jobs_consumed", 0))},
		{"label": "Saldo de empregos", "value": "%+d" % int(region.get("jobs_balance", 0))},
		{"label": "Demanda comercial", "value": "%.2f" % float(region.get("commercial_demand_index", 0.0))},
		{"label": "Demanda serviços", "value": "%.2f" % float(region.get("service_demand_index", 0.0))}
	]))

	var detail_released_lots := int(region_upt.get("available_lots", 0)) + int(region_upt.get("owned_lots", 0))
	var detail_total_lots := int(region_upt.get("lot_count", 0))
	var detail_released_percent := float(detail_released_lots) / float(detail_total_lots) if detail_total_lots > 0 else 0.0
	columns.add_child(_create_detail_section("Território e risco", [
		{"label": "Estado de expansão", "value": _expansion_state_label(str(region.get("territorial_state", GameState.get_region_expansion_visual_state(region_id))))},
		{"label": "Liberado", "value": "%.0f%% (%d/%d lotes)" % [detail_released_percent * 100.0, detail_released_lots, detail_total_lots]},
		{"label": "UPT ocupada", "value": "%d / %d" % [int(region_upt.get("upt_occupied", 0)), int(region_upt.get("upt_total", 0))]},
		{"label": "Lotes", "value": "%d total | %d livres | %d bloqueados" % [
			int(region_upt.get("lot_count", 0)),
			int(region_upt.get("available_lots", 0)),
			int(region_upt.get("blocked_lots", 0))
		]},
		{"label": "Lotes do jogador", "value": "%d" % int(region_upt.get("owned_lots", 0))},
		{"label": "Crescimento", "value": "%.2f" % float(region.get("urban_growth_score", 0.0))},
		{"label": "Degradação", "value": _percent(float(region.get("decay_score", 0.0)))},
		{"label": "Acesso viário", "value": "%s | rua %d" % [_humanize(str(region_upt.get("road_access", ""))), int(region_upt.get("street_quality", 0))]}
	]))

	detail_body.add_child(_create_territorial_history_section(region_id))

	var footer := HBoxContainer.new()
	footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_theme_constant_override("separation", 8)
	body.add_child(footer)

	var note := Label.new()
	note.text = "A média salarial é estimada por classe, ocupação, demanda e crescimento enquanto o jogo ainda não possui salários individuais por morador."
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", Color(0.58, 0.60, 0.66))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.add_child(note)

	var focus_button := Button.new()
	focus_button.name = "FocusRegionButton"
	focus_button.text = "Focar no mapa"
	focus_button.custom_minimum_size = Vector2(118, 28)
	focus_button.add_theme_font_size_override("font_size", 11)
	focus_button.pressed.connect(_on_focus_region_pressed.bind(region_id))
	footer.add_child(focus_button)

	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.custom_minimum_size = Vector2(80, 28)
	close_button.add_theme_font_size_override("font_size", 11)
	close_button.pressed.connect(Callable(_detail_dialog, "hide"))
	footer.add_child(close_button)

	_detail_dialog.popup_centered(DETAIL_POPUP_SIZE)

func _ensure_region_detail_dialog() -> void:
	if is_instance_valid(_detail_dialog):
		return
	_detail_dialog = Window.new()
	_detail_dialog.name = "RegionDetailDialog"
	_detail_dialog.title = "Detalhes regionais"
	_detail_dialog.min_size = DETAIL_POPUP_SIZE
	_detail_dialog.close_requested.connect(Callable(_detail_dialog, "hide"))
	add_child(_detail_dialog)

func _create_detail_section(section_title: String, rows: Array) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(0, 260)
	panel.add_theme_color_override("panel", Color(0.09, 0.09, 0.12, 0.88))

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 7)
	margin.add_child(body)

	var title := Label.new()
	title.text = section_title
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.88, 0.75, 0.38))
	body.add_child(title)

	for row_data in rows:
		if typeof(row_data) != TYPE_DICTIONARY:
			continue
		_add_detail_row(body, row_data)
	return panel

func _add_detail_row(parent: VBoxContainer, row: Dictionary) -> void:
	var line := HBoxContainer.new()
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_theme_constant_override("separation", 8)
	parent.add_child(line)

	var label := Label.new()
	label.text = str(row.get("label", ""))
	label.custom_minimum_size = Vector2(116, 0)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.66, 0.64, 0.52))
	label.clip_text = true
	line.add_child(label)

	var value := Label.new()
	value.text = str(row.get("value", ""))
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.add_theme_font_size_override("font_size", 12)
	value.add_theme_color_override("font_color", Color(0.88, 0.88, 0.90))
	value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_child(value)

func _create_territorial_history_section(region_id: String) -> PanelContainer:
	var rows := _build_territorial_history_rows(region_id)
	if rows.is_empty():
		rows.append({
			"label": "Sem registros",
			"value": "Nenhuma manifestação de interesse ou projeto territorial registrado para este bairro."
		})
	return _create_detail_section("Histórico territorial", rows)

func _build_territorial_history_rows(region_id: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for interest in _get_region_interest_history(region_id):
		var unlocked := bool(interest.get("unlocked", false))
		var status_text := "liberado" if unlocked else "recusado"
		var reputation_text := "%.0f/%.0f" % [
			float(interest.get("current_reputation", 0.0)),
			float(interest.get("required_reputation", 0.0))
		]
		var reason := str(interest.get("reason", ""))
		if reason.is_empty():
			reason = "Interesse aceito pelo Império." if unlocked else "Interesse recusado."
		rows.append({
			"label": "Interesse %s" % str(interest.get("lot_id", "")),
			"value": "%s %s | reputação %s | %s" % [
				str(interest.get("date", "")),
				status_text,
				reputation_text,
				reason
			]
		})

	for project in _get_region_unlock_history(region_id):
		var status := str(project.get("status", ""))
		var date_text := str(project.get("completed_at", project.get("started_at", project.get("date", ""))))
		var unlocked_lots: Array = project.get("unlocked_lots", [])
		var lot_count := int(project.get("unlocked_lot_count", unlocked_lots.size()))
		var lot_text := "%d lotes" % lot_count if lot_count > 0 else "sem lote liberado ainda"
		var source_name := str(project.get("region_name", project.get("region_id", "")))
		var target_name := str(project.get("target_name", project.get("unlock_target", "")))
		var percent_text := ""
		if project.has("target_released_percent"):
			percent_text = " | %.0f%% liberado" % (float(project.get("target_released_percent", 0.0)) * 100.0)
		rows.append({
			"label": "Desbloqueio %s" % _project_status_label(status),
			"value": "%s | %s → %s | %s%s | %s" % [
				date_text,
				source_name,
				target_name,
				lot_text,
				percent_text,
				_get_project_type_label(str(project.get("project_type", "")))
			]
		})

	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("value", "")) > str(b.get("value", ""))
	)
	while rows.size() > 6:
		rows.pop_back()
	return rows

func _get_region_interest_history(region_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if GameState == null or not GameState.has_method("get_lot_interest_history_snapshot"):
		return result
	for interest_value in GameState.get_lot_interest_history_snapshot():
		if typeof(interest_value) != TYPE_DICTIONARY:
			continue
		var interest: Dictionary = interest_value
		if str(interest.get("neighborhood_id", "")) != region_id:
			continue
		result.append(interest.duplicate(true))
	return result

func _get_region_unlock_history(region_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if GameState.has_method("get_region_unlock_history_snapshot"):
		for entry_value in GameState.get_region_unlock_history_snapshot():
			if typeof(entry_value) != TYPE_DICTIONARY:
				continue
			var entry: Dictionary = entry_value
			if str(entry.get("region_id", "")) != region_id and str(entry.get("unlock_target", "")) != region_id:
				continue
			result.append(entry.duplicate(true))
	for project_value in GameState.get_region_unlock_projects_snapshot().values():
		if typeof(project_value) != TYPE_DICTIONARY:
			continue
		var project: Dictionary = project_value
		if str(project.get("status", "")) != "active":
			continue
		if str(project.get("region_id", "")) != region_id and str(project.get("unlock_target", "")) != region_id:
			continue
		result.append(project.duplicate(true))
	return result

func _project_status_label(status: String) -> String:
	match status:
		"active":
			return "ativo"
		"completed":
			return "concluído"
		"available":
			return "disponível"
	return status

func _on_focus_region_pressed(region_id: String) -> void:
	if region_id.is_empty():
		return
	EventBus.emit("region_navigation_requested", {
		"region_id": region_id,
		"source": "regional_info_panel"
	})

static func _estimate_average_salary(region: Dictionary, current_year: int = 1) -> float:
	var class_text := str(region.get("location_class", "D"))
	var year_index: int = max(0, current_year - 1)
	var minimum_salary := MINIMUM_SALARY_BASE * pow(1.0 + MINIMUM_SALARY_ANNUAL_GROWTH, year_index)
	var class_multiplier := 1.0
	match class_text:
		"S": class_multiplier = 4.40
		"A": class_multiplier = 3.20
		"B": class_multiplier = 2.20
		"C": class_multiplier = 1.55
		"D": class_multiplier = 1.0
	var base_salary := minimum_salary
	if class_multiplier > 1.0:
		base_salary = max(
			minimum_salary,
			MINIMUM_SALARY_BASE * class_multiplier * pow(1.0 + HIGHER_INCOME_ANNUAL_GROWTH, year_index)
		)
	var demand_average := (float(region.get("commercial_demand_index", 0.0)) + float(region.get("service_demand_index", 0.0))) / 2.0
	var demand_factor := clampf(demand_average, 0.65, 1.35)
	var occupancy_factor := clampf(0.85 + (float(region.get("occupancy_rate", 0.0)) * 0.25), 0.85, 1.12)
	var growth_factor := clampf(1.0 + (float(region.get("urban_growth_score", 0.0)) * 0.35), 0.95, 1.30)
	return round(max(minimum_salary, base_salary * demand_factor * occupancy_factor * growth_factor))

static func _salary_band(salary: float) -> String:
	if salary >= 6500.0:
		return "Alta"
	if salary >= 4200.0:
		return "Media alta"
	if salary >= 2600.0:
		return "Media"
	return "Inicial"

static func _money(value: float) -> String:
	return "R$ %.2f" % value

static func _percent(value: float) -> String:
	return "%.1f%%" % (value * 100.0)

static func _humanize(value: String) -> String:
	return value.replace("_", " ").capitalize()

static func _class_color(class_text: String) -> Color:
	match class_text:
		"S": return Color(1.0, 0.85, 0.4)
		"A": return Color(0.7, 1.0, 0.7)
		"B": return Color(0.6, 0.9, 1.0)
		"C": return Color(1.0, 0.8, 0.6)
		"D": return Color(0.8, 0.8, 0.8)
	return Color.WHITE

static func _occupancy_color(rate: float) -> Color:
	if rate >= 0.9: return Color(0.3, 1.0, 0.3)
	if rate >= 0.7: return Color(0.6, 1.0, 0.6)
	if rate >= 0.4: return Color(1.0, 1.0, 0.5)
	return Color(1.0, 0.6, 0.4)

static func _growth_color(score: float) -> Color:
	if score >= 0.5: return Color(0.3, 1.0, 0.3)
	if score >= 0.2: return Color(0.6, 1.0, 0.6)
	if score >= 0.05: return Color(1.0, 1.0, 0.5)
	return Color(1.0, 0.6, 0.4)

static func _format_jobs_balance(generated: int, consumed: int, balance: int) -> String:
	"""Formata o saldo de empregos para exibição."""
	if generated == 0 and consumed == 0:
		return "—"
	var balance_str: String = "%+d" % balance
	return "%d/%d %s" % [generated, consumed, balance_str]

static func _jobs_balance_color(balance: int) -> Color:
	if balance > 0:
		return Color(0.3, 1.0, 0.3)  # verde — superávit (mais trabalhadores que vagas)
	if balance < 0:
		return Color(1.0, 0.6, 0.4)  # vermelho — déficit de trabalhadores
	return Color(0.8, 0.8, 0.8)       # cinza — equilibrado

static func _get_project_type_label(project_type: String) -> String:
	match project_type:
		"natural_growth": return "maturidade"
		"urban_improvement": return "urbanismo"
		"access": return "acesso"
		"logistics": return "logística"
		"transport": return "transporte"
		"infrastructure": return "infra"
		"institutional": return "institucional"
		"tourism_access": return "turismo"
	return project_type

static func _get_requirement_label(project: Dictionary) -> String:
	match str(project.get("requirement_type", "")):
		"maturity":
			return "Maturidade territorial"
		"reputation":
			return "Reputação institucional %.0f" % float(project.get("required_value", 0.0))
		"green_area":
			return "Infraestrutura verde"
		"bridge":
			return "Ponte/acesso físico"
		"road_access":
			return "Corredor logístico"
		"transit":
			return "Transporte urbano"
		"sanitation":
			return "Saneamento"
		"coastal_road":
			return "Estrada costeira"
		"tourism_infra":
			return "Infraestrutura turística"
	return str(project.get("requirement_type", "Projeto territorial"))

static func _decay_color(score: float) -> Color:
	if score <= 0.05: return Color(0.3, 1.0, 0.3)    # verde — saudável
	if score <= 0.15: return Color(0.8, 1.0, 0.3)    # verde claro — atenção baixa
	if score <= 0.3:  return Color(1.0, 1.0, 0.5)    # amarelo — atenção média
	if score <= 0.6:  return Color(1.0, 0.7, 0.3)    # laranja — degradação alta
	return Color(1.0, 0.3, 0.3)                       # vermelho — crítica
