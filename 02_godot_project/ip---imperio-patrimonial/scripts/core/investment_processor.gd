extends RefCounted

const Participant := preload("res://scripts/participants/participant.gd")

const STOCK_ASSET_TYPE := "stock"
const CONCESSION_ASSET_TYPE := "concession"
const MAX_QUANTITY_PER_TICKER := 1000
const SERVICE_TYPES := ["energia", "agua", "saneamento", "telecom", "gas", "coleta"]
const SERVICE_TARIFFS := {
	"energia": 95.0,
	"agua": 58.0,
	"saneamento": 42.0,
	"telecom": 76.0,
	"gas": 64.0,
	"coleta": 38.0
}
const SERVICE_COST_RATES := {
	"energia": 0.42,
	"agua": 0.36,
	"saneamento": 0.44,
	"telecom": 0.33,
	"gas": 0.39,
	"coleta": 0.46
}
const SERVICE_REFERENCE_LOADS := {
	"energia": 220.0,
	"agua": 190.0,
	"saneamento": 170.0,
	"telecom": 180.0,
	"gas": 130.0,
	"coleta": 165.0
}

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

static func calculate_city_market_metrics(
	map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var metrics := {
		"active_buildings": 0.0,
		"residential_buildings": 0.0,
		"commercial_buildings": 0.0,
		"tourism_buildings": 0.0,
		"utility_load": 0.0,
		"service_loads": _empty_service_float_map(),
		"service_financials": {},
		"residential_capacity": 0.0,
		"commercial_capacity": 0.0,
		"tourism_capacity": 0.0,
		"jobs_generated": 0.0,
		"asset_revenue": 0.0,
		"asset_income": 0.0,
		"population": 0.0,
		"commercial_demand": 0.0,
		"service_demand": 0.0,
		"urban_growth": 0.0
	}

	for lot_value in map_lots.values():
		if typeof(lot_value) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_value
		var building_id := str(lot.get("building_type", ""))
		if building_id.is_empty():
			continue
		var visual_state := str(lot.get("visual_state", ""))
		if visual_state in ["degradado_abandonado", "interditado", "bloqueado"]:
			continue
		var building_data: Dictionary = building_types.get(building_id, {})
		if building_data.is_empty():
			continue
		var category := str(building_data.get("category", ""))
		metrics["active_buildings"] = float(metrics["active_buildings"]) + 1.0
		match category:
			"residential":
				metrics["residential_buildings"] = float(metrics["residential_buildings"]) + 1.0
			"commercial":
				metrics["commercial_buildings"] = float(metrics["commercial_buildings"]) + 1.0
			"tourism", "hotel":
				metrics["tourism_buildings"] = float(metrics["tourism_buildings"]) + 1.0
		metrics["utility_load"] = float(metrics["utility_load"]) + float(building_data.get("utility_consumption", 0.0))
		metrics["residential_capacity"] = float(metrics["residential_capacity"]) + float(building_data.get("residential_capacity", 0.0))
		metrics["commercial_capacity"] = float(metrics["commercial_capacity"]) + float(building_data.get("commercial_capacity", 0.0))
		metrics["tourism_capacity"] = float(metrics["tourism_capacity"]) + float(building_data.get("tourism_capacity", 0.0))
		metrics["jobs_generated"] = float(metrics["jobs_generated"]) + float(building_data.get("jobs_generated", 0.0))
		metrics["asset_revenue"] = float(metrics["asset_revenue"]) + float(lot.get("monthly_revenue", building_data.get("monthly_revenue", 0.0)))
		metrics["asset_income"] = float(metrics["asset_income"]) + float(lot.get("monthly_income", building_data.get("monthly_income", 0.0)))
		_add_building_service_load(metrics, building_data)

	for region_value in regional_population.values():
		if typeof(region_value) != TYPE_DICTIONARY:
			continue
		var region: Dictionary = region_value
		metrics["population"] = float(metrics["population"]) + float(region.get("population", 0.0))
		metrics["commercial_demand"] = float(metrics["commercial_demand"]) + float(region.get("commercial_demand_index", 0.0))
		metrics["service_demand"] = float(metrics["service_demand"]) + float(region.get("service_demand_index", 0.0))
		metrics["urban_growth"] = float(metrics["urban_growth"]) + float(region.get("urban_growth_score", 0.0))
		metrics["jobs_generated"] = max(float(metrics["jobs_generated"]), float(region.get("jobs_generated", 0.0)))
		_add_regional_service_load(metrics, region)

	metrics["service_financials"] = _calculate_service_financials(metrics)
	return metrics

static func build_dynamic_stock_catalog(
	stock_catalog: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var metrics := calculate_city_market_metrics(map_lots, building_types, regional_population)
	var result: Dictionary = {}
	for ticker_value in stock_catalog.keys():
		var ticker := str(ticker_value).to_upper()
		var stock_data: Dictionary = stock_catalog.get(ticker_value, {}).duplicate(true)
		var sector := str(stock_data.get("sector", ""))
		var initial_price := float(stock_data.get("initial_price", stock_data.get("current_price", 0.0)))
		var base_yield := float(stock_data.get("base_annual_dividend_yield", stock_data.get("annual_dividend_yield", 0.0)))
		if not _uses_city_market_driver(sector):
			stock_data["ticker"] = ticker
			stock_data["base_annual_dividend_yield"] = base_yield
			stock_data["current_price"] = float(stock_data.get("current_price", initial_price))
			stock_data["annual_dividend_yield"] = base_yield
			stock_data["market_driver_score"] = 0.0
			stock_data["market_driver_summary"] = "Catalogo estatico"
			result[ticker] = stock_data
			continue
		var sector_score := _calculate_sector_score(sector, metrics)
		var price_multiplier := _calculate_price_multiplier(sector_score)
		var yield_multiplier := _calculate_dividend_yield_multiplier(sector_score)
		stock_data["ticker"] = ticker
		stock_data["base_annual_dividend_yield"] = base_yield
		stock_data["current_price"] = _round_to(max(1.0, initial_price * price_multiplier), 2)
		stock_data["annual_dividend_yield"] = _round_to(clamp(base_yield * yield_multiplier, 0.0, 0.22), 4)
		stock_data["market_driver_score"] = _round_to(sector_score, 3)
		stock_data["market_driver_summary"] = _build_market_driver_summary(sector, metrics)
		stock_data["service_driver"] = _get_sector_service_type(sector)
		stock_data["service_load"] = _get_service_load(metrics, str(stock_data["service_driver"]))
		stock_data["service_financials"] = _get_service_financial(metrics, str(stock_data["service_driver"]))
		result[ticker] = stock_data
	return result

static func build_dynamic_concession_catalog(
	concession_catalog: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var metrics := calculate_city_market_metrics(map_lots, building_types, regional_population)
	var result: Dictionary = {}
	for concession_id_data in concession_catalog.keys():
		var concession_id := str(concession_id_data)
		var concession: Dictionary = concession_catalog.get(concession_id_data, {}).duplicate(true)
		var service_type := str(concession.get("service_type", ""))
		var sector_score := _calculate_concession_score(service_type, metrics)
		var financials := _get_service_financial(metrics, service_type)
		var failure_risk := float(financials.get("failure_risk", 0.0))
		var fiscalization_pressure := float(financials.get("fiscalization_pressure", 0.0))
		var revenue_multiplier: float = clampf(0.70 + (sector_score * 1.05), 0.45, 3.20)
		var cost_multiplier: float = clampf(0.75 + (sector_score * 0.28) + (failure_risk * 0.35) + (fiscalization_pressure * 0.12), 0.65, 2.15)
		var value_multiplier := _calculate_price_multiplier(sector_score)
		var base_revenue := float(concession.get("base_monthly_revenue", concession.get("monthly_revenue", 0.0)))
		var base_cost := float(concession.get("base_monthly_cost", concession.get("monthly_cost", 0.0)))
		var base_market_value := float(concession.get("base_market_value", concession.get("market_value", 0.0)))
		concession["base_monthly_revenue"] = base_revenue
		concession["base_monthly_cost"] = base_cost
		concession["base_market_value"] = base_market_value
		concession["monthly_revenue"] = _round_to(base_revenue * revenue_multiplier, 2)
		concession["monthly_cost"] = _round_to(base_cost * cost_multiplier, 2)
		concession["monthly_income"] = _round_to(float(concession["monthly_revenue"]) - float(concession["monthly_cost"]), 2)
		concession["market_value"] = _round_to(max(1.0, base_market_value * value_multiplier), 2)
		concession["minimum_bid"] = _round_to(max(1.0, float(concession.get("minimum_bid", 0.0)) * value_multiplier), 2)
		concession["market_driver_score"] = _round_to(sector_score, 3)
		concession["market_driver_summary"] = _build_market_driver_summary(service_type, metrics)
		concession["service_load"] = _round_to(_get_service_load(metrics, service_type), 2)
		concession["tariff_revenue_estimate"] = _round_to(float(financials.get("monthly_revenue", 0.0)), 2)
		concession["operational_cost_estimate"] = _round_to(float(financials.get("monthly_cost", 0.0)), 2)
		concession["operational_margin_estimate"] = _round_to(float(financials.get("monthly_margin", 0.0)), 2)
		concession["failure_risk"] = _round_to(failure_risk, 3)
		concession["fiscalization_pressure"] = _round_to(fiscalization_pressure, 3)
		result[concession_id] = concession
	return result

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

static func recalculate_participant_market_assets(
	participant: Dictionary,
	stock_catalog: Dictionary,
	concession_catalog: Dictionary
) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var updated_assets := 0
	for index in range(assets.size()):
		if typeof(assets[index]) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = assets[index]
		match str(asset.get("type", "")):
			"stock":
				var ticker := str(asset.get("ticker", "")).to_upper()
				var stock_data: Dictionary = stock_catalog.get(ticker, {})
				if stock_data.is_empty():
					continue
				asset = _refresh_holding(asset, stock_data)
				updated_assets += 1
			"concession":
				var concession_id := str(asset.get("concession_id", ""))
				var concession_data: Dictionary = concession_catalog.get(concession_id, {})
				if concession_data.is_empty():
					continue
				asset = _refresh_concession_asset(asset, concession_data)
				updated_assets += 1
			_:
				continue
		assets[index] = asset
	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"updated_assets": updated_assets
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
	updated["current_price"] = get_stock_price(stock_data)
	var market_value := calculate_holding_market_value(updated, stock_data)
	var monthly_dividend := calculate_holding_monthly_dividend(updated, stock_data)
	updated["market_value"] = market_value
	updated["monthly_revenue"] = monthly_dividend
	updated["monthly_income"] = monthly_dividend
	updated["monthly_dividend"] = monthly_dividend
	updated["annual_dividend_yield"] = float(stock_data.get("annual_dividend_yield", updated.get("annual_dividend_yield", 0.0)))
	updated["risk"] = str(stock_data.get("risk", updated.get("risk", "")))
	updated["volatility"] = float(stock_data.get("volatility", updated.get("volatility", 0.0)))
	updated["market_driver_score"] = float(stock_data.get("market_driver_score", updated.get("market_driver_score", 0.0)))
	return updated

static func _refresh_concession_asset(asset: Dictionary, concession_data: Dictionary) -> Dictionary:
	var updated := asset.duplicate(true)
	var purchase_price := float(updated.get("purchase_price", 0.0))
	var market_value: float = maxf(purchase_price, float(concession_data.get("market_value", updated.get("market_value", 0.0))))
	var monthly_revenue := float(concession_data.get("monthly_revenue", updated.get("monthly_revenue", 0.0)))
	var monthly_cost := float(concession_data.get("monthly_cost", updated.get("monthly_cost", 0.0)))
	updated["market_value"] = market_value
	updated["monthly_revenue"] = monthly_revenue
	updated["monthly_cost"] = monthly_cost
	updated["monthly_income"] = monthly_revenue - monthly_cost
	updated["market_driver_score"] = float(concession_data.get("market_driver_score", updated.get("market_driver_score", 0.0)))
	updated["market_driver_summary"] = str(concession_data.get("market_driver_summary", updated.get("market_driver_summary", "")))
	updated["service_load"] = float(concession_data.get("service_load", updated.get("service_load", 0.0)))
	updated["tariff_revenue_estimate"] = float(concession_data.get("tariff_revenue_estimate", updated.get("tariff_revenue_estimate", 0.0)))
	updated["operational_cost_estimate"] = float(concession_data.get("operational_cost_estimate", updated.get("operational_cost_estimate", 0.0)))
	updated["operational_margin_estimate"] = float(concession_data.get("operational_margin_estimate", updated.get("operational_margin_estimate", 0.0)))
	updated["failure_risk"] = float(concession_data.get("failure_risk", updated.get("failure_risk", 0.0)))
	updated["fiscalization_pressure"] = float(concession_data.get("fiscalization_pressure", updated.get("fiscalization_pressure", 0.0)))
	return updated

static func _calculate_sector_score(sector: String, metrics: Dictionary) -> float:
	var normalized_utility := _normalized(float(metrics.get("utility_load", 0.0)), 160.0)
	var normalized_buildings := _normalized(float(metrics.get("active_buildings", 0.0)), 60.0)
	var normalized_population := _normalized(float(metrics.get("population", 0.0)), 1200.0)
	var normalized_commercial := _normalized(float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0)), 24.0)
	var normalized_jobs := _normalized(float(metrics.get("jobs_generated", 0.0)), 220.0)
	var normalized_revenue := _normalized(float(metrics.get("asset_income", 0.0)), 120000.0)
	var normalized_tourism := _normalized(float(metrics.get("tourism_capacity", 0.0)) + (float(metrics.get("tourism_buildings", 0.0)) * 20.0), 180.0)
	match sector:
		"energia":
			return _round_to((_service_score("energia", metrics) * 0.58) + (normalized_buildings * 0.14) + (normalized_population * 0.10) + (normalized_revenue * 0.18), 3)
		"saneamento":
			var water_sanitation_score := (_service_score("agua", metrics) * 0.48) + (_service_score("saneamento", metrics) * 0.52)
			return _round_to((water_sanitation_score * 0.58) + (normalized_population * 0.18) + (_normalized(float(metrics.get("residential_buildings", 0.0)), 40.0) * 0.16) + (normalized_buildings * 0.08), 3)
		"telecom":
			return _round_to((_service_score("telecom", metrics) * 0.48) + (normalized_commercial * 0.22) + (normalized_jobs * 0.18) + (normalized_population * 0.12), 3)
		"gas":
			return _round_to((_service_score("gas", metrics) * 0.56) + (_normalized(float(metrics.get("commercial_buildings", 0.0)) + float(metrics.get("tourism_buildings", 0.0)), 35.0) * 0.24) + (normalized_population * 0.10) + (normalized_revenue * 0.10), 3)
		"coleta":
			return _calculate_concession_score("coleta", metrics)
		"imoveis_shoppings":
			return _round_to((normalized_commercial * 0.45) + (normalized_population * 0.30) + (normalized_revenue * 0.25), 3)
		"turismo":
			return _round_to((normalized_tourism * 0.45) + (normalized_commercial * 0.25) + (normalized_revenue * 0.20) + (normalized_buildings * 0.10), 3)
		"logistica":
			return _round_to((normalized_commercial * 0.30) + (normalized_jobs * 0.25) + (normalized_buildings * 0.18) + (_service_score("coleta", metrics) * 0.17) + (normalized_utility * 0.10), 3)
		"bancos", "seguros":
			return _round_to((normalized_revenue * 0.35) + (normalized_buildings * 0.25) + (normalized_commercial * 0.25) + (normalized_population * 0.15), 3)
	return 0.25

static func _uses_city_market_driver(sector: String) -> bool:
	return sector in [
		"energia",
		"saneamento",
		"telecom",
		"gas",
		"coleta",
		"imoveis_shoppings",
		"turismo",
		"logistica",
		"bancos",
		"seguros"
	]

static func _calculate_concession_score(service_type: String, metrics: Dictionary) -> float:
	match service_type:
		"energia":
			return _calculate_sector_score("energia", metrics)
		"agua":
			return _round_to((_service_score("agua", metrics) * 0.68) + (_calculate_sector_score("saneamento", metrics) * 0.32), 3)
		"saneamento":
			return _round_to((_service_score("saneamento", metrics) * 0.68) + (_calculate_sector_score("saneamento", metrics) * 0.32), 3)
		"agua_saneamento":
			return _calculate_sector_score("saneamento", metrics)
		"telecom":
			return _calculate_sector_score("telecom", metrics)
		"gas":
			return _round_to((_service_score("gas", metrics) * 0.70) + (_normalized(float(metrics.get("commercial_buildings", 0.0)) + float(metrics.get("tourism_buildings", 0.0)), 35.0) * 0.30), 3)
		"coleta":
			var normalized_buildings := _normalized(float(metrics.get("active_buildings", 0.0)), 60.0)
			var normalized_commercial := _normalized(float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0)), 24.0)
			var normalized_population := _normalized(float(metrics.get("population", 0.0)), 1200.0)
			return _round_to((_service_score("coleta", metrics) * 0.52) + (normalized_buildings * 0.18) + (normalized_commercial * 0.14) + (normalized_population * 0.16), 3)
	return _calculate_sector_score("logistica", metrics)

