extends RefCounted

# AuctionFlowProcessor — liquidação e validação de fluxo de leilões.
#
# Mantém regras de caixa, ativo, concessão e transferência fora do GameState.
# O GameState segue como fachada para buscar/aplicar participantes, lotes e eventos.

const AuctionProcessor := preload("res://scripts/core/auction_processor.gd")
const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const TerrainProcessor := preload("res://scripts/core/terrain_processor.gd")

static func place_bid(
	auctions: Dictionary,
	auction_id: String,
	participant: Dictionary,
	participant_id: String,
	amount: float,
	active_purchase_count: int,
	active_concession_count: int,
	bid_date: String
) -> Dictionary:
	var auction: Dictionary = AuctionProcessor.get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if str(auction.get("seller_id", "")) == participant_id:
		return {"ok": false, "reason": "Vendedor nao pode dar lance no proprio ativo.", "auction_id": auction_id, "participant_id": participant_id}
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "auction_id": auction_id, "participant_id": participant_id}
	if not Participant.can_afford(participant, amount):
		return {
			"ok": false,
			"reason": "Saldo insuficiente.",
			"auction_id": auction_id,
			"participant_id": participant_id,
			"required_cash": amount,
			"current_cash": float(participant.get("cash", 0.0))
		}

	var required_bid: float = AuctionProcessor.get_required_bid(auction)
	if amount < required_bid:
		return {"ok": false, "reason": "Lance abaixo do minimo.", "auction_id": auction_id, "required_bid": required_bid}

	if str(auction.get("highest_bidder_id", "")) != participant_id:
		var operation_type: String = Participant.OPERATION_PURCHASE_AUCTION
		var active_count: int = active_purchase_count
		if str(auction.get("type", "")) == "concession":
			operation_type = Participant.OPERATION_CONCESSION
			active_count = active_concession_count

		var operation_check: Dictionary = Participant.can_start_operation(participant, operation_type, active_count)
		if not bool(operation_check.get("allowed", false)):
			return {"ok": false, "reason": str(operation_check.get("reason", "Limite de leilao atingido.")), "auction_id": auction_id}

	return AuctionProcessor.place_bid(auctions, auction_id, participant_id, amount, bid_date)

static func finalize_public_land(
	auctions: Dictionary,
	auction_id: String,
	lot: Dictionary,
	winner: Dictionary,
	transaction_date: String
) -> Dictionary:
	var auction: Dictionary = AuctionProcessor.get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id}

	var winner_id: String = str(auction.get("highest_bidder_id", ""))
	if winner_id.is_empty():
		return AuctionProcessor.finalize_without_bids(auctions, auction_id, lot)

	var final_price: float = float(auction.get("current_bid", 0.0))
	if winner.is_empty():
		return {"ok": false, "reason": "Vencedor inexistente.", "auction_id": auction_id, "participant_id": winner_id}
	if not Participant.can_afford(winner, final_price):
		return {"ok": false, "reason": "Vencedor sem caixa para liquidar.", "auction_id": auction_id, "participant_id": winner_id, "required_cash": final_price}

	var updated_winner: Dictionary = Participant.spend_cash(winner, final_price)
	if not bool(updated_winner.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa do vencedor.", "auction_id": auction_id}

	var close_result: Dictionary = AuctionProcessor.finalize_with_winner(auctions, auction_id, lot, winner_id)
	if not bool(close_result.get("ok", false)):
		return close_result

	var closed_lot: Dictionary = close_result.get("lot", lot)
	var land_asset: Dictionary = TerrainProcessor.create_land_asset(closed_lot)
	land_asset["market_value"] = final_price
	updated_winner = Participant.add_asset(updated_winner, land_asset)
	updated_winner = Participant.record_transaction(
		updated_winner,
		_create_transaction(transaction_date, "auction_land_purchase", -final_price, "Arremate do terreno %s" % str(closed_lot.get("lot_id", "")), "expense", "auction", str(closed_lot.get("lot_id", "")))
	)

	var result: Dictionary = close_result.duplicate(true)
	result["participant_id"] = winner_id
	result["participant"] = updated_winner
	return result

static func finalize_private_sale_deadline(auctions: Dictionary, auction_id: String, lot: Dictionary) -> Dictionary:
	var auction: Dictionary = AuctionProcessor.get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id}

	var result: Dictionary
	if str(auction.get("highest_bidder_id", "")).is_empty():
		result = AuctionProcessor.close_private_sale_without_bids(auctions, auction_id, lot)
	else:
		result = AuctionProcessor.expire_private_sale(auctions, auction_id, lot)
	if bool(result.get("ok", false)):
		result["event"] = "auction_finalized"
	return result

