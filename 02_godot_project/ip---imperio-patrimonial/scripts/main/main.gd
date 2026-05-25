extends Node3D

const MapGenerator := preload("res://scripts/map/map_generator.gd")

func _ready() -> void:
	print("IP — Império Patrimonial iniciado.")
	print("Data inicial: " + GameState.get_game_date_text())
	print("Caixa inicial do jogador: R$ %.2f" % GameState.player_cash)

	_setup_world()

func _setup_world() -> void:
	var map := MapGenerator.new()
	map.name = "Map"
	add_child(map)

	var light := DirectionalLight3D.new()
	light.name = "Sun_Light"
	light.rotation_degrees = Vector3(-55.0, 35.0, 0.0)
	light.light_energy = 2.5
	add_child(light)

	var camera := Camera3D.new()
	camera.name = "Main_Camera"
	camera.position = Vector3(22.0, 24.0, 22.0)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3.ZERO, Vector3.UP)
