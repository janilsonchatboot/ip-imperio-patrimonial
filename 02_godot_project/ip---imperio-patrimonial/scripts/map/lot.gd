extends StaticBody3D

var grid_x: int = 0
var grid_z: int = 0
var lot_id: String = ""
var price: float = 50000.0
var status: String = "available"
var lot_type_id: String = "lot_small"
var upt_capacity: int = 2
var upt_occupied: int = 0

var building_type: String = ""
var building_cost: float = 10000.0
var building_market_value: float = 0.0
var monthly_revenue: float = 0.0
var monthly_cost: float = 0.0
var monthly_income: float = 1200.0

var mesh_instance: MeshInstance3D
var building_instance: MeshInstance3D

var available_material: StandardMaterial3D
var selected_material: StandardMaterial3D
var owned_material: StandardMaterial3D
var building_material: StandardMaterial3D

func setup(
	p_grid_x: int,
	p_grid_z: int,
	p_lot_size: float,
	p_available_material: StandardMaterial3D,
	p_selected_material: StandardMaterial3D,
	p_owned_material: StandardMaterial3D,
	p_building_material: StandardMaterial3D
) -> void:
	grid_x = p_grid_x
	grid_z = p_grid_z
	lot_id = "Lot_%02d_%02d" % [grid_x, grid_z]
	name = lot_id

	available_material = p_available_material
	selected_material = p_selected_material
	owned_material = p_owned_material
	building_material = p_building_material

	price = 50000.0 + float(grid_x + grid_z) * 2500.0
	_apply_lot_upt_type()

	var lot_mesh := BoxMesh.new()
	lot_mesh.size = Vector3(p_lot_size, 0.18, p_lot_size)

	mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "Visual"
	mesh_instance.mesh = lot_mesh
	mesh_instance.material_override = available_material
	add_child(mesh_instance)

	var shape := BoxShape3D.new()
	shape.size = Vector3(p_lot_size, 0.25, p_lot_size)

	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	collision.shape = shape
	add_child(collision)

func set_selected(is_selected: bool) -> void:
	if mesh_instance == null:
		return

	if is_selected:
		mesh_instance.material_override = selected_material
		return

	if status == "owned":
		mesh_instance.material_override = owned_material
	else:
		mesh_instance.material_override = available_material

func mark_owned() -> void:
	status = "owned"

	if mesh_instance != null:
		mesh_instance.material_override = owned_material

func is_available() -> bool:
	return status == "available"

func can_build() -> bool:
	return status == "owned" and building_type == ""

func can_build_type(building_id: String) -> bool:
	return can_build() and GameState.can_build_on_lot(building_id, upt_capacity)

func build(building_id: String) -> bool:
	if not can_build_type(building_id):
		return false

	var building_data: Dictionary = GameState.get_building_data(building_id)

	if building_data.is_empty():
		push_error("Tipo de construção desconhecido: %s" % building_id)
		return false

	building_type = building_id
	building_cost = building_data.get("cost", 0.0)
	building_market_value = building_data.get("market_value", 0.0)
	monthly_revenue = building_data.get("monthly_revenue", 0.0)
	monthly_cost = building_data.get("monthly_cost", 0.0)
	monthly_income = building_data.get("monthly_income", 0.0)
	upt_occupied = int(building_data.get("upt_cost", 0))

	_create_building_visual(building_data)
	return true

func build_simple_house() -> void:
	build("casa_simples")

func _create_building_visual(building_data: Dictionary = {}) -> void:
	var height: float = building_data.get("height", 1.4)
	var name_suffix: String = building_data.get("name", building_type).replace(" ", "_")

	var building_mesh := BoxMesh.new()
	building_mesh.size = Vector3(1.8, height, 1.8)

	building_instance = MeshInstance3D.new()
	building_instance.name = "Building_%s" % name_suffix
	building_instance.mesh = building_mesh
	building_instance.position = Vector3(0.0, height / 2.0, 0.0)

	var building_mat: StandardMaterial3D = building_material.duplicate()

	var color_offset: float = building_data.get("color_offset", 0.0)
	if color_offset != 0.0:
		var base_color: Color = building_mat.albedo_color
		building_mat.albedo_color = Color(
			clamp(base_color.r + color_offset, 0.0, 1.0),
			clamp(base_color.g - color_offset * 0.3, 0.0, 1.0),
			clamp(base_color.b - color_offset * 0.3, 0.0, 1.0),
			1.0
		)

	building_instance.material_override = building_mat
	add_child(building_instance)

func get_summary() -> String:
	return "%s | Preço: R$ %.2f | UPT: %d/%d | Status: %s | Construção: %s" % [
		lot_id,
		price,
		upt_occupied,
		upt_capacity,
		status,
		get_building_text()
	]

func get_building_text() -> String:
	if building_type == "":
		return "Nenhuma"

	return GameState.get_building_name(building_type)

func _apply_lot_upt_type() -> void:
	var lot_data := GameState.get_upt_lot_data(lot_type_id)
	if lot_data.is_empty():
		return

	upt_capacity = int(lot_data.get("upt_value", upt_capacity))
