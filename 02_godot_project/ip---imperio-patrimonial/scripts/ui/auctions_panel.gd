## AuctionsPanel — Painel de Leiloes Ativos
##
## Exibe todos os leiloes ativos e abre o popup central de disputa.
##
## Integra-se ao UIManager/PanelRegistry como painel do RightDock.
## Conecta-se ao EventBus para atualizar automaticamente.
##
## Dependencias:
##   GameState (autoload) — auctions, lot states
##   EventBus (autoload) — auction events

extends PanelContainer

const AuctionDetailDialog := preload("res://scripts/ui/auction_detail_dialog.gd")

# ─── Constantes de Layout ──────────────────────────────────
const PANEL_WIDTH := 390
const PANEL_HEIGHT := 560
const TITLE_HEIGHT := 36
const SUMMARY_HEIGHT := 50
const ITEM_MARGIN := 8
const WIDGET_HEIGHT := 100
const BUTTON_MIN_WIDTH := 60

# ─── Cores por Status de Leilao ────────────────────────────
const STATUS_COLORS := {
	"active": Color(0.3, 0.9, 0.3),          # Verde — ativo
	"closed": Color(0.5, 0.5, 0.6),          # Cinza — fechado
	"closed_no_bids": Color(0.6, 0.3, 0.3),  # Vermelho escuro — sem lances
}

# ─── Cores por Classe de Localizacao ───────────────────────
const CLASS_COLORS := {
	"S": Color(1.0, 0.8, 0.2),   # Dourado
	"A": Color(0.8, 0.4, 0.2),   # Laranja
	"B": Color(0.4, 0.7, 1.0),   # Azul
	"C": Color(0.4, 0.8, 0.4),   # Verde
	"D": Color(0.6, 0.6, 0.6),   # Cinza
}

const CLASS_NAMES := {
	"S": "Classe S",
	"A": "Classe A",
	"B": "Classe B",
	"C": "Classe C",
	"D": "Classe D",
}

# ─── Metadados do Painel ───────────────────────────────────
var panel_type: String = "LEILÕES"
var panel_title: String = "Ativos"

# ─── Nos Internos ──────────────────────────────────────────
var _title_label: Label
var _summary_label: Label
var _scroll_container: ScrollContainer
var _auctions_container: VBoxContainer
var _empty_label: Label
var _concession_button: Button
var _detail_dialog: Window = null

# ─── Filtro Atual ──────────────────────────────────────────
enum Filter { TODOS, MEUS_LANCES, SEM_LANCES }
var _current_filter: int = Filter.TODOS
var _filter_buttons: Array[Button] = []
var _filter_group := ButtonGroup.new()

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

	_build_ui()
	_refresh()

	# Atualiza quando eventos de leilao ocorrem
	EventBus.subscribe("public_land_auction_started", _on_auction_event)
	EventBus.subscribe("concession_auction_started", _on_auction_event)
	EventBus.subscribe("auction_bid_placed", _on_auction_event)
	EventBus.subscribe("npc_auction_bids_processed", _on_auction_event)
	EventBus.subscribe("auction_finalized", _on_auction_event)
	EventBus.subscribe("auction_deadlines_processed", _on_auction_event)
	EventBus.subscribe("day_started", _on_auction_event)

func _exit_tree() -> void:
	EventBus.unsubscribe("public_land_auction_started", _on_auction_event)
	EventBus.unsubscribe("concession_auction_started", _on_auction_event)
	EventBus.unsubscribe("auction_bid_placed", _on_auction_event)
	EventBus.unsubscribe("npc_auction_bids_processed", _on_auction_event)
	EventBus.unsubscribe("auction_finalized", _on_auction_event)
	EventBus.unsubscribe("auction_deadlines_processed", _on_auction_event)
	EventBus.unsubscribe("day_started", _on_auction_event)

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
	_title_label.text = "🔨  Leiloes Ativos"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.custom_minimum_size = Vector2(0, TITLE_HEIGHT)
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Color(1.0, 0.6, 0.3))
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

	# Filtros
	var filter_row := HBoxContainer.new()
	filter_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_theme_constant_override("separation", 4)

	var filter_configs := [
		{"label": "Todos", "filter": Filter.TODOS},
		{"label": "Meus Lances", "filter": Filter.MEUS_LANCES},
		{"label": "Sem Lances", "filter": Filter.SEM_LANCES},
	]

	for config in filter_configs:
		var btn := Button.new()
		btn.text = config["label"]
		btn.custom_minimum_size = Vector2(BUTTON_MIN_WIDTH, 24)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		btn.toggle_mode = true
		btn.button_group = _filter_group
		btn.button_pressed = int(config["filter"]) == _current_filter
		btn.pressed.connect(_on_filter_selected.bind(config["filter"], btn))
		filter_row.add_child(btn)
		_filter_buttons.append(btn)

	root.add_child(filter_row)

	var concession_row := HBoxContainer.new()
	concession_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	concession_row.add_theme_constant_override("separation", 4)

	_concession_button = Button.new()
	_concession_button.text = "Abrir leilao de concessao"
	_concession_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_concession_button.custom_minimum_size = Vector2(0, 26)
	_concession_button.pressed.connect(_on_start_concession_pressed)
	concession_row.add_child(_concession_button)

	root.add_child(concession_row)

	# Separador 2
	var sep2 := HSeparator.new()
	sep2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sep2.custom_minimum_size = Vector2(0, 2)
	root.add_child(sep2)

	# Scroll container
	_scroll_container = ScrollContainer.new()
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_scroll_container)

	_auctions_container = VBoxContainer.new()
	_auctions_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_auctions_container.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_auctions_container.add_theme_constant_override("separation", 4)
	_scroll_container.add_child(_auctions_container)

	# Mensagem vazia
	_empty_label = Label.new()
	_empty_label.text = "Nenhum leilao ativo no momento."
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_empty_label.custom_minimum_size = Vector2(0, 48)
	_empty_label.add_theme_font_size_override("font_size", 13)
	_empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	_auctions_container.add_child(_empty_label)

