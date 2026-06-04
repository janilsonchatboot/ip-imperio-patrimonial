extends GutTest

const NpcAuctionExecutor := preload("res://scripts/npcs/npc_auction_executor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

func test_executor_processes_npc_bid_round_through_game_state_facade():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = [Participant.create_npc("npc_executor_bidder", "NPC Executor", 250000.0, "agressivo_leiloes")]
	GameState.ensure_map_lots_initialized()

	var auction_result := GameState.start_public_land_auction("Lot_00_00")
	assert_true(bool(auction_result.get("ok")))
	var auction_id: String = str(auction_result.get("auction", {}).get("id", ""))
	var auction: Dictionary = GameState.get_auction_state(auction_id)
	var lot: Dictionary = GameState.get_lot_state(str(auction.get("lot_id", "")))

	var result: Dictionary = NpcAuctionExecutor.execute_auction_bid_rounds(
		GameState,
		GameState.npcs,
		auction_id,
		auction,
		lot,
		1
	)

	assert_true(bool(result.get("ok")))
	assert_eq((result.get("bids", []) as Array).size(), 1)
	assert_eq(str(GameState.get_auction_state(auction_id).get("highest_bidder_id", "")), "npc_executor_bidder")

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
