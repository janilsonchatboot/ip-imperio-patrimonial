## NotificationManager — Roteador de Notificações
##
## Autoload que traduz eventos do jogo em notificações para a UI 22A.
## A camada visual é responsabilidade do UIManager + ToastLayer.
##
## Uso:
##   NotificationManager.notify("Título", "Mensagem", "tipo")
##   NotificationManager.notify_important("Título", "Mensagem")
##
## Tipos: info, success, warning, alert
##
## Conecta-se automaticamente ao EventBus para gerar notificações
## a partir de eventos do jogo.

extends Node

const EventCatalog := preload("res://scripts/core/event_catalog.gd")

const DEFAULT_DURATION := 5.0
const MARKET_VALUE_ALERT_THRESHOLD := 0.12
const MARKET_DIVIDEND_ALERT_THRESHOLD := 0.10

# ─── Estado Interno ────────────────────────────────────────
var _notification_history: Array[Dictionary] = []
var max_history_entries: int = 50
var _last_market_summary: Dictionary = {}
var _last_stock_holdings: Dictionary = {}
var _last_available_stock_tickers: Dictionary = {}

func _ready() -> void:
	_connect_events()
	call_deferred("_seed_market_signal_state")

func _exit_tree() -> void:
	_disconnect_events()

func _validate(data) -> bool:
	return typeof(data) == TYPE_DICTIONARY

# ─── API Pública ───────────────────────────────────────────

func notify(title: String, message: String, type: String = "info", duration: float = DEFAULT_DURATION) -> void:
	var normalized_type: String = _normalize_type(type)
	var full_message: String = _build_message(title, message)
	if full_message.is_empty():
		return

	var notification: Dictionary = {
		"title": title,
		"message": full_message,
		"type": normalized_type,
		"duration": duration,
	}
	_record_notification(notification)
	EventBus.emit(EventCatalog.NOTIFICATION_PUSHED, notification.duplicate(true))

func notify_important(title: String, message: String) -> void:
	notify(title, message, "error", 8.0)

func notify_success(title: String, message: String) -> void:
	notify(title, message, "success", 4.0)

func notify_warning(title: String, message: String) -> void:
	notify(title, message, "warning", 6.0)

func clear_all() -> void:
	_notification_history.clear()
	if UIManager != null and UIManager.get("_toast_layer") != null:
		var toast_layer = UIManager.get("_toast_layer")
		if toast_layer != null and is_instance_valid(toast_layer) and toast_layer.has_method("clear_all"):
			toast_layer.call("clear_all")

func get_notification_history() -> Array[Dictionary]:
	return _notification_history.duplicate(true)

# ─── Conexão com EventBus ─────────────────────────────────

func _connect_events() -> void:
	if EventBus == null:
		return

	EventBus.subscribe("gazeta_news_published", _on_gazeta_news_published)
	EventBus.subscribe("lot_purchased", _on_lot_purchased)
	EventBus.subscribe("building_constructed", _on_building_constructed)
	EventBus.subscribe("public_land_auction_started", _on_auction_started)
	EventBus.subscribe("concession_auction_started", _on_concession_auction_started)
	EventBus.subscribe("auction_finalized", _on_auction_finalized)
	EventBus.subscribe("bills_paid", _on_bills_paid)
	EventBus.subscribe("month_processed", _on_month_processed)
	EventBus.subscribe("loan_granted", _on_loan_granted)
	EventBus.subscribe("financing_granted", _on_financing_granted)
	EventBus.subscribe("loan_installment_paid", _on_loan_installment_paid)
	EventBus.subscribe("loan_installment_missed", _on_loan_installment_missed)
	EventBus.subscribe("loan_paid_off", _on_loan_paid_off)
	EventBus.subscribe("loan_defaulted", _on_loan_defaulted)
	EventBus.subscribe("loan_late_fee_applied", _on_loan_late_fee_applied)
	EventBus.subscribe(EventCatalog.LOCKED_LOT_INTEREST_REGISTERED, _on_locked_lot_interest_registered)
	EventBus.subscribe(EventCatalog.ASSET_REVENUES_RECALCULATED, _on_asset_revenues_recalculated)
	EventBus.subscribe(EventCatalog.STOCK_PURCHASED, _on_stock_purchased)
	EventBus.subscribe(EventCatalog.STOCK_SOLD, _on_stock_sold)

