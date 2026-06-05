## NPCPanel — Painel de Oponentes (NPCs)
##
## Exibe todos os NPCs do jogo com suas estatisticas:
## nome, personalidade, caixa, patrimonio, nivel, ativos,
## estado legal e reputacao.
##
## Integra-se ao UIManager/PanelRegistry como painel do RightDock.
## Conecta-se ao EventBus para atualizar automaticamente.
##
## Dependencias:
##   GameState (autoload) — npcs[]
##   EventBus (autoload) — month_processed, npc_simple_actions_processed

extends PanelContainer

# ─── Constantes de Layout ──────────────────────────────────
const NPCDetailDialog := preload("res://scripts/ui/npc_detail_dialog.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const PANEL_WIDTH := 390
const PANEL_HEIGHT := 560
const TITLE_HEIGHT := 36
const SUMMARY_HEIGHT := 50
const ITEM_MARGIN := 8
const WIDGET_HEIGHT := 112

# ─── Cores por Nivel ───────────────────────────────────────
const LEVEL_COLORS := {
	Participant.LEVEL_APPRENTICE: Color(0.6, 0.6, 0.6),   # Aprendiz — cinza
	Participant.LEVEL_BRONZE: Color(0.8, 0.6, 0.3),   # Bronze
	Participant.LEVEL_SILVER: Color(0.6, 0.6, 0.9),   # Prata
	Participant.LEVEL_GOLD: Color(1.0, 0.8, 0.2),   # Ouro
}

# ─── Mapeamento de Personalidade ───────────────────────────
const PERSONALITY_EMOJIS := {
	"imobiliario_patrimonialista": "🏛️",
	"empresarial": "💼",
	"investidor": "📈",
	"institucional": "🎖️",
	"filantropo": "🤝",
	"agressivo_leiloes": "🔨",
	"conservador": "🛡️",
	"especulador": "🔍",
	"gestor_organizado": "📋",
	"problematico_legal": "⚠️",
	"turistico_hoteleiro": "🏖️",
	"concessionario_infraestrutura": "🏗️",
}

const PERSONALITY_NAMES := {
	"imobiliario_patrimonialista": "Imobiliario",
	"empresarial": "Empresarial",
	"investidor": "Investidor",
	"institucional": "Institucional",
	"filantropo": "Filantropo",
	"agressivo_leiloes": "Agressivo (Leiloes)",
	"conservador": "Conservador",
	"especulador": "Especulador",
	"gestor_organizado": "Gestor",
	"problematico_legal": "Problematico",
	"turistico_hoteleiro": "Turistico",
	"concessionario_infraestrutura": "Concessionario",
}

const PERSONALITY_COLORS := {
	"imobiliario_patrimonialista": Color(0.3, 0.6, 1.0),
	"empresarial": Color(1.0, 0.7, 0.3),
	"investidor": Color(0.3, 1.0, 0.3),
	"institucional": Color(0.6, 0.4, 1.0),
	"filantropo": Color(0.3, 0.8, 0.5),
	"agressivo_leiloes": Color(1.0, 0.3, 0.3),
	"conservador": Color(0.5, 0.7, 0.8),
	"especulador": Color(1.0, 0.6, 0.8),
	"gestor_organizado": Color(0.5, 0.8, 0.8),
	"problematico_legal": Color(1.0, 0.8, 0.2),
	"turistico_hoteleiro": Color(0.3, 0.8, 1.0),
	"concessionario_infraestrutura": Color(0.8, 0.5, 0.3),
}

# ─── Cores por Estado Legal ────────────────────────────────
const LEGAL_STATE_COLORS := {
	"regular": Color(0.3, 0.9, 0.3),
	"notificado": Color(1.0, 0.8, 0.2),
	"restrito": Color(1.0, 0.5, 0.2),
	"bloqueado": Color(1.0, 0.3, 0.3),
	"falido": Color(0.6, 0.2, 0.2),
}

const LEGAL_STATE_NAMES := {
	"regular": "Regular ✅",
	"notificado": "Notificado ⚠️",
	"restrito": "Restrito 🔒",
	"bloqueado": "Bloqueado 🚫",
	"falido": "Falido 💀",
}

# ─── Metadados do Painel ───────────────────────────────────
var panel_type: String = "NPCs"
var panel_title: String = "Oponentes"

# ─── Nos Internos ──────────────────────────────────────────
var _title_label: Label
var _summary_label: Label
var _scroll_container: ScrollContainer
var _npc_container: VBoxContainer
var _empty_label: Label
var _npc_detail_dialog: Window = null

# ─── Cache ─────────────────────────────────────────────────
var _personality_focus: Dictionary = {}

# ─── Inicializacao ─────────────────────────────────────────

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

	_load_personality_data()
	_build_ui()
	_refresh()

	# Atualiza quando o jogo avanca mes ou NPCs agem
	EventBus.subscribe("month_processed", _on_npc_event)
	EventBus.subscribe("npc_simple_actions_processed", _on_npc_event)
	EventBus.subscribe("auction_finalized", _on_npc_event)
	EventBus.subscribe("building_constructed", _on_npc_event)

func _exit_tree() -> void:
	EventBus.unsubscribe("month_processed", _on_npc_event)
	EventBus.unsubscribe("npc_simple_actions_processed", _on_npc_event)
	EventBus.unsubscribe("auction_finalized", _on_npc_event)
	EventBus.unsubscribe("building_constructed", _on_npc_event)

# ─── Carregamento de Dados de Personalidade ────────────────

func _load_personality_data() -> void:
	# Tenta carregar dados adicionais de personalidade do JSON
	var file := FileAccess.open("res://data/npcs/personalities.json", FileAccess.READ)
	if file == null:
		return

	var json_text := file.get_as_text()
	var json_result = JSON.parse_string(json_text)
	if typeof(json_result) != TYPE_ARRAY:
		return

	for entry in json_result:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var pid := str(entry.get("id", ""))
		if pid.is_empty():
			continue
		_personality_focus[pid] = str(entry.get("focus", ""))

# ─── API de Visibilidade ───────────────────────────────────

func show_panel() -> void:
	visible = true
	_refresh()

func close_panel() -> void:
	visible = false

# ─── Construcao da UI ──────────────────────────────────────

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

	# Titulo
	_title_label = Label.new()
	_title_label.text = "👥  Oponentes (NPCs)"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.add_theme_font_size_override("font_size", 14)
	_title_label.add_theme_color_override("font_color", Color(0.7, 0.5, 1.0))
	root.add_child(_title_label)

	# Separador
	var sep1 := HSeparator.new()
	sep1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep1.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep1)

	# Painel de resumo
	var summary_panel := PanelContainer.new()
	summary_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_panel.custom_minimum_size = Vector2(0, SUMMARY_HEIGHT)
	summary_panel.add_theme_color_override("panel", Color(0.08, 0.10, 0.15, 0.6))
	root.add_child(summary_panel)

	var summary_margin := MarginContainer.new()
	summary_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_margin.add_theme_constant_override("margin_left", 10)
	summary_margin.add_theme_constant_override("margin_top", 6)
	summary_margin.add_theme_constant_override("margin_right", 10)
	summary_margin.add_theme_constant_override("margin_bottom", 6)
	summary_panel.add_child(summary_margin)

	_summary_label = Label.new()
	_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_summary_label.add_theme_font_size_override("font_size", 11)
	_summary_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.95))
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_margin.add_child(_summary_label)

	# Separador 2
	var sep2 := HSeparator.new()
	sep2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep2.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep2)

	# Scroll container
	_scroll_container = ScrollContainer.new()
	_scroll_container.custom_minimum_size = Vector2(0, 0)
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_scroll_container)

	_npc_container = VBoxContainer.new()
	_npc_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_npc_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_npc_container.add_theme_constant_override("separation", 4)
	_scroll_container.add_child(_npc_container)

	# Mensagem vazia
	_empty_label = Label.new()
	_empty_label.text = "Nenhum oponente encontrado."
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_empty_label.custom_minimum_size = Vector2(0, 48)
	_empty_label.add_theme_font_size_override("font_size", 13)
	_empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	_npc_container.add_child(_empty_label)

