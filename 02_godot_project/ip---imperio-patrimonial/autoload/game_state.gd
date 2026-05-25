extends Node

var game_name: String = "IP — Império Patrimonial"
var current_day: int = 1
var current_month: int = 1
var current_year: int = 1

var player_cash: float = 100000.0
var player_net_worth: float = 100000.0
var player_monthly_income: float = 0.0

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

func get_cash_text() -> String:
	return "R$ %.2f" % player_cash

func get_net_worth_text() -> String:
	return "R$ %.2f" % player_net_worth

func get_monthly_income_text() -> String:
	return "R$ %.2f" % player_monthly_income