func _disconnect_events() -> void:
	if EventBus == null:
		return

	EventBus.unsubscribe("gazeta_news_published", _on_gazeta_news_published)
	EventBus.unsubscribe("lot_purchased", _on_lot_purchased)
	EventBus.unsubscribe("building_constructed", _on_building_constructed)
	EventBus.unsubscribe("public_land_auction_started", _on_auction_started)
	EventBus.unsubscribe("concession_auction_started", _on_concession_auction_started)
	EventBus.unsubscribe("auction_finalized", _on_auction_finalized)
	EventBus.unsubscribe("bills_paid", _on_bills_paid)
	EventBus.unsubscribe("month_processed", _on_month_processed)
	EventBus.unsubscribe("loan_granted", _on_loan_granted)
	EventBus.unsubscribe("financing_granted", _on_financing_granted)
	EventBus.unsubscribe("loan_installment_paid", _on_loan_installment_paid)
	EventBus.unsubscribe("loan_installment_missed", _on_loan_installment_missed)
	EventBus.unsubscribe("loan_paid_off", _on_loan_paid_off)
	EventBus.unsubscribe("loan_defaulted", _on_loan_defaulted)
	EventBus.unsubscribe("loan_late_fee_applied", _on_loan_late_fee_applied)
	EventBus.unsubscribe(EventCatalog.LOCKED_LOT_INTEREST_REGISTERED, _on_locked_lot_interest_registered)
	EventBus.unsubscribe(EventCatalog.ASSET_REVENUES_RECALCULATED, _on_asset_revenues_recalculated)
	EventBus.unsubscribe(EventCatalog.STOCK_PURCHASED, _on_stock_purchased)
	EventBus.unsubscribe(EventCatalog.STOCK_SOLD, _on_stock_sold)

func _seed_market_signal_state() -> void:
	if GameState == null:
		return
	_last_market_summary = _get_current_market_summary()
	_last_stock_holdings = _get_current_stock_holding_signals()
	_last_available_stock_tickers = _get_current_available_stock_tickers()

func _normalize_type(type: String) -> String:
	match type:
		"success", "warning", "error", "info":
			return type
		"alert":
			return "error"
		_:
			return "info"

func _build_message(title: String, message: String) -> String:
	if title.is_empty():
		return message
	if message.is_empty():
		return title
	return "%s — %s" % [title, message]

func _record_notification(notification: Dictionary) -> void:
	_notification_history.append(notification.duplicate(true))
	while _notification_history.size() > max_history_entries:
		_notification_history.pop_front()

func _get_current_market_summary() -> Dictionary:
	if GameState == null or not GameState.has_method("get_player_stock_market_summary"):
		return {}
	return GameState.get_player_stock_market_summary()

func _get_current_stock_holding_signals() -> Dictionary:
	var result: Dictionary = {}
	if GameState == null:
		return result
	var player_data: Dictionary = GameState.get("player")
	for asset_data in player_data.get("assets", []):
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		if str(asset.get("type", "")) != "stock":
			continue
		var ticker := str(asset.get("ticker", "")).to_upper()
		if ticker.is_empty():
			continue
		result[ticker] = {
			"name": str(asset.get("name", ticker)),
			"quantity": int(asset.get("quantity", 0)),
			"market_value": float(asset.get("market_value", 0.0)),
			"monthly_dividend": float(asset.get("monthly_dividend", asset.get("monthly_income", 0.0))),
			"current_price": float(asset.get("current_price", 0.0))
		}
	return result

func _get_current_available_stock_tickers() -> Dictionary:
	var result: Dictionary = {}
	if GameState == null or not GameState.has_method("get_all_stock_tickers"):
		return result
	for ticker_value in GameState.get_all_stock_tickers():
		var ticker := str(ticker_value).to_upper()
		if not ticker.is_empty():
			result[ticker] = true
	return result

func _build_market_signal_notifications(
	current_summary: Dictionary,
	previous_summary: Dictionary,
	current_holdings: Dictionary,
	previous_holdings: Dictionary
) -> Array[Dictionary]:
	var notifications: Array[Dictionary] = []
	_append_total_market_signal(notifications, current_summary, previous_summary)
	_append_total_dividend_signal(notifications, current_summary, previous_summary)
	_append_holding_market_signals(notifications, current_holdings, previous_holdings)
	return notifications

