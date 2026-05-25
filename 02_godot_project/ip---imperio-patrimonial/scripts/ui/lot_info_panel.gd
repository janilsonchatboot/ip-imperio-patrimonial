extends PanelContainer

@onready var cash_label: Label = %CashLabel
@onready var lot_name_label: Label = %LotNameLabel
@onready var price_label: Label = %PriceLabel
@onready var status_label: Label = %StatusLabel
@onready var buy_button: Button = %BuyButton

var selected_lot: Node = null

func _ready() -> void:
	visible = false
	buy_button.pressed.connect(_on_buy_button_pressed)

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
		buy_button.disabled = true
		return

	var lot_id := "Lote desconhecido"
	var price := 0.0
	var status := "indefinido"

	if selected_lot.get("lot_id") != null:
		lot_id = str(selected_lot.get("lot_id"))

	if selected_lot.get("price") != null:
		price = float(selected_lot.get("price"))

	if selected_lot.get("status") != null:
		status = str(selected_lot.get("status"))

	lot_name_label.text = "Lote: %s" % lot_id
	price_label.text = "Preço: R$ %.2f" % price
	status_label.text = "Status: %s" % _translate_status(status)

	buy_button.disabled = status != "available"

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

	var price := float(selected_lot.get("price"))

	if not GameState.can_afford(price):
		print("Compra recusada: saldo insuficiente. Caixa atual: %s" % GameState.get_cash_text())
		_refresh()
		return

	var paid := GameState.spend_cash(price)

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
