extends Node3D

const MapGenerator := preload("res://scripts/map/map_generator.gd")

# ─── Novo layout UI (22A.1.5) ─────────────────────────────
const TopBarScene: PackedScene = preload("res://scenes/ui/layout/top_bar.tscn")
const LeftDockScene: PackedScene = preload("res://scenes/ui/layout/left_dock.tscn")
const RightDockScene: PackedScene = preload("res://scenes/ui/layout/right_dock.tscn")
const BottomStatusBarScene: PackedScene = preload("res://scenes/ui/layout/bottom_status_bar.tscn")
const MapModeSelectorScene: PackedScene = preload("res://scenes/ui/layout/map_mode_selector.tscn")
const ToastLayerScene: PackedScene = preload("res://scenes/ui/layout/toast_layer.tscn")
const ModalLayerScene: PackedScene = preload("res://scenes/ui/layout/modal_layer.tscn")
const GovernanceDetailDialog := preload("res://scripts/ui/governance_detail_dialog.gd")
const StrategicLandmarkDetailDialog := preload("res://scripts/ui/strategic_landmark_detail_dialog.gd")

const STARTUP_LOADING_IMAGE_PATHS: Array[String] = [
	"res://resources/images/startup_city_333.png",
	"res://resources/images/startup_city_111.png"
]

var map: Node3D
var camera: Camera3D
var map_mode_selector: Control = null
var map_controls_hint: Label = null
var selected_lot: Node = null
var governance_detail_dialog: Window = null
var strategic_landmark_detail_dialog: Window = null
var startup_loading_layer: CanvasLayer = null

var camera_focus: Vector3 = Vector3.ZERO
var camera_distance: float = 56.0
var camera_yaw: float = deg_to_rad(45.0)
var camera_pitch: float = deg_to_rad(-36.0)
var camera_min_distance: float = 1.8
var camera_max_distance: float = 92.0
var camera_pan_speed: float = 0.045
var camera_keyboard_pan_speed: float = 11.0
var camera_rotate_speed: float = 0.008
var camera_zoom_step: float = 3.0
var camera_focus_bounds: float = 48.0
var camera_navigation_mode: String = "strategic"
var _is_panning_map: bool = false
var _is_rotating_map: bool = false
var _startup_bootstrap_complete: bool = false

const MAP_CONTROLS_HINT_TEXT := "Mover: botão do meio ou WASD  •  Zoom: roda do mouse  •  Girar: botão direito ou Q/E  •  F: focar lote  •  Home: centro"
const STRATEGIC_CAMERA_PITCH := -36.0
const NEIGHBORHOOD_CAMERA_PITCH := -25.0
const STREET_CAMERA_PITCH := -14.0
const NEIGHBORHOOD_INSPECTION_DISTANCE := 16.0
const STREET_INSPECTION_DISTANCE := 5.5
const STREET_MODE_DISTANCE := 7.0
const NEIGHBORHOOD_MODE_DISTANCE := 20.0

func _ready() -> void:
	print("IP — Império Patrimonial iniciado.")
	print("Data inicial: " + GameState.get_game_date_text())
	print("Caixa inicial do jogador: %s" % GameState.get_cash_text())

	EventBus.subscribe("region_navigation_requested", _on_region_navigation_requested)
	_show_startup_loading_screen()
	call_deferred("_start_runtime_bootstrap")

func _start_runtime_bootstrap() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_setup_new_ui()
	_setup_world()
	if UIManager != null:
		UIManager.open_left_panel("dashboard")
	await _wait_for_map_visual_bootstrap()
	_hide_startup_loading_screen()
	_startup_bootstrap_complete = true

func _exit_tree() -> void:
	EventBus.unsubscribe("region_navigation_requested", _on_region_navigation_requested)

func is_startup_bootstrap_complete() -> bool:
	return _startup_bootstrap_complete

func _show_startup_loading_screen() -> void:
	if startup_loading_layer != null and is_instance_valid(startup_loading_layer):
		return
	startup_loading_layer = CanvasLayer.new()
	startup_loading_layer.name = "StartupLoadingLayer"
	startup_loading_layer.layer = 100
	add_child(startup_loading_layer)

	var overlay := Control.new()
	overlay.name = "StartupLoadingOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	startup_loading_layer.add_child(overlay)

	var background := ColorRect.new()
	background.name = "Background"
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.04, 0.04, 0.035, 1.0)
	overlay.add_child(background)

	var texture := _load_startup_loading_texture()
	if texture == null:
		return

	var image_rect := TextureRect.new()
	image_rect.name = "CityPreview"
	image_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	image_rect.texture = texture
	image_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	overlay.add_child(image_rect)

	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.0, 0.0, 0.0, 0.18)
	overlay.add_child(shade)

