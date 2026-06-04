extends RefCounted

const Participant := preload("res://scripts/participants/participant.gd")

const STOCK_ASSET_TYPE := "stock"
const MAX_QUANTITY_PER_TICKER := 1000

static func get_stock_price(stock_data: Dictionary) -> float:
	return float(stock_data.get("current_price", stock_data.get("initial_price", 0.0)))

static func calculate_monthly_dividend(invested_value: float, annual_dividend_yield: float) -> float:
	if invested_value <= 0.0 or annual_dividend_yield <= 0.0:
		return 0.0
	return invested_value * annual_dividend_yield / 12.0

static func calculate_holding_monthly_dividend(holding: Dictionary, stock_data: Dictionary) -> float:
	var market_value := calculate_holding_market_value(holding, stock_data)
	var annual_yield := float(holding.get("annual_dividend_yield", stock_data.get("annual_dividend_yield", 0.0)))
	return calculate_monthly_dividend(market_value, annual_yield)

static func calculate_holding_market_value(holding: Dictionary, stock_data: Dictionary) -> float:
	var quantity := int(holding.get("quantity", 0))
	var price := float(holding.get("current_price", get_stock_price(stock_data)))
	return float(quantity) * price

static func get_stock_holdings(participant: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for asset_data in participant.get("assets", []):
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		if str(asset.get("type", "")) == STOCK_ASSET_TYPE:
			result.append(asset.duplicate(true))
	return result

static func get_holding_for_ticker(participant: Dictionary, ticker: String) -> Dictionary:
	var normalized_ticker := ticker.to_upper()
	for asset_data in participant.get("assets", []):
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		if str(asset.get("type", "")) != STOCK_ASSET_TYPE:
			continue
		if str(asset.get("ticker", "")).to_upper() == normalized_ticker:
			return asset.duplicate(true)
	return {}

static func get_total_stock_quantity(participant: Dictionary) -> int:
	var total := 0
	for holding in get_stock_holdings(participant):
		total += int(holding.get("quantity", 0))
	return total

static func build_stock_asset(stock_data: Dictionary, quantity: int) -> Dictionary:
	var ticker := str(stock_data.get("ticker", "")).to_upper()
	var price := get_stock_price(stock_data)
	var market_value := float(quantity) * price
	var annual_yield := float(stock_data.get("annual_dividend_yield", 0.0))
	var monthly_dividend := calculate_monthly_dividend(market_value, annual_yield)
	return {
		"id": "stock_%s" % ticker.to_lower(),
		"type": STOCK_ASSET_TYPE,
		"category": "investment",
		"ticker": ticker,
		"name": str(stock_data.get("name", ticker)),
		"sector": str(stock_data.get("sector", "")),
		"quantity": quantity,
		"average_price": price,
		"current_price": price,
		"market_value": market_value,
		"monthly_revenue": monthly_dividend,
		"monthly_income": monthly_dividend,
		"monthly_dividend": monthly_dividend,
		"annual_dividend_yield": annual_yield,
		"risk": str(stock_data.get("risk", "")),
		"volatility": float(stock_data.get("volatility", 0.0)),
		"source_module": "investment"
	}

static func buy_stock(
	participant: Dictionary,
	stock_data: Dictionary,
	quantity: int,
	transaction_date: String
) -> Dictionary:
	if stock_data.is_empty():
		return _failure(participant, "Papel nao encontrado.")
	if quantity <= 0:
		return _failure(participant, "Quantidade invalida.")

	var ticker := str(stock_data.get("ticker", "")).to_upper()
	var price := get_stock_price(stock_data)
	if ticker.is_empty() or price <= 0.0:
		return _failure(participant, "Papel sem preco valido.")

	var holding := get_holding_for_ticker(participant, ticker)
	var ticker_quantity_after := int(holding.get("quantity", 0)) + quantity
	if ticker_quantity_after > MAX_QUANTITY_PER_TICKER:
		return _failure(participant, "Quantidade de papéis acima do limite de 1000 por empresa.")

	var permission := Participant.can_start_operation(participant, Participant.OPERATION_STOCK_PURCHASE, 0, ticker_quantity_after)
	if not bool(permission.get("allowed", false)):
		return _failure(participant, str(permission.get("reason", "Operacao bloqueada.")))

	var total_cost := price * float(quantity)
	if not Participant.can_afford(participant, total_cost):
		return _failure(participant, "Caixa insuficiente para comprar os papeis.")

	var updated := Participant.spend_cash(participant, total_cost)
	updated = _upsert_holding_after_purchase(updated, stock_data, quantity, price)
	updated = Participant.record_transaction(
		updated,
		_create_transaction(transaction_date, "stock_purchase", -total_cost, "Compra de %d %s" % [quantity, ticker], "expense", ticker)
	)
	updated = Participant.refresh_financials(updated)

	return {
		"ok": true,
		"reason": "Compra realizada.",
		"participant": updated,
		"ticker": ticker,
		"quantity": quantity,
		"amount": total_cost,
		"price": price,
		"holding": get_holding_for_ticker(updated, ticker)
	}

static func sell_stock(
	participant: Dictionary,
	stock_data: Dictionary,
	quantity: int,
	transaction_date: String
) -> Dictionary:
	if stock_data.is_empty():
		return _failure(participant, "Papel nao encontrado.")
	if quantity <= 0:
		return _failure(participant, "Quantidade invalida.")

	var ticker := str(stock_data.get("ticker", "")).to_upper()
	var price := get_stock_price(stock_data)
	var holding := get_holding_for_ticker(participant, ticker)
	var current_quantity := int(holding.get("quantity", 0))
	if holding.is_empty() or current_quantity <= 0:
		return _failure(participant, "Nenhum papel deste ticker na carteira.")
	if quantity > current_quantity:
		return _failure(participant, "Quantidade maior que a posicao atual.")

	var total_received := price * float(quantity)
	var updated := Participant.add_cash(participant, total_received)
	updated = _apply_holding_sale(updated, stock_data, quantity, price)
	updated = Participant.record_transaction(
		updated,
		_create_transaction(transaction_date, "stock_sale", total_received, "Venda de %d %s" % [quantity, ticker], "income", ticker)
	)
	updated = Participant.refresh_financials(updated)

	return {
		"ok": true,
		"reason": "Venda realizada.",
		"participant": updated,
		"ticker": ticker,
		"quantity": quantity,
		"amount": total_received,
		"price": price,
		"holding": get_holding_for_ticker(updated, ticker)
	}

static func build_market_summary(participant: Dictionary, stock_catalog: Dictionary) -> Dictionary:
	var holdings := get_stock_holdings(participant)
	var total_market_value := 0.0
	var total_monthly_dividend := 0.0
	var total_quantity := 0
	for holding in holdings:
		var ticker := str(holding.get("ticker", "")).to_upper()
		var stock_data: Dictionary = stock_catalog.get(ticker, {})
		total_market_value += calculate_holding_market_value(holding, stock_data)
		total_monthly_dividend += calculate_holding_monthly_dividend(holding, stock_data)
		total_quantity += int(holding.get("quantity", 0))

	return {
		"holding_count": holdings.size(),
		"total_quantity": total_quantity,
		"total_market_value": total_market_value,
		"total_monthly_dividend": total_monthly_dividend,
		"stock_limit": int(Participant.get_operational_limits(participant).get("stock_quantity", 0)),
		"cash": float(participant.get("cash", 0.0))
	}

static func _upsert_holding_after_purchase(participant: Dictionary, stock_data: Dictionary, quantity: int, price: float) -> Dictionary:
	var updated := participant.duplicate(true)
	var ticker := str(stock_data.get("ticker", "")).to_upper()
	var assets: Array = updated.get("assets", [])
	var merged := false
	for index in range(assets.size()):
		if typeof(assets[index]) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = assets[index]
		if str(asset.get("type", "")) != STOCK_ASSET_TYPE:
			continue
		if str(asset.get("ticker", "")).to_upper() != ticker:
			continue
		var previous_quantity := int(asset.get("quantity", 0))
		var previous_average := float(asset.get("average_price", price))
		var new_quantity := previous_quantity + quantity
		var new_average := ((previous_average * float(previous_quantity)) + (price * float(quantity))) / float(new_quantity)
		asset["quantity"] = new_quantity
		asset["average_price"] = new_average
		asset["current_price"] = price
		asset = _refresh_holding(asset, stock_data)
		assets[index] = asset
		merged = true
		break

	if not merged:
		assets.append(build_stock_asset(stock_data, quantity))

	updated["assets"] = assets
	return updated

static func _apply_holding_sale(participant: Dictionary, stock_data: Dictionary, quantity: int, price: float) -> Dictionary:
	var updated := participant.duplicate(true)
	var ticker := str(stock_data.get("ticker", "")).to_upper()
	var assets: Array = updated.get("assets", [])
	var new_assets: Array = []
	var sold := false
	for asset_data in assets:
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		if not sold and str(asset.get("type", "")) == STOCK_ASSET_TYPE and str(asset.get("ticker", "")).to_upper() == ticker:
			var remaining := int(asset.get("quantity", 0)) - quantity
			sold = true
			if remaining > 0:
				asset["quantity"] = remaining
				asset["current_price"] = price
				asset = _refresh_holding(asset, stock_data)
				new_assets.append(asset)
			continue
		new_assets.append(asset.duplicate(true))
	updated["assets"] = new_assets
	return updated

static func _refresh_holding(holding: Dictionary, stock_data: Dictionary) -> Dictionary:
	var updated := holding.duplicate(true)
	var market_value := calculate_holding_market_value(updated, stock_data)
	var monthly_dividend := calculate_holding_monthly_dividend(updated, stock_data)
	updated["market_value"] = market_value
	updated["monthly_revenue"] = monthly_dividend
	updated["monthly_income"] = monthly_dividend
	updated["monthly_dividend"] = monthly_dividend
	updated["annual_dividend_yield"] = float(stock_data.get("annual_dividend_yield", updated.get("annual_dividend_yield", 0.0)))
	updated["risk"] = str(stock_data.get("risk", updated.get("risk", "")))
	updated["volatility"] = float(stock_data.get("volatility", updated.get("volatility", 0.0)))
	return updated

static func _create_transaction(
	transaction_date: String,
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	ticker: String
) -> Dictionary:
	return {
		"date": transaction_date,
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": "investment",
		"asset_id": ticker
	}

static func _failure(participant: Dictionary, reason: String) -> Dictionary:
	return {
		"ok": false,
		"reason": reason,
		"participant": participant
	}
