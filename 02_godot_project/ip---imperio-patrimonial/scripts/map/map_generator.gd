extends Node3D

signal lot_selected(lot: Node)

const Lot := preload("res://scripts/map/lot.gd")

@export var grid_width: int = 8
@export var grid_depth: int = 8
@export var lot_size: float = 4.0
@export var lot_gap: float = 0.35

var ground_material: StandardMaterial3D
var lot_available_material: StandardMaterial3D
var lot_selected_material: StandardMaterial3D
var lot_owned_material: StandardMaterial3D
var building_material: StandardMaterial3D

var selected_lot: StaticBody3D = null

func _ready() -> void:
	_create_materials()
	_create_ground()
	_create_lots()
	EventBus.subscribe("game_loaded", _on_game_loaded)
	EventBus.subscribe("construction_progress_updated", _on_construction_progress_updated)
	print("Mapa base criado: %dx%d lotes." % [grid_width, grid_depth])

func _create_materials() -> void:
	ground_material = _make_material(Color(0.10, 0.10, 0.10, 1.0))
	lot_available_material = _make_material(Color(0.18, 0.48, 0.23, 1.0))
	lot_selected_material = _make_material(Color(0.95, 0.78, 0.20, 1.0))
	lot_owned_material = _make_material(Color(0.20, 0.35, 0.95, 1.0))
	building_material = _make_material(Color(0.80, 0.80, 0.82, 1.0))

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
			var lot := Lot.new()
			lot.setup(
				x,
				z,
				lot_size,
				lot_available_material,
				lot_selected_material,
				lot_owned_material,
				building_material
			)

			lot.position = Vector3(
				x * (lot_size + lot_gap) - offset_x,
				0.05,
				z * (lot_size + lot_gap) - offset_z
			)

			add_child(lot)

			if x == 0 and z == 0:
				select_lot(lot)

func select_lot(lot: StaticBody3D) -> void:
	if selected_lot != null and selected_lot.has_method("set_selected"):
		selected_lot.set_selected(false)

	selected_lot = lot

	if selected_lot != null and selected_lot.has_method("set_selected"):
		selected_lot.set_selected(true)

	if selected_lot != null and selected_lot.has_method("get_summary"):
		print("Lote selecionado: " + selected_lot.get_summary())

	lot_selected.emit(selected_lot)

func _on_game_loaded(_state: Dictionary) -> void:
	_refresh_lots_from_state()

func _on_construction_progress_updated(_data: Dictionary) -> void:
	_refresh_lots_from_state()

func _refresh_lots_from_state() -> void:
	for child in get_children():
		if child.has_method("apply_lot_state") and child.has_method("persist_state"):
			var lot_state: Dictionary = GameState.get_lot_state(str(child.get("lot_id")))
			if not lot_state.is_empty():
				child.apply_lot_state(lot_state)
				if child.has_method("refresh_visual_from_state"):
					child.refresh_visual_from_state(child == selected_lot)
				else:
					child.set_selected(child == selected_lot)