# ─── Refresh ───────────────────────────────────────────────

func _refresh() -> void:
	_clear_npcs()

	var npcs: Array = GameState.npcs
	if npcs.is_empty():
		_empty_label.visible = true
		_summary_label.text = "Nenhum oponente disponivel."
		return

	# Ordena NPCs por patrimonio (decrescente)
	var sorted_npcs: Array = npcs.duplicate()
	sorted_npcs.sort_custom(func(a, b) -> bool:
		return float(a.get("net_worth", 0.0)) > float(b.get("net_worth", 0.0))
	)

	# Calcula resumo
	var total_npcs: int = sorted_npcs.size()
	var total_cash: float = 0.0
	var total_net_worth: float = 0.0
	var total_assets: int = 0

	for npc in sorted_npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		total_cash += float(npc.get("cash", 0.0))
		total_net_worth += float(npc.get("net_worth", 0.0))
		total_assets += npc.get("assets", []).size()

	_summary_label.text = "Total: %d NPCs | Caixa: R$ %.0f | Patrimonio: R$ %.0f | Ativos: %d" % [
		total_npcs, total_cash, total_net_worth, total_assets
	]

	_empty_label.visible = false

	# Cria widgets
	var rank: int = 1
	for npc in sorted_npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var widget := _create_npc_widget(npc, rank)
		_npc_container.add_child(widget)
		rank += 1