# ─── Filtros ───────────────────────────────────────────────

func _on_filter_selected(filter_id: int, _btn: Button) -> void:
	_current_filter = filter_id
	_refresh()

func _is_auction_filtered(auction: Dictionary) -> bool:
	match _current_filter:
		Filter.TODOS:
			return true
		Filter.MEUS_LANCES:
			var highest_bidder = str(auction.get("highest_bidder_id", ""))
			return highest_bidder == "player"
		Filter.SEM_LANCES:
			return float(auction.get("current_bid", 0.0)) <= 0.0
	return true

# ─── Refresh ───────────────────────────────────────────────

func _refresh() -> void:
	_clear_auctions()
	_update_concession_button()

	var all_auctions := GameState.get_auctions_snapshot()
	if all_auctions.is_empty():
		_empty_label.visible = true
		_summary_label.text = "Nenhum leilao disponivel."
		return

	# Coleta leiloes ativos filtrados
	var filtered: Array[Dictionary] = []
	for auction_id in all_auctions.keys():
		var auction = all_auctions[auction_id]
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue
		if _is_auction_filtered(auction):
			filtered.append(auction.duplicate(true))

	if filtered.is_empty():
		_empty_label.visible = true
		_summary_label.text = "Nenhum leilao corresponde ao filtro selecionado."
		return

	# Ordena: ativos primeiro, depois por dias restantes (crescente)
	filtered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_active = str(a.get("status", "")) == "active"
		var b_active = str(b.get("status", "")) == "active"
		if a_active != b_active:
			return a_active
		return int(a.get("days_remaining", 0)) < int(b.get("days_remaining", 0))
	)

	# Calcula resumo
	var active_count := 0
	var player_bids := 0
	var total_value: float = 0.0

	for auction in filtered:
		if str(auction.get("status", "")) == "active":
			active_count += 1
		if str(auction.get("highest_bidder_id", "")) == "player":
			player_bids += 1
		total_value += max(
			float(auction.get("minimum_bid", 0.0)),
			float(auction.get("current_bid", 0.0))
		)

	_summary_label.text = "Ativos: %d  |  Seus lances: %d  |  Total em disputa: R$ %.2f  |  Total leiloes: %d" % [
		active_count, player_bids, total_value, filtered.size()
	]

	_empty_label.visible = false

	# Cria widgets
	for auction in filtered:
		var widget := _create_auction_widget(auction)
		_auctions_container.add_child(widget)

# ─── Widget de Leilao ──────────────────────────────────────

