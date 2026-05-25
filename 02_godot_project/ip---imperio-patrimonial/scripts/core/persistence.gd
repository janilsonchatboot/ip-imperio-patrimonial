extends Node

func save_json(path: String, data) -> bool:
    var file = File.new()
    var err = file.open(path, File.WRITE)
    if err != OK:
        return false
    var json = to_json(data)
    file.store_string(json)
    file.close()
    return true

func load_json(path: String):
    var file = File.new()
    if not file.file_exists(path):
        return null
    var err = file.open(path, File.READ)
    if err != OK:
        return null
    var content = file.get_as_text()
    file.close()
    var parsed = parse_json(content)
    if typeof(parsed) == TYPE_DICTIONARY or typeof(parsed) == TYPE_ARRAY:
        return parsed
    return null
