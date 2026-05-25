extends Node3D

@export var grid_width: int = 8
@export var grid_depth: int = 8
@export var lot_size: float = 4.0
@export var lot_gap: float = 0.35

var ground_material: StandardMaterial3D
var lot_available_material: StandardMaterial3D
var lot_highlight_material: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	_create_ground()
	_create_lots()
	print("Mapa base criado: %dx%d lotes." % [grid_width, grid_depth])

func _create_materials() -> void:
	ground_material = _make_material(Color(0.10, 0.10, 0.10, 1.0))
	lot_available_material = _make_material(Color(0.18, 0.48, 0.23, 1.0))
	lot_highlight_material = _make_material(Color(0.75, 0.62, 0.18, 1.0))

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material

func _create_ground() -> void:
	var total_width := grid_width * (lot_size + lot_gap) + 4.0
	var total_depth := grid_depth * (lot_size + lot_gap) + 4.0

	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(total_width, 0.10, total_depth)

	var ground := MeshInstance3D.new()
	ground.name = "Ground_Base"
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.08, 0)
	ground.material_override = ground_material

	add_child(ground)

func _create_lots() -> void:
	var offset_x := (grid_width - 1) * (lot_size + lot_gap) / 2.0
	var offset_z := (grid_depth - 1) * (lot_size + lot_gap) / 2.0

	for x in range(grid_width):
		for z in range(grid_depth):
			var lot_mesh := BoxMesh.new()
			lot_mesh.size = Vector3(lot_size, 0.18, lot_size)

			var lot := MeshInstance3D.new()
			lot.name = "Lot_%02d_%02d" % [x, z]
			lot.mesh = lot_mesh
			lot.position = Vector3(
				x * (lot_size + lot_gap) - offset_x,
				0.05,
				z * (lot_size + lot_gap) - offset_z
			)

			if x == 0 and z == 0:
				lot.material_override = lot_highlight_material
			else:
				lot.material_override = lot_available_material

			add_child(lot)
