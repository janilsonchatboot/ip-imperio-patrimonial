extends Node

signal news_published(news_item: Dictionary)

const TYPE_NEWS := "noticia"
const TYPE_REPORT := "reportagem"
const TYPE_INTERVIEW := "entrevista"
const TYPE_STATEMENT := "comunicado"

const IMPORTANCE_LOW := 1
const IMPORTANCE_MEDIUM := 2
const IMPORTANCE_HIGH := 3

var news_items: Array[Dictionary] = []
var max_news_items: int = 100
var _next_news_id: int = 1

func _ready() -> void:
	EventBus.subscribe("public_land_auction_started", _on_public_land_auction_started)
	EventBus.subscribe("concession_auction_started", _on_concession_auction_started)
	EventBus.subscribe("auction_finalized", _on_auction_finalized)
	EventBus.subscribe("lot_purchased", _on_lot_purchased)
	EventBus.subscribe("building_constructed", _on_building_constructed)
	EventBus.subscribe("business_operation_failed", _on_business_operation_failed)

func _exit_tree() -> void:
	EventBus.unsubscribe("public_land_auction_started", _on_public_land_auction_started)
	EventBus.unsubscribe("concession_auction_started", _on_concession_auction_started)
	EventBus.unsubscribe("auction_finalized", _on_auction_finalized)
	EventBus.unsubscribe("lot_purchased", _on_lot_purchased)
	EventBus.unsubscribe("building_constructed", _on_building_constructed)
	EventBus.unsubscribe("business_operation_failed", _on_business_operation_failed)

func clear_news() -> void:
	news_items = []
	_next_news_id = 1

func get_news_snapshot() -> Array[Dictionary]:
	return news_items.duplicate(true)

func load_news_snapshot(items: Array) -> void:
	news_items = []
	_next_news_id = 1

	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var news_item: Dictionary = item.duplicate(true)
		news_items.append(news_item)
		_next_news_id = max(_next_news_id, _extract_news_number(str(news_item.get("id", ""))) + 1)

	while news_items.size() > max_news_items:
		news_items.pop_front()

func publish_news(
	news_type: String,
	title: String,
	body: String,
	source_module: String,
	participants: Array = [],
	importance: int = IMPORTANCE_MEDIUM,
	visible: bool = true,
	toast_visible: bool = true
) -> Dictionary:
	var news_item := {
		"id": _create_news_id(),
		"type": news_type,
		"title": title,
		"body": body,
		"date": _get_current_date_text(),
		"participants": participants.duplicate(true),
		"importance": importance,
		"source_module": source_module,
		"visible": visible,
		"toast_visible": toast_visible
	}

	news_items.append(news_item.duplicate(true))
	while news_items.size() > max_news_items:
		news_items.pop_front()

	news_published.emit(news_item.duplicate(true))
	EventBus.emit("gazeta_news_published", news_item.duplicate(true))
	return news_item

func _on_public_land_auction_started(data: Dictionary) -> void:
	var auction: Dictionary = data.get("auction", {})
	var lot: Dictionary = data.get("lot", {})
	var lot_id := str(lot.get("lot_id", auction.get("lot_id", "")))
	var neighborhood := str(lot.get("neighborhood_name", lot.get("neighborhood_id", "")))
	var minimum_bid := float(auction.get("minimum_bid", 0.0))

	publish_news(
		TYPE_NEWS,
		"Império abre leilão público de terreno",
		"O lote %s em %s entrou em leilão público imperial com lance mínimo de R$ %.2f." % [
			lot_id,
			neighborhood,
			minimum_bid
		],
		"leiloes",
		_get_participants_from_values([auction.get("requested_by", "")]),
		IMPORTANCE_MEDIUM,
		true,
		false
	)

func _on_concession_auction_started(data: Dictionary) -> void:
	var auction: Dictionary = data.get("auction", {})
	var concession: Dictionary = data.get("concession", {})
	var concession_name := str(auction.get("concession_name", concession.get("name", auction.get("concession_id", ""))))
	var ticker := str(auction.get("listed_ticker", concession.get("listed_ticker", "")))
	var minimum_bid := float(auction.get("minimum_bid", 0.0))

	publish_news(
		TYPE_NEWS,
		"Concessão imperial entra em leilão",
		"%s (%s) abriu disputa institucional com lance mínimo de R$ %.2f." % [
			concession_name,
			ticker,
			minimum_bid
		],
		"utilidades",
		_get_participants_from_values([auction.get("requested_by", "")]),
		IMPORTANCE_HIGH,
		true,
		false
	)

