## PanelRegistry — Catálogo Central de Painéis
##
## Contém o registro oficial de todos os painéis da interface.
## Cada entrada define: título, tipo, dock, cena e metadados.

extends RefCounted
class_name PanelRegistry

## Dicionário completo de painéis registrados.
const PANELS: Dictionary = {
	# ─── Dashboard fixo no LeftDock ─────────────────────
	"dashboard": {
		"title": "Resumo",
		"icon": "▦",
		"type": "dashboard",
		"dock": "left",
		"scene": "res://scenes/ui/DashboardPanel.tscn"
	},
	# ─── Conteúdo aberto no RightDock ───────────────────
	"lot_info": {
		"title": "Lote",
		"icon": "▣",
		"type": "contextual",
		"dock": "right",
		"scene": "res://scenes/ui/LotInfoPanel.tscn"
	},
	"bills": {
		"title": "Contas",
		"icon": "💰",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/BillsPanel.tscn"
	},
	"management_center": {
		"title": "Central",
		"icon": "▤",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/ManagementLauncherPanel.tscn"
	},
	"financial_stmt": {
		"title": "Extrato",
		"icon": "📄",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/FinancialStatementPanel.tscn"
	},
	"portfolio": {
		"title": "Carteira",
		"icon": "📋",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/PortfolioPanel.tscn"
	},
	"venture_returns": {
		"title": "Empreend.",
		"icon": "🏗",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/VentureReturnsPanel.tscn"
	},
	# ─── Right Dock ───────────────────────────────────
	"region_info": {
		"title": "Região",
		"icon": "📊",
		"type": "contextual",
		"dock": "right",
		"scene": "res://scenes/ui/RegionalInfoPanel.tscn"
	},
	"gazeta": {
		"title": "Gazeta",
		"icon": "📰",
		"type": "gazeta",
		"dock": "right",
		"scene": "res://scenes/ui/GazetaPanel.tscn"
	},
	"npc_panel": {
		"title": "NPCs",
		"icon": "👥",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/NPCPanel.tscn"
	},
	"auctions": {
		"title": "Leilões",
		"icon": "⚖",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/AuctionsPanel.tscn"
	},
	"bank": {
		"title": "Banco",
		"icon": "🏦",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/BankPanel.tscn"
	},
	"professionals": {
		"title": "Equipe",
		"icon": "🧰",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/ProfessionalsPanel.tscn"
	},
	"governance": {
		"title": "Gov.",
		"icon": "🏛",
		"type": "system",
		"dock": "right",
		"scene": "res://scenes/ui/GovernancePanel.tscn"
	},
	# ─── Modais ────────────────────────────────────────
	"confirm_purchase": {
		"title": "Confirmar Compra",
		"type": "modal",
		"dock": "modal",
		"scene": ""
	},
	"confirm_bid": {
		"title": "Confirmar Lance",
		"type": "modal",
		"dock": "modal",
		"scene": ""
	},
	"pay_bill": {
		"title": "Pagar Conta",
		"type": "modal",
		"dock": "modal",
		"scene": ""
	}
}

## Retorna os dados de um painel pelo ID.
static func get_panel(panel_id: String) -> Dictionary:
	var result: Dictionary = PANELS.get(panel_id, {})
	if result.is_empty():
		push_warning("PanelRegistry: painel '%s' não encontrado." % panel_id)
	return result

## Retorna todos os painéis de um dock específico.
static func get_panels_by_dock(dock_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for panel_id: String in PANELS.keys():
		var panel: Dictionary = PANELS[panel_id]
		if str(panel.get("dock", "")) == dock_id:
			result.append(panel)
	return result

## Verifica se um painel está registrado.
static func is_registered(panel_id: String) -> bool:
	return PANELS.has(panel_id)

## Retorna os IDs dos painéis de um dock.
static func get_panel_ids_by_dock(dock_id: String) -> Array[String]:
	var result: Array[String] = []
	for panel_id: String in PANELS.keys():
		var panel: Dictionary = PANELS[panel_id]
		if str(panel.get("dock", "")) == dock_id:
			result.append(panel_id)
	return result
