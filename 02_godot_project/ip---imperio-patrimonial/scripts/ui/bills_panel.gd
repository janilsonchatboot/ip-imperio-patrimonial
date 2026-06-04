## BillsPanel — resumo de Contas Pendentes
##
## Mantém o RightDock leve. A gestão completa de contas, pagamento
## individual/todas e pagamento automático fica no BillsManagementDialog.

extends PanelContainer

const BillsManagementDialog := preload("res://scripts/ui/bills_management_dialog.gd")

const PANEL_WIDTH := 430
const PANEL_HEIGHT := 500
const TITLE_HEIGHT := 36
const ITEM_MARGIN := 8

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

var panel_type: String = "CONTAS"
var panel_title: String = "Pendentes"

var _title_label: Label
var _summary_label: Label
var _auto_label: Label
var _open_dialog_button: Button
var _dialog: BillsManagementDialog = null
var _has_loaded_initial_data: bool = false

func _init() -> void:
	custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready() -> void:
	add_theme_constant_override("margin_left", ITEM_MARGIN)
	add_theme_constant_override("margin_top", ITEM_MARGIN)
	add_theme_constant_override("margin_right", ITEM_MARGIN)
	add_theme_constant_override("margin_bottom", ITEM_MARGIN)

	_build_ui()
	_refresh()
	_has_loaded_initial_data = true

	EventBus.subscribe("bills_paid", _on_bills_changed)
	EventBus.subscribe("month_processed", _on_bills_changed)
	EventBus.subscribe("pending_bills_generated", _on_bills_changed)

func _exit_tree() -> void:
	EventBus.unsubscribe("bills_paid", _on_bills_changed)
	EventBus.unsubscribe("month_processed", _on_bills_changed)
	EventBus.unsubscribe("pending_bills_generated", _on_bills_changed)

func show_panel() -> void:
	visible = true
	if _has_loaded_initial_data:
		call_deferred("_refresh")

func close_panel() -> void:
	visible = false

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", ITEM_MARGIN)
	margin.add_theme_constant_override("margin_top", ITEM_MARGIN)
	margin.add_theme_constant_override("margin_right", ITEM_MARGIN)
	margin.add_theme_constant_override("margin_bottom", ITEM_MARGIN)
	add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	_title_label = Label.new()
	_title_label.text = "💰  Contas Pendentes"
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
	root.add_child(_title_label)

	var sep := HSeparator.new()
	sep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(sep)

	var summary_panel := PanelContainer.new()
	summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_panel.add_theme_color_override("panel", Color(0.1, 0.1, 0.12, 0.62))
	root.add_child(summary_panel)

	var summary_margin := MarginContainer.new()
	summary_margin.add_theme_constant_override("margin_left", 10)
	summary_margin.add_theme_constant_override("margin_top", 8)
	summary_margin.add_theme_constant_override("margin_right", 10)
	summary_margin.add_theme_constant_override("margin_bottom", 8)
	summary_panel.add_child(summary_margin)

	var summary_box := VBoxContainer.new()
	summary_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_box.add_theme_constant_override("separation", 8)
	summary_margin.add_child(summary_box)

	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_label.add_theme_font_size_override("font_size", 13)
	_summary_label.add_theme_color_override("font_color", Color(0.86, 0.84, 0.74))
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_box.add_child(_summary_label)

	_auto_label = Label.new()
	_auto_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_auto_label.add_theme_font_size_override("font_size", 12)
	_auto_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.92))
	_auto_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_box.add_child(_auto_label)

	_open_dialog_button = Button.new()
	_open_dialog_button.text = "Abrir Gestão de Contas"
	_open_dialog_button.custom_minimum_size = Vector2(0, 38)
	_open_dialog_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_open_dialog_button.pressed.connect(_on_open_dialog_pressed)
	root.add_child(_open_dialog_button)

	var hint := Label.new()
	hint.text = "Use o popup para pagar contas individuais, pagar todas e configurar pagamento automático por tipo."
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.62, 0.60, 0.52))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hint)

func _refresh() -> void:
	var totals: Dictionary = GameState.get_player_pending_bills_total()
	var total_unpaid := float(totals.get("total_unpaid", 0.0))
	var by_type: Dictionary = totals.get("by_type", {})
	var settings: Dictionary = GameState.get_player_bill_payment_settings()
	var count_unpaid := _count_unpaid_bills()

	if total_unpaid <= 0.0:
		_summary_label.text = "Nenhuma conta pendente.\nTodas as obrigações estão em dia."
	else:
		var parts := PackedStringArray()
		for bill_type in TYPE_LABELS.keys():
			var type_total := float(by_type.get(bill_type, 0.0))
			if type_total > 0.0:
				parts.append("%s: R$ %.2f" % [TYPE_LABELS.get(bill_type), type_total])
		_summary_label.text = "Em aberto: %d conta(s) | R$ %.2f\n%s" % [
			count_unpaid,
			total_unpaid,
			" | ".join(parts)
		]

	_auto_label.text = _format_auto_settings(settings)

func _count_unpaid_bills() -> int:
	var count := 0
	for bill in GameState.get_player_pending_bills():
		if typeof(bill) == TYPE_DICTIONARY and not bool((bill as Dictionary).get("paid", false)):
			count += 1
	return count

func _format_auto_settings(settings: Dictionary) -> String:
	if not bool(settings.get("enabled", false)):
		return "Automático: desligado"
	if bool(settings.get("all_types", true)):
		return "Automático: ligado para todas as contas"
	var labels := PackedStringArray()
	for bill_type in settings.get("types", []):
		labels.append(TYPE_LABELS.get(str(bill_type), str(bill_type)))
	return "Automático: %s" % (", ".join(labels) if not labels.is_empty() else "sem tipos selecionados")

func _on_open_dialog_pressed() -> void:
	if UIManager != null and UIManager.has_method("open_management_center"):
		UIManager.open_management_center("bills")
		return
	if _dialog == null or not is_instance_valid(_dialog):
		_dialog = BillsManagementDialog.new()
		_dialog.bills_action_completed.connect(_on_dialog_action_completed)
		add_child(_dialog)
	_dialog.show_management()

func _on_dialog_action_completed(_result: Dictionary = {}) -> void:
	_refresh()

func _on_bills_changed(_data: Dictionary = {}) -> void:
	_refresh()
