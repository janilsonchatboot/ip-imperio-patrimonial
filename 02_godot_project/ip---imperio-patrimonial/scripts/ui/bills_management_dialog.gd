extends Window

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

const POPUP_SIZE := Vector2i(980, 660)
const TITLE_FONT_SIZE := 14
const SECTION_TITLE_FONT_SIZE := 13
const BODY_FONT_SIZE := 14

const TYPE_ICONS := {
	"living_cost": "🏠",
	"utility": "💡",
	"property_tax": "🏛️",
	"income_tax": "💰",
}

const TYPE_LABELS := {
	"living_cost": "Custo de Vida",
	"utility": "Utilidades",
	"property_tax": "IPTU",
	"income_tax": "Imposto de Renda",
}

signal bills_action_completed(result: Dictionary)

var _built := false
var _title_label: Label
var _summary_label: Label
var _auto_enabled_checkbox: CheckBox
var _auto_all_checkbox: CheckBox
var _auto_type_checkboxes: Dictionary = {}
var _bills_container: VBoxContainer
var _empty_label: Label
var _pay_all_button: Button
var _message_label: Label
var _bill_widgets: Dictionary = {}
var _cached_total_unpaid := 0.0
var _suppress_auto_option_events := false

func _ready() -> void:
	_ensure_ui()
	close_requested.connect(hide)
	EventBus.subscribe("bills_paid", _on_bills_changed)
	EventBus.subscribe("month_processed", _on_bills_changed)
	EventBus.subscribe("pending_bills_generated", _on_bills_changed)
	hide()

func _exit_tree() -> void:
	EventBus.unsubscribe("bills_paid", _on_bills_changed)
	EventBus.unsubscribe("month_processed", _on_bills_changed)
	EventBus.unsubscribe("pending_bills_generated", _on_bills_changed)