static func _calculate_price_multiplier(sector_score: float) -> float:
	return clamp(0.85 + (sector_score * 0.85), 0.70, 2.40)

static func _calculate_dividend_yield_multiplier(sector_score: float) -> float:
	return clamp(0.90 + (sector_score * 0.45), 0.55, 1.75)

static func _normalized(value: float, reference: float) -> float:
	if reference <= 0.0:
		return 0.0
	return clamp(value / reference, 0.0, 2.0)

static func _build_market_driver_summary(sector: String, metrics: Dictionary) -> String:
	var service_type := _get_sector_service_type(sector)
	var service_text := "serv. %s %.1f" % [service_type, _get_service_load(metrics, service_type)] if not service_type.is_empty() else "util. %.0f" % float(metrics.get("utility_load", 0.0))
	return "%s | predios %.0f | pop. %.0f | %s | comercio %.1f" % [
		sector,
		float(metrics.get("active_buildings", 0.0)),
		float(metrics.get("population", 0.0)),
		service_text,
		float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0))
	]

static func _empty_service_float_map() -> Dictionary:
	var result: Dictionary = {}
	for service_type in SERVICE_TYPES:
		result[service_type] = 0.0
	return result

static func _add_building_service_load(metrics: Dictionary, building_data: Dictionary) -> void:
	var category := str(building_data.get("category", ""))
	var utility := float(building_data.get("utility_consumption", 0.0))
	var residential_capacity := float(building_data.get("residential_capacity", 0.0))
	var commercial_capacity := float(building_data.get("commercial_capacity", 0.0))
	var tourism_capacity := float(building_data.get("tourism_capacity", 0.0))
	var jobs := float(building_data.get("jobs_generated", 0.0))
	match category:
		"residential":
			_add_service_load(metrics, "energia", utility * 1.00 + residential_capacity * 0.08)
			_add_service_load(metrics, "agua", utility * 0.82 + residential_capacity * 0.12)
			_add_service_load(metrics, "saneamento", utility * 0.70 + residential_capacity * 0.10)
			_add_service_load(metrics, "telecom", utility * 0.42 + residential_capacity * 0.04)
			_add_service_load(metrics, "gas", utility * 0.18 + residential_capacity * 0.02)
			_add_service_load(metrics, "coleta", utility * 0.52 + residential_capacity * 0.05)
		"commercial":
			_add_service_load(metrics, "energia", utility * 1.18 + commercial_capacity * 0.04 + jobs * 0.05)
			_add_service_load(metrics, "agua", utility * 0.58 + commercial_capacity * 0.02)
			_add_service_load(metrics, "saneamento", utility * 0.50 + commercial_capacity * 0.02)
			_add_service_load(metrics, "telecom", utility * 0.88 + commercial_capacity * 0.03 + jobs * 0.06)
			_add_service_load(metrics, "gas", utility * 0.34 + commercial_capacity * 0.02)
			_add_service_load(metrics, "coleta", utility * 0.92 + commercial_capacity * 0.04)
		"tourism", "hotel":
			_add_service_load(metrics, "energia", utility * 1.30 + tourism_capacity * 0.05 + jobs * 0.04)
			_add_service_load(metrics, "agua", utility * 1.05 + tourism_capacity * 0.08)
			_add_service_load(metrics, "saneamento", utility * 0.92 + tourism_capacity * 0.07)
			_add_service_load(metrics, "telecom", utility * 0.72 + tourism_capacity * 0.03 + jobs * 0.04)
			_add_service_load(metrics, "gas", utility * 0.55 + tourism_capacity * 0.04)
			_add_service_load(metrics, "coleta", utility * 1.00 + tourism_capacity * 0.06)
		_:
			for service_type in SERVICE_TYPES:
				_add_service_load(metrics, service_type, utility * 0.45)

