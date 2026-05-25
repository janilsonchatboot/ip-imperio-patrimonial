extends Node

func test_property_types_loaded_from_csv():
	var building_ids := GameState.get_all_building_ids()

	assert(building_ids.size() >= 10)
	assert(building_ids.has("casa_simples"))

	var casa_simples := GameState.get_building_data("casa_simples")
	assert(casa_simples.get("name") == "Casa Simples")
	assert(float(casa_simples.get("cost")) == 85000.0)
	assert(float(casa_simples.get("market_value")) == 309375.0)
	assert(float(casa_simples.get("monthly_revenue")) == 1546.875)
	assert(float(casa_simples.get("monthly_cost")) == 1237.5)
	assert(float(casa_simples.get("monthly_income")) == 309.375)

func test_stocks_loaded_from_csv_and_dividend_formula():
	var tickers := GameState.get_all_stock_tickers()

	assert(tickers.size() >= 10)
	assert(tickers.has("ENIP3"))

	var energia := GameState.get_stock_data("ENIP3")
	assert(energia.get("name") == "Energia Imperial")
	assert(float(energia.get("annual_dividend_yield")) == 0.08)
	assert(abs(GameState.calculate_monthly_dividend(10000.0, 0.08) - 66.6667) < 0.01)

func test_purchase_and_building_accounting_rules():
	var original_cash := GameState.player_cash
	var original_net_worth := GameState.player_net_worth
	var original_monthly_income := GameState.player_monthly_income

	var lot_price := 50000.0
	var casa_simples := GameState.get_building_data("casa_simples")
	var construction_cost := float(casa_simples.get("cost"))
	var market_value := float(casa_simples.get("market_value"))
	var monthly_income := float(casa_simples.get("monthly_income"))

	assert(GameState.can_afford(lot_price))
	assert(GameState.spend_cash(lot_price))
	GameState.add_net_worth(lot_price)

	assert(GameState.can_afford(construction_cost))
	assert(GameState.spend_cash(construction_cost))
	GameState.add_net_worth(market_value)
	GameState.add_monthly_income(monthly_income)

	assert(GameState.player_cash == original_cash - lot_price - construction_cost)
	assert(GameState.player_net_worth == original_net_worth + lot_price + market_value)
	assert(GameState.player_monthly_income == original_monthly_income + monthly_income)

	GameState.player_cash = original_cash
	GameState.player_net_worth = original_net_worth
	GameState.player_monthly_income = original_monthly_income
