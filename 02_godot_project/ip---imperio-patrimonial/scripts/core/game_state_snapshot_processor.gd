## GameStateSnapshotProcessor — montagem e hidratação de snapshot do jogo.
##
## Mantém save/load estrutural fora do GameState. O autoload continua
## responsável por persistir JSON, aplicar o resultado e emitir eventos.

extends RefCounted

const NpcCatalog := preload("res://scripts/npcs/npc_catalog.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const RegionUnlockProcessor := preload("res://scripts/map/region_unlock_processor.gd")

static func build_snapshot(
	date_text: String,
	current_day: int,
	current_month: int,
	current_year: int,
	current_hour: int,
	current_minute: int,
	current_second: int,
	player: Dictionary,
	npcs: Array[Dictionary],
	map_lots: Dictionary,
	regional_population: Dictionary,
	region_unlock_projects: Dictionary,
	civic_landmarks: Dictionary,
	strategic_landmark_projects: Dictionary,
	lot_interest_history: Array,
	auctions: Dictionary,
	gazeta_news: Array,
	region_unlock_history: Array = []
) -> Dictionary:
	var refreshed_player: Dictionary = Participant.refresh_financials(player)
	var refreshed_npcs: Array[Dictionary] = _refresh_npcs(npcs)
	return {
		"date": date_text,
		"day": current_day,
		"month": current_month,
		"year": current_year,
		"hour": current_hour,
		"minute": current_minute,
		"second": current_second,
		"player_cash": float(refreshed_player.get("cash", 0.0)),
		"player_net_worth": float(refreshed_player.get("net_worth", 0.0)),
		"player_monthly_income": float(refreshed_player.get("monthly_income", 0.0)),
		"player": refreshed_player.duplicate(true),
		"npcs": refreshed_npcs.duplicate(true),
		"map": {
			"lots": map_lots.duplicate(true),
			"regional_population": regional_population.duplicate(true),
			"region_unlock_projects": region_unlock_projects.duplicate(true),
			"region_unlock_history": RegionUnlockProcessor.merge_unlock_history(region_unlock_history, region_unlock_projects),
			"civic_landmarks": civic_landmarks.duplicate(true),
			"strategic_landmark_projects": strategic_landmark_projects.duplicate(true),
			"lot_interest_history": lot_interest_history.duplicate(true)
		},
		"auctions": auctions.duplicate(true),
		"participants": {
			"player": refreshed_player.duplicate(true),
			"npcs": refreshed_npcs.duplicate(true)
		},
		"gazeta": {
			"news_items": gazeta_news.duplicate(true)
		}
	}

static func hydrate_snapshot(
	data: Dictionary,
	current_day: int,
	current_month: int,
	current_year: int,
	current_hour: int,
	current_minute: int,
	current_second: int,
	fallback_cash: float,
	fallback_monthly_income: float,
	fallback_net_worth: float
) -> Dictionary:
	if data.is_empty():
		return {"ok": false, "reason": "Snapshot vazio."}

	var loaded_day: int = int(data.get("day", current_day))
	var loaded_month: int = int(data.get("month", current_month))
	var loaded_year: int = int(data.get("year", current_year))
	var loaded_hour: int = int(data.get("hour", current_hour))
	var loaded_minute: int = int(data.get("minute", current_minute))
	var loaded_second: int = int(data.get("second", current_second))
	var loaded_player: Dictionary = _hydrate_player(data, fallback_cash, fallback_monthly_income, fallback_net_worth)
	var loaded_npcs: Array[Dictionary] = _hydrate_npcs(data, int(loaded_player.get("level", 1)))
	var map_data: Dictionary = _hydrate_map_data(data)

	return {
		"ok": true,
		"day": loaded_day,
		"month": loaded_month,
		"year": loaded_year,
		"hour": loaded_hour,
		"minute": loaded_minute,
		"second": loaded_second,
		"player": loaded_player,
		"npcs": loaded_npcs,
		"map_lots": map_data.get("lots", {}),
		"regional_population": map_data.get("regional_population", {}),
		"region_unlock_projects": map_data.get("region_unlock_projects", {}),
		"region_unlock_history": map_data.get("region_unlock_history", []),
		"civic_landmarks": map_data.get("civic_landmarks", {}),
		"strategic_landmark_projects": map_data.get("strategic_landmark_projects", {}),
		"lot_interest_history": map_data.get("lot_interest_history", []),
		"auctions": _hydrate_dictionary(data.get("auctions", {})),
		"gazeta_news": _hydrate_gazeta_news(data)
	}

static func _hydrate_player(data: Dictionary, fallback_cash: float, fallback_monthly_income: float, fallback_net_worth: float) -> Dictionary:
	var player_data = data.get("player", {})
	if typeof(player_data) == TYPE_DICTIONARY and not (player_data as Dictionary).is_empty():
		return Participant.refresh_financials(player_data)

	var created: Dictionary = Participant.create_player(
		float(data.get("player_cash", fallback_cash)),
		float(data.get("player_monthly_income", fallback_monthly_income)),
		float(data.get("player_net_worth", fallback_net_worth))
	)
	return Participant.refresh_financials(created)

static func _hydrate_npcs(data: Dictionary, player_level: int) -> Array[Dictionary]:
	var loaded_npcs: Array[Dictionary] = []
	var npc_data = data.get("npcs", [])
	if typeof(npc_data) == TYPE_ARRAY:
		for npc in npc_data:
			if typeof(npc) == TYPE_DICTIONARY:
				loaded_npcs.append(Participant.refresh_financials(npc))

	if loaded_npcs.is_empty():
		loaded_npcs = NpcCatalog.load_active_npcs_for_player_level(player_level)
	return loaded_npcs

static func _hydrate_map_data(data: Dictionary) -> Dictionary:
	var map_data = data.get("map", {})
	if typeof(map_data) != TYPE_DICTIONARY:
		return {
			"lots": {},
			"regional_population": {},
			"region_unlock_projects": {},
			"region_unlock_history": [],
			"civic_landmarks": {},
			"strategic_landmark_projects": {},
			"lot_interest_history": []
		}

	var map_dict: Dictionary = map_data
	var unlock_projects := _hydrate_dictionary(map_dict.get("region_unlock_projects", {}))
	return {
		"lots": _hydrate_dictionary(map_dict.get("lots", {})),
		"regional_population": _hydrate_dictionary(map_dict.get("regional_population", {})),
		"region_unlock_projects": unlock_projects,
		"region_unlock_history": RegionUnlockProcessor.merge_unlock_history(
			_hydrate_array(map_dict.get("region_unlock_history", [])),
			unlock_projects
		),
		"civic_landmarks": _hydrate_dictionary(map_dict.get("civic_landmarks", {})),
		"strategic_landmark_projects": _hydrate_dictionary(map_dict.get("strategic_landmark_projects", {})),
		"lot_interest_history": _hydrate_array(map_dict.get("lot_interest_history", []))
	}

static func _hydrate_gazeta_news(data: Dictionary) -> Array:
	var gazeta_data = data.get("gazeta", {})
	if typeof(gazeta_data) != TYPE_DICTIONARY:
		return []
	var news_data = (gazeta_data as Dictionary).get("news_items", [])
	if typeof(news_data) != TYPE_ARRAY:
		return []
	return (news_data as Array).duplicate(true)

static func _hydrate_dictionary(value) -> Dictionary:
	if typeof(value) != TYPE_DICTIONARY:
		return {}
	return (value as Dictionary).duplicate(true)

static func _hydrate_array(value) -> Array:
	if typeof(value) != TYPE_ARRAY:
		return []
	return (value as Array).duplicate(true)

static func _refresh_npcs(npcs: Array[Dictionary]) -> Array[Dictionary]:
	var refreshed: Array[Dictionary] = []
	for npc in npcs:
		if typeof(npc) == TYPE_DICTIONARY:
			refreshed.append(Participant.refresh_financials(npc))
	return refreshed
