extends RefCounted

const Participant := preload("res://scripts/participants/participant.gd")

const DEFAULT_INITIAL_NPCS_PATH := "res://data/npcs/initial_npcs.json"
const INITIAL_ACTIVE_NPCS_BY_PLAYER_LEVEL := {
	1: 3,
	2: 6,
	3: 9,
	4: 12,
	5: 12
}

static func load_initial_npcs(path: String = DEFAULT_INITIAL_NPCS_PATH) -> Array[Dictionary]:
	var rows: Array[Dictionary] = load_initial_npc_rows(path)
	return create_npcs_from_rows(rows)

static func load_active_npcs_for_player_level(player_level: int, path: String = DEFAULT_INITIAL_NPCS_PATH) -> Array[Dictionary]:
	var rows: Array[Dictionary] = load_initial_npc_rows(path)
	var active_limit: int = get_active_npc_limit_for_player_level(player_level, rows.size())
	return create_npcs_from_rows(rows.slice(0, active_limit))

static func get_active_npc_limit_for_player_level(player_level: int, total_npcs: int = 12) -> int:
	var normalized_level: int = max(1, player_level)
	var configured_limit: int = int(INITIAL_ACTIVE_NPCS_BY_PLAYER_LEVEL.get(normalized_level, 12))
	return clamp(configured_limit, 0, max(0, total_npcs))

static func load_initial_npc_rows(path: String = DEFAULT_INITIAL_NPCS_PATH) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Falha ao abrir catálogo inicial de NPCs: %s" % path)
		return []

	var text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		push_error("Catálogo inicial de NPCs inválido: %s" % path)
		return []

	var rows: Array[Dictionary] = []
	for entry: Variant in parsed:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = entry
		rows.append(row.duplicate(true))

	return rows

static func create_npcs_from_rows(rows: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []

	for row: Dictionary in rows:
		var participant_id := str(row.get("id", ""))
		if participant_id.is_empty():
			continue

		var participant_name := str(row.get("name", participant_id))
		var starting_cash := float(row.get("starting_cash", row.get("cash", 0.0)))
		var personality_id := str(row.get("personality_id", ""))

		var npc: Dictionary = Participant.create_npc(participant_id, participant_name, starting_cash, personality_id)
		npc["is_active"] = true
		result.append(npc)

	return result
