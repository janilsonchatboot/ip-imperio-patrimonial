extends RefCounted

const DEFAULT_RELATIONSHIP_SCORE := 0
const MIN_RELATIONSHIP_SCORE := -100
const MAX_RELATIONSHIP_SCORE := 100
const MAX_MEMORY_EVENTS := 20

static func load_relationship_rules(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Falha ao abrir regras de relacionamento de NPCs: %s" % path)
		return {}

	var text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Regras de relacionamento de NPCs invalidas: %s" % path)
		return {}

	return (parsed as Dictionary).duplicate(true)

static func ensure_relationship_state(npc: Dictionary, rules: Dictionary = {}) -> Dictionary:
	var updated := npc.duplicate(true)
	var relationship: Dictionary = updated.get("relationship_with_player", {})
	var score := int(relationship.get("score", DEFAULT_RELATIONSHIP_SCORE))
	var scale_entry := get_relationship_scale_entry(score, rules)

	relationship["score"] = clampi(score, MIN_RELATIONSHIP_SCORE, MAX_RELATIONSHIP_SCORE)
	relationship["state"] = str(scale_entry.get("state", "neutro"))
	relationship["label"] = str(scale_entry.get("label", "Neutro"))
	relationship["behavior"] = str(scale_entry.get("behavior", "Age por interesse proprio."))
	updated["relationship_with_player"] = relationship
	if not updated.has("relationship_event_memory"):
		updated["relationship_event_memory"] = []
	return updated

static func apply_player_event(
	npc: Dictionary,
	event_id: String,
	rules: Dictionary,
	date_text: String = "",
	context: Dictionary = {}
) -> Dictionary:
	var updated := ensure_relationship_state(npc, rules)
	var event_rule := get_event_rule(event_id, rules)
	if event_rule.is_empty():
		return {
			"ok": false,
			"reason": "Evento de relacionamento desconhecido.",
			"event": event_id,
			"npc": updated
		}

	var relationship: Dictionary = updated.get("relationship_with_player", {})
	var old_score := int(relationship.get("score", DEFAULT_RELATIONSHIP_SCORE))
	var delta := parse_delta(event_rule.get("delta", 0))
	var new_score := clampi(old_score + delta, MIN_RELATIONSHIP_SCORE, MAX_RELATIONSHIP_SCORE)
	var scale_entry := get_relationship_scale_entry(new_score, rules)

	relationship["score"] = new_score
	relationship["state"] = str(scale_entry.get("state", "neutro"))
	relationship["label"] = str(scale_entry.get("label", "Neutro"))
	relationship["behavior"] = str(scale_entry.get("behavior", "Age por interesse proprio."))
	relationship["last_event"] = event_id
	relationship["updated_at"] = date_text
	updated["relationship_with_player"] = relationship

	var memory: Array = updated.get("relationship_event_memory", [])
	memory.append({
		"event": event_id,
		"label": str(event_rule.get("label", event_id)),
		"delta": delta,
		"score_before": old_score,
		"score_after": new_score,
		"date": date_text,
		"context": context.duplicate(true)
	})
	while memory.size() > MAX_MEMORY_EVENTS:
		memory.pop_front()
	updated["relationship_event_memory"] = memory

	return {
		"ok": true,
		"event": event_id,
		"label": str(event_rule.get("label", event_id)),
		"delta": delta,
		"old_score": old_score,
		"new_score": new_score,
		"state": str(relationship.get("state", "neutro")),
		"npc": updated
	}

static func process_auction_finalized(
	npcs: Array[Dictionary],
	auction_result: Dictionary,
	rules: Dictionary,
	date_text: String = ""
) -> Dictionary:
	var auction: Dictionary = auction_result.get("auction", {})
	if auction.is_empty():
		return {"npcs": npcs.duplicate(true), "updates": []}

	var winner_id := str(auction.get("winner_id", auction.get("highest_bidder_id", "")))
	var bids: Array = auction.get("bids", [])
	var player_bid := false
	var npc_bidder_ids: Array[String] = []
	for bid_data in bids:
		if typeof(bid_data) != TYPE_DICTIONARY:
			continue
		var participant_id := str((bid_data as Dictionary).get("participant_id", ""))
		if participant_id == "player":
			player_bid = true
			continue
		if _is_npc_id(participant_id) and not npc_bidder_ids.has(participant_id):
			npc_bidder_ids.append(participant_id)

	var target_event := ""
	var target_npc_ids: Array[String] = []
	if winner_id == "player" and not npc_bidder_ids.is_empty():
		target_event = "player_wins_important_auction_against_npc"
		target_npc_ids = npc_bidder_ids
	elif player_bid and _is_npc_id(winner_id):
		target_event = "npc_wins_important_auction_against_player"
		target_npc_ids = [winner_id]

	if target_event.is_empty() or target_npc_ids.is_empty():
		return {"npcs": npcs.duplicate(true), "updates": []}

	var updated_npcs: Array[Dictionary] = []
	var updates: Array[Dictionary] = []
	var context := {
		"auction_id": str(auction.get("id", "")),
		"auction_type": str(auction.get("type", "")),
		"lot_id": str(auction.get("lot_id", "")),
		"winner_id": winner_id,
		"final_price": float(auction.get("final_price", auction.get("current_bid", 0.0)))
	}

	for npc in npcs:
		var npc_id := str(npc.get("id", ""))
		if not target_npc_ids.has(npc_id):
			updated_npcs.append(npc.duplicate(true))
			continue
		var event_result := apply_player_event(npc, target_event, rules, date_text, context)
		var updated_npc: Dictionary = event_result.get("npc", npc)
		updated_npcs.append(updated_npc)
		if bool(event_result.get("ok", false)):
			var update := event_result.duplicate(true)
			update.erase("npc")
			update["npc_id"] = npc_id
			update["relationship"] = updated_npc.get("relationship_with_player", {}).duplicate(true)
			updates.append(update)

	return {"npcs": updated_npcs, "updates": updates}

static func get_event_rule(event_id: String, rules: Dictionary) -> Dictionary:
	for collection_name in ["rivalry_increase_events", "partnership_events"]:
		for item in rules.get(collection_name, []):
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var event_rule: Dictionary = item
			if str(event_rule.get("event", "")) == event_id:
				return event_rule.duplicate(true)
	return {}

static func get_relationship_scale_entry(score: int, rules: Dictionary) -> Dictionary:
	var normalized := clampi(score, MIN_RELATIONSHIP_SCORE, MAX_RELATIONSHIP_SCORE)
	for item in rules.get("relationship_scale", []):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var scale_entry: Dictionary = item
		if normalized >= int(scale_entry.get("min", MIN_RELATIONSHIP_SCORE)) and normalized <= int(scale_entry.get("max", MAX_RELATIONSHIP_SCORE)):
			return scale_entry.duplicate(true)
	return {
		"state": "neutro",
		"label": "Neutro",
		"behavior": "Age por interesse proprio."
	}

static func parse_delta(value: Variant) -> int:
	if typeof(value) == TYPE_INT:
		return int(value)
	if typeof(value) == TYPE_FLOAT:
		return int(round(float(value)))

	var text := str(value).strip_edges().replace("+", "")
	if text.is_empty():
		return 0
	if text.is_valid_float():
		return int(round(float(text)))

	var parts := text.split(" to ")
	if parts.size() == 2:
		var left := str(parts[0]).strip_edges()
		var right := str(parts[1]).strip_edges()
		if left.is_valid_float() and right.is_valid_float():
			return int(round((float(left) + float(right)) / 2.0))

	return 0

static func _is_npc_id(participant_id: String) -> bool:
	return participant_id.begins_with("npc_")
