extends PanelContainer

@onready var cash_label: Label = %CashLabel
@onready var lot_name_label: Label = %LotNameLabel
@onready var price_label: Label = %PriceLabel
@onready var status_label: Label = %StatusLabel
@onready var building_label: Label = %BuildingLabel
@onready var income_label: Label = %IncomeLabel
@onready var buy_button: Button = %BuyButton
@onready var build_button: Button = %BuildButton
@onready var build_type_option: OptionButton = %BuildTypeOption

var selected_lot: Node = null
var selected_building_type: String = ""

func _ready() -> void:
	visible = false
	buy_button.pressed.connect(_on_buy_button_pressed)
	build_button.pressed.connect(_on_build_button_pressed)
	build_type_option.item_selected.connect(_on_build_type_selected)
	_populate_building_types()

func show_lot(lot: Node) -> void:
	selected_lot = lot
	visible = true
	_refresh()

func _populate_building_types() -> void:
	build_type_option.clear()
	var building_ids: PackedStringArray = GameState.get_all_building_ids()

	for building_id in building_ids:
		var building_name: String = GameState.get_building_name(building_id)
		var building_data: Dictionary = GameState.get_building_data(building_id)
		var cost: float = building_data.get("cost", 0.0)
		var display_text: String = "%s (R$ %.2f)" % [building_name, cost]

		build_type_option.add_item(display_text, hash(building_id))

	if build_type_option.item_count > 0:
		selected_building_type = GameState.get_all_building_ids()[0]
		build_type_option.select(0)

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
		build_type_option.disabled = true
		return

	var lot_id: String = str(selected_lot.get("lot_id"))
	var price: float = float(selected_lot.get("price"))
	var upt_capacity: int = int(selected_lot.get("upt_capacity"))
	var upt_occupied: int = int(selected_lot.get("upt_occupied"))
	var status: String = str(selected_lot.get("status"))
	var building_text: String = "Nenhuma"

	if selected_lot.has_method("get_building_text"):
		building_text = selected_lot.get_building_text()

	lot_name_label.text = "Lote: %s" % lot_id
	price_label.text = "Preço: R$ %.2f | UPT: %d/%d" % [price, upt_occupied, upt_capacity]
	status_label.text = "Status: %s" % _translate_status(status)
	building_label.text = "Construção: %s" % building_text

	var can_build_lot: bool = false

	if selected_lot.has_method("can_build"):
		can_build_lot = bool(selected_lot.can_build())

	build_type_option.disabled = not can_build_lot

	var building_data: Dictionary = GameState.get_building_data(selected_building_type)
	var building_cost: float = building_data.get("cost", 0.0)
	var building_upt_cost: int = int(building_data.get("upt_cost", 0))
	var revenue: float = building_data.get("monthly_revenue", 0.0)
	var monthly_cost: float = building_data.get("monthly_cost", 0.0)
	var income: float = building_data.get("monthly_income", 0.0)
	var building_name: String = building_data.get("name", "Desconhecido")

	income_label.text = "Receita: R$ %.2f | Custo: R$ %.2f | Líquido: R$ %.2f/mês" % [
		revenue,
		monthly_cost,
		income
	]
	build_button.text = "Construir %s - R$ %.2f" % [building_name, building_cost]
	if building_upt_cost > upt_capacity:
		build_button.text = "%s exige %d UPT" % [building_name, building_upt_cost]

	build_button.disabled = not can_build_lot or not GameState.can_afford(building_cost) or building_upt_cost > upt_capacity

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

	var price: float = float(selected_lot.get("price"))

	if not GameState.can_afford(price):
		print("Compra recusada: saldo insuficiente. Caixa atual: %s" % GameState.get_cash_text())
		_refresh()
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var paid: bool = GameState.spend_cash(price, "Compra do terreno %s" % lot_id, "land_purchase", "land", lot_id)

	if not paid:
		print("Compra recusada: falha ao descontar caixa.")
		_refresh()
		return

	if selected_lot.has_method("mark_owned"):
		selected_lot.mark_owned()

	GameState.add_player_asset({
		"id": str(selected_lot.get("lot_id")),
		"type": "land",
		"market_value": price,
		"monthly_revenue": 0.0,
		"monthly_cost": 0.0
	})

	print("Terreno comprado: " + selected_lot.get_summary())
	print("Caixa restante: %s" % GameState.get_cash_text())
	print("Patrimônio líquido: %s" % GameState.get_net_worth_text())

	_refresh()

func _on_build_button_pressed() -> void:
	if selected_lot == null:
		return

	if not selected_lot.has_method("can_build_type") or not selected_lot.can_build_type(selected_building_type):
		print("Construção bloqueada: lote indisponível para construir.")
		_refresh()
		return

	var building_data: Dictionary = GameState.get_building_data(selected_building_type)
	var cost: float = building_data.get("cost", 0.0)
	var market_value: float = building_data.get("market_value", cost)
	var income: float = building_data.get("monthly_income", 0.0)
	var building_name: String = building_data.get("name", "Desconhecido")

	if not GameState.can_afford(cost):
		print("Construção recusada: saldo insuficiente. Caixa atual: %s" % GameState.get_cash_text())
		_refresh()
		return

	var lot_id := str(selected_lot.get("lot_id"))
	var asset_id := "%s_%s" % [lot_id, selected_building_type]

	if not GameState.spend_cash(cost, "Construção %s em %s" % [building_name, lot_id], "construction", "construction", asset_id):
		print("Construção recusada: falha ao descontar caixa.")
		_refresh()
		return

	if selected_lot.has_method("build"):
		selected_lot.build(selected_building_type)

	GameState.add_player_asset({
		"id": asset_id,
		"type": "building",
		"building_type": selected_building_type,
		"landplot_id": selected_lot.get("lot_id"),
		"market_value": market_value,
		"monthly_revenue": float(building_data.get("monthly_revenue", 0.0)),
		"monthly_cost": float(building_data.get("monthly_cost", 0.0)),
		"monthly_income": income
	})

	print("Construção concluída em %s: %s" % [selected_lot.get("lot_id"), building_name])
	print("Custo da construção: R$ %.2f" % cost)
	print("Valor de mercado estimado: R$ %.2f" % market_value)
	print("Nova renda mensal: %s" % GameState.get_monthly_income_text())

	_refresh()

func _on_build_type_selected(index: int) -> void:
	var building_ids: PackedStringArray = GameState.get_all_building_ids()

	if index >= 0 and index < building_ids.size():
		selected_building_type = building_ids[index]
		_refresh()
