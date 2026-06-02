extends RefCounted

# DataTableLoader — infraestrutura de leitura de tabelas CSV.
#
# Mantém o GameState como orquestrador fino: módulos chamam este loader para
# obter linhas tipadas e dicionários indexados, sem carregar parsing de CSV.

static func load_csv_rows(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Falha ao abrir CSV: %s" % path)
		return []

	var headers := PackedStringArray(file.get_csv_line())
	var rows: Array[Dictionary] = []

	while not file.eof_reached():
		var values := PackedStringArray(file.get_csv_line())
		if values.size() == 0 or (values.size() == 1 and values[0].strip_edges().is_empty()):
			continue

		var row: Dictionary = {}
		for index in range(headers.size()):
			var key := headers[index]
			var value := ""
			if index < values.size():
				value = values[index]
			row[key] = convert_csv_value(value)
		rows.append(row)

	file.close()
	return rows

static func load_csv_dictionary(path: String, key_field: String) -> Dictionary:
	var rows := load_csv_rows(path)
	return rows_to_dictionary(rows, key_field)

static func rows_to_dictionary(rows: Array[Dictionary], key_field: String) -> Dictionary:
	var result: Dictionary = {}

	for row in rows:
		var key := str(row.get(key_field, ""))
		if key.is_empty():
			continue
		result[key] = row

	return result

static func convert_csv_value(value: String):
	var normalized := value.strip_edges()
	var lowered := normalized.to_lower()

	if lowered == "true":
		return true
	if lowered == "false":
		return false
	if normalized.is_empty():
		return ""
	if normalized.is_valid_int():
		return int(normalized)
	if normalized.is_valid_float():
		return float(normalized)

	return value
