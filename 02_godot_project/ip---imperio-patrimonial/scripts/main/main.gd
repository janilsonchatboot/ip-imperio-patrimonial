extends Node3D

const MapGenerator := preload("res://scripts/map/map_generator.gd")
const MainHUDScene := preload("res://scenes/ui/MainHUD.tscn")
const LotInfoPanelScene := preload("res://scenes/ui/LotInfoPanel.tscn")

var map: Node3D
var camera: Camera3D
var main_hud: Control
var lot_info_panel: Control

func _ready() -> void:
	print("IP — Império Patrimonial iniciado.")
	print("Data inicial: " + GameState.get_game_date_text())
	print("Caixa inicial do jogador: R$ %.2f" % GameState.player_cash)

	_setup_world()

func _setup_world() -> void:
	_setup_ui()

	map = MapGenerator.new()
	map.name = "Map"
	map.lot_selected.connect(_on_lot_selected)
	add_child(map)

	var light := DirectionalLight3D.new()
	light.name = "Sun_Light"
	light.rotation_degrees = Vector3(-55.0, 35.0, 0.0)
	light.light_energy = 2.5
	add_child(light)

	camera = Camera3D.new()
	camera.name = "Main_Camera"
	camera.position = Vector3(22.0, 24.0, 22.0)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3.ZERO, Vector3.UP)

func _setup_ui() -> void:
	var ui_layer := get_node_or_null("UI") as CanvasLayer

	if ui_layer == null:
		ui_layer = CanvasLayer.new()
		ui_layer.name = "UI"
		add_child(ui_layer)

	main_hud = MainHUDScene.instantiate()
	ui_layer.add_child(main_hud)

	lot_info_panel = LotInfoPanelScene.instantiate()
	ui_layer.add_child(lot_info_panel)

func _on_lot_selected(lot: Node) -> void:
	if lot_info_panel != null and lot_info_panel.has_method("show_lot"):
		lot_info_panel.show_lot(lot)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_try_select_lot(event.position)

func _try_select_lot(mouse_position: Vector2) -> void:
	if camera == null:
		return

	var ray_origin := camera.project_ray_origin(mouse_position)
	var ray_direction := camera.project_ray_normal(mouse_position)
	var ray_end := ray_origin + ray_direction * 1000.0

	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	var result := space_state.intersect_ray(query)

	if result.is_empty():
		return

	var collider = result.get("collider")

	if collider != null and collider.has_method("get_summary"):
		if map != null and map.has_method("select_lot"):
			map.select_lot(collider)