func _create_auction_widget(auction: Dictionary) -> PanelContainer:
	var auction_id = str(auction.get("id", ""))
	var auction_type = str(auction.get("type", "public_land"))
	var lot_id = str(auction.get("lot_id", ""))
	var status = str(auction.get("status", ""))
	var is_active = status == "active"
	var highest_bidder = str(auction.get("highest_bidder_id", ""))
	var current_bid = float(auction.get("current_bid", 0.0))
	var minimum_bid = float(auction.get("minimum_bid", 0.0))
	var days_remaining = int(auction.get("days_remaining", 0))
	var duration_days = int(auction.get("duration_days", 1))
	var bids_count = auction.get("bids", []).size()

	# Dados do lote/concessao
	var lot := GameState.get_lot_state(lot_id)
	var neighborhood_name = str(lot.get("neighborhood_name", "Desconhecido"))
	var location_class = str(lot.get("location_class", "C"))
	if auction_type == "concession":
		neighborhood_name = str(auction.get("service_type", "Institucional")).capitalize()
		location_class = "S"
	var class_color = CLASS_COLORS.get(location_class, Color(0.6, 0.6, 0.6))
	var class_label_name = CLASS_NAMES.get(location_class, location_class)

	# Container principal
	var bg := PanelContainer.new()
	bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bg.custom_minimum_size = Vector2(0, WIDGET_HEIGHT)
	bg.add_theme_color_override("panel", Color(0.10, 0.10, 0.12, 0.4))
	bg.set_meta("auction_id", auction_id)
	bg.set_meta("lot_id", lot_id)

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
	inner.add_theme_constant_override("separation", 8)
	margin.add_child(inner)

	# Coluna icone de classe
	var class_label := Label.new()
	class_label.text = location_class
	class_label.add_theme_font_size_override("font_size", 16)
	class_label.add_theme_color_override("font_color", class_color)
	class_label.custom_minimum_size = Vector2(28, 0)
	class_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	class_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(class_label)

	# Coluna info (expand)
	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 1)

	# Linha 1: Nome do lote + localizacao
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label := Label.new()
	if auction_type == "concession":
		name_label.text = "Concessao — %s" % str(auction.get("concession_name", auction.get("concession_id", "")))
	else:
		name_label.text = "%s — %s" % [lot_id, neighborhood_name]
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	header.add_child(name_label)

	# Badge de classe
	var class_badge := Label.new()
	class_badge.text = class_label_name
	class_badge.add_theme_font_size_override("font_size", 11)
	class_badge.add_theme_color_override("font_color", class_color)
	class_badge.size_flags_horizontal = Control.SIZE_SHRINK_END
	class_badge.add_theme_constant_override("margin_left", 6)
	class_badge.add_theme_constant_override("margin_right", 4)
	header.add_child(class_badge)

	info_col.add_child(header)

	# Linha 2: Status, lances, prazo
	var status_row := HBoxContainer.new()
	status_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_theme_constant_override("separation", 8)

	var status_text: String
	var status_color: Color
	if is_active:
		status_text = "🟢 Ativo"
		status_color = Color(0.3, 0.9, 0.3)
	else:
		status_text = "🔴 Fechado"
		status_color = Color(0.6, 0.3, 0.3)

	var status_label := Label.new()
	status_label.text = status_text
	status_label.add_theme_font_size_override("font_size", 11)
	status_label.add_theme_color_override("font_color", status_color)
	status_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	status_row.add_child(status_label)

	var bids_label := Label.new()
	bids_label.text = "Lances: %d" % bids_count
	bids_label.add_theme_font_size_override("font_size", 11)
	bids_label.add_theme_color_override("font_color", Color(0.65, 0.65, 0.75))
	bids_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	status_row.add_child(bids_label)

	if is_active:
		var time_label := Label.new()
		time_label.text = "Prazo: %d/%d dias" % [days_remaining, duration_days]
		time_label.add_theme_font_size_override("font_size", 11)
		time_label.add_theme_color_override("font_color", Color(0.8, 0.7, 0.3) if days_remaining <= 2 else Color(0.65, 0.65, 0.75))
		time_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		status_row.add_child(time_label)

	info_col.add_child(status_row)

	# Linha 3: Valores
	var value_row := HBoxContainer.new()
	value_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_row.add_theme_constant_override("separation", 8)

	var min_bid_label := Label.new()
	min_bid_label.text = "Min: R$ %.2f" % minimum_bid
	min_bid_label.add_theme_font_size_override("font_size", 11)
	min_bid_label.add_theme_color_override("font_color", Color(0.55, 0.55, 0.65))
	min_bid_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	value_row.add_child(min_bid_label)

	if current_bid > 0.0:
		var current_label := Label.new()
		var current_color_text := Color(1.0, 0.8, 0.3)
		if highest_bidder == "player":
			current_color_text = Color(0.3, 1.0, 0.3)

		current_label.text = "Atual: R$ %.2f" % current_bid
		current_label.add_theme_font_size_override("font_size", 11)
		current_label.add_theme_color_override("font_color", current_color_text)
		current_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		value_row.add_child(current_label)

	info_col.add_child(value_row)

	# Linha 4: Maior lance (quem esta ganhando)
	if not highest_bidder.is_empty():
		var bidder_row := HBoxContainer.new()
		bidder_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var bidder_name := _get_participant_name(highest_bidder)
		var is_player = highest_bidder == "player"
		var bidder_text := "Lider: %s" % bidder_name
		if is_player:
			bidder_text = "🏆 Voce e o lider!"

		var bidder_label := Label.new()
		bidder_label.text = bidder_text
		bidder_label.add_theme_font_size_override("font_size", 11)
		bidder_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3) if is_player else Color(0.85, 0.7, 0.3))
		bidder_row.add_child(bidder_label)

		info_col.add_child(bidder_row)

	inner.add_child(info_col)

	# Coluna de acao (direita)
	var action_col := VBoxContainer.new()
	action_col.size_flags_horizontal = Control.SIZE_SHRINK_END
	action_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action_col.add_theme_constant_override("separation", 4)
	action_col.custom_minimum_size = Vector2(108, 0)

	var details_btn := Button.new()
	details_btn.text = "Detalhes"
	details_btn.custom_minimum_size = Vector2(96, 22)
	details_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	details_btn.flat = true
	details_btn.pressed.connect(_on_show_details_pressed.bind(auction_id))
	action_col.add_child(details_btn)

	if not is_active:
		# Leilao fechado — mostra resultado
		var result_text: String
		if status == "closed_no_bids":
			result_text = "Sem lances"
		else:
			var winner = str(auction.get("winner_id", ""))
			var final_price = float(auction.get("final_price", 0.0))
			var winner_name := _get_participant_name(winner)
			result_text = "Vencedor: %s\nR$ %.2f" % [winner_name, final_price]

		var result_label := Label.new()
		result_label.text = result_text
		result_label.add_theme_font_size_override("font_size", 11)
		result_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
		result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		action_col.add_child(result_label)

	inner.add_child(action_col)

	return bg