# ─── Widget de NPC ─────────────────────────────────────────

func _create_npc_widget(npc: Dictionary, rank: int) -> PanelContainer:
	var npc_name: String = str(npc.get("name", "NPC Desconhecido"))
	var npc_id: String = str(npc.get("id", ""))
	var personality_id: String = str(npc.get("personality_id", ""))
	var cash: float = float(npc.get("cash", 0.0))
	var net_worth: float = float(npc.get("net_worth", 0.0))
	var monthly_income: float = float(npc.get("monthly_income", 0.0))
	var level: int = int(npc.get("level", 1))
	var assets_count: int = npc.get("assets", []).size()
	var legal_state: String = str(npc.get("legal_state", "regular"))
	var reputation: Dictionary = npc.get("reputation", {})

	# Personalidade
	var pers_emoji: String = PERSONALITY_EMOJIS.get(personality_id, "👤")
	var pers_name: String = PERSONALITY_NAMES.get(personality_id, personality_id.capitalize())
	var pers_color: Color = PERSONALITY_COLORS.get(personality_id, Color(0.7, 0.7, 0.7))
	var pers_focus: String = _personality_focus.get(personality_id, "")

	# Nivel
	var level_color: Color = LEVEL_COLORS.get(level, Color(0.6, 0.6, 0.6))
	var level_name: String = _get_short_level_name(level)

	# Estado legal
	var legal_color: Color = LEGAL_STATE_COLORS.get(legal_state, Color(0.5, 0.5, 0.5))
	var legal_text: String = LEGAL_STATE_NAMES.get(legal_state, legal_state.capitalize())

	# Reputacao
	var inst_rep: float = float(reputation.get("institutional", 0.0))
	var social_rep: float = float(reputation.get("social", 0.0))
	var business_rep: float = float(reputation.get("business", 0.0))

	# Container principal
	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.custom_minimum_size = Vector2(0, WIDGET_HEIGHT)
	bg.add_theme_color_override("panel", Color(0.10, 0.10, 0.12, 0.4))
	bg.set_meta("npc_id", npc_id)
	bg.set_meta("rank", rank)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 6)
	bg.add_child(margin)

	var inner := HBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 6)
	margin.add_child(inner)

	# Coluna avatar
	var avatar_label := Label.new()
	avatar_label.text = pers_emoji
	avatar_label.add_theme_font_size_override("font_size", 14)
	avatar_label.custom_minimum_size = Vector2(28, 0)
	avatar_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	inner.add_child(avatar_label)

	# Coluna info (expand)
	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 1)

	# Linha 1: Nome + badge de nivel
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label := Label.new()
	name_label.text = "%s. %s" % [rank, npc_name]
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	header.add_child(name_label)

	# Badge de nivel
	var level_badge := Label.new()
	level_badge.text = level_name
	level_badge.add_theme_font_size_override("font_size", 11)
	level_badge.add_theme_color_override("font_color", level_color)
	level_badge.size_flags_horizontal = Control.SIZE_SHRINK_END
	level_badge.add_theme_constant_override("margin_left", 6)
	level_badge.add_theme_constant_override("margin_right", 4)
	header.add_child(level_badge)

	info_col.add_child(header)

	# Linha 2: Personalidade
	var pers_label := Label.new()
	pers_label.text = "%s %s" % [pers_emoji, pers_name]
	pers_label.add_theme_font_size_override("font_size", 11)
	pers_label.add_theme_color_override("font_color", pers_color)
	pers_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pers_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	pers_label.clip_text = true

	if not pers_focus.is_empty():
		pers_label.text += " — %s" % pers_focus

	info_col.add_child(pers_label)

	# Linha 3: Stats compactos
	var stats_grid := GridContainer.new()
	stats_grid.columns = 4
	stats_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_grid.add_theme_constant_override("h_separation", 4)
	stats_grid.add_theme_constant_override("v_separation", 0)
	info_col.add_child(stats_grid)

	_add_stat_cell(stats_grid, "R$ %.0f" % cash, "Caixa", Color(0.68, 0.72, 0.82))
	_add_stat_cell(stats_grid, "R$ %.0f" % net_worth, "Patrimônio", Color(0.5, 0.8, 1.0))
	_add_stat_cell(stats_grid, "R$ %.0f" % monthly_income, "Renda/mês", Color(0.55, 0.82, 0.62))
	_add_stat_cell(stats_grid, "%d" % assets_count, "Ativos", Color(0.74, 0.67, 0.88))

	# Linha 4: Estado legal + reputacao
	var status_row := HBoxContainer.new()
	status_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_theme_constant_override("separation", 8)

	var legal_label := Label.new()
	legal_label.text = legal_text
	legal_label.add_theme_font_size_override("font_size", 11)
	legal_label.add_theme_color_override("font_color", legal_color)
	legal_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	status_row.add_child(legal_label)

	var rep_label := Label.new()
	rep_label.text = "Rep: I=%d S=%d E=%d" % [inst_rep, social_rep, business_rep]
	rep_label.add_theme_font_size_override("font_size", 11)
	rep_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	rep_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	status_row.add_child(rep_label)

	info_col.add_child(status_row)

	inner.add_child(info_col)

	var details_button := Button.new()
	details_button.name = "NPCDetailsButton"
	details_button.text = "Detalhes"
	details_button.custom_minimum_size = Vector2(74, 30)
	details_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	details_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	details_button.add_theme_font_size_override("font_size", 11)
	details_button.pressed.connect(_open_npc_detail.bind(npc.duplicate(true), rank, pers_focus))
	inner.add_child(details_button)

	return bg

