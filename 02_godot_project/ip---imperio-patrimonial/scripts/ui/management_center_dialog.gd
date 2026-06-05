extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")
const BillsManagementDialog := preload("res://scripts/ui/bills_management_dialog.gd")
const AuctionsPanel := preload("res://scripts/ui/auctions_panel.gd")
const BackendModulePanel := preload("res://scripts/ui/backend_module_panel.gd")
const PortfolioPanel := preload("res://scripts/ui/portfolio_panel.gd")
const VentureReturnsPanel := preload("res://scripts/ui/venture_returns_panel.gd")
const RegionalInfoPanel := preload("res://scripts/ui/regional_info_panel.gd")
const NPCPanel := preload("res://scripts/ui/npc_panel.gd")

const POPUP_SIZE := Vector2i(1120, 720)
const TITLE_FONT_SIZE := 14
const BODY_FONT_SIZE := 14

const PAGES := [
	{"id": "bills", "title": "Contas", "kind": "bills"},
	{"id": "auctions", "title": "Leilões", "kind": "panel", "script": AuctionsPanel},
	{"id": "bank", "title": "Banco", "kind": "backend", "module_id": "bank"},
	{"id": "portfolio", "title": "Carteira", "kind": "panel", "script": PortfolioPanel},
	{"id": "venture_returns", "title": "Empreendimentos", "kind": "panel", "script": VentureReturnsPanel},
	{"id": "professionals", "title": "Equipe", "kind": "backend", "module_id": "professionals"},
	{"id": "governance", "title": "Governo", "kind": "backend", "module_id": "governance"},
	{"id": "region_info", "title": "Região", "kind": "panel", "script": RegionalInfoPanel},
	{"id": "npc_panel", "title": "NPCs", "kind": "panel", "script": NPCPanel},
]

var _built := false
var _title_label: Label = null
var _nav_bar: HBoxContainer = null
var _content_host: PanelContainer = null
var _content_box: VBoxContainer = null
var _page_buttons: Dictionary = {}
var _page_instances: Dictionary = {}
var _active_page_id := ""
var _bills_dialog: Window = null

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	hide()

func _exit_tree() -> void:
	dispose_page_cache()

func show_management(page_id: String = "bills") -> void:
	_ensure_ui()
	_show_page(page_id)
	popup_centered(POPUP_SIZE)

func get_active_page_id() -> String:
	return _active_page_id

func get_page_instance(page_id: String) -> Control:
	return _page_instances.get(page_id, null)

func dispose_page_cache() -> void:
	for page_value in _page_instances.values():
		if page_value is Node and is_instance_valid(page_value):
			var page_node: Node = page_value
			if page_node.get_parent() != null:
				page_node.get_parent().remove_child(page_node)
			page_node.free()
	_page_instances.clear()

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(940, 620)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Central de Gestão"

	var root_panel := PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.97))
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

	_title_label = Label.new()
	_title_label.text = "Central de Gestão"
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, TITLE_FONT_SIZE)
	root.add_child(_title_label)

	_nav_bar = HBoxContainer.new()
	_nav_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nav_bar.add_theme_constant_override("separation", 6)
	root.add_child(_nav_bar)
	_build_nav()

	_content_host = PanelContainer.new()
	_content_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_host.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.80))
	root.add_child(_content_host)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	_content_host.add_child(_content_box)

func _build_nav() -> void:
	for page_value in PAGES:
		var page: Dictionary = page_value
		var page_id := str(page.get("id", ""))
		var button := Button.new()
		button.text = str(page.get("title", page_id))
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(92, 34)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_show_page.bind(page_id))
		_UIStyle.style_button(button, BODY_FONT_SIZE)
		_nav_bar.add_child(button)
		_page_buttons[page_id] = button