# ─── Acoes ──────────────────────────────────────────────────

func _on_start_concession_pressed() -> void:
	var concession_id := _find_startable_concession_id()
	if concession_id.is_empty():
		NotificationManager.notify_warning("Concessao", "Nenhuma concessao disponivel ou elegivel no momento.")
		return
	var result: Dictionary = GameState.start_concession_auction(concession_id)
	if bool(result.get("ok", false)):
		var auction: Dictionary = result.get("auction", {})
		NotificationManager.notify_success("Concessao", "Leilao institucional aberto: %s" % str(auction.get("concession_name", concession_id)))
		_refresh()
		_show_auction_details(str(auction.get("id", "")))
	else:
		NotificationManager.notify_warning("Concessao", str(result.get("reason", "Erro ao abrir concessao.")))

# ─── Utilitarios ───────────────────────────────────────────

func _get_participant_name(participant_id: String) -> String:
	if participant_id == "player":
		var player_name = GameState.player.get("name", "")
		if not player_name.is_empty():
			return str(player_name)
		return "Voce"
	# Busca NPC pelo ID
	for npc in GameState.npcs:
		if typeof(npc) == TYPE_DICTIONARY and str(npc.get("id", "")) == participant_id:
			return str(npc.get("name", participant_id))
	return participant_id

func _update_concession_button() -> void:
	if _concession_button == null:
		return
	var concession_id := _find_startable_concession_id()
	if concession_id.is_empty():
		_concession_button.text = "Concessoes indisponiveis"
		_concession_button.disabled = true
		return
	var concession: Dictionary = GameState.get_concession_state(concession_id)
	_concession_button.text = "Abrir concessao: %s" % str(concession.get("name", concession_id))
	_concession_button.disabled = false

func _find_startable_concession_id() -> String:
	var catalog: Dictionary = GameState.get_concession_catalog()
	for concession_id in catalog.keys():
		if not _has_active_concession_auction(str(concession_id)):
			return str(concession_id)
	return ""

func _has_active_concession_auction(concession_id: String) -> bool:
	var all_auctions: Dictionary = GameState.get_auctions_snapshot()
	for auction_value in all_auctions.values():
		if typeof(auction_value) != TYPE_DICTIONARY:
			continue
		var auction: Dictionary = auction_value
		if str(auction.get("status", "")) != "active":
			continue
		if str(auction.get("type", "")) == "concession" and str(auction.get("concession_id", "")) == concession_id:
			return true
	return false

func _on_show_details_pressed(auction_id: String) -> void:
	_show_auction_details(auction_id)

func _show_auction_details(auction_id: String) -> void:
	if auction_id.is_empty():
		return
	if UIManager != null and UIManager.has_method("open_auction_detail"):
		UIManager.open_auction_detail(auction_id)
		return
	if _detail_dialog == null or not is_instance_valid(_detail_dialog):
		_detail_dialog = AuctionDetailDialog.new()
		add_child(_detail_dialog)
	_detail_dialog.call("show_auction", auction_id)

func _clear_auctions() -> void:
	for child in _auctions_container.get_children():
		if child != _empty_label:
			_auctions_container.remove_child(child)
			child.queue_free()

# ─── Callbacks ─────────────────────────────────────────────

func _on_auction_event(_data = null) -> void:
	_refresh()