static func _add_regional_service_load(metrics: Dictionary, region: Dictionary) -> void:
	var population := float(region.get("population", 0.0))
	var commercial_demand := float(region.get("commercial_demand_index", 0.0))
	var service_demand := float(region.get("service_demand_index", 0.0))
	_add_service_load(metrics, "energia", population * 0.030 + commercial_demand * 1.30 + service_demand * 0.90)
	_add_service_load(metrics, "agua", population * 0.038 + commercial_demand * 0.45 + service_demand * 0.35)
	_add_service_load(metrics, "saneamento", population * 0.034 + commercial_demand * 0.38 + service_demand * 0.30)
	_add_service_load(metrics, "telecom", population * 0.024 + commercial_demand * 1.05 + service_demand * 1.15)
	_add_service_load(metrics, "gas", population * 0.010 + commercial_demand * 0.45 + service_demand * 0.20)
	_add_service_load(metrics, "coleta", population * 0.018 + commercial_demand * 0.95 + service_demand * 0.55)

static func _add_service_load(metrics: Dictionary, service_type: String, amount: float) -> void:
	if amount <= 0.0:
		return
	var service_loads: Dictionary = metrics.get("service_loads", _empty_service_float_map())
	service_loads[service_type] = float(service_loads.get(service_type, 0.0)) + amount
	metrics["service_loads"] = service_loads

