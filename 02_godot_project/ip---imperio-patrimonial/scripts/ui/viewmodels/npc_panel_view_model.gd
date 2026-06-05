## NPCPanelViewModel — ViewModel do Painel de Oponentes
##
## Transforma dados crus dos NPCs em dados prontos
## para o NPCPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name NPCPanelViewModel

const Participant := preload("res://scripts/participants/participant.gd")

# ═══════════════════════════════════════════
# Constants — Níveis
# ═══════════════════════════════════════════

const LEVEL_COLORS := {
	Participant.LEVEL_APPRENTICE: Color(0.6, 0.6, 0.6),
	Participant.LEVEL_BRONZE: Color(0.8, 0.6, 0.3),
	Participant.LEVEL_SILVER: Color(0.6, 0.6, 0.9),
	Participant.LEVEL_GOLD: Color(1.0, 0.8, 0.2),
}

const LEGAL_COLORS := {
	"regular": Color(0.3, 0.9, 0.3),
	"notificado": Color(0.9, 0.7, 0.3),
	"restrito": Color(0.9, 0.4, 0.3),
	"bloqueado": Color(0.6, 0.2, 0.2),
	"inadimplente": Color(0.9, 0.3, 0.3),
}

const LEGAL_LABELS := {
	"regular": "Regular",
	"notificado": "Notificado",
	"restrito": "Restrito",
	"bloqueado": "Bloqueado",
	"inadimplente": "Inadimplente",
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o NPCPanel.
##
## [param npcs] Array de Dictionaries com dados dos NPCs.
##   Cada npc: { "id": String, "name": String, "personality": String,
##               "cash": float, "net_worth": float, "level": int,
##               "asset_count": int, "legal_state": String,
##               "reputation": float, "is_active": bool }
##
## [return] Dictionary formatado.
static func build(npcs: Array) -> Dictionary:
	var npc_list: Array[Dictionary] = []
	var total_net_worth: float = 0.0
	var active_count: int = 0
	var top_npc_name: String = "---"
	var top_npc_worth: float = 0.0

	for npc: Dictionary in npcs:
		var npc_id: String = BasePanelViewModel.safe_string(npc, "id", "npc_unknown")
		var name: String = BasePanelViewModel.safe_string(npc, "name", "NPC")
		var personality: String = BasePanelViewModel.safe_string(npc, "personality", "neutro")
		var cash: float = BasePanelViewModel.safe_float(npc, "cash", 0.0)
		var net_worth: float = BasePanelViewModel.safe_float(npc, "net_worth", 0.0)
		var level: int = BasePanelViewModel.safe_int(npc, "level", 1)
		var asset_count: int = BasePanelViewModel.safe_int(npc, "asset_count", 0)
		var legal_state: String = BasePanelViewModel.safe_string(npc, "legal_state", "regular")
		var reputation: float = BasePanelViewModel.safe_float(npc, "reputation", 50.0)
		var is_active: bool = BasePanelViewModel.safe_bool(npc, "is_active", true)

		total_net_worth += net_worth
		if is_active:
			active_count += 1

		if net_worth > top_npc_worth:
			top_npc_worth = net_worth
			top_npc_name = name

		# Estado legal
		var legal_label: String = LEGAL_LABELS.get(legal_state, legal_state.capitalize())
		var legal_color: Color = LEGAL_COLORS.get(legal_state, Color(0.6, 0.6, 0.6))

		# Nível
		var level_name: String = _get_short_level_name(level)
		var level_color: Color = LEVEL_COLORS.get(level, Color(0.6, 0.6, 0.6))

		# Reputação visual
		var rep_color: Color
		if reputation >= 70.0:
			rep_color = Color(0.3, 0.9, 0.3)
		elif reputation >= 40.0:
			rep_color = Color(0.9, 0.7, 0.3)
		else:
			rep_color = Color(0.9, 0.3, 0.3)

		npc_list.append({
			"id": npc_id,
			"name": name,
			"personality": personality.capitalize(),
			"personality_icon": _get_personality_icon(personality),
			"cash_label": "Caixa: %s" % BasePanelViewModel.format_money_short(cash),
			"net_worth_label": "Patrimônio: %s" % BasePanelViewModel.format_money_short(net_worth),
			"net_worth": net_worth,
			"level_name": level_name,
			"level_color": level_color,
			"level": level,
			"asset_count": asset_count,
			"asset_label": "%d ativo(s)" % asset_count,
			"legal_state": legal_label,
			"legal_color": legal_color,
			"reputation_label": "Reputação: %s" % BasePanelViewModel.format_percent(reputation),
			"reputation_color": rep_color,
			"reputation": reputation,
			"is_active": is_active,
			"status_icon": "🟢" if is_active else "🔴",
		})

	# Ordena: maior patrimônio primeiro
	npc_list.sort_custom(func(a, b): return a.net_worth > b.net_worth)

	return {
		"npc_list": npc_list,
		"count": npc_list.size(),
		"active_count": active_count,
		"total_net_worth_label": "Patrimônio total dos NPCs: %s" % BasePanelViewModel.format_money_short(total_net_worth),
		"top_npc": top_npc_name,
		"top_npc_worth": top_npc_worth,
		"has_npcs": not npcs.is_empty(),
		"empty_text": "Nenhum NPC encontrado.",
	}

## Retorna ícone baseado na personalidade do NPC.
static func _get_personality_icon(personality: String) -> String:
	match personality.to_lower():
		"patrimonialista":
			return "🏛️"
		"especulador":
			return "📈"
		"conservador":
			return "🛡️"
		"empreendedor":
			return "💼"
		"rival":
			return "⚔️"
		"parceiro":
			return "🤝"
		"neutro":
			return "⚖️"
		_:
			return "👤"

static func _get_short_level_name(level: int) -> String:
	var full_name := Participant.get_level_name(level)
	if full_name.is_empty() or full_name == "Desconhecido":
		return "Nível %d" % level
	return full_name.split("/")[0].strip_edges()