func _get_short_level_name(level: int) -> String:
	var full_name := Participant.get_level_name(level)
	if full_name.is_empty() or full_name == "Desconhecido":
		return "Nível %d" % level
	return full_name.split("/")[0].strip_edges()

func _add_stat_cell(parent: GridContainer, value_text: String, label_text: String, value_color: Color) -> void:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_theme_constant_override("separation", 0)
	parent.add_child(cell)

	var value := Label.new()
	value.text = value_text
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.add_theme_font_size_override("font_size", 11)
	value.add_theme_color_override("font_color", value_color)
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	value.clip_text = true
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_child(value)

	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.48, 0.50, 0.56))
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.clip_text = true
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_child(label)

# ─── Gerenciamento de Conteudo ─────────────────────────────

func _clear_npcs() -> void:
	for child in _npc_container.get_children():
		if child != _empty_label:
			_npc_container.remove_child(child)
			child.queue_free()

# ─── Callbacks ─────────────────────────────────────────────

func _on_npc_event(_data = null) -> void:
	_refresh()

func _open_npc_detail(npc_snapshot: Dictionary, rank: int, personality_focus: String = "") -> void:
	if _npc_detail_dialog == null or not is_instance_valid(_npc_detail_dialog):
		_npc_detail_dialog = NPCDetailDialog.new()
		add_child(_npc_detail_dialog)
	_npc_detail_dialog.call("show_npc", npc_snapshot, rank, personality_focus)