func _on_auction_finalized(data: Dictionary) -> void:
	var auction: Dictionary = data.get("auction", {})
	var lot: Dictionary = data.get("lot", {})
	var winner_id := str(auction.get("winner_id", ""))
	if str(auction.get("type", "")) == "concession":
		var concession_name := str(auction.get("concession_name", auction.get("concession_id", "concessão")))
		var final_price := float(auction.get("final_price", auction.get("current_bid", 0.0)))
		if winner_id.is_empty():
			publish_news(
				TYPE_NEWS,
				"Leilão de concessão termina sem vencedor",
				"%s voltou ao controle direto do Império após não receber lance vencedor." % concession_name,
				"utilidades",
				[],
				IMPORTANCE_MEDIUM,
				true,
				false
			)
			return
		publish_news(
			TYPE_NEWS,
			"Concessão imperial troca de controlador",
			"%s assumiu %s por R$ %.2f." % [
				_get_participant_name(winner_id),
				concession_name,
				final_price
			],
			"utilidades",
			_get_participants_from_values([winner_id]),
			IMPORTANCE_HIGH,
			true,
			false
		)
		return

	if winner_id.is_empty():
		publish_news(
			TYPE_NEWS,
			"Leilão público termina sem lances",
			"O lote %s voltou à lista de oportunidades do Império após não receber lances." % str(lot.get("lot_id", auction.get("lot_id", ""))),
			"leiloes",
			[],
			IMPORTANCE_LOW,
			true,
			false
		)
		return

	var lot_id := str(lot.get("lot_id", auction.get("lot_id", "")))
	var final_price := float(auction.get("final_price", 0.0))
	var winner_name := _get_participant_name(winner_id)

	publish_news(
		TYPE_NEWS,
		"Leilão imperial define novo proprietário",
		"%s venceu a disputa pelo lote %s com lance final de R$ %.2f." % [
			winner_name,
			lot_id,
			final_price
		],
		"leiloes",
		_get_participants_from_values([winner_id]),
		IMPORTANCE_HIGH if winner_id != "player" else IMPORTANCE_MEDIUM,
		true,
		false
	)

func _on_lot_purchased(data: Dictionary) -> void:
	var lot_id := str(data.get("lot_id", ""))
	var participant_id := str(data.get("participant_id", ""))
	var participant_name := _get_participant_name(participant_id)
	var price := float(data.get("price", 0.0))

	publish_news(
		TYPE_NEWS,
		"Ativo privado registra compra direta",
		"%s comprou o lote %s por R$ %.2f em compra direta pelo valor cheio." % [
			participant_name,
			lot_id,
			price
		],
		"terrenos",
		_get_participants_from_values([participant_id]),
		IMPORTANCE_LOW
	)

func _on_building_constructed(data: Dictionary) -> void:
	var lot_id := str(data.get("lot_id", ""))
	var building_id := str(data.get("building_id", ""))
	var participant_id := str(data.get("participant_id", ""))
	var participant_name := _get_participant_name(participant_id)

	publish_news(
		TYPE_NEWS,
		"Nova construção movimenta a cidade",
		"%s concluiu %s no lote %s, reforçando a ocupação urbana da região." % [
			participant_name,
			building_id,
			lot_id
		],
		"terrenos",
		_get_participants_from_values([participant_id]),
		IMPORTANCE_MEDIUM,
		true,
		false
	)

func _on_business_operation_failed(data: Dictionary) -> void:
	var participant_id := str(data.get("participant_id", ""))
	var participant_name := _get_participant_name(participant_id)
	var building_type := str(data.get("building_type", data.get("asset_id", "empreendimento")))
	var lot_id := str(data.get("landplot_id", ""))
	var reason := str(data.get("reason_label", "risco operacional elevado"))

	publish_news(
		TYPE_NEWS,
		"Falha operacional atinge empreendimento",
		"%s registrou falha operacional em %s no lote %s. Motivo: %s." % [
			participant_name,
			building_type,
			lot_id,
			reason
		],
		"negocios_catalogo",
		_get_participants_from_values([participant_id]),
		IMPORTANCE_HIGH,
		true,
		true
	)

func _create_news_id() -> String:
	var news_id := "news_%04d" % _next_news_id
	_next_news_id += 1
	return news_id

func _extract_news_number(news_id: String) -> int:
	var parts := news_id.split("_")
	if parts.size() < 2:
		return 0
	var number := str(parts[parts.size() - 1])
	if not number.is_valid_int():
		return 0
	return int(number)

func _get_current_date_text() -> String:
	if has_node("/root/GameState"):
		return GameState.get_game_date_text()
	return ""

func _get_participant_name(participant_id: String) -> String:
	if participant_id == "player":
		return "Jogador"
	if has_node("/root/GameState"):
		for npc in GameState.get_npc_participants_snapshot():
			if str(npc.get("id", "")) == participant_id:
				return str(npc.get("name", participant_id))
	return participant_id

func _get_participants_from_values(values: Array) -> Array:
	var participants: Array = []
	for value in values:
		var participant_id := str(value)
		if participant_id.is_empty():
			continue
		participants.append(participant_id)
	return participants
