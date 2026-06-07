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
const AUCTION_BID_EXTENSION_DAYS := 1
const PUBLIC_LAND_START_BID_FACTOR := 0.70
const PUBLIC_LAND_AUCTION_DURATION_DAYS := 1
const CONCESSION_AUCTION_DURATION_DAYS := 1
const PRIVATE_SALE_DURATION_DAYS := 1
const PRIVATE_SALE_MIN_BID_FACTOR := 0.80

const DEFAULT_CONCESSIONS := {
	"energia_urbana": {
		"id": "energia_urbana",
		"name": "Concessao de Energia Urbana",
		"service_type": "energia",
		"company_id": "energia_imperial",
		"company_name": "Energia Imperial",
		"listed_ticker": "ENIP3",
		"initial_controller_id": "imperio",
		"current_controller_id": "imperio",
		"ownership_status": "imperial_owned_listed",
		"minimum_bid": 450000.0,
		"market_value": 900000.0,
		"term_years": 5,
		"monthly_revenue": 8500.0,
		"monthly_cost": 3200.0
	},
	"agua_saneamento": {
		"id": "agua_saneamento",
		"name": "Concessao de Agua e Saneamento",
		"service_type": "agua_saneamento",
		"company_id": "aguas_do_reino",
		"company_name": "Aguas do Reino",
		"listed_ticker": "AGUA3",
		"initial_controller_id": "imperio",
		"current_controller_id": "imperio",
		"ownership_status": "imperial_owned_listed",
		"minimum_bid": 380000.0,
		"market_value": 760000.0,
		"term_years": 5,
		"monthly_revenue": 7200.0,
		"monthly_cost": 2800.0
	},
	"telecom_urbana": {
		"id": "telecom_urbana",
		"name": "Concessao de Telecom Urbana",
		"service_type": "telecom",
		"company_id": "conecta_ip",
		"company_name": "Conecta IP",
		"listed_ticker": "CONE3",
		"initial_controller_id": "imperio",
		"current_controller_id": "imperio",
		"ownership_status": "imperial_owned_listed",
		"minimum_bid": 310000.0,
		"market_value": 620000.0,
		"term_years": 4,
		"monthly_revenue": 6100.0,
		"monthly_cost": 2300.0
	},
	"gas_urbano": {
		"id": "gas_urbano",
		"name": "Concessao de Gas Urbano",
		"service_type": "gas",
		"company_id": "gas_imperial",
		"company_name": "Gas Imperial",
		"listed_ticker": "GASI3",
		"initial_controller_id": "imperio",
		"current_controller_id": "imperio",
		"ownership_status": "imperial_owned_listed",
		"minimum_bid": 260000.0,
		"market_value": 520000.0,
		"term_years": 4,
		"monthly_revenue": 5000.0,
		"monthly_cost": 2100.0
	},
	"coleta_urbana": {
		"id": "coleta_urbana",
		"name": "Concessao de Coleta Urbana",
		"service_type": "coleta",
		"company_id": "coleta_real",
		"company_name": "Coleta Real",
		"listed_ticker": "COLE3",
		"initial_controller_id": "imperio",
		"current_controller_id": "imperio",
		"ownership_status": "imperial_owned_listed",
		"minimum_bid": 220000.0,
		"market_value": 440000.0,
		"term_years": 2,
		"monthly_revenue": 4200.0,
		"monthly_cost": 1900.0
	}
}

# ═══════════════════════════════════════════════════════════
# API Pública
# ═══════════════════════════════════════════════════════════

## Retorna snapshot dos leilões.
static func get_auctions_snapshot(auctions: Dictionary) -> Dictionary:
	return auctions.duplicate(true)

## Retorna o estado de um leilão.
static func get_auction_state(auctions: Dictionary, auction_id: String) -> Dictionary:
	return auctions.get(auction_id, {}).duplicate(true)

static func get_concession_catalog() -> Dictionary:
	return DEFAULT_CONCESSIONS.duplicate(true)

static func get_concession_state(concession_id: String) -> Dictionary:
	return DEFAULT_CONCESSIONS.get(concession_id, {}).duplicate(true)

