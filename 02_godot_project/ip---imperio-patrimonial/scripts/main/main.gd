extends Node3D

const MapGenerator := preload("res://scripts/map/map_generator.gd")

var map: Node3D
var camera: Camera3D

func _ready() -> void:
	print("IP — Império Patrimonial iniciado.")
	print("Data inicial: " + GameState.get_game_date_text())
	print("Caixa inicial do jogador: R$ %.2f" % GameState.player_cash)

	_setup_world()

func _setup_world() -> void:
	map = MapGenerator.new()
	map.name = "Map"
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