func _load_startup_loading_texture() -> Texture2D:
	for path in STARTUP_LOADING_IMAGE_PATHS:
		var texture := ResourceLoader.load(path, "Texture2D") as Texture2D
		if texture != null:
			return texture
	return null

func _wait_for_map_visual_bootstrap() -> void:
	if map == null or not is_instance_valid(map):
		return
	if map.has_method("is_visual_bootstrap_complete") and bool(map.call("is_visual_bootstrap_complete")):
		return
	if map.has_signal("visual_bootstrap_completed"):
		await map.visual_bootstrap_completed

func _hide_startup_loading_screen() -> void:
	if startup_loading_layer == null or not is_instance_valid(startup_loading_layer):
		return
	startup_loading_layer.queue_free()
	startup_loading_layer = null

func _setup_world() -> void:
	_setup_environment()

	map = MapGenerator.new()
	map.name = "Map"
	map.lot_selected.connect(_on_lot_selected)
	add_child(map)
	if map_mode_selector != null and map_mode_selector.has_method("set_map"):
		map_mode_selector.call("set_map", map)

	var light := DirectionalLight3D.new()
	light.name = "Sun_Light"
	light.rotation_degrees = Vector3(-48.0, 35.0, 0.0)
	light.light_energy = 3.2
	add_child(light)

	camera = Camera3D.new()
	camera.name = "Main_Camera"
	camera.current = true
	camera.near = 0.05
	add_child(camera)
	_focus_initial_playable_region()
	_update_camera_transform()

func _setup_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.18, 0.18, 0.17)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.60, 0.55)
	environment.ambient_light_energy = 0.72

	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	world_environment.environment = environment
	add_child(world_environment)

# ─── Novo Layout UI (22A.1.5) ──────────────────────────────

func _setup_new_ui() -> void:
	var new_ui := CanvasLayer.new()
	new_ui.name = "NewUI"
	new_ui.layer = 5
	add_child(new_ui)

	# TopBar
	var top_bar: Control = TopBarScene.instantiate()
	new_ui.add_child(top_bar)

	# LeftDock
	var left_dock: Control = LeftDockScene.instantiate()
	new_ui.add_child(left_dock)

	# RightDock
	var right_dock: Control = RightDockScene.instantiate()
	new_ui.add_child(right_dock)

	# BottomStatusBar
	var bottom_bar: Control = BottomStatusBarScene.instantiate()
	new_ui.add_child(bottom_bar)

	# Dica discreta dos controles do mapa, acima da barra inferior e sem capturar o mouse.
	map_controls_hint = _create_map_controls_hint()
	new_ui.add_child(map_controls_hint)

	# MapModeSelector
	map_mode_selector = MapModeSelectorScene.instantiate()
	new_ui.add_child(map_mode_selector)

	# ToastLayer
	var toast_layer: CanvasLayer = ToastLayerScene.instantiate()
	add_child(toast_layer)

	# ModalLayer
	var modal_layer: CanvasLayer = ModalLayerScene.instantiate()
	add_child(modal_layer)

	# Conecta via UIManager
	if UIManager.has_method("set_layout_references"):
		UIManager.set_layout_references(
			top_bar,
			left_dock,
			right_dock,
			bottom_bar,
			toast_layer,
			modal_layer
		)
		print("UIManager: layout references set.")

static func get_map_controls_hint_text() -> String:
	return MAP_CONTROLS_HINT_TEXT

func _create_map_controls_hint() -> Label:
	var hint := Label.new()
	hint.name = "MapControlsHint"
	hint.text = MAP_CONTROLS_HINT_TEXT
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.clip_text = true
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -440.0
	hint.offset_right = 440.0
	hint.offset_top = -58.0
	hint.offset_bottom = -34.0
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.82, 0.80, 0.72, 0.92))
	var hint_background := StyleBoxFlat.new()
	hint_background.bg_color = Color(0.05, 0.05, 0.06, 0.55)
	hint_background.corner_radius_top_left = 6
	hint_background.corner_radius_top_right = 6
	hint_background.corner_radius_bottom_left = 6
	hint_background.corner_radius_bottom_right = 6
	hint_background.content_margin_left = 10.0
	hint_background.content_margin_right = 10.0
	hint.add_theme_stylebox_override("normal", hint_background)
	return hint

func _on_lot_selected(lot: Node) -> void:
	selected_lot = lot
	if UIManager != null and UIManager.has_method("open_lot_panel"):
		UIManager.open_lot_panel(lot)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if _is_mouse_event_over_ui(event):
			return
		_handle_mouse_button_navigation(event)
	elif event is InputEventMouseMotion:
		if _is_mouse_event_over_ui(event):
			return
		_handle_mouse_motion_navigation(event)
	elif event is InputEventKey and event.pressed and not event.echo:
		_handle_key_navigation(event)