## Retorna leilão ativo de um lote, se existir.
static func get_active_auction_for_lot(auctions: Dictionary, lot_id: String) -> Dictionary:
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("lot_id", "")) == lot_id and str(auction.get("status", "")) == "active":
			return auction.duplicate(true)
	return {}

static func get_current_auction_for_lot(auctions: Dictionary, lot_id: String) -> Dictionary:
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("lot_id", "")) != lot_id:
			continue
		if str(auction.get("status", "")) == "active":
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
		if str(auction.get("type", "")) == "concession":
			continue
		if str(auction.get("highest_bidder_id", "")) == participant_id:
			count += 1
	return count

static func get_active_concession_auction_count(auctions: Dictionary, participant_id: String) -> int:
	var count := 0
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue
		if str(auction.get("type", "")) != "concession":
			continue
		if str(auction.get("highest_bidder_id", "")) == participant_id or str(auction.get("requested_by", "")) == participant_id:
			count += 1
	return count

static func get_active_sale_auction_count(auctions: Dictionary, participant_id: String) -> int:
	var count := 0
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue
		if str(auction.get("type", "")) != "private_sale":
			continue
		if str(auction.get("seller_id", "")) == participant_id:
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

	var existing: Dictionary = get_active_auction_for_lot(auctions, lot_id)
	if not existing.is_empty():
		return {"ok": false, "reason": "Lote ja possui leilao ativo.", "lot_id": lot_id, "auction_id": existing.get("id", "")}

	var auction_id: String = create_auction_id(lot_id, auctions.size())
	var appraisal_value: float = float(lot.get("price", 0.0))
	var minimum_bid: float = max(1.0, round(appraisal_value * PUBLIC_LAND_START_BID_FACTOR))
	var duration_days: int = get_public_land_auction_duration_days(lot)
	var auction: Dictionary = {
		"id": auction_id,
		"type": "public_land",
		"status": "active",
		"seller_id": "imperio",
		"lot_id": lot_id,
		"requested_by": requested_by,
		"minimum_bid": minimum_bid,
		"appraisal_value": appraisal_value,
		"reserve_price": appraisal_value,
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

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	var updated_lot: Dictionary = lot.duplicate(true)
	updated_lot["status"] = "in_auction"
	updated_lot["visual_state"] = "em_leilao_publico"

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
	}