static func accept_private_sale(
	auctions: Dictionary,
	auction_id: String,
	primary_lot: Dictionary,
	map_lots: Dictionary,
	seller: Dictionary,
	buyer: Dictionary,
	seller_id: String,
	building_types: Dictionary,
	transaction_date: String
) -> Dictionary:
	var auction: Dictionary = AuctionProcessor.get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if primary_lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": str(auction.get("lot_id", ""))}

	var buyer_id: String = str(auction.get("highest_bidder_id", ""))
	var final_price: float = float(auction.get("current_bid", 0.0))
	if buyer.is_empty():
		return {"ok": false, "reason": "Comprador inexistente.", "auction_id": auction_id, "participant_id": buyer_id}
	if seller.is_empty():
		return {"ok": false, "reason": "Vendedor inexistente.", "auction_id": auction_id, "participant_id": seller_id}
	if not Participant.can_afford(buyer, final_price):
		return {"ok": false, "reason": "Comprador sem caixa para liquidar.", "auction_id": auction_id, "participant_id": buyer_id, "required_cash": final_price}

	var accept_result: Dictionary = AuctionProcessor.accept_private_sale(auctions, auction_id, primary_lot, seller_id)
	if not bool(accept_result.get("ok", false)):
		return accept_result

	var transfer_result: Dictionary = _transfer_private_sale_lot_group(
		primary_lot,
		map_lots,
		seller,
		buyer,
		seller_id,
		buyer_id,
		final_price,
		building_types,
		transaction_date
	)
	if not bool(transfer_result.get("ok", false)):
		return transfer_result

	var result: Dictionary = accept_result.duplicate(true)
	result["map_lots"] = transfer_result.get("map_lots", map_lots)
	result["seller_id"] = seller_id
	result["seller"] = transfer_result.get("seller", seller)
	result["buyer_id"] = buyer_id
	result["buyer"] = transfer_result.get("buyer", buyer)
	result["lot"] = (result.get("map_lots", {}) as Dictionary).get(str(primary_lot.get("lot_id", "")), accept_result.get("lot", primary_lot))
	return result

static func reject_private_sale(auctions: Dictionary, auction_id: String, lot: Dictionary, seller_id: String) -> Dictionary:
	return AuctionProcessor.reject_private_sale(auctions, auction_id, lot, seller_id)

