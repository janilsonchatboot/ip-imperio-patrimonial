extends PanelContainer

@onready var title_label: Label = %TitleLabel
@onready var date_label: Label = %DateLabel
@onready var cash_label: Label = %CashLabel
@onready var net_worth_label: Label = %NetWorthLabel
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

func _on_advance_day_pressed() -> void:
	GameState.advance_day()
	print("Dia avançado: " + GameState.get_game_date_text())
	_refresh()
