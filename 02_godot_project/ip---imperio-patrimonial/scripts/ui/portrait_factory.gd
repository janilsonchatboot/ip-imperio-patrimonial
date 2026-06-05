extends RefCounted

const DEFAULT_SIZE := 128

static func make_portrait_texture(seed_text: String, size: int = DEFAULT_SIZE) -> ImageTexture:
	var safe_size := maxi(64, size)
	var seed := _positive_hash(seed_text)
	var image := Image.create(safe_size, safe_size, false, Image.FORMAT_RGBA8)

	var hue := float(seed % 360) / 360.0
	var bg := Color.from_hsv(hue, 0.42, 0.24, 1.0)
	var accent := Color.from_hsv(fmod(hue + 0.10, 1.0), 0.72, 0.92, 1.0)
	var skin_palette := [
		Color(0.86, 0.62, 0.43, 1.0),
		Color(0.72, 0.47, 0.31, 1.0),
		Color(0.94, 0.74, 0.55, 1.0),
		Color(0.55, 0.34, 0.24, 1.0),
		Color(0.78, 0.55, 0.40, 1.0),
	]
	var hair_palette := [
		Color(0.10, 0.07, 0.05, 1.0),
		Color(0.20, 0.12, 0.06, 1.0),
		Color(0.34, 0.22, 0.12, 1.0),
		Color(0.60, 0.47, 0.31, 1.0),
		Color(0.08, 0.08, 0.10, 1.0),
	]
	var skin: Color = skin_palette[seed % skin_palette.size()]
	var hair: Color = hair_palette[int(seed / 7) % hair_palette.size()]

	image.fill(bg)
	_draw_circle(image, Vector2i(safe_size / 2, safe_size / 2), safe_size / 2 - 6, Color(bg.r * 0.72, bg.g * 0.72, bg.b * 0.72, 1.0))
	_draw_circle(image, Vector2i(safe_size / 2, safe_size / 2 + 1), safe_size / 2 - 12, accent.darkened(0.35))

	var head_center := Vector2i(safe_size / 2, int(safe_size * 0.47))
	var head_radius := int(safe_size * 0.27)
	_draw_circle(image, Vector2i(head_center.x, head_center.y - int(safe_size * 0.10)), head_radius, hair)
	_draw_circle(image, head_center, head_radius, skin)

	var hairline_offset := int(seed % 9) - 4
	_draw_rect(image, Rect2i(head_center.x - head_radius, head_center.y - head_radius, head_radius * 2, int(head_radius * 0.58) + hairline_offset), hair)
	_draw_circle(image, Vector2i(head_center.x - head_radius + 4, head_center.y - 2), int(head_radius * 0.38), skin)
	_draw_circle(image, Vector2i(head_center.x + head_radius - 4, head_center.y - 2), int(head_radius * 0.38), skin)

	var eye_y := head_center.y - int(head_radius * 0.08)
	var eye_gap := int(head_radius * 0.42)
	_draw_circle(image, Vector2i(head_center.x - eye_gap, eye_y), 4, Color(0.05, 0.05, 0.06, 1.0))
	_draw_circle(image, Vector2i(head_center.x + eye_gap, eye_y), 4, Color(0.05, 0.05, 0.06, 1.0))
	_draw_circle(image, Vector2i(head_center.x - eye_gap + 1, eye_y - 1), 1, Color.WHITE)
	_draw_circle(image, Vector2i(head_center.x + eye_gap + 1, eye_y - 1), 1, Color.WHITE)

	var nose_color := skin.darkened(0.18)
	_draw_rect(image, Rect2i(head_center.x - 1, head_center.y, 3, 9), nose_color)
	_draw_circle(image, Vector2i(head_center.x, head_center.y + 11), 2, nose_color)

	var mouth_y := head_center.y + int(head_radius * 0.43)
	_draw_rect(image, Rect2i(head_center.x - 12, mouth_y, 24, 3), Color(0.36, 0.10, 0.10, 1.0))
	if seed % 2 == 0:
		_draw_rect(image, Rect2i(head_center.x - 8, mouth_y + 3, 16, 2), Color(0.95, 0.72, 0.70, 1.0))

	var shoulder_y := int(safe_size * 0.82)
	_draw_circle(image, Vector2i(head_center.x - int(safe_size * 0.24), shoulder_y), int(safe_size * 0.22), accent.darkened(0.20))
	_draw_circle(image, Vector2i(head_center.x + int(safe_size * 0.24), shoulder_y), int(safe_size * 0.22), accent.darkened(0.20))
	_draw_rect(image, Rect2i(int(safe_size * 0.24), shoulder_y - 8, int(safe_size * 0.52), int(safe_size * 0.20)), accent.darkened(0.20))

	var texture := ImageTexture.create_from_image(image)
	return texture

static func make_portrait_card(seed_text: String, size: int = DEFAULT_SIZE) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = "PortraitImage"
	rect.texture = make_portrait_texture(seed_text, size)
	rect.custom_minimum_size = Vector2(size, size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.size_flags_horizontal = Control.SIZE_SHRINK_END
	rect.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	return rect

static func _positive_hash(seed_text: String) -> int:
	var value := int(seed_text.hash())
	if value < 0:
		value = -value
	return maxi(1, value)

static func _draw_rect(image: Image, rect: Rect2i, color: Color) -> void:
	var clipped := rect.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if clipped.size.x <= 0 or clipped.size.y <= 0:
		return
	image.fill_rect(clipped, color)

static func _draw_circle(image: Image, center: Vector2i, radius: int, color: Color) -> void:
	var radius_sq := radius * radius
	var bounds := Rect2i(center.x - radius, center.y - radius, radius * 2 + 1, radius * 2 + 1)
	var clipped := bounds.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	for y in range(clipped.position.y, clipped.position.y + clipped.size.y):
		for x in range(clipped.position.x, clipped.position.x + clipped.size.x):
			var dx := x - center.x
			var dy := y - center.y
			if dx * dx + dy * dy <= radius_sq:
				image.set_pixel(x, y, color)
