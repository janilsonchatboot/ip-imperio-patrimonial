extends PanelContainer

@onready var title_label: Label = %TitleLabel
@onready var date_label: Label = %DateLabel
@onready var cash_label: Label = %CashLabel
@onready var net_worth_label: Label = %NetWorthLabel
@onready var monthly_income_label: Label = %MonthlyIncomeLabel
@onready var advance_day_button: Button = %AdvanceDayButton

func _ready() -> void:
	advance_day_button.pressed.connect(_on_advance_day_pressed)
	_refresh()

func _process(_delta: float) -> void:
	_refresh()

func _refresh() -> void:
	title_label.text = GameState.game_name
	date_label.text = "Data: %s" % GameState.get_game_date_text()
	cash_label.text = "Caixa: %s" % GameState.get_cash_text()
	net_worth_label.text = "Patrimônio: %s" % GameState.get_net_worth_text()
	monthly_income_label.text = "Renda Mensal: %s" % GameState.get_monthly_income_text()

func _on_advance_day_pressed() -> void:
	var result: Dictionary = GameState.advance_day()

	print("Dia avançado: " + GameState.get_game_date_text())

	var monthly_result: float = float(result.get("monthly_result", 0.0))
	if monthly_result > 0.0:
		print("Renda mensal recebida: R$ %.2f" % monthly_result)
	elif monthly_result < 0.0:
		print("Fechamento mensal negativo: R$ %.2f" % abs(monthly_result))

	_refresh()