static func finalize_concession(
	auctions: Dictionary,
	auction_id: String,
	winner: Dictionary,
	transaction_date: String
) -> Dictionary:
	var auction: Dictionary = AuctionProcessor.get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}

	var winner_id: String = str(auction.get("highest_bidder_id", ""))
	if winner_id.is_empty():
		return AuctionProcessor.finalize_concession_without_bids(auctions, auction_id)

	var final_price: float = float(auction.get("current_bid", 0.0))
	if winner.is_empty():
		return {"ok": false, "reason": "Vencedor inexistente.", "auction_id": auction_id, "participant_id": winner_id}
	if not Participant.can_afford(winner, final_price):
		return {"ok": false, "reason": "Vencedor sem caixa para liquidar.", "auction_id": auction_id, "participant_id": winner_id, "required_cash": final_price}

	var updated_winner: Dictionary = Participant.spend_cash(winner, final_price)
	if not bool(updated_winner.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa do vencedor.", "auction_id": auction_id}

	var close_result: Dictionary = AuctionProcessor.finalize_concession_with_winner(auctions, auction_id, winner_id)
	if not bool(close_result.get("ok", false)):
		return close_result

	var concession_asset: Dictionary = _create_concession_asset(close_result.get("auction", auction))
	updated_winner = Participant.add_asset(updated_winner, concession_asset)
	updated_winner = Participant.record_transaction(
		updated_winner,
		_create_transaction(
			transaction_date,
			"concession_auction_purchase",
			-final_price,
			"Arremate da concessao %s" % str(concession_asset.get("name", "")),
			"expense",
			"auction",
			str(concession_asset.get("id", ""))
		)
	)

	var result: Dictionary = close_result.duplicate(true)
	result["participant_id"] = winner_id
	result["participant"] = updated_winner
	result["concession"] = concession_asset
	return result

static func _transfer_private_sale_lot_group(
	primary_lot: Dictionary,
	map_lots: Dictionary,
	seller: Dictionary,
	buyer: Dictionary,
	seller_id: String,
	buyer_id: String,
	final_price: float,
	building_types: Dictionary,
	transaction_date: String
) -> Dictionary:
	var primary_lot_id: String = str(primary_lot.get("lot_id", ""))
	var lot_ids: Array = primary_lot.get("linked_lot_ids", [])
	if lot_ids.is_empty():
		lot_ids = [primary_lot_id]

	var updated_map_lots: Dictionary = map_lots.duplicate(true)
	var updated_seller: Dictionary = Participant.add_cash(seller, final_price)
	var updated_buyer: Dictionary = Participant.spend_cash(buyer, final_price)
	if not bool(updated_buyer.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa do comprador.", "lot_id": primary_lot_id}

	for lot_id_data in lot_ids:
		var lot_id: String = str(lot_id_data)
		if not updated_map_lots.has(lot_id):
			continue
		var lot: Dictionary = updated_map_lots.get(lot_id, {}).duplicate(true)
		updated_seller = Participant.remove_asset_by_id(updated_seller, lot_id)
		lot["owner_id"] = buyer_id
		lot["status"] = "owned"
		updated_map_lots[lot_id] = lot
		updated_buyer = Participant.add_asset(updated_buyer, TerrainProcessor.create_land_asset(lot))

	var building_id: String = str(primary_lot.get("building_type", ""))
	if not building_id.is_empty():
		var building_asset_id: String = "%s_%s" % [primary_lot_id, building_id]
		updated_seller = Participant.remove_asset_by_id(updated_seller, building_asset_id)
		var building_data: Dictionary = building_types.get(building_id, {})
		if not building_data.is_empty():
			updated_buyer = Participant.add_asset(
				updated_buyer,
				ConstructionProcessor.create_building_asset(building_asset_id, updated_map_lots.get(primary_lot_id, primary_lot), building_data)
			)

	updated_seller = Participant.record_transaction(
		updated_seller,
		_create_transaction(transaction_date, "private_sale_income", final_price, "Venda privada do ativo %s" % primary_lot_id, "income", "auction", primary_lot_id)
	)
	updated_buyer = Participant.record_transaction(
		updated_buyer,
		_create_transaction(transaction_date, "private_sale_purchase", -final_price, "Compra privada do ativo %s" % primary_lot_id, "expense", "auction", primary_lot_id)
	)

	return {
		"ok": true,
		"map_lots": updated_map_lots,
		"seller": updated_seller,
		"buyer": updated_buyer
	}

static func _create_concession_asset(auction: Dictionary) -> Dictionary:
	var concession_id: String = str(auction.get("concession_id", ""))
	var concession: Dictionary = AuctionProcessor.get_concession_state(concession_id)
	var final_price: float = float(auction.get("final_price", auction.get("current_bid", 0.0)))
	var monthly_revenue: float = float(auction.get("monthly_revenue", concession.get("monthly_revenue", 0.0)))
	var monthly_cost: float = float(auction.get("monthly_cost", concession.get("monthly_cost", 0.0)))
	return {
		"id": "concession_%s_%s" % [concession_id, str(auction.get("id", ""))],
		"type": "concession",
		"asset_type": "concession",
		"category": "concession",
		"concession_id": concession_id,
		"name": str(concession.get("name", auction.get("concession_name", concession_id))),
		"service_type": str(concession.get("service_type", auction.get("service_type", ""))),
		"company_id": str(auction.get("company_id", concession.get("company_id", ""))),
		"company_name": str(auction.get("company_name", concession.get("company_name", concession.get("name", concession_id)))),
		"listed_ticker": str(auction.get("listed_ticker", concession.get("listed_ticker", ""))),
		"initial_controller_id": str(auction.get("initial_controller_id", concession.get("initial_controller_id", "imperio"))),
		"current_controller_id": str(auction.get("winner_id", auction.get("current_controller_id", ""))),
		"previous_controller_id": str(auction.get("current_controller_id", "imperio")),
		"ownership_status": "participant_controlled_listed",
		"market_value": max(final_price, float(auction.get("appraisal_value", concession.get("market_value", 0.0)))),
		"purchase_price": final_price,
		"monthly_revenue": monthly_revenue,
		"monthly_cost": monthly_cost,
		"monthly_income": monthly_revenue - monthly_cost,
		"market_driver_score": float(auction.get("market_driver_score", 0.0)),
		"market_driver_summary": str(auction.get("market_driver_summary", "")),
		"service_load": float(auction.get("service_load", 0.0)),
		"tariff_revenue_estimate": float(auction.get("tariff_revenue_estimate", 0.0)),
		"operational_cost_estimate": float(auction.get("operational_cost_estimate", 0.0)),
		"operational_margin_estimate": float(auction.get("operational_margin_estimate", 0.0)),
		"failure_risk": float(auction.get("failure_risk", 0.0)),
		"fiscalization_pressure": float(auction.get("fiscalization_pressure", 0.0)),
		"service_coverage_target": int(auction.get("service_coverage_target", 0)),
		"service_coverage_neighborhood_ids": auction.get("service_coverage_neighborhood_ids", []),
		"service_coverage_neighborhood_count": int(auction.get("service_coverage_neighborhood_count", 0)),
		"service_coverage_summary": str(auction.get("service_coverage_summary", "")),
		"term_years": int(auction.get("term_years", concession.get("term_years", 5))),
		"remaining_months": int(auction.get("term_years", concession.get("term_years", 5))) * 12,
		"source_module": "auction",
		"status": "active"
	}

static func _create_transaction(
	transaction_date: String,
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	source_module: String = "",
	asset_id: String = ""
) -> Dictionary:
	return {
		"date": transaction_date,
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": source_module,
		"asset_id": asset_id
	}