func _process(delta: float) -> void:
	if camera == null:
		return
	var movement := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		movement.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		movement.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		movement.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		movement.x += 1.0
	if movement.length() > 0.0:
		_move_camera_local(movement.normalized() * camera_keyboard_pan_speed * delta)

	if Input.is_key_pressed(KEY_Q):
		rotate_map_navigation(-camera_rotate_speed * 80.0 * delta)
	if Input.is_key_pressed(KEY_E):
		rotate_map_navigation(camera_rotate_speed * 80.0 * delta)

func _handle_mouse_button_navigation(event: InputEventMouseButton) -> void:
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if event.pressed:
				_try_select_lot(event.position)
		MOUSE_BUTTON_MIDDLE:
			_is_panning_map = event.pressed
		MOUSE_BUTTON_RIGHT:
			_is_rotating_map = event.pressed
		MOUSE_BUTTON_WHEEL_UP:
			if event.pressed:
				zoom_map_navigation(-camera_zoom_step)
		MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				zoom_map_navigation(camera_zoom_step)

func _handle_mouse_motion_navigation(event: InputEventMouseMotion) -> void:
	if _is_panning_map:
		pan_map_navigation(event.relative)
	elif _is_rotating_map:
		rotate_map_navigation(-event.relative.x * camera_rotate_speed)

func _is_mouse_event_over_ui(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return is_screen_point_over_ui((event as InputEventMouseButton).position)
	if event is InputEventMouseMotion:
		return is_screen_point_over_ui((event as InputEventMouseMotion).position)
	return false

func is_screen_point_over_ui(screen_point: Vector2) -> bool:
	var viewport: Viewport = get_viewport()
	if viewport == null:
		return false
	var hovered_control: Control = viewport.gui_get_hovered_control()
	if hovered_control == null:
		return false
	return _is_visible_ui_control_at_point(hovered_control, screen_point)

func _is_visible_ui_control_at_point(control: Control, screen_point: Vector2) -> bool:
	var current: Node = control
	while current != null:
		if current is Control:
			var current_control := current as Control
			if not current_control.visible:
				return false
			if current_control.get_global_rect().has_point(screen_point):
				return true
		current = current.get_parent()
	return false

func _handle_key_navigation(event: InputEventKey) -> void:
	match event.keycode:
		KEY_HOME:
			focus_map_on_world_origin()
		KEY_F:
			focus_map_on_selected_lot()
		KEY_I:
			enter_selected_lot_inspection()
		KEY_EQUAL, KEY_PLUS:
			zoom_map_navigation(-camera_zoom_step)
		KEY_MINUS:
			zoom_map_navigation(camera_zoom_step)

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

	if collider != null and collider.has_meta("governance_landmark"):
		_show_governance_landmark_details(collider.get_meta("governance_context", {}))
		return

	if collider != null and collider.has_meta("strategic_landmark"):
		_show_strategic_landmark_details(collider.get_meta("landmark_context", {}))
		return

	if collider != null and collider.has_method("get_summary"):
		if map != null and map.has_method("select_lot"):
			map.select_lot(collider)

func _show_governance_landmark_details(context: Dictionary) -> void:
	if UIManager != null:
		UIManager.open_right_panel("governance", context)
	if governance_detail_dialog == null or not is_instance_valid(governance_detail_dialog):
		governance_detail_dialog = GovernanceDetailDialog.new()
		add_child(governance_detail_dialog)
	governance_detail_dialog.call("show_governance", context)

func _show_strategic_landmark_details(context: Dictionary) -> void:
	if strategic_landmark_detail_dialog == null or not is_instance_valid(strategic_landmark_detail_dialog):
		strategic_landmark_detail_dialog = StrategicLandmarkDetailDialog.new()
		add_child(strategic_landmark_detail_dialog)
	strategic_landmark_detail_dialog.call("show_landmark", context)

func pan_map_navigation(screen_delta: Vector2) -> void:
	var scaled_delta: Vector2 = Vector2(screen_delta.x, screen_delta.y) * _get_pan_speed_scale()
	_move_camera_local(scaled_delta)

func rotate_map_navigation(yaw_delta: float) -> void:
	camera_yaw += yaw_delta
	_update_camera_transform()

func zoom_map_navigation(distance_delta: float) -> void:
	camera_distance = clampf(camera_distance + distance_delta, camera_min_distance, camera_max_distance)
	_update_camera_navigation_mode_from_distance()
	_update_camera_transform()

func focus_map_on_selected_lot() -> void:
	if selected_lot == null or not is_instance_valid(selected_lot):
		return
	camera_focus = selected_lot.global_position
	camera_focus.y = 0.0
	camera_distance = STREET_INSPECTION_DISTANCE
	camera_navigation_mode = "street_inspection"
	_clamp_camera_focus()
	_update_camera_transform()

func enter_selected_lot_inspection() -> bool:
	if selected_lot == null or not is_instance_valid(selected_lot):
		return false
	focus_map_on_selected_lot()
	return true

func focus_map_on_world_origin() -> void:
	camera_focus = Vector3.ZERO
	camera_distance = 28.0
	camera_navigation_mode = "strategic"
	_update_camera_transform()

func _focus_initial_playable_region() -> void:
	if map == null:
		return
	var initial_region_id: String = GameState.get_initial_map_neighborhood_id()
	if initial_region_id.is_empty():
		return
	if map.has_method("set_focused_region"):
		map.call("set_focused_region", initial_region_id)
	if map.has_method("has_region") and bool(map.call("has_region", initial_region_id)):
		camera_focus = map.call("get_region_center", initial_region_id)
	camera_distance = clampf(22.0, camera_min_distance, camera_max_distance)
	_update_camera_navigation_mode_from_distance()
	_clamp_camera_focus()

func focus_map_on_region(region_id: String) -> bool:
	if map == null or region_id.is_empty():
		return false
	if not map.has_method("has_region") or not bool(map.call("has_region", region_id)):
		return false
	if map.has_method("set_focused_region"):
		map.call("set_focused_region", region_id)
	if map.has_method("set_visual_mode"):
		map.call("set_visual_mode", "region")
	camera_focus = map.call("get_region_center", region_id)
	camera_distance = NEIGHBORHOOD_INSPECTION_DISTANCE
	camera_navigation_mode = "neighborhood_inspection"
	_clamp_camera_focus()
	_update_camera_transform()
	return true

func get_map_navigation_state() -> Dictionary:
	return {
		"focus": camera_focus,
		"distance": camera_distance,
		"yaw": camera_yaw,
		"pitch": camera_pitch,
		"mode": camera_navigation_mode
	}

func _get_pan_speed_scale() -> float:
	var distance_factor: float = max(camera_distance / 30.0, 0.20)
	match camera_navigation_mode:
		"street_inspection":
			return camera_pan_speed * max(distance_factor * 0.45, 0.08)
		"neighborhood_inspection":
			return camera_pan_speed * max(distance_factor * 0.75, 0.18)
	return camera_pan_speed * max(distance_factor, 0.35)

func _move_camera_local(delta: Vector2) -> void:
	var right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw)).normalized()
	var forward := Vector3(sin(camera_yaw), 0.0, cos(camera_yaw)).normalized()
	camera_focus += right * delta.x + forward * delta.y
	_clamp_camera_focus()
	_update_camera_transform()

