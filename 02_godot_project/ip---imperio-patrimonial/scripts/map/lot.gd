extends StaticBody3D

var grid_x: int = 0
var grid_z: int = 0
var lot_id: String = ""
var price: float = 50000.0
var status: String = "available"

var mesh_instance: MeshInstance3D
var available_material: StandardMaterial3D
var selected_material: StandardMaterial3D
var owned_material: StandardMaterial3D

func setup(
	p_grid_x: int,
	p_grid_z: int,
	p_lot_size: float,
	p_available_material: StandardMaterial3D,
	p_selected_material: StandardMaterial3D,
	p_owned_material: StandardMaterial3D
) -> void:
	grid_x = p_grid_x
	grid_z = p_grid_z
	lot_id = "Lot_%02d_%02d" % [grid_x, grid_z]
	name = lot_id

	available_material = p_available_material
	selected_material = p_selected_material
	owned_material = p_owned_material

	price = 50000.0 + float(grid_x + grid_z) * 2500.0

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

func get_summary() -> String:
	return "%s | Preço: R$ %.2f | Status: %s" % [lot_id, price, status]
