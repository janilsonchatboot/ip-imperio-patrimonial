extends RefCounted

# AuctionProcessor — Processador de Leilões
#
# Módulo 13 — gerencia estado, prazos, lances e fechamento de
# leilões. GameState segue como fachada para participantes, eventos
# e integração com o mapa.
#
# Padrão RefCounted estático (Módulo 6):
# recebe dados, processa regras, retorna resultados.
#
# GameState chama:
#   get_*() — consultas/snapshots de leilão
#   start_public_land_auction() — criação de leilão público imperial
#   place_bid() — aplicação de lance após validações externas
#   finalize_*() — fechamento de leilão com/sem vencedor
#   process_auction_deadlines() — no advance_day()

# Constantes
const AUCTION_MIN_INCREMENT := 1.0
const AUCTION_BID_EXTENSION_DAYS := 2

# ═══════════════════════════════════════════════════════════
# API Pública
# ═══════════════════════════════════════════════════════════

## Retorna snapshot dos leilões.
static func get_auctions_snapshot(auctions: Dictionary) -> Dictionary:
	return auctions.duplicate(true)

## Retorna o estado de um leilão.
static func get_auction_state(auctions: Dictionary, auction_id: String) -> Dictionary:
	return auctions.get(auction_id, {}).duplicate(true)

## Retorna leilão ativo de um lote, se existir.
static func get_active_auction_for_lot(auctions: Dictionary, lot_id: String) -> Dictionary:
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("lot_id", "")) == lot_id and str(auction.get("status", "")) == "active":
			return auction.duplicate(true)
	return {}

## Conta leilões de compra ativos liderados pelo participante.
static func get_active_purchase_auction_count(auctions: Dictionary, participant_id: String) -> int:
	var count := 0
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue
		if str(auction.get("highest_bidder_id", "")) == participant_id:
			count += 1
	return count

## Cria leilão público imperial e retorna os dicionários atualizados.
## Validação de participante/limite operacional fica no GameState.
static func start_public_land_auction(
	auctions: Dictionary,
	lot: Dictionary,
	lot_id: String,
	requested_by: String,
	created_date: String
) -> Dictionary:
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "available":
		return {"ok": false, "reason": "Lote indisponivel para leilao.", "lot_id": lot_id}

	var existing := get_active_auction_for_lot(auctions, lot_id)
	if not existing.is_empty():
		return {"ok": false, "reason": "Lote ja possui leilao ativo.", "lot_id": lot_id, "auction_id": existing.get("id", "")}

	var auction_id := create_auction_id(lot_id, auctions.size())
	var minimum_bid := float(lot.get("price", 0.0))
	var duration_days := get_public_land_auction_duration_days(lot)
	var auction := {
		"id": auction_id,
		"type": "public_land",
		"status": "active",
		"seller_id": "imperio",
		"lot_id": lot_id,
		"requested_by": requested_by,
		"minimum_bid": minimum_bid,
		"minimum_increment": AUCTION_MIN_INCREMENT,
		"current_bid": 0.0,
		"highest_bidder_id": "",
		"bids": [],
		"created_date": created_date,
		"duration_days": duration_days,
		"days_remaining": duration_days,
		"winner_id": "",
		"final_price": 0.0
	}

	var updated_auctions := auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	var updated_lot := lot.duplicate(true)
	updated_lot["status"] = "in_auction"
	updated_lot["visual_state"] = "em_leilao_publico"

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
	}

## Calcula o menor lance aceitável para o estado atual do leilão.
static func get_required_bid(auction: Dictionary) -> float:
	var minimum_bid := float(auction.get("minimum_bid", 0.0))
	var current_bid := float(auction.get("current_bid", 0.0))
	var minimum_increment := float(auction.get("minimum_increment", AUCTION_MIN_INCREMENT))
	return max(minimum_bid, current_bid + minimum_increment)