static func start_concession_auction(
	auctions: Dictionary,
	concession_id: String,
	requested_by: String,
	created_date: String,
	concession_override: Dictionary = {}
) -> Dictionary:
	var concession: Dictionary = concession_override.duplicate(true) if not concession_override.is_empty() else get_concession_state(concession_id)
	if concession.is_empty():
		return {"ok": false, "reason": "Concessao inexistente.", "concession_id": concession_id}

	for auction_value in auctions.values():
		if typeof(auction_value) != TYPE_DICTIONARY:
			continue
		var auction: Dictionary = auction_value
		if str(auction.get("status", "")) == "active" and str(auction.get("type", "")) == "concession" and str(auction.get("concession_id", "")) == concession_id:
			return {
				"ok": false,
				"reason": "Concessao ja possui leilao ativo.",
				"concession_id": concession_id,
				"auction_id": str(auction.get("id", ""))
			}

	var auction_id: String = create_auction_id("concession_%s" % concession_id, auctions.size())
	var auction: Dictionary = {
		"id": auction_id,
		"type": "concession",
		"status": "active",
		"seller_id": "imperio",
		"concession_id": concession_id,
		"concession_name": str(concession.get("name", concession_id)),
		"service_type": str(concession.get("service_type", "")),
		"company_id": str(concession.get("company_id", "")),
		"company_name": str(concession.get("company_name", concession.get("name", concession_id))),
		"listed_ticker": str(concession.get("listed_ticker", "")),
		"initial_controller_id": str(concession.get("initial_controller_id", "imperio")),
		"current_controller_id": str(concession.get("current_controller_id", "imperio")),
		"ownership_status": str(concession.get("ownership_status", "imperial_owned_listed")),
		"requested_by": requested_by,
		"minimum_bid": float(concession.get("minimum_bid", 0.0)),
		"appraisal_value": float(concession.get("market_value", 0.0)),
		"reserve_price": float(concession.get("minimum_bid", 0.0)),
		"monthly_revenue": float(concession.get("monthly_revenue", 0.0)),
		"monthly_cost": float(concession.get("monthly_cost", 0.0)),
		"market_driver_score": float(concession.get("market_driver_score", 0.0)),
		"market_driver_summary": str(concession.get("market_driver_summary", "")),
		"service_load": float(concession.get("service_load", 0.0)),
		"tariff_revenue_estimate": float(concession.get("tariff_revenue_estimate", 0.0)),
		"operational_cost_estimate": float(concession.get("operational_cost_estimate", 0.0)),
		"operational_margin_estimate": float(concession.get("operational_margin_estimate", 0.0)),
		"failure_risk": float(concession.get("failure_risk", 0.0)),
		"fiscalization_pressure": float(concession.get("fiscalization_pressure", 0.0)),
		"service_coverage_target": int(concession.get("service_coverage_target", 0)),
		"service_coverage_neighborhood_ids": concession.get("service_coverage_neighborhood_ids", []),
		"service_coverage_neighborhood_count": int(concession.get("service_coverage_neighborhood_count", 0)),
		"service_coverage_summary": str(concession.get("service_coverage_summary", "")),
		"minimum_increment": AUCTION_MIN_INCREMENT,
		"current_bid": 0.0,
		"highest_bidder_id": "",
		"bids": [],
		"created_date": created_date,
		"duration_days": CONCESSION_AUCTION_DURATION_DAYS,
		"days_remaining": CONCESSION_AUCTION_DURATION_DAYS,
		"term_years": int(concession.get("term_years", 5)),
		"winner_id": "",
		"final_price": 0.0
	}

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"concession": concession.duplicate(true)
	}

static func get_private_sale_asking_price(lot: Dictionary) -> float:
	var sale_market_value := float(lot.get("sale_market_value", lot.get("taxable_market_value", 0.0)))
	if sale_market_value > 0.0:
		return max(1.0, round(sale_market_value))
	var land_price: float = float(lot.get("price", 0.0))
	var building_cost: float = float(lot.get("building_cost", 0.0))
	var market_value: float = float(lot.get("market_value", 0.0))
	var base_value: float = max(market_value, land_price + building_cost, land_price)
	return max(1.0, round(base_value * 1.05))

static func start_private_sale_auction(
	auctions: Dictionary,
	lot: Dictionary,
	lot_id: String,
	seller_id: String,
	asking_price: float,
	created_date: String
) -> Dictionary:
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if seller_id.is_empty():
		return {"ok": false, "reason": "Vendedor inexistente.", "lot_id": lot_id}
	if str(lot.get("owner_id", "")) != seller_id:
		return {"ok": false, "reason": "Participante nao e dono do ativo.", "lot_id": lot_id, "seller_id": seller_id}
	if str(lot.get("status", "")) != "owned":
		return {"ok": false, "reason": "Ativo indisponivel para venda privada.", "lot_id": lot_id}
	if not str(lot.get("reserved_by_lot_id", "")).is_empty():
		return {"ok": false, "reason": "Lote anexado deve ser vendido pelo lote principal.", "lot_id": lot_id}

	var existing: Dictionary = get_current_auction_for_lot(auctions, lot_id)
	if not existing.is_empty():
		return {"ok": false, "reason": "Ativo ja possui leilao/venda em aberto.", "lot_id": lot_id, "auction_id": existing.get("id", "")}

	var final_asking_price: float = asking_price if asking_price > 0.0 else get_private_sale_asking_price(lot)
	var minimum_bid: float = max(1.0, round(final_asking_price * PRIVATE_SALE_MIN_BID_FACTOR))
	var auction_id: String = create_auction_id("sale_%s" % lot_id, auctions.size())
	var auction: Dictionary = {
		"id": auction_id,
		"type": "private_sale",
		"status": "active",
		"private_status": "aberto",
		"seller_id": seller_id,
		"lot_id": lot_id,
		"requested_by": seller_id,
		"asking_price": final_asking_price,
		"minimum_bid": minimum_bid,
		"appraisal_value": final_asking_price,
		"reserve_price": final_asking_price,
		"minimum_increment": AUCTION_MIN_INCREMENT,
		"current_bid": 0.0,
		"highest_bidder_id": "",
		"bids": [],
		"created_date": created_date,
		"duration_days": PRIVATE_SALE_DURATION_DAYS,
		"days_remaining": PRIVATE_SALE_DURATION_DAYS,
		"winner_id": "",
		"final_price": 0.0
	}

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	var updated_lot: Dictionary = lot.duplicate(true)
	updated_lot["status"] = "in_auction"
	updated_lot["visual_state"] = "em_leilao_privado"
	updated_lot["sale_asking_price"] = final_asking_price

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
	}

