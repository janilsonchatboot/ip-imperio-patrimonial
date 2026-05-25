extends PanelContainer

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

	var lot_id := "Lote desconhecido"
	var price := 0.0
	var status := "indefinido"

	if lot.get("lot_id") != null:
		lot_id = str(lot.get("lot_id"))

	if lot.get("price") != null:
		price = float(lot.get("price"))

	if lot.get("status") != null:
		status = str(lot.get("status"))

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

	print("Comprar terreno solicitado: " + selected_lot.get_summary())
