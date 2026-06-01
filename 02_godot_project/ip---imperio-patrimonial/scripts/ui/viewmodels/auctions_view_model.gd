## AuctionsViewModel — ViewModel do Painel de Leilões
##
## Transforma dados crus dos leilões ativos em dados prontos
## para o AuctionsPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name AuctionsViewModel

# ═══════════════════════════════════════════
# Constants — Cores
# ═══════════════════════════════════════════

const STATUS_COLORS := {
	"active": Color(0.3, 0.9, 0.3),
	"closed": Color(0.5, 0.5, 0.6),
	"closed_no_bids": Color(0.6, 0.3, 0.3),
	"pending": Color(0.9, 0.7, 0.3),
}

const CLASS_COLORS := {
	"S": Color(1.0, 0.8, 0.2),
	"A": Color(0.8, 0.4, 0.2),
	"B": Color(0.4, 0.7, 1.0),
	"C": Color(0.4, 0.8, 0.4),
	"D": Color(0.6, 0.6, 0.6),
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o AuctionsPanel.
##
## [param auctions] Array de Dictionaries com leilões.
##   Cada auction: { "id": String, "lot_id": String,
##                   "minimum_bid": float, "current_bid": float,
##                   "highest_bidder_id": String, "days_remaining": int,
##                   "status": String, "location_class": String,
##                   "neighborhood": String, "vocation": String,
##                   "total_bids": int }
##
## [param player_id] String — ID do jogador para identificar lances próprios.
##
## [return] Dictionary formatado.
static func build(auctions: Array, player_id: String = "player") -> Dictionary:
	var auction_list: Array[Dictionary] = []
	var active_count: int = 0
	var player_bid_count: int = 0
	var highest_bid_total: float = 0.0

	for auction: Dictionary in auctions:
		var lot_id: String = BasePanelViewModel.safe_string(auction, "lot_id", "---")
		var min_bid: float = BasePanelViewModel.safe_float(auction, "minimum_bid", 0.0)
		var current_bid: float = BasePanelViewModel.safe_float(auction, "current_bid", min_bid)
		var highest_bidder: String = BasePanelViewModel.safe_string(auction, "highest_bidder_id", "")
		var days_remaining: int = BasePanelViewModel.safe_int(auction, "days_remaining", 0)
		var status: String = BasePanelViewModel.safe_string(auction, "status", "active")
		var location_class: String = BasePanelViewModel.safe_string(auction, "location_class", "D")
		var neighborhood: String = BasePanelViewModel.safe_string(auction, "neighborhood", "---")
		var vocation: String = BasePanelViewModel.safe_string(auction, "vocation", "---")
		var total_bids: int = BasePanelViewModel.safe_int(auction, "total_bids", 0)

		var is_active: bool = (status == "active")
		var is_own_bid: bool = (highest_bidder == player_id)

		if is_active:
			active_count += 1
		if is_own_bid:
			player_bid_count += 1
			highest_bid_total += current_bid

		# Status label
		var status_label: String = ""
		match status:
			"active":
				status_label = "Ativo — %d dia(s)" % days_remaining
			"closed":
				status_label = "Fechado"
			"closed_no_bids":
				status_label = "Sem lances"
			"pending":
				status_label = "Pendente"
			_:
				status_label = status.capitalize()

		# Classe
		var class_color: Color = CLASS_COLORS.get(location_class, Color(0.6, 0.6, 0.6))

		# Líder
		var leader_display: String = "Você" if is_own_bid else BasePanelViewModel.translate_owner(highest_bidder)

		auction_list.append({
			"id": BasePanelViewModel.safe_string(auction, "id", ""),
			"lot_id": lot_id,
			"minimum_bid_label": "Mínimo: %s" % BasePanelViewModel.format_money(min_bid),
			"minimum_bid": min_bid,
			"current_bid_label": "Lance atual: %s" % BasePanelViewModel.format_money(current_bid),
			"current_bid": current_bid,
			"bid_increment_label": "Incremento: %s" % BasePanelViewModel.format_money(current_bid * 0.1),
			"highest_bidder": highest_bidder,
			"leader": leader_display,
			"days_remaining": days_remaining,
			"days_label": "%d dia(s)" % days_remaining,
			"status": status,
			"status_label": status_label,
			"status_color": STATUS_COLORS.get(status, Color(0.6, 0.6, 0.6)),
			"is_active": is_active,
			"is_own_bid": is_own_bid,
			"class": location_class,
			"class_color": class_color,
			"neighborhood": neighborhood,
			"vocation": vocation,
			"total_bids": total_bids,
			"bids_label": "%d lance(s)" % total_bids,
		})

	# Ordena: ativos primeiro, depois por dias restantes
	auction_list.sort_custom(func(a, b):
		if a.is_active != b.is_active:
			return a.is_active and not b.is_active
		return a.days_remaining < b.days_remaining
	)

	return {
		"auction_list": auction_list,
		"count": auction_list.size(),
		"active_count": active_count,
		"player_bid_count": player_bid_count,
		"highest_bid_total": highest_bid_total,
		"highest_bid_label": "Seus lances: %s" % BasePanelViewModel.format_money(highest_bid_total),
		"has_active": active_count > 0,
		"has_auctions": not auctions.is_empty(),
		"empty_text": "Nenhum leilão ativo no momento.",
	}