func _clamp_camera_focus() -> void:
	camera_focus.x = clampf(camera_focus.x, -camera_focus_bounds, camera_focus_bounds)
	camera_focus.z = clampf(camera_focus.z, -camera_focus_bounds, camera_focus_bounds)
	camera_focus.y = 0.0

func _update_camera_transform() -> void:
	if camera == null:
		return
	_apply_camera_navigation_mode()
	if map != null and map.has_method("set_camera_distance"):
		map.call("set_camera_distance", camera_distance)
	var horizontal_distance := cos(abs(camera_pitch)) * camera_distance
	var height := sin(abs(camera_pitch)) * camera_distance
	var offset := Vector3(
		sin(camera_yaw) * horizontal_distance,
		height,
		cos(camera_yaw) * horizontal_distance
	)
	camera.position = camera_focus + offset
	camera.look_at(camera_focus, Vector3.UP)

func _update_camera_navigation_mode_from_distance() -> void:
	if camera_distance <= STREET_MODE_DISTANCE:
		camera_navigation_mode = "street_inspection"
	elif camera_distance <= NEIGHBORHOOD_MODE_DISTANCE:
		camera_navigation_mode = "neighborhood_inspection"
	else:
		camera_navigation_mode = "strategic"

func _apply_camera_navigation_mode() -> void:
	match camera_navigation_mode:
		"street_inspection":
			camera_pitch = deg_to_rad(STREET_CAMERA_PITCH)
		"neighborhood_inspection":
			camera_pitch = deg_to_rad(NEIGHBORHOOD_CAMERA_PITCH)
		_:
			camera_pitch = deg_to_rad(STRATEGIC_CAMERA_PITCH)

func _on_region_navigation_requested(data: Dictionary) -> void:
	var region_id := str(data.get("region_id", ""))
	focus_map_on_region(region_id)