func _build_new_stock_availability_notifications(current_tickers: Dictionary, previous_tickers: Dictionary) -> Array[Dictionary]:
	var notifications: Array[Dictionary] = []
	for ticker_value in current_tickers.keys():
		var ticker := str(ticker_value).to_upper()
		if ticker.is_empty() or previous_tickers.has(ticker):
			continue
		notifications.append({
			"title": "Bolsa Imperial",
			"message": "%s disponível para negociação." % ticker,
			"type": "info",
			"duration": 4.0
		})
	return notifications

func _append_total_market_signal(notifications: Array[Dictionary], current_summary: Dictionary, previous_summary: Dictionary) -> void:
	var previous_value := float(previous_summary.get("total_market_value", 0.0))
	var current_value := float(current_summary.get("total_market_value", 0.0))
	if previous_value <= 0.0 or current_value <= 0.0:
		return
	var variation := (current_value - previous_value) / previous_value
	if absf(variation) < MARKET_VALUE_ALERT_THRESHOLD:
		return
	var direction := "subiu"
	var notif_type := "success"
	if variation < 0.0:
		direction = "caiu"
		notif_type = "warning"
	notifications.append({
		"title": "Bolsa Imperial",
		"message": "Valor da carteira %s %.1f%%." % [direction, absf(variation) * 100.0],
		"type": notif_type,
		"duration": 6.0
	})

func _append_total_dividend_signal(notifications: Array[Dictionary], current_summary: Dictionary, previous_summary: Dictionary) -> void:
	var previous_dividend := float(previous_summary.get("total_monthly_dividend", 0.0))
	var current_dividend := float(current_summary.get("total_monthly_dividend", 0.0))
	if previous_dividend <= 0.0 or current_dividend <= 0.0:
		return
	var variation := (current_dividend - previous_dividend) / previous_dividend
	if absf(variation) < MARKET_DIVIDEND_ALERT_THRESHOLD:
		return
	var direction := "subiram"
	var notif_type := "success"
	if variation < 0.0:
		direction = "caíram"
		notif_type = "warning"
	notifications.append({
		"title": "Dividendos",
		"message": "Dividendos mensais %s %.1f%%." % [direction, absf(variation) * 100.0],
		"type": notif_type,
		"duration": 6.0
	})

func _append_holding_market_signals(notifications: Array[Dictionary], current_holdings: Dictionary, previous_holdings: Dictionary) -> void:
	for ticker_value in current_holdings.keys():
		var ticker := str(ticker_value).to_upper()
		var current: Dictionary = current_holdings.get(ticker_value, {})
		var previous: Dictionary = previous_holdings.get(ticker, previous_holdings.get(ticker_value, {}))
		if previous.is_empty():
			continue
		var previous_price := float(previous.get("current_price", 0.0))
		var current_price := float(current.get("current_price", 0.0))
		if previous_price <= 0.0 or current_price <= 0.0:
			continue
		var price_variation := (current_price - previous_price) / previous_price
		if absf(price_variation) < MARKET_VALUE_ALERT_THRESHOLD:
			continue
		var direction := "valorizou"
		var notif_type := "success"
		if price_variation < 0.0:
			direction = "desvalorizou"
			notif_type = "warning"
		notifications.append({
			"title": "%s na Bolsa" % ticker,
			"message": "%s %s %.1f%%." % [str(current.get("name", ticker)), direction, absf(price_variation) * 100.0],
			"type": notif_type,
			"duration": 6.0
		})

func _get_participant_name(participant_id: String) -> String:
	if participant_id == "player":
		return "Jogador"
	if GameState != null and GameState.has_method("get_npc_participants_snapshot"):
		for npc: Dictionary in GameState.get_npc_participants_snapshot():
			if str(npc.get("id", "")) == participant_id:
				return str(npc.get("name", participant_id))
	return participant_id

