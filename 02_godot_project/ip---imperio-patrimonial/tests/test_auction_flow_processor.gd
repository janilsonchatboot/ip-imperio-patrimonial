extends GutTest

const AuctionFlowProcessor := preload("res://scripts/core/auction_flow_processor.gd")
const AuctionProcessor := preload("res://scripts/core/auction_processor.gd")
const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const TerrainProcessor := preload("res://scripts/core/terrain_processor.gd")

func test_finalize_public_land_liquidates_cash_and_creates_asset() -> void:
	var lot := {
		"lot_id": "Lot_FLOW_01",
		"status": "available",
		"price": 1000.0,
		"location_class": "S",
		"visual_state": "terreno_vazio"
	}
	var start: Dictionary = AuctionProcessor.start_public_land_auction({}, lot, "Lot_FLOW_01", "player", "Ano 1, Mes 1, Dia 1")
	assert_true(bool(start.get("ok", false)))

	var auction_id: String = str(start.get("auction", {}).get("id", ""))
	var auctions: Dictionary = start.get("auctions", {})
	var bid: Dictionary = AuctionFlowProcessor.place_bid(
		auctions,
		auction_id,
		Participant.create_player(10000.0, 0.0, 10000.0),
		"player",
		700.0,
		0,
		0,
		"Ano 1, Mes 1, Dia 1"
	)
	assert_true(bool(bid.get("ok", false)))

	var winner := Participant.create_player(10000.0, 0.0, 10000.0)
	var close: Dictionary = AuctionFlowProcessor.finalize_public_land(
		bid.get("auctions", auctions),
		auction_id,
		start.get("lot", {}),
		winner,
		"Ano 1, Mes 1, Dia 3"
	)
	assert_true(bool(close.get("ok", false)))
	assert_eq(str(close.get("lot", {}).get("owner_id", "")), "player")

	var updated_winner: Dictionary = close.get("participant", {})
	assert_almost_eq(float(updated_winner.get("cash", 0.0)), 9300.0, 0.01)
	assert_eq((updated_winner.get("assets", []) as Array).size(), 1)
	assert_eq(str((updated_winner.get("assets", []) as Array)[0].get("id", "")), "Lot_FLOW_01")

func test_accept_private_sale_transfers_group_and_building_asset() -> void:
	var primary_lot := {
		"lot_id": "Lot_FLOW_10",
		"status": "owned",
		"owner_id": "seller",
		"price": 50000.0,
		"building_type": "casa_media",
		"linked_lot_ids": ["Lot_FLOW_10", "Lot_FLOW_11"],
		"visual_state": "ativo_concluido"
	}
	var secondary_lot := {
		"lot_id": "Lot_FLOW_11",
		"status": "owned",
		"owner_id": "seller",
		"price": 50000.0,
		"reserved_by_lot_id": "Lot_FLOW_10",
		"visual_state": "ativo_anexado"
	}
	var map_lots := {
		"Lot_FLOW_10": primary_lot,
		"Lot_FLOW_11": secondary_lot
	}
	var seller := Participant.create_npc("seller", "NPC Vendedor", 1000.0)
	seller = Participant.add_asset(seller, TerrainProcessor.create_land_asset(primary_lot))
	seller = Participant.add_asset(seller, TerrainProcessor.create_land_asset(secondary_lot))
	seller = Participant.add_asset(
		seller,
		ConstructionProcessor.create_building_asset("Lot_FLOW_10_casa_media", primary_lot, _casa_media_data())
	)
	var buyer := Participant.create_player(200000.0, 0.0, 200000.0)

	var start: Dictionary = AuctionProcessor.start_private_sale_auction({}, primary_lot, "Lot_FLOW_10", "seller", 100000.0, "Ano 1, Mes 1, Dia 1")
	assert_true(bool(start.get("ok", false)))
	var auction_id: String = str(start.get("auction", {}).get("id", ""))
	var bid: Dictionary = AuctionProcessor.place_bid(start.get("auctions", {}), auction_id, "player", 90000.0, "Ano 1, Mes 1, Dia 1")
	assert_true(bool(bid.get("ok", false)))

	var result: Dictionary = AuctionFlowProcessor.accept_private_sale(
		bid.get("auctions", {}),
		auction_id,
		primary_lot,
		map_lots,
		seller,
		buyer,
		"seller",
		{"casa_media": _casa_media_data()},
		"Ano 1, Mes 1, Dia 3"
	)
	assert_true(bool(result.get("ok", false)))

	var updated_lots: Dictionary = result.get("map_lots", {})
	assert_eq(str(updated_lots.get("Lot_FLOW_10", {}).get("owner_id", "")), "player")
	assert_eq(str(updated_lots.get("Lot_FLOW_11", {}).get("owner_id", "")), "player")

	var updated_buyer: Dictionary = result.get("buyer", {})
	assert_almost_eq(float(updated_buyer.get("cash", 0.0)), 110000.0, 0.01)
	assert_true((updated_buyer.get("assets", []) as Array).size() >= 3)

	var updated_seller: Dictionary = result.get("seller", {})
	assert_almost_eq(float(updated_seller.get("cash", 0.0)), 91000.0, 0.01)

func _casa_media_data() -> Dictionary:
	return {
		"id": "casa_media",
		"name": "Casa Media",
		"category": "residencial",
		"business_size": "medio",
		"asset_level": 2,
		"market_value": 155000.0,
		"monthly_revenue": 2240.62,
		"monthly_cost": 637.50,
		"monthly_income": 1550.0,
		"upt_cost": 2
	}
