extends PanelContainer

@onready var cash_label: Label = %CashLabel
@onready var lot_name_label: Label = %LotNameLabel
@onready var price_label: Label = %PriceLabel
@onready var status_label: Label = %StatusLabel
@onready var building_label: Label = %BuildingLabel
@onready var income_label: Label = %IncomeLabel
@onready var buy_button: Button = %BuyButton
@onready var build_button: Button = %BuildButton

var selected_lot: Node = null

func _ready() -> void:
	visible = false
	buy_button.pressed.connect(_on_buy_button_pressed)
	build_button.pressed.connect(_on_build_button_pressed)

func show_lot(lot: Node) -> void:
	selected_lot = lot
	visible = true
	_refresh()

func _refresh() -> void:
	cash_label.text = "Caixa: %s" % GameState.get_cash_text()

	if selected_lot == null:
		lot_name_label.text = "Lote: -"
		price_label.text = "Preço: -"
		status_label.text = "Status: -"
		building_label.text = "Construção: -"
		income_label.text = "Renda: -"
		buy_button.disabled = true
		build_button.disabled = true
		return

	var lot_id: String = str(selected_lot.get("lot_id"))
	var price: float = float(selected_lot.get("price"))
	var status: String = str(selected_lot.get("status"))
	var building_text: String = "Nenhuma"
	var income: float = 0.0
	var building_cost: float = 0.0

	if selected_lot.has_method("get_building_text"):
		building_text = selected_lot.get_building_text()

	if selected_lot.get("monthly_income") != null:
		income = float(selected_lot.get("monthly_income"))

	if selected_lot.get("building_cost") != null:
		building_cost = float(selected_lot.get("building_cost"))

	lot_name_label.text = "Lote: %s" % lot_id
	price_label.text = "Preço: R$ %.2f" % price
	status_label.text = "Status: %s" % _translate_status(status)
	building_label.text = "Construção: %s" % building_text
	income_label.text = "Renda da construção: R$ %.2f/mês" % income

	buy_button.disabled = status != "available"
	build_button.text = "Construir Casa Simples - R$ %.2f" % building_cost

	var can_build_lot: bool = false

	if selected_lot.has_method("can_build"):
		can_build_lot = bool(selected_lot.can_build())

	build_button.disabled = not can_build_lot or not GameState.can_afford(building_cost)

func _translate_status(status: String) -> String:
	match status:
		"available":
			return "Disponível"
		"owned":
			return "Comprado"
		"blocked":
			return "Bloqueado"
		_:
			return status

func _on_buy_button_pressed() -> void:
	if selected_lot == null:
		return

	if not selected_lot.has_method("is_available") or not selected_lot.is_available():
		print("Compra bloqueada: terreno não está disponível.")
		_refresh()
		return

	var price: float = float(selected_lot.get("price"))

	if not GameState.can_afford(price):
		print("Compra recusada: saldo insuficiente. Caixa atual: %s" % GameState.get_cash_text())
		_refresh()
		return

	var paid: bool = GameState.spend_cash(price)

	if not paid:
		print("Compra recusada: falha ao descontar caixa.")
		_refresh()
		return

	if selected_lot.has_method("mark_owned"):
		selected_lot.mark_owned()

	GameState.add_net_worth(price)

	print("Terreno comprado: " + selected_lot.get_summary())
	print("Caixa restante: %s" % GameState.get_cash_text())
	print("Patrimônio líquido: %s" % GameState.get_net_worth_text())

	_refresh()

func _on_build_button_pressed() -> void:
	if selected_lot == null:
		return

	if not selected_lot.has_method("can_build") or not selected_lot.can_build():
		print("Construção bloqueada: lote indisponível para construir.")
		_refresh()
		return

	var cost: float = float(selected_lot.get("building_cost"))
	var income: float = float(selected_lot.get("monthly_income"))

	if not GameState.can_afford(cost):
		print("Construção recusada: saldo insuficiente. Caixa atual: %s" % GameState.get_cash_text())
		_refresh()
		return

	if not GameState.spend_cash(cost):
		print("Construção recusada: falha ao descontar caixa.")
		_refresh()
		return

	if selected_lot.has_method("build_simple_house"):
		selected_lot.build_simple_house()

	GameState.add_net_worth(cost)
	GameState.add_monthly_income(income)

	print("Construção concluída em %s: Casa Simples" % selected_lot.get("lot_id"))
	print("Custo da construção: R$ %.2f" % cost)
	print("Nova renda mensal: %s" % GameState.get_monthly_income_text())

	_refresh()