func _on_gazeta_news_published(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	if not bool(data.get("toast_visible", true)):
		return
	var title: String = str(data.get("title", ""))
	var importance: int = int(data.get("importance", 2))
	var notif_type = "info"
	if importance >= 3:
		notif_type = "warning"
	notify(title, "", notif_type, 4.0)

func _on_lot_purchased(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var participant: String = str(data.get("participant_id", ""))
	var lot_id: String = str(data.get("lot_id", ""))
	if participant == "player":
		notify_success("Lote adquirido!", "Você comprou o lote %s." % lot_id)
	else:
		notify("Concorrente adquiriu lote", "%s comprou o lote %s." % [_get_participant_name(participant), lot_id], "info", 4.0)

func _on_building_constructed(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var participant: String = str(data.get("participant_id", ""))
	var lot_id: String = str(data.get("lot_id", ""))
	var building: String = str(data.get("building_id", ""))
	if participant == "player":
		notify_success("Construção concluída!", "%s finalizada no lote %s." % [building, lot_id])
	else:
		notify("Nova construção na cidade", "%s construiu %s no lote %s." % [_get_participant_name(participant), building, lot_id], "info", 4.0)

func _on_auction_started(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var auction: Dictionary = data.get("auction", {})
	var lot: Dictionary = data.get("lot", {})
	if not _should_toast_auction_event(auction, lot):
		return
	var lot_id: String = str(auction.get("lot_id", ""))
	notify("Leilão público aberto!", "Lote %s está em disputa." % lot_id, "warning", 5.0)

func _on_concession_auction_started(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var auction: Dictionary = data.get("auction", {})
	var concession_name := str(auction.get("concession_name", auction.get("concession_id", "concessão")))
	notify("Concessão em leilão", "%s entrou em disputa institucional." % concession_name, "warning", 5.0)

func _on_auction_finalized(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var auction: Dictionary = data.get("auction", {})
	var lot: Dictionary = data.get("lot", {})
	if not _should_toast_auction_event(auction, lot):
		return
	var winner: String = str(auction.get("winner_id", ""))
	if str(auction.get("type", "")) == "concession":
		var concession_name := str(auction.get("concession_name", auction.get("concession_id", "concessão")))
		if winner.is_empty():
			notify_warning("Concessão sem vencedor", "%s voltou ao controle do Império." % concession_name)
		elif winner == "player":
			notify_success("Você venceu a concessão!", "%s assumida com sucesso." % concession_name)
		else:
			notify("Concessão finalizada", "%s assumiu %s." % [_get_participant_name(winner), concession_name], "info", 4.0)
		return

	var lot_id: String = str(auction.get("lot_id", ""))
	if winner.is_empty():
		notify_warning("Leilão encerrado", "Lote %s não recebeu lances." % lot_id)
	elif winner == "player":
		notify_success("Você venceu o leilão!", "Lote %s arrematado com sucesso." % lot_id)
	else:
		notify("Leilão finalizado", "%s arrematou o lote %s." % [_get_participant_name(winner), lot_id], "info", 4.0)

func _should_toast_auction_event(auction: Dictionary, lot: Dictionary = {}) -> bool:
	if str(auction.get("type", "")) == "concession":
		return true
	var building_id := str(lot.get("building_type", lot.get("planned_building_type", "")))
	if building_id.is_empty() and GameState != null and GameState.has_method("get_lot_state"):
		var lot_id := str(auction.get("lot_id", ""))
		if not lot_id.is_empty():
			var current_lot: Dictionary = GameState.get_lot_state(lot_id)
			building_id = str(current_lot.get("building_type", current_lot.get("planned_building_type", "")))
	if building_id.is_empty() or GameState == null or not GameState.has_method("get_building_data"):
		return false
	var building: Dictionary = GameState.get_building_data(building_id)
	return int(building.get("asset_level", 0)) >= 5

func _on_bills_paid(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var total_paid: float = float(data.get("total_paid", 0.0))
	if total_paid > 0.0:
		notify_success("Contas pagas!", "Total de R$ %.2f quitado." % total_paid)

func _on_month_processed(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var monthly: float = float(data.get("monthly_result", 0.0))
	if monthly > 0.0:
		notify_success("Fechamento mensal", "Saldo positivo: R$ %.2f" % monthly)
	elif monthly < 0.0:
		notify_warning("Fechamento mensal", "Saldo negativo: R$ %.2f" % abs(monthly))

func _on_asset_revenues_recalculated(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var current_summary := _get_current_market_summary()
	var current_holdings := _get_current_stock_holding_signals()
	var current_tickers := _get_current_available_stock_tickers()
	for notification in _build_new_stock_availability_notifications(current_tickers, _last_available_stock_tickers):
		notify(
			str(notification.get("title", "")),
			str(notification.get("message", "")),
			str(notification.get("type", "info")),
			float(notification.get("duration", DEFAULT_DURATION))
		)
	for notification in _build_market_signal_notifications(current_summary, _last_market_summary, current_holdings, _last_stock_holdings):
		notify(
			str(notification.get("title", "")),
			str(notification.get("message", "")),
			str(notification.get("type", "info")),
			float(notification.get("duration", DEFAULT_DURATION))
		)
	_last_market_summary = current_summary
	_last_stock_holdings = current_holdings
	_last_available_stock_tickers = current_tickers

func _on_locked_lot_interest_registered(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	if str(data.get("participant_id", "")) != "player":
		return
	var lot_id := str(data.get("lot_id", ""))
	if bool(data.get("unlocked", false)):
		return
	var reason := str(data.get("reason", "Manifestação recusada."))
	var required := float(data.get("required_reputation", 0.0))
	var current := float(data.get("current_reputation", 0.0))
	if required != 0.0 or current != 0.0:
		reason = "%s Reputação institucional: %.0f/%.0f." % [reason, current, required]
	notify_warning("Interesse recusado", "Lote %s: %s" % [lot_id, reason])

func _on_stock_purchased(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	if str(data.get("participant_id", "")) != "player":
		return
	_seed_market_signal_state()

func _on_stock_sold(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	if str(data.get("participant_id", "")) != "player":
		return
	_seed_market_signal_state()

# ─── Eventos de Crédito (Módulo 11) ───────────────────────

func _on_loan_granted(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var amount: float = float(data.get("amount", 0.0))
	notify_success("Empréstimo aprovado!", "R$ %.2f liberados (%.1f%% ao mês)." % [amount, float(data.get("interest_rate", 0.0)) * 100.0])

func _on_financing_granted(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var amount: float = float(data.get("amount", 0.0))
	var down: float = float(data.get("down_payment", 0.0))
	notify_success("Financiamento aprovado!", "R$ %.2f financiados (entrada: R$ %.2f, %d meses)." % [amount, down, int(data.get("term_months", 0))])

func _on_loan_installment_paid(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	# Só notifica se for do jogador
	if str(data.get("participant_id", "")) == "player":
		var contract_id: String = str(data.get("contract_id", ""))
		var amount: float = float(data.get("amount", 0.0))
		notify("Parcela paga", "Contrato %s: R$ %.2f" % [contract_id, amount], "info", 3.0)

func _on_loan_installment_missed(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var participant_id: String = str(data.get("participant_id", ""))
	var contract_id: String = str(data.get("contract_id", ""))
	var amount: float = float(data.get("amount", 0.0))

	if participant_id == "player":
		notify_warning("Parcela não paga!", "Contrato %s: R$ %.2f em atraso." % [contract_id, amount])
	else:
		notify("Inadimplência", "Um concorrente não pagou parcela.", "warning", 4.0)

func _on_loan_paid_off(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var participant_id: String = str(data.get("participant_id", ""))
	if participant_id == "player":
		notify_success("Contrato quitado!", "Empréstimo liquidado com sucesso.")

func _on_loan_defaulted(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var participant_id: String = str(data.get("participant_id", ""))
	var contract_id: String = str(data.get("contract_id", ""))

	if participant_id == "player":
		notify_important("ALERTA: Contrato em inadimplência!", "O contrato %s foi classificado como inadimplente. Crédito bloqueado." % contract_id)
	else:
		notify_warning("Concorrente em inadimplência", "Um participante teve contrato classificado como inadimplente.")

func _on_loan_late_fee_applied(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var participant_id: String = str(data.get("participant_id", ""))
	var amount: float = float(data.get("amount", 0.0))
	if participant_id == "player":
		notify_warning("Multa por atraso!", "R$ %.2f aplicados por atraso em parcela." % amount)