## Calcula o menor lance aceitável para o estado atual do leilão.
static func get_required_bid(auction: Dictionary) -> float:
	var minimum_bid: float = float(auction.get("minimum_bid", 0.0))
	var current_bid: float = float(auction.get("current_bid", 0.0))
	var minimum_increment: float = float(auction.get("minimum_increment", AUCTION_MIN_INCREMENT))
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
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}

	var required_bid: float = get_required_bid(auction)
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

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true)
	}

## Fecha leilão ativo sem lances e libera o lote.
static func finalize_without_bids(auctions: Dictionary, auction_id: String, lot: Dictionary) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id}

	auction["status"] = "closed_no_bids"

	var updated_lot: Dictionary = lot.duplicate(true)
	updated_lot["status"] = "available"
	updated_lot["visual_state"] = "terreno_vazio"

	var updated_auctions: Dictionary = auctions.duplicate(true)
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
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id}
	if winner_id.is_empty():
		return finalize_without_bids(auctions, auction_id, lot)

	var final_price: float = float(auction.get("current_bid", 0.0))
	auction["status"] = "closed"
	auction["winner_id"] = winner_id
	auction["final_price"] = final_price

	var updated_lot: Dictionary = lot.duplicate(true)
	updated_lot["status"] = "owned"
	updated_lot["owner_id"] = winner_id
	updated_lot["visual_state"] = "terreno_vazio"

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot,
		"winner_id": winner_id,
		"final_price": final_price
	}

static func finalize_concession_without_bids(auctions: Dictionary, auction_id: String) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if str(auction.get("type", "")) != "concession":
		return {"ok": false, "reason": "Leilao nao e de concessao.", "auction_id": auction_id}

	auction["status"] = "closed_no_bids"

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true)
	}

static func finalize_concession_with_winner(auctions: Dictionary, auction_id: String, winner_id: String) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if str(auction.get("type", "")) != "concession":
		return {"ok": false, "reason": "Leilao nao e de concessao.", "auction_id": auction_id}
	if winner_id.is_empty():
		return finalize_concession_without_bids(auctions, auction_id)

	var final_price: float = float(auction.get("current_bid", 0.0))
	auction["status"] = "closed"
	auction["winner_id"] = winner_id
	auction["final_price"] = final_price

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"winner_id": winner_id,
		"final_price": final_price
	}

static func close_private_sale_without_bids(auctions: Dictionary, auction_id: String, lot: Dictionary) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("type", "")) != "private_sale":
		return {"ok": false, "reason": "Leilao nao e venda privada.", "auction_id": auction_id}
		if str(auction.get("status", "")) != "active":
			return {"ok": false, "reason": "Venda privada nao esta aberta.", "auction_id": auction_id}

	auction["status"] = "closed_no_bids"
	auction["private_status"] = "cancelado"

	var updated_lot: Dictionary = _restore_private_sale_lot_state(lot, str(auction.get("seller_id", "")))
	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
	}

static func expire_private_sale(auctions: Dictionary, auction_id: String, lot: Dictionary) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("type", "")) != "private_sale":
		return {"ok": false, "reason": "Leilao nao e venda privada.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Venda privada nao esta ativa.", "auction_id": auction_id}

	auction["status"] = "expired"
	auction["private_status"] = "expirado_sem_aceite"
	auction["days_remaining"] = 0
	auction["winner_id"] = ""
	auction["final_price"] = 0.0

	var updated_lot: Dictionary = _restore_private_sale_lot_state(lot, str(auction.get("seller_id", "")))
	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
	}

