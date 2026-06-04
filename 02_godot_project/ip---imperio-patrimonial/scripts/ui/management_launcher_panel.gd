extends PanelContainer

const _UIStyle = preload("res://scripts/ui/core/ui_style.gd")

var panel_type: String = "CENTRAL"
var panel_title: String = "Gestão"

func _ready() -> void:
	custom_minimum_size = Vector2(430, 500)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", _UIStyle.make_panel_style(0.76))
	_build_ui()

func show_panel() -> void:
	visible = true

func close_panel() -> void:
	visible = false

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var title := Label.new()
	title.text = "▤  Central de Gestão"
	_UIStyle.style_label(title, _UIStyle.GOLD_LIGHT, 16)
	root.add_child(title)

	var description := Label.new()
	description.text = "Abra uma mesa única para navegar por Contas, Leilões, Banco, Carteira, Empreendimentos, Equipe, Governo, Região e NPCs."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_UIStyle.style_label(description, _UIStyle.PARCHMENT, 14)
	root.add_child(description)

	var pages := [
		{"id": "bills", "label": "Contas"},
		{"id": "auctions", "label": "Leilões"},
		{"id": "bank", "label": "Banco"},
		{"id": "portfolio", "label": "Carteira"},
		{"id": "venture_returns", "label": "Empreendimentos"},
		{"id": "professionals", "label": "Equipe"},
		{"id": "governance", "label": "Governo"},
		{"id": "region_info", "label": "Região"},
		{"id": "npc_panel", "label": "NPCs"},
	]
	for page_value in pages:
		var page: Dictionary = page_value
		var button := Button.new()
		button.text = str(page.get("label", "Gestão"))
		button.custom_minimum_size = Vector2(0, 34)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_open_page.bind(str(page.get("id", "bills"))))
		_UIStyle.style_button(button, 13)
		root.add_child(button)

func _open_page(page_id: String) -> void:
	if UIManager != null and UIManager.has_method("open_management_center"):
		UIManager.open_management_center(page_id)
