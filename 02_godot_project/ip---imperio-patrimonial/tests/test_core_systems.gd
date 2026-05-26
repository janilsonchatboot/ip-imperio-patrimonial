extends GutTest

const Calendar := preload("res://scripts/core/calendar.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")

var _last_month_event: Dictionary = {}
var _last_year_event: Dictionary = {}
var _event_bus_call_count := 0

func test_calendar_advances_day_month_and_year():
	var day_result := Calendar.advance_day(1, 1, 1)
	assert_true(day_result["day"] == 2)
	assert_true(day_result["month"] == 1)
	assert_true(day_result["year"] == 1)
	assert_true(not day_result["month_changed"])
	assert_true(not day_result["year_changed"])

	var month_result := Calendar.advance_day(30, 1, 1)
	assert_true(month_result["day"] == 1)
	assert_true(month_result["month"] == 2)
	assert_true(month_result["year"] == 1)
	assert_true(month_result["month_changed"])
	assert_true(not month_result["year_changed"])

	var year_result := Calendar.advance_day(30, 12, 1)
	assert_true(year_result["day"] == 1)
	assert_true(year_result["month"] == 1)
	assert_true(year_result["year"] == 2)
	assert_true(year_result["month_changed"])
	assert_true(year_result["year_changed"])

func test_economy_processor_applies_positive_monthly_income():
	var result := EconomyProcessor.process_monthly_income(1000.0, 250.0)

	assert_true(result["cash"] == 1250.0)
	assert_true(result["monthly_result"] == 250.0)
	assert_true(result["income_received"] == 250.0)
	assert_true(result["expense_paid"] == 0.0)

func test_economy_processor_applies_negative_monthly_cash_flow():
	var result := EconomyProcessor.process_monthly_cash_flow(1000.0, -125.0)

	assert_true(result["cash"] == 875.0)
	assert_true(result["monthly_result"] == -125.0)
	assert_true(result["income_received"] == 0.0)
	assert_true(result["expense_paid"] == 125.0)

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

	assert_true(result["month_changed"])
	assert_true(not result["year_changed"])
	assert_true(result["monthly_result"] == 250.0)
	assert_true(result["income_received"] == 250.0)
	assert_true(GameState.player_cash == 1250.0)
	assert_true(_last_month_event.get("monthly_result") == 250.0)
	assert_true(_last_month_event.get("income_received") == 250.0)

	EventBus.unsubscribe("month_processed", _on_month_processed)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player_cash = original_cash
	GameState.player_monthly_income = original_income

func test_game_state_month_cycle_charges_negative_monthly_result():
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
	GameState.player_monthly_income = -150.0

	var result := GameState.advance_day()

	assert_true(result["month_changed"])
	assert_true(result["monthly_result"] == -150.0)
	assert_true(result["income_received"] == 0.0)
	assert_true(result["expense_paid"] == 150.0)
	assert_true(GameState.player_cash == 850.0)
	assert_true(_last_month_event.get("monthly_result") == -150.0)
	assert_true(_last_month_event.get("expense_paid") == 150.0)

	EventBus.unsubscribe("month_processed", _on_month_processed)
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player_cash = original_cash
	GameState.player_monthly_income = original_income

func test_game_state_year_cycle_emits_event_and_keeps_monthly_processing():
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_cash := GameState.player_cash
	var original_income := GameState.player_monthly_income

	_last_month_event = {}
	_last_year_event = {}
	EventBus.subscribe("month_processed", _on_month_processed)
	EventBus.subscribe("year_started", _on_year_started)

	GameState.current_day = 30
	GameState.current_month = 12
	GameState.current_year = 1
	GameState.player_cash = 1000.0
	GameState.player_monthly_income = 300.0

	var result := GameState.advance_day()

	assert_true(result["month_changed"])
	assert_true(result["year_changed"])
	assert_true(result["monthly_result"] == 300.0)
	assert_true(GameState.current_day == 1)
	assert_true(GameState.current_month == 1)
	assert_true(GameState.current_year == 2)
	assert_true(GameState.player_cash == 1300.0)
	assert_true(_last_month_event.get("date") == "Ano 2, Mês 1, Dia 1")
	assert_true(_last_month_event.get("monthly_result") == 300.0)
	assert_true(_last_year_event.get("date") == "Ano 2, Mês 1, Dia 1")
	assert_true(_last_year_event.get("year") == 2)

	EventBus.unsubscribe("month_processed", _on_month_processed)
	EventBus.unsubscribe("year_started", _on_year_started)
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

	assert_true(GameState.save_game(path))

	GameState.player_cash = 1.0
	GameState.player_net_worth = 1.0
	GameState.player_monthly_income = 1.0

	assert_true(GameState.load_game(path))
	assert_true(GameState.player_cash == 12345.0)
	assert_true(GameState.player_net_worth == 67890.0)
	assert_true(GameState.player_monthly_income == 321.0)

	GameState.player_cash = original_cash
	GameState.player_net_worth = original_net_worth
	GameState.player_monthly_income = original_income

func test_event_bus_avoids_duplicate_subscription_and_tracks_history():
	_event_bus_call_count = 0
	EventBus.clear_event_history()
	EventBus.subscribe("test_event_bus_event", _on_test_event_bus_event)
	EventBus.subscribe("test_event_bus_event", _on_test_event_bus_event)

	EventBus.emit("test_event_bus_event", {"value": 7})

	assert_true(_event_bus_call_count == 1)
	assert_true(EventBus.get_event_history().size() == 1)
	assert_true(EventBus.get_event_history()[0].get("name") == "test_event_bus_event")

	EventBus.unsubscribe("test_event_bus_event", _on_test_event_bus_event)
	EventBus.clear_event_history()

func _on_month_processed(data: Dictionary) -> void:
	_last_month_event = data

func _on_year_started(data: Dictionary) -> void:
	_last_year_event = data

func _on_test_event_bus_event(_data: Dictionary) -> void:
	_event_bus_call_count += 1