static func _calculate_service_financials(metrics: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for service_type in SERVICE_TYPES:
		var load := _get_service_load(metrics, service_type)
		var tariff := float(SERVICE_TARIFFS.get(service_type, 0.0))
		var monthly_revenue := load * tariff
		var monthly_cost := monthly_revenue * float(SERVICE_COST_RATES.get(service_type, 0.40))
		var pressure := _normalized(load, float(SERVICE_REFERENCE_LOADS.get(service_type, 1.0)))
		var fiscalization := clampf((pressure * 0.42) + (_normalized(float(metrics.get("active_buildings", 0.0)), 85.0) * 0.22) + (_normalized(float(metrics.get("population", 0.0)), 1500.0) * 0.22) + (_normalized(float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0)), 28.0) * 0.14), 0.0, 2.0)
		result[service_type] = {
			"service_type": service_type,
			"load": _round_to(load, 2),
			"tariff": tariff,
			"monthly_revenue": _round_to(monthly_revenue, 2),
			"monthly_cost": _round_to(monthly_cost, 2),
			"monthly_margin": _round_to(monthly_revenue - monthly_cost, 2),
			"failure_risk": _round_to(clampf((pressure - 0.72) * 0.45, 0.0, 0.65), 3),
			"fiscalization_pressure": _round_to(fiscalization, 3)
		}
	return result

