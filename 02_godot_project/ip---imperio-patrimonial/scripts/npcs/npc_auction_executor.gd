## NpcAuctionExecutor — Execução de lances de NPCs em leilões (Módulo 14 + Módulo 13)
##
## Mantém o comportamento de disputa NPC/leilão fora do GameState.
## A decisão continua no NpcDecisionProcessor; a aplicação do lance usa a
## fachada pública recebida em game_state.

extends RefCounted

const NpcDecisionProcessor := preload("res://scripts/npcs/npc_decision_processor.gd")

static func execute_auction_bid_rounds(
	game_state: Node,
	npcs: Array,
	auction_id: String,
	auction: Dictionary,
	auction_subject: Dictionary,
	max_rounds: int = 3
) -> Dictionary:
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id, "bids": []}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id, "bids": []}
	if auction_subject.is_empty():
		return {"ok": false, "reason": "Objeto do leilao inexistente.", "auction_id": auction_id, "bids": []}

	var npc_bids: Array = []
	for _round_index in range(max(0, max_rounds)):
		auction = game_state.get_auction_state(auction_id)
		if auction.is_empty() or str(auction.get("status", "")) != "active":
			break

		var active_purchase_counts: Dictionary = _get_active_purchase_counts(game_state, npcs)
		var active_concession_counts: Dictionary = _get_active_concession_counts(game_state, npcs)
		var bid_plan: Dictionary = NpcDecisionProcessor.select_auction_bid_candidate(
			npcs,
			auction,
			auction_subject,
			active_purchase_counts,
			active_concession_counts
		)
		if bid_plan.is_empty():
			break

		var bidder_id: String = str(bid_plan.get("participant_id", ""))
		var bid_amount: float = float(bid_plan.get("amount", 0.0))
		var bid_result: Dictionary = game_state.place_auction_bid(auction_id, bidder_id, bid_amount)
		if not bool(bid_result.get("ok", false)):
			break

		npc_bids.append({
			"participant_id": bidder_id,
			"name": str(bid_plan.get("name", "")),
			"amount": bid_amount,
			"score": float(bid_plan.get("score", 0.0)),
			"bid_limit": float(bid_plan.get("bid_limit", 0.0))
		})

	return {
		"ok": true,
		"auction": game_state.get_auction_state(auction_id),
		"bids": npc_bids
	}

static func _get_active_purchase_counts(game_state: Node, npcs: Array) -> Dictionary:
	var active_counts: Dictionary = {}
	for npc_data in npcs:
		if typeof(npc_data) != TYPE_DICTIONARY:
			continue
		var npc: Dictionary = npc_data
		var npc_id: String = str(npc.get("id", ""))
		if not npc_id.is_empty():
			active_counts[npc_id] = game_state.get_active_purchase_auction_count(npc_id)
	return active_counts

static func _get_active_concession_counts(game_state: Node, npcs: Array) -> Dictionary:
	var active_counts: Dictionary = {}
	for npc_data in npcs:
		if typeof(npc_data) != TYPE_DICTIONARY:
			continue
		var npc: Dictionary = npc_data
		var npc_id: String = str(npc.get("id", ""))
		if not npc_id.is_empty():
			active_counts[npc_id] = game_state.get_active_concession_auction_count(npc_id)
	return active_counts
