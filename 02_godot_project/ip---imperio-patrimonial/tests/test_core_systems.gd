extends Node

const Calendar := preload("res://scripts/core/calendar.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")

var _last_month_event: Dictionary = {}

func test_calendar_advances_day_month_and_year():
	var day_result := Calendar.advance_day(1, 1, 1)
	assert(day_result["day"] == 2)
	assert(day_result["month"] == 1)
	assert(day_result["year"] == 1)
	assert(not day_result["month_changed"])
	assert(not day_result["year_changed"])

	var month_result := Calendar.advance_day(30, 1, 1)
	assert(month_result["day"] == 1)
	assert(month_result["month"] == 2)
	assert(month_result["year"] == 1)
	assert(month_result["month_changed"])
	assert(not month_result["year_changed"])

	var year_result := Calendar.advance_day(30, 12, 1)
	assert(year_result["day"] == 1)
	assert(year_result["month"] == 1)
	assert(year_result["year"] == 2)
	assert(year_result["month_changed"])
	assert(year_result["year_changed"])

func test_economy_processor_applies_positive_monthly_income():
	var result := EconomyProcessor.process_monthly_income(1000.0, 250.0)

	assert(result["cash"] == 1250.0)
	assert(result["income_received"] == 250.0)

func test_game_state_month_cycle_emits_event_and_adds_income():
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_cash := GameState.player_cash
	var original_income := GameState.player_monthly_income

	_last_month_event = {}
	EventBus.subscribe("month_processed", _on_month_processed)

	GameState.current_day = 30
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player_cash = 1000.0
	GameState.player_monthly_income = 250.0

	var result := GameState.advance_day()

	assert(result["month_changed"])
	assert(not result["year_changed"])
	assert(result["income_received"] == 250.0)
	assert(GameState.player_cash == 1250.0)
	assert(_last_month_event.get("income_received") == 250.0)

	EventBus.unsubscribe("month_processed", _on_month_processed)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player_cash = original_cash
	GameState.player_monthly_income = original_income

func test_game_state_snapshot_and_save_load_roundtrip():
	var path := "user://test_core_save.json"
	var original_cash := GameState.player_cash
	var original_net_worth := GameState.player_net_worth
	var original_income := GameState.player_monthly_income

	GameState.player_cash = 12345.0
	GameState.player_net_worth = 67890.0
	GameState.player_monthly_income = 321.0

	assert(GameState.save_game(path))

	GameState.player_cash = 1.0
	GameState.player_net_worth = 1.0
	GameState.player_monthly_income = 1.0

	assert(GameState.load_game(path))
	assert(GameState.player_cash == 12345.0)
	assert(GameState.player_net_worth == 67890.0)
	assert(GameState.player_monthly_income == 321.0)

	GameState.player_cash = original_cash
	GameState.player_net_worth = original_net_worth
	GameState.player_monthly_income = original_income

func _on_month_processed(data: Dictionary) -> void:
	_last_month_event = data