func show_management() -> void:
	_ensure_ui()
	_refresh()
	popup_centered(POPUP_SIZE)

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	min_size = Vector2i(860, 560)
	unresizable = false
	initial_position = Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	title = "Gestão de Contas a Pagar"

	var root_panel := PanelContainer.new()
	root_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_panel.custom_minimum_size = Vector2.ZERO
	root_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_panel.add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.96))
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
	_title_label.text = "Gestão de Contas a Pagar"
	_UIStyle.style_label(_title_label, _UIStyle.GOLD_LIGHT, TITLE_FONT_SIZE)
	root.add_child(_title_label)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_summary_label, _UIStyle.PARCHMENT, BODY_FONT_SIZE)
	root.add_child(_summary_label)

	var content := HBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	root.add_child(content)

	var settings_panel := _make_section_panel("Pagamento automático")
	settings_panel.custom_minimum_size = Vector2(285, 0)
	content.add_child(settings_panel)
	var settings_box := settings_panel.get_child(0) as VBoxContainer

	_auto_enabled_checkbox = _make_checkbox("Ativar automático")
	_auto_enabled_checkbox.name = "AutoBillPaymentEnabledCheckbox"
	_auto_enabled_checkbox.toggled.connect(_on_auto_enabled_toggled)
	settings_box.add_child(_auto_enabled_checkbox)

	_auto_all_checkbox = _make_checkbox("Pagar todas as categorias")
	_auto_all_checkbox.name = "AutoBillPaymentAllCheckbox"
	_auto_all_checkbox.toggled.connect(_on_auto_all_toggled)
	settings_box.add_child(_auto_all_checkbox)

	var type_title := Label.new()
	type_title.text = "Categorias automáticas"
	_UIStyle.style_label(type_title, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	settings_box.add_child(type_title)

	for bill_type in TYPE_LABELS.keys():
		var checkbox := _make_checkbox("%s  %s" % [TYPE_ICONS.get(bill_type, ""), TYPE_LABELS.get(bill_type, bill_type)])
		checkbox.name = "AutoBillPaymentType_%s" % bill_type
		checkbox.toggled.connect(_on_auto_type_toggled)
		_auto_type_checkboxes[bill_type] = checkbox
		settings_box.add_child(checkbox)

	var helper := Label.new()
	helper.text = "Na virada do mês, o sistema paga primeiro contas mais antigas e menores, dentro dos tipos selecionados e do caixa disponível."
	helper.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(helper, _UIStyle.PARCHMENT_DIM, 12)
	settings_box.add_child(helper)

	var bills_panel := _make_section_panel("Contas em aberto")
	bills_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bills_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(bills_panel)
	var bills_box := bills_panel.get_child(0) as VBoxContainer

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bills_box.add_child(scroll)

	_bills_container = VBoxContainer.new()
	_bills_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bills_container.add_theme_constant_override("separation", 8)
	scroll.add_child(_bills_container)

	_empty_label = Label.new()
	_empty_label.text = "Nenhuma conta pendente."
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_UIStyle.style_label(_empty_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	_bills_container.add_child(_empty_label)

	_pay_all_button = Button.new()
	_pay_all_button.text = "Pagar Todas"
	_pay_all_button.custom_minimum_size = Vector2(0, 42)
	_pay_all_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_UIStyle.style_button(_pay_all_button, BODY_FONT_SIZE)
	_pay_all_button.pressed.connect(_on_pay_all_pressed)
	root.add_child(_pay_all_button)

	_message_label = Label.new()
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(_message_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
	root.add_child(_message_label)

func _make_section_panel(section_title: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.74))

	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title_label := Label.new()
	title_label.text = section_title
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, SECTION_TITLE_FONT_SIZE)
	box.add_child(title_label)
	return panel

func _make_checkbox(text: String) -> CheckBox:
	var checkbox := CheckBox.new()
	checkbox.text = text
	checkbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	checkbox.add_theme_font_size_override("font_size", BODY_FONT_SIZE)
	checkbox.add_theme_color_override("font_color", _UIStyle.PARCHMENT)
	checkbox.add_theme_color_override("font_hover_color", _UIStyle.GOLD_LIGHT)
	checkbox.add_theme_color_override("font_pressed_color", _UIStyle.GOLD_LIGHT)
	return checkbox

func _refresh() -> void:
	var totals: Dictionary = GameState.get_player_pending_bills_total()
	var total_unpaid := float(totals.get("total_unpaid", 0.0))
	var by_type: Dictionary = totals.get("by_type", {})
	_cached_total_unpaid = total_unpaid
	_summary_label.text = _format_summary(total_unpaid, by_type)
	_pay_all_button.text = "💳  Pagar Todas (R$ %.2f)" % total_unpaid
	_pay_all_button.disabled = total_unpaid <= 0.0
	_sync_auto_controls_from_settings()
	_rebuild_bill_list()

func _format_summary(total_unpaid: float, by_type: Dictionary) -> String:
	if total_unpaid <= 0.0:
		return "Total em aberto: R$ 0.00 | sem pendências"
	var parts := PackedStringArray()
	for bill_type in TYPE_LABELS.keys():
		var type_total := float(by_type.get(bill_type, 0.0))
		if type_total > 0.0:
			parts.append("%s R$ %.2f" % [TYPE_LABELS.get(bill_type), type_total])
	return "Total em aberto: R$ %.2f\n%s" % [total_unpaid, " | ".join(parts)]

func _sync_auto_controls_from_settings() -> void:
	_suppress_auto_option_events = true
	var settings: Dictionary = GameState.get_player_bill_payment_settings()
	var selected_types: Array = settings.get("types", [])
	var enabled := bool(settings.get("enabled", false))
	var all_types := bool(settings.get("all_types", true))
	_auto_enabled_checkbox.button_pressed = enabled
	_auto_all_checkbox.button_pressed = all_types
	_auto_all_checkbox.disabled = false
	for bill_type in _auto_type_checkboxes.keys():
		var checkbox: CheckBox = _auto_type_checkboxes[bill_type]
		checkbox.button_pressed = all_types or selected_types.has(str(bill_type))
		checkbox.disabled = false
	_suppress_auto_option_events = false

func _rebuild_bill_list() -> void:
	for child in _bills_container.get_children():
		child.queue_free()
	_bill_widgets.clear()

	var bills := GameState.get_player_pending_bills()
	var visible_count := 0
	for index in range(bills.size()):
		if typeof(bills[index]) != TYPE_DICTIONARY:
			continue
		var bill: Dictionary = bills[index]
		if bool(bill.get("paid", false)):
			continue
		var widget := _make_bill_widget(index, bill)
		_bills_container.add_child(widget)
		_bill_widgets[index] = widget
		visible_count += 1

	if visible_count == 0:
		_empty_label = Label.new()
		_empty_label.text = "Nenhuma conta pendente."
		_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_UIStyle.style_label(_empty_label, _UIStyle.PARCHMENT_DIM, BODY_FONT_SIZE)
		_bills_container.add_child(_empty_label)

func _make_bill_widget(bill_index: int, bill: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _UIStyle.make_inner_panel_style(0.50))

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)

	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 2)
	row.add_child(text_box)

	var bill_type := str(bill.get("type", "unknown"))
	var title_label := Label.new()
	title_label.text = "%s %s" % [TYPE_ICONS.get(bill_type, "•"), TYPE_LABELS.get(bill_type, bill_type)]
	_UIStyle.style_label(title_label, _UIStyle.GOLD_LIGHT, BODY_FONT_SIZE)
	text_box.add_child(title_label)

	var details_label := Label.new()
	details_label.text = "%s\n%s | Mês %d/%d" % [
		str(bill.get("description", "")),
		str(bill.get("recipient_name", bill.get("recipient_id", ""))),
		int(bill.get("month", 0)),
		int(bill.get("year", 0))
	]
	details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(details_label, _UIStyle.PARCHMENT_DIM, 12)
	text_box.add_child(details_label)

	var action_box := VBoxContainer.new()
	action_box.custom_minimum_size = Vector2(130, 0)
	action_box.add_theme_constant_override("separation", 4)
	row.add_child(action_box)

	var amount_label := Label.new()
	amount_label.text = "R$ %.2f" % float(bill.get("amount", 0.0))
	amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_UIStyle.style_label(amount_label, _UIStyle.GOLD_LIGHT, BODY_FONT_SIZE)
	action_box.add_child(amount_label)

	var pay_button := Button.new()
	pay_button.text = "Pagar"
	pay_button.custom_minimum_size = Vector2(0, 32)
	_UIStyle.style_button(pay_button, BODY_FONT_SIZE)
	pay_button.pressed.connect(_on_pay_single_pressed.bind(bill_index))
	action_box.add_child(pay_button)

	return panel

