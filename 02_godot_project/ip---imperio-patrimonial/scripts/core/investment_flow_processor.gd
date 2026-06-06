extends RefCounted

## InvestmentFlowProcessor — fluxo de compra/venda de papéis.
##
## InvestmentProcessor mantém a regra; este fluxo devolve participante e evento
## pronto para o GameState apenas aplicar e publicar.

const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const InvestmentProcessor := preload("res://scripts/core/investment_processor.gd")

static func buy_player_stock(
	player: Dictionary,
	stock_data: Dictionary,
	ticker: String,
	quantity: int,
	date_text: String
) -> Dictionary:
	var result := InvestmentProcessor.buy_stock(player, stock_data, quantity, date_text)
	if not bool(result.get("ok", false)):
		result["events"] = []
		return result

	result["events"] = [_build_stock_event(EventCatalog.STOCK_PURCHASED, result, ticker)]
	return result

static func sell_player_stock(
	player: Dictionary,
	stock_data: Dictionary,
	ticker: String,
	quantity: int,
	date_text: String
) -> Dictionary:
	var result := InvestmentProcessor.sell_stock(player, stock_data, quantity, date_text)
	if not bool(result.get("ok", false)):
		result["events"] = []
		return result

	result["events"] = [_build_stock_event(EventCatalog.STOCK_SOLD, result, ticker)]
	return result

static func _build_stock_event(event_name: String, result: Dictionary, fallback_ticker: String) -> Dictionary:
	return {
		"name": event_name,
		"data": {
			"participant_id": "player",
			"ticker": str(result.get("ticker", fallback_ticker.to_upper())),
			"quantity": int(result.get("quantity", 0)),
			"amount": float(result.get("amount", 0.0)),
			"price": float(result.get("price", 0.0))
		}
	}