## Aplica um lance em leilão ativo.
## Validação de participante, caixa e limite operacional fica no GameState.
static func place_bid(
	auctions: Dictionary,
	auction_id: String,
	participant_id: String,
	amount: float,
	bid_date: String
) -> Dictionary:
	var auction := get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}

	var required_bid := get_required_bid(auction)
	if amount < required_bid:
		return {"ok": false, "reason": "Lance abaixo do minimo.", "auction_id": auction_id, "required_bid": required_bid}

	var bids: Array = auction.get("bids", [])
	bids.append({
		"participant_id": participant_id,
		"amount": amount,
		"date": bid_date
	})

	auction["bids"] = bids
	auction["current_bid"] = amount
	auction["highest_bidder_id"] = participant_id
	if int(auction.get("days_remaining", 0)) <= AUCTION_BID_EXTENSION_DAYS:
		auction["days_remaining"] = AUCTION_BID_EXTENSION_DAYS

	var updated_auctions := auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true)
	}

## Fecha leilão ativo sem lances e libera o lote.
static func finalize_without_bids(auctions: Dictionary, auction_id: String, lot: Dictionary) -> Dictionary:
	var auction := get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id}

	auction["status"] = "closed_no_bids"

	var updated_lot := lot.duplicate(true)
	updated_lot["status"] = "available"
	updated_lot["visual_state"] = "terreno_vazio"

	var updated_auctions := auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
	}

## Marca leilão como fechado com vencedor e transfere o lote no domínio do mapa.
## Liquidação financeira e registro de asset ficam no GameState.
static func finalize_with_winner(auctions: Dictionary, auction_id: String, lot: Dictionary, winner_id: String) -> Dictionary:
	var auction := get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id}
	if winner_id.is_empty():
		return finalize_without_bids(auctions, auction_id, lot)

	var final_price := float(auction.get("current_bid", 0.0))
	auction["status"] = "closed"
	auction["winner_id"] = winner_id
	auction["final_price"] = final_price

	var updated_lot := lot.duplicate(true)
	updated_lot["status"] = "owned"
	updated_lot["owner_id"] = winner_id
	updated_lot["visual_state"] = "terreno_vazio"

	var updated_auctions := auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot,
		"winner_id": winner_id,
		"final_price": final_price
	}

## Processa prazos de todos os leilões ativos.
## Decrementa days_remaining e retorna os leilões que expiraram
## (ainda não finalizados — GameState deve chamar finalize_auction).
##
## Parâmetros:
##   auctions: Dictionary — snapshot de auctions (auction_id -> auction)
##
## Retorna:
##   {
##     "updated_auctions": {auction_id: auction_dict, ...},  # leilões com dias decrementados
##     "expired": [auction_id, ...]                         # leilões que expiraram (precisa finalizar)
##   }
static func process_auction_deadlines(auctions: Dictionary) -> Dictionary:
	var updated_auctions: Dictionary = {}
	var expired: Array = []

	for auction_id in auctions.keys():
		var auction: Dictionary = auctions.get(auction_id, {})
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue

		var updated := auction.duplicate(true)
		var days_remaining: int = int(updated.get("days_remaining", updated.get("duration_days", 3)))
		days_remaining = max(0, days_remaining - 1)
		updated["days_remaining"] = days_remaining

		if days_remaining <= 0:
			expired.append(auction_id)

		updated_auctions[auction_id] = updated

	return {
		"updated_auctions": updated_auctions,
		"expired": expired
	}

## Retorna a duração em dias de um leilão público baseado na classe
## de localização do lote.
static func get_public_land_auction_duration_days(lot: Dictionary) -> int:
	var location_class := str(lot.get("location_class", "C"))
	match location_class:
		"S":
			return 3
		"A":
			return 2
		_:
			return 1

## Cria um ID único para um leilão baseado no lote e contagem atual.
static func create_auction_id(lot_id: String, current_auction_count: int) -> String:
	var normalized_lot_id := lot_id.to_lower()
	return "auction_%s_%04d" % [normalized_lot_id, current_auction_count + 1]