func _show_page(page_id: String) -> void:
	var page := _get_page(page_id)
	if page.is_empty():
		page = _get_page("bills")
	page_id = str(page.get("id", "bills"))
	_active_page_id = page_id
	_title_label.text = "Central de Gestão | %s" % str(page.get("title", page_id))
	_set_active_button(page_id)
	_clear_content()

	var content := _get_or_create_page_instance(page)
	if content == null:
		_add_unavailable_page(page)
		return
	if content.get_parent() != _content_box:
		_content_box.add_child(content)
	content.custom_minimum_size = Vector2.ZERO
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.visible = true
	call_deferred("_refresh_page_content", content)

func _refresh_page_content(content: Control) -> void:
	if content == null or not is_instance_valid(content) or not content.visible:
		return
	if content.has_method("refresh"):
		content.call("refresh")
	elif content.has_method("show_panel"):
		content.call("show_panel")

func _get_page(page_id: String) -> Dictionary:
	for page_value in PAGES:
		var page: Dictionary = page_value
		if str(page.get("id", "")) == page_id:
			return page
	return {}

func _set_active_button(page_id: String) -> void:
	for button_id in _page_buttons.keys():
		var button: Button = _page_buttons[button_id]
		button.button_pressed = str(button_id) == page_id

func _clear_content() -> void:
	for child in _content_box.get_children():
		child.visible = false

func _get_or_create_page_instance(page: Dictionary) -> Control:
	var page_id := str(page.get("id", ""))
	if _page_instances.has(page_id):
		return _page_instances[page_id]

	var kind := str(page.get("kind", "panel"))
	var instance: Control = null
	match kind:
		"bills":
			instance = _create_bills_entry_page()
		"backend":
			var panel := BackendModulePanel.new()
			panel.module_id = str(page.get("module_id", "bank"))
			instance = panel
		"panel":
			var script_ref: Script = page.get("script", null)
			if script_ref != null:
				instance = script_ref.new()
	if instance != null:
		instance.name = "ManagementPage_%s" % page_id
	_page_instances[page_id] = instance
	return instance

func _create_bills_entry_page() -> Control:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)

	var label := Label.new()
	label.text = "Gestão de Contas concentra pagamento individual, pagamento total e automação por categoria."
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	box.add_child(label)

	var summary := Label.new()
	summary.name = "BillsSummary"
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(summary, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	box.add_child(summary)

	var open_button := Button.new()
	open_button.text = "Abrir Gestão de Contas"
	open_button.custom_minimum_size = Vector2(0, 42)
	open_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open_button.pressed.connect(_open_bills_management_dialog)
	_UIStyle.style_button(open_button, BODY_FONT_SIZE)
	box.add_child(open_button)

	var refresh_button := Button.new()
	refresh_button.text = "Atualizar resumo"
	refresh_button.custom_minimum_size = Vector2(0, 34)
	refresh_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	refresh_button.pressed.connect(_refresh_bills_entry_page.bind(summary))
	_UIStyle.style_button(refresh_button, BODY_FONT_SIZE)
	box.add_child(refresh_button)

	_refresh_bills_entry_page(summary)
	return box

func _refresh_bills_entry_page(summary: Label) -> void:
	if summary == null:
		return
	var totals: Dictionary = GameState.get_player_pending_bills_total()
	var total := float(totals.get("total_unpaid", 0.0))
	var settings: Dictionary = GameState.get_player_bill_payment_settings()
	summary.text = "Total pendente: R$ %.2f\nPagamento automático: %s" % [
		total,
		"ativo" if bool(settings.get("enabled", false)) else "desativado"
	]

func _open_bills_management_dialog() -> void:
	if _bills_dialog == null or not is_instance_valid(_bills_dialog):
		_bills_dialog = BillsManagementDialog.new()
		add_child(_bills_dialog)
	_bills_dialog.call("show_management")

func _add_unavailable_page(page: Dictionary) -> void:
	var label := Label.new()
	label.text = "Gestão %s ainda não possui página carregável." % str(page.get("title", ""))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	_content_box.add_child(label)