static func _get_service_load(metrics: Dictionary, service_type: String) -> float:
	if service_type.is_empty():
		return 0.0
	var service_loads: Dictionary = metrics.get("service_loads", {})
	if service_type == "agua_saneamento":
		return float(service_loads.get("agua", 0.0)) + float(service_loads.get("saneamento", 0.0))
	return float(service_loads.get(service_type, 0.0))

static func _get_service_financial(metrics: Dictionary, service_type: String) -> Dictionary:
	var financials: Dictionary = metrics.get("service_financials", {})
	if service_type == "agua_saneamento":
		var water: Dictionary = financials.get("agua", {})
		var sanitation: Dictionary = financials.get("saneamento", {})
		return {
			"service_type": "agua_saneamento",
			"load": float(water.get("load", 0.0)) + float(sanitation.get("load", 0.0)),
			"monthly_revenue": float(water.get("monthly_revenue", 0.0)) + float(sanitation.get("monthly_revenue", 0.0)),
			"monthly_cost": float(water.get("monthly_cost", 0.0)) + float(sanitation.get("monthly_cost", 0.0)),
			"monthly_margin": float(water.get("monthly_margin", 0.0)) + float(sanitation.get("monthly_margin", 0.0)),
			"failure_risk": maxf(float(water.get("failure_risk", 0.0)), float(sanitation.get("failure_risk", 0.0))),
			"fiscalization_pressure": maxf(float(water.get("fiscalization_pressure", 0.0)), float(sanitation.get("fiscalization_pressure", 0.0)))
		}
	return financials.get(service_type, {})

static func _service_score(service_type: String, metrics: Dictionary) -> float:
	return _normalized(_get_service_load(metrics, service_type), float(SERVICE_REFERENCE_LOADS.get(service_type, 160.0)))

static func _get_sector_service_type(sector: String) -> String:
	match sector:
		"energia":
			return "energia"
		"saneamento":
			return "agua_saneamento"
		"telecom":
			return "telecom"
		"gas":
			return "gas"
		"coleta":
			return "coleta"
	return ""

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier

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
