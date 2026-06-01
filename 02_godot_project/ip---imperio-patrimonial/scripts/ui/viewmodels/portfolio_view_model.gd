## PortfolioViewModel — ViewModel da Carteira de Ativos
##
## Transforma dados crus dos ativos do jogador em dados
## prontos para o PortfolioPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name PortfolioViewModel

# ═══════════════════════════════════════════
# Constants — Categorias
# ═══════════════════════════════════════════

const CATEGORY_ICONS := {
	"residential": "🏠",
	"commercial": "🏪",
	"tourism": "🏖️",
	"land": "🗺️",
	"building": "🏗️",
}

const CATEGORY_LABELS := {
	"residential": "Residencial",
	"commercial": "Comercial",
	"tourism": "Turismo",
	"land": "Terreno",
	"building": "Construção",
}

const CATEGORY_COLORS := {
	"residential": Color(0.3, 0.8, 0.5),
	"commercial": Color(0.8, 0.6, 0.3),
	"tourism": Color(0.3, 0.6, 1.0),
	"land": Color(0.5, 0.5, 0.6),
	"building": Color(0.6, 0.4, 1.0),
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o PortfolioPanel.
##
## [param assets] Array de Dictionaries com ativos do jogador.
##   Cada asset: { "id": String, "type": String, "category": String,
##                 "name": String, "location": String,
##                 "market_value": float, "monthly_income": float,
##                 "upt_occupied": int, "upt_capacity": int,
##                 "maturity_pct": float, "demand_pct": float }
##
## [return] Dictionary formatado.
static func build(assets: Array, player_name: String = "Jogador") -> Dictionary:
	var asset_list: Array[Dictionary] = []
	var total_value: float = 0.0
	var total_income: float = 0.0
	var land_count: int = 0
	var building_count: int = 0

	for asset: Dictionary in assets:
		var asset_type: String = BasePanelViewModel.safe_string(asset, "type", "land")
		var category: String = BasePanelViewModel.safe_string(asset, "category", "land")
		var name: String = BasePanelViewModel.safe_string(asset, "name", "Ativo")
		var location: String = BasePanelViewModel.safe_string(asset, "location", "---")
		var market_value: float = BasePanelViewModel.safe_float(asset, "market_value", 0.0)
		var monthly_income: float = BasePanelViewModel.safe_float(asset, "monthly_income", 0.0)
		var upt_occupied: int = BasePanelViewModel.safe_int(asset, "upt_occupied", 0)
		var upt_capacity: int = BasePanelViewModel.safe_int(asset, "upt_capacity", 0)
		var maturity_pct: float = BasePanelViewModel.safe_float(asset, "maturity_pct", 0.0)
		var demand_pct: float = BasePanelViewModel.safe_float(asset, "demand_pct", 0.0)

		total_value += market_value
		total_income += monthly_income

		if asset_type == "land":
			land_count += 1
		else:
			building_count += 1

		# Retorno sobre investimento (ROI mensal)
		var roi_pct: float = 0.0
		if market_value > 0:
			roi_pct = (monthly_income / market_value) * 100.0

		asset_list.append({
			"name": name,
			"type": asset_type,
			"type_icon": CATEGORY_ICONS.get(category, CATEGORY_ICONS.get(asset_type, "📦")),
			"type_label": CATEGORY_LABELS.get(category, CATEGORY_LABELS.get(asset_type, "Ativo")),
			"type_color": CATEGORY_COLORS.get(category, CATEGORY_COLORS.get(asset_type, Color(0.6, 0.6, 0.6))),
			"location": location,
			"value_label": BasePanelViewModel.format_money(market_value),
			"income_label": BasePanelViewModel.format_money(monthly_income),
			"upt_label": "%d/%d UPT" % [upt_occupied, upt_capacity],
			"maturity_label": "Maturação: %s" % BasePanelViewModel.format_percent(maturity_pct),
			"demand_label": "Demanda: %s" % BasePanelViewModel.format_percent(demand_pct),
			"roi_label": "ROI: %s/mês" % BasePanelViewModel.format_percent(roi_pct),
			"market_value": market_value,
			"monthly_income": monthly_income,
		})

	# Ordena: maior valor primeiro
	asset_list.sort_custom(func(a, b): return a.market_value > b.market_value)

	return {
		"asset_list": asset_list,
		"count": asset_list.size(),
		"land_count": land_count,
		"building_count": building_count,
		"total_value_label": "Valor total: %s" % BasePanelViewModel.format_money_short(total_value),
		"total_income_label": "Renda total: %s/mês" % BasePanelViewModel.format_money(total_income),
		"total_value": total_value,
		"total_income": total_income,
		"has_assets": not assets.is_empty(),
		"empty_text": "Nenhum ativo adquirido.",
		"player_name": player_name,
	}
