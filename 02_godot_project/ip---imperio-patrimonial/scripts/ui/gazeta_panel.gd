## GazetaPanel — Painel de Notícias da Gazeta Patrimonial
##
## Exibe as notícias geradas pelo sistema Gazeta em formato de jornal.
## Integra-se ao UIManager/PanelRegistry como painel do RightDock.
## Atualiza automaticamente quando novas notícias são publicadas.
##
## Uso:
##   GazetaPanel.new() — instancia o painel
##   panel.show_panel() / panel.close_panel() — controle direto de visibilidade
##
## Dependências:
##   Gazeta (autoload) — fonte das notícias
##   EventBus (autoload) — evento gazeta_news_published

extends PanelContainer

# ─── Constantes de Layout ──────────────────────────────────
const PANEL_WIDTH := 390
const PANEL_HEIGHT := 560
const TITLE_HEIGHT := 36
const ITEM_MARGIN := 8

# ─── Constantes de Estilo ──────────────────────────────────
const TYPE_ICONS := {
	"noticia": "📰",
	"reportagem": "📝",
	"entrevista": "🎙️",
	"comunicado": "📢",
}

const TYPE_LABELS := {
	"noticia": "Notícia",
	"reportagem": "Reportagem",
	"entrevista": "Entrevista",
	"comunicado": "Comunicado",
}

const IMPORTANCE_LABELS := {
	1: "→",
	2: "◆",
	3: "★",
}

const IMPORTANCE_COLORS := {
	1: Color(0.6, 0.6, 0.6),   # Baixa — cinza
	2: Color(0.9, 0.9, 0.9),   # Média — branco
	3: Color(1.0, 0.8, 0.3),   # Alta — dourado
}

const IMPORTANCE_BG_COLORS := {
	1: Color(0.12, 0.12, 0.12, 0.4),
	2: Color(0.15, 0.15, 0.18, 0.5),
	3: Color(0.25, 0.20, 0.10, 0.6),
}

# ─── Metadados do Painel ───────────────────────────────────
var panel_type: String = "GAZETA"
var panel_title: String = "Jornal"

# ─── Nós Internos ──────────────────────────────────────────
var _title_label: Label
var _scroll_container: ScrollContainer
var _news_container: VBoxContainer

# ─── Inicialização ─────────────────────────────────────────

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
	_load_news()

	# Escuta novas publicações
	EventBus.subscribe("gazeta_news_published", _on_news_published)

func _exit_tree() -> void:
	EventBus.unsubscribe("gazeta_news_published", _on_news_published)

# ─── API de Visibilidade ───────────────────────────────────

func show_panel() -> void:
	visible = true
	_load_news()

func close_panel() -> void:
	visible = false

# ─── Construção da UI ──────────────────────────────────────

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
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)

	# Cabeçalho
	_title_label = Label.new()
	_title_label.text = "📰  Gazeta Patrimonial"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Color(1.0, 0.7, 0.4))
	root.add_child(_title_label)

	# Linha separadora
	var separator := HSeparator.new()
	separator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	separator.custom_minimum_size = Vector2(0, 2)
	root.add_child(separator)

	# Scroll container
	_scroll_container = ScrollContainer.new()
	_scroll_container.custom_minimum_size = Vector2(0, 0)
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_scroll_container)

	# Container de notícias
	_news_container = VBoxContainer.new()
	_news_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_news_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_news_container.add_theme_constant_override("separation", 6)
	_scroll_container.add_child(_news_container)

# ─── Carregamento de Notícias ──────────────────────────────

func _load_news() -> void:
	_clear_news()

	var items := Gazeta.get_news_snapshot()
	if items.is_empty():
		_add_empty_message()
		return

	# Inverte para mostrar mais recente primeiro
	items.reverse()

	for item in items:
		if not bool(item.get("visible", true)):
			continue
		_add_news_item(item)

func _clear_news() -> void:
	for child in _news_container.get_children():
		_news_container.remove_child(child)
		child.queue_free()

func _add_empty_message() -> void:
	var label := Label.new()
	label.text = "Nenhuma notícia publicada ainda.\nAvance o tempo para que eventos ocorram."
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_news_container.add_child(label)

# ─── Criação de Item de Notícia ────────────────────────────

func _add_news_item(item: Dictionary) -> void:
	var widget := _create_news_item_widget(item)
	_news_container.add_child(widget)

func _create_news_item_widget(item: Dictionary) -> Control:
	var news_type: String = str(item.get("type", "noticia"))
	var title: String = str(item.get("title", ""))
	var body: String = str(item.get("body", ""))
	var date: String = str(item.get("date", ""))
	var importance: int = int(item.get("importance", 2))
	var source: String = str(item.get("source_module", ""))

	# Container principal do item
	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.add_theme_color_override("panel", IMPORTANCE_BG_COLORS.get(importance, IMPORTANCE_BG_COLORS[2]))
	bg.custom_minimum_size = Vector2(0, 60)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 6)
	bg.add_child(margin)

	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 3)
	margin.add_child(inner)

	# Linha 1: Tipo + Data
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var type_icon: String = TYPE_ICONS.get(news_type, "📰")
	var type_label_text: String = TYPE_LABELS.get(news_type, "Notícia")
	var importance_marker: String = IMPORTANCE_LABELS.get(importance, "◆")

	var type_badge := Label.new()
	type_badge.text = "%s %s %s" % [type_icon, type_label_text, importance_marker]
	type_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_badge.add_theme_font_size_override("font_size", 11)
	type_badge.add_theme_color_override("font_color", IMPORTANCE_COLORS.get(importance, IMPORTANCE_COLORS[2]))
	type_badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	type_badge.clip_text = true
	header.add_child(type_badge)

	var date_label := Label.new()
	date_label.text = date
	date_label.add_theme_font_size_override("font_size", 11)
	date_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.7))
	date_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	header.add_child(date_label)

	inner.add_child(header)

	# Linha 2: Título
	var title_label := Label.new()
	title_label.text = title
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size", 13)
	title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inner.add_child(title_label)

	# Linha 3: Corpo (se houver)
	if not body.is_empty():
		var body_label := Label.new()
		body_label.text = body
		body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body_label.add_theme_font_size_override("font_size", 11)
		body_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
		body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_label.custom_minimum_size = Vector2(0, 16)
		inner.add_child(body_label)

	# Linha 4: Origem (se houver)
	if not source.is_empty():
		var source_label := Label.new()
		source_label.text = "Fonte: %s" % _translate_source(source)
		source_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		source_label.add_theme_font_size_override("font_size", 11)
		source_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
		source_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		source_label.clip_text = true
		inner.add_child(source_label)

	return bg

# ─── Utilitários ───────────────────────────────────────────

func _translate_source(source: String) -> String:
	match source:
		"leiloes":
			return "Cartório de Leilões"
		"terrenos":
			return "Registro de Terrenos"
		"core":
			return "Núcleo Econômico"
		"npcs":
			return "Coluna Social"
		"governanca":
			return "Secretaria de Governança"
		_:
			return source.capitalize()

# ─── Callbacks de Eventos ──────────────────────────────────

func _on_news_published(_data: Dictionary) -> void:
	# Recarrega a lista inteira para manter ordem correta
	_load_news()
