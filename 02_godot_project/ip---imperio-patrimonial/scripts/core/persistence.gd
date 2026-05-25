extends Node

func save_json(path: String, data) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Falha ao abrir arquivo para escrita: %s" % path)
		return false

	file.store_string(JSON.stringify(data, "\t"))
	return true

func load_json(path: String):
	if not FileAccess.file_exists(path):
		return null

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Falha ao abrir arquivo para leitura: %s" % path)
		return null

	var content := file.get_as_text()
	var parsed = JSON.parse_string(content)
	if typeof(parsed) == TYPE_DICTIONARY or typeof(parsed) == TYPE_ARRAY:
		return parsed

	return null