func _on_pay_single_pressed(bill_index: int) -> void:
	var result := GameState.pay_player_pending_bill(bill_index)
	_message_label.text = str(result.get("reason", ""))
	bills_action_completed.emit(result)
	_refresh()

func _on_pay_all_pressed() -> void:
	var result := GameState.pay_player_pending_bills()
	_message_label.text = str(result.get("reason", ""))
	bills_action_completed.emit(result)
	_refresh()

func _on_auto_enabled_toggled(_pressed: bool) -> void:
	_save_auto_payment_settings()

func _on_auto_all_toggled(pressed: bool) -> void:
	if _suppress_auto_option_events:
		return
	if pressed:
		_set_auto_type_checkboxes(true)
	_save_auto_payment_settings()

func _on_auto_type_toggled(_pressed: bool) -> void:
	if _suppress_auto_option_events:
		return
	if _auto_all_checkbox.button_pressed:
		_suppress_auto_option_events = true
		_auto_all_checkbox.button_pressed = false
		_suppress_auto_option_events = false
	_save_auto_payment_settings()

func _save_auto_payment_settings() -> void:
	if _suppress_auto_option_events:
		return
	var settings := GameState.set_player_auto_bill_payment(
		_auto_enabled_checkbox.button_pressed,
		_auto_all_checkbox.button_pressed,
		_get_selected_auto_payment_types()
	)
	_message_label.text = "Pagamento automático atualizado."
	bills_action_completed.emit({"ok": true, "settings": settings})
	_sync_auto_controls_from_settings()

func _get_selected_auto_payment_types() -> Array:
	var selected: Array = []
	for bill_type in TYPE_LABELS.keys():
		var checkbox: CheckBox = _auto_type_checkboxes.get(bill_type)
		if checkbox != null and checkbox.button_pressed:
			selected.append(str(bill_type))
	return selected

func _set_auto_type_checkboxes(pressed: bool) -> void:
	_suppress_auto_option_events = true
	for bill_type in _auto_type_checkboxes.keys():
		var checkbox: CheckBox = _auto_type_checkboxes[bill_type]
		checkbox.button_pressed = pressed
		checkbox.disabled = false
	_suppress_auto_option_events = false

func _on_bills_changed(_data: Dictionary = {}) -> void:
	if visible:
		_refresh()