static func accept_private_sale(auctions: Dictionary, auction_id: String, lot: Dictionary, seller_id: String) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("type", "")) != "private_sale":
		return {"ok": false, "reason": "Leilao nao e venda privada.", "auction_id": auction_id}
	if str(auction.get("seller_id", "")) != seller_id:
		return {"ok": false, "reason": "Somente o vendedor pode aceitar a proposta.", "auction_id": auction_id}
	if str(auction.get("highest_bidder_id", "")).is_empty():
		return {"ok": false, "reason": "Venda privada sem proposta para aceitar.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Venda privada nao esta aberta.", "auction_id": auction_id}
	if int(auction.get("days_remaining", 0)) <= 0:
		return {"ok": false, "reason": "Prazo da venda privada encerrado.", "auction_id": auction_id}

	var buyer_id: String = str(auction.get("highest_bidder_id", ""))
	var final_price: float = float(auction.get("current_bid", 0.0))
	auction["status"] = "closed"
	auction["private_status"] = "aceito"
	auction["winner_id"] = buyer_id
	auction["final_price"] = final_price

	var updated_lot: Dictionary = _restore_private_sale_lot_state(lot, buyer_id)
	updated_lot["owner_id"] = buyer_id

	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot,
		"seller_id": seller_id,
		"buyer_id": buyer_id,
		"final_price": final_price
	}

static func reject_private_sale(auctions: Dictionary, auction_id: String, lot: Dictionary, seller_id: String) -> Dictionary:
	var auction: Dictionary = get_auction_state(auctions, auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("type", "")) != "private_sale":
		return {"ok": false, "reason": "Leilao nao e venda privada.", "auction_id": auction_id}
	if str(auction.get("seller_id", "")) != seller_id:
		return {"ok": false, "reason": "Somente o vendedor pode recusar a proposta.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Venda privada nao esta aberta.", "auction_id": auction_id}
	if int(auction.get("days_remaining", 0)) <= 0:
		return {"ok": false, "reason": "Prazo da venda privada encerrado.", "auction_id": auction_id}

	auction["status"] = "rejected"
	auction["private_status"] = "recusado"

	var updated_lot: Dictionary = _restore_private_sale_lot_state(lot, seller_id)
	var updated_auctions: Dictionary = auctions.duplicate(true)
	updated_auctions[auction_id] = auction.duplicate(true)

	return {
		"ok": true,
		"auctions": updated_auctions,
		"auction": auction.duplicate(true),
		"lot": updated_lot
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

		var updated: Dictionary = auction.duplicate(true)
		var days_remaining: int = int(updated.get("days_remaining", updated.get("duration_days", 1)))
		days_remaining = max(0, days_remaining - 1)
		updated["days_remaining"] = days_remaining

		if days_remaining <= 0:
			expired.append(auction_id)

		updated_auctions[auction_id] = updated

	return {
		"updated_auctions": updated_auctions,
		"expired": expired
	}

## Retorna a duração em dias de um leilão público.
static func get_public_land_auction_duration_days(_lot: Dictionary) -> int:
	return PUBLIC_LAND_AUCTION_DURATION_DAYS

## Cria um ID único para um leilão baseado no lote e contagem atual.
static func create_auction_id(lot_id: String, current_auction_count: int) -> String:
	var normalized_lot_id: String = lot_id.to_lower()
	return "auction_%s_%04d" % [normalized_lot_id, current_auction_count + 1]

static func _restore_private_sale_lot_state(lot: Dictionary, owner_id: String) -> Dictionary:
	var updated_lot: Dictionary = lot.duplicate(true)
	updated_lot["owner_id"] = owner_id
	updated_lot["status"] = "owned"
	updated_lot.erase("sale_asking_price")
	if not str(updated_lot.get("building_type", "")).is_empty():
		updated_lot["visual_state"] = "ativo_concluido"
	else:
		updated_lot["visual_state"] = "terreno_vazio"
	return updated_lot
