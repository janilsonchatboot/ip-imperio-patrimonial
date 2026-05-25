extends Node

const PROPERTY_TYPES_CSV := "res://data/balance/property_types.csv"
const STOCKS_CSV := "res://data/balance/stocks.csv"
const RENT_RULES_CSV := "res://data/balance/rent_rules.csv"
const UPT_CSV := "res://data/balance/upt.csv"

var game_name: String = "IP — Império Patrimonial"
var current_day: int = 1
var current_month: int = 1
var current_year: int = 1

var player_cash: float = 250000.0
var player_net_worth: float = 250000.0
var player_monthly_income: float = 0.0

var building_types: Dictionary = {}
var stock_types: Dictionary = {}
var rent_rules: Dictionary = {}
var upt_lot_types: Dictionary = {}

func _ready() -> void:
	load_balance_data()

func load_balance_data() -> void:
	rent_rules = _load_csv_dictionary(RENT_RULES_CSV, "id")
	upt_lot_types = _load_csv_dictionary(UPT_CSV, "id")
	building_types = _load_property_types(PROPERTY_TYPES_CSV)
	stock_types = _load_csv_dictionary(STOCKS_CSV, "ticker")

	if building_types.is_empty():
		push_error("Nenhum imóvel carregado de %s" % PROPERTY_TYPES_CSV)

	if stock_types.is_empty():
		push_error("Nenhuma ação carregada de %s" % STOCKS_CSV)

	if upt_lot_types.is_empty():
		push_error("Nenhuma regra de UPT carregada de %s" % UPT_CSV)

func _load_csv_rows(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Falha ao abrir CSV: %s" % path)
		return []

	var headers := PackedStringArray(file.get_csv_line())
	var rows: Array[Dictionary] = []

	while not file.eof_reached():
		var values := PackedStringArray(file.get_csv_line())
		if values.size() == 0 or (values.size() == 1 and values[0].strip_edges().is_empty()):
			continue

		var row: Dictionary = {}
		for index in range(headers.size()):
			var key := headers[index]
			var value := ""
			if index < values.size():
				value = values[index]
			row[key] = _convert_csv_value(value)
		rows.append(row)

	return rows

func _load_csv_dictionary(path: String, key_field: String) -> Dictionary:
	var rows := _load_csv_rows(path)
	var result: Dictionary = {}

	for row in rows:
		var key := str(row.get(key_field, ""))
		if key.is_empty():
			continue
		result[key] = row

	return result

func _load_property_types(path: String) -> Dictionary:
	var rows := _load_csv_rows(path)
	var result: Dictionary = {}

	for row in rows:
		var building_id := str(row.get("id", ""))
		if building_id.is_empty():
			continue

		var market_value := float(row.get("base_class_b_value", 0.0))
		var monthly_revenue := calculate_monthly_rent(market_value, float(row.get("rent_rate", 0.005)))
		if bool(row.get("tourism_sensitive", false)):
			monthly_revenue = calculate_tourism_monthly_revenue(market_value, float(row.get("rent_rate", 0.005)), 0.65)

		var monthly_cost := market_value * float(row.get("monthly_cost_rate", 0.0))
		row["cost"] = float(row.get("construction_cost", 0.0))
		row["market_value"] = market_value
		row["monthly_revenue"] = monthly_revenue
		row["monthly_cost"] = monthly_cost
		row["monthly_income"] = monthly_revenue - monthly_cost
		row["upt_cost"] = int(row.get("upt_cost", 1))
		row["height"] = float(row.get("visual_height", 1.4))
		row["color_offset"] = float(row.get("color_offset", 0.0))
		result[building_id] = row

	return result

func _convert_csv_value(value: String):
	var normalized := value.strip_edges()
	var lowered := normalized.to_lower()

	if lowered == "true":
		return true
	if lowered == "false":
		return false
	if normalized.is_empty():
		return ""
	if normalized.is_valid_int():
		return int(normalized)
	if normalized.is_valid_float():
		return float(normalized)

	return value

func get_game_date_text() -> String:
	return "Ano %d, Mês %d, Dia %d" % [current_year, current_month, current_day]

func advance_day() -> Dictionary:
	current_day += 1
	var month_changed := false
	var income_received := 0.0

	if current_day > 30:
		current_day = 1
		current_month += 1
		month_changed = true

	if current_month > 12:
		current_month = 1
		current_year += 1

	if month_changed and player_monthly_income > 0:
		income_received = player_monthly_income
		player_cash += income_received

	return {
		"month_changed": month_changed,
		"income_received": income_received
	}

func can_afford(amount: float) -> bool:
	return player_cash >= amount

func spend_cash(amount: float) -> bool:
	if amount <= 0:
		return false

	if not can_afford(amount):
		return false

	player_cash -= amount
	return true

func add_net_worth(amount: float) -> void:
	player_net_worth += amount

func add_monthly_income(amount: float) -> void:
	player_monthly_income += amount

func calculate_monthly_rent(market_value: float, rent_rate: float = 0.005) -> float:
	return market_value * rent_rate

func calculate_tourism_monthly_revenue(market_value: float, rent_rate: float, occupancy_factor: float) -> float:
	return calculate_monthly_rent(market_value, rent_rate) * occupancy_factor

func calculate_monthly_dividend(invested_value: float, annual_dividend_yield: float) -> float:
	return invested_value * annual_dividend_yield / 12.0

func calculate_map_share_percent(occupied_upt: int, total_upt: int = 6000) -> float:
	if total_upt <= 0:
		return 0.0
	return float(occupied_upt) / float(total_upt) * 100.0

func can_build_on_lot(building_id: String, lot_upt_capacity: int) -> bool:
	var building_data := get_building_data(building_id)
	if building_data.is_empty():
		return false
	return int(building_data.get("upt_cost", 0)) <= lot_upt_capacity

func get_cash_text() -> String:
	return "R$ %.2f" % player_cash

func get_net_worth_text() -> String:
	return "R$ %.2f" % player_net_worth

func get_monthly_income_text() -> String:
	return "R$ %.2f" % player_monthly_income

func get_building_types() -> Dictionary:
	return building_types.duplicate()

func get_building_data(building_id: String) -> Dictionary:
	return building_types.get(building_id, {})

func get_building_name(building_id: String) -> String:
	return building_types.get(building_id, {}).get("name", "Desconhecido")

func get_all_building_ids() -> PackedStringArray:
	return PackedStringArray(building_types.keys())

func get_stock_types() -> Dictionary:
	return stock_types.duplicate()

func get_stock_data(ticker: String) -> Dictionary:
	return stock_types.get(ticker, {})

func get_all_stock_tickers() -> PackedStringArray:
	return PackedStringArray(stock_types.keys())

func get_upt_lot_types() -> Dictionary:
	return upt_lot_types.duplicate()

func get_upt_lot_data(lot_type_id: String) -> Dictionary:
	return upt_lot_types.get(lot_type_id, {})
