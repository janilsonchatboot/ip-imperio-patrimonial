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

# ─── Estado Interno ────────────────────────────────────────
var _notification_history: Array[Dictionary] = []
var max_history_entries: int = 50

func _ready() -> void:
	_connect_events()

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

func _disconnect_events() -> void:
	if EventBus == null:
		return

	EventBus.unsubscribe("gazeta_news_published", _on_gazeta_news_published)
	EventBus.unsubscribe("lot_purchased", _on_lot_purchased)
	EventBus.unsubscribe("building_constructed", _on_building_constructed)
	EventBus.unsubscribe("public_land_auction_started", _on_auction_started)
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
	var lot_id: String = str(auction.get("lot_id", ""))
	notify("Leilão público aberto!", "Lote %s está em disputa." % lot_id, "warning", 5.0)

func _on_auction_finalized(data = null) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var auction: Dictionary = data.get("auction", {})
	var winner: String = str(auction.get("winner_id", ""))
	var lot_id: String = str(auction.get("lot_id", ""))
	if winner.is_empty():
		notify_warning("Leilão encerrado", "Lote %s não recebeu lances." % lot_id)
	elif winner == "player":
		notify_success("Você venceu o leilão!", "Lote %s arrematado com sucesso." % lot_id)
	else:
		notify("Leilão finalizado", "%s arrematou o lote %s." % [_get_participant_name(winner), lot_id], "info", 4.0)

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
