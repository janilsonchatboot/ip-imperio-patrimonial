## FinancialStmtViewModel — ViewModel do Extrato Financeiro
##
## Transforma dados crus do ledger financeiro em dados
## prontos para o FinancialStatementPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name FinancialStmtViewModel

# ═══════════════════════════════════════════
# Constants — Categorias
# ═══════════════════════════════════════════

## Configuração visual por categoria de lançamento.
const CATEGORY_CONFIG := {
	"monthly_income": {
		"icon": "📅",
		"label": "Receita Mensal",
		"color": Color(0.3, 0.9, 0.3),
		"type": "income",
	},
	"monthly_expense": {
		"icon": "📅",
		"label": "Despesa Mensal",
		"color": Color(0.9, 0.3, 0.3),
		"type": "expense",
	},
	"bill_payment": {
		"icon": "💳",
		"label": "Pagamento de Conta",
		"color": Color(1.0, 0.7, 0.3),
		"type": "expense",
	},
	"land_purchase": {
		"icon": "🏠",
		"label": "Compra de Terreno",
		"color": Color(0.3, 0.6, 1.0),
		"type": "expense",
	},
	"construction": {
		"icon": "🏗️",
		"label": "Construção",
		"color": Color(0.6, 0.4, 1.0),
		"type": "expense",
	},
	"auction_income": {
		"icon": "⚖",
		"label": "Receita de Leilão",
		"color": Color(0.8, 0.6, 0.3),
		"type": "income",
	},
	"auction_expense": {
		"icon": "⚖",
		"label": "Despesa de Leilão",
		"color": Color(0.8, 0.4, 0.3),
		"type": "expense",
	},
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o FinancialStatementPanel.
##
## [param entries] Array de Dictionaries com lançamentos.
##   Cada entry: { "date": String, "category": String,
##                 "description": String, "value": float }
## [param summary] Dictionary com resumo.
##   { "income": float, "expense": float, "balance": float }
##
## [return] Dictionary formatado.
static func build(entries: Array, summary: Dictionary = {}) -> Dictionary:
	var total_income: float = BasePanelViewModel.safe_float(summary, "income", 0.0)
	var total_expense: float = BasePanelViewModel.safe_float(summary, "expense", 0.0)
	var balance: float = BasePanelViewModel.safe_float(summary, "balance", total_income - total_expense)

	var entry_list: Array[Dictionary] = []
	var income_total: float = 0.0
	var expense_total: float = 0.0

	for entry: Dictionary in entries:
		var category: String = BasePanelViewModel.safe_string(entry, "category", "unknown")
		var value: float = BasePanelViewModel.safe_float(entry, "value", 0.0)
		var description: String = BasePanelViewModel.safe_string(entry, "description", "---")
		var date: String = BasePanelViewModel.safe_string(entry, "date", "---")

		var cfg: Dictionary = CATEGORY_CONFIG.get(category, {
			"icon": "📄",
			"label": category.capitalize(),
			"color": Color(0.6, 0.6, 0.6),
			"type": "expense" if value < 0 else "income",
		})

		var entry_type: String = str(cfg.get("type", "expense"))
		if entry_type == "income":
			income_total += value
		else:
			expense_total += absf(value)

		var value_color: Color = Color(0.3, 0.9, 0.3) if value >= 0 else Color(0.9, 0.3, 0.3)

		entry_list.append({
			"date": date,
			"icon": str(cfg.get("icon", "📄")),
			"label": str(cfg.get("label", category.capitalize())),
			"color": cfg.get("color", Color(0.6, 0.6, 0.6)),
			"description": description,
			"value_label": BasePanelViewModel.format_money(value),
			"value": value,
			"value_color": value_color,
			"type": entry_type,
		})

	# Ordena por valor absoluto decrescente (maiores primeiro)
	entry_list.sort_custom(func(a, b): return absf(a.value) > absf(b.value))

	var balance_color: Color = Color(0.3, 0.9, 0.3) if balance >= 0 else Color(0.9, 0.3, 0.3)

	return {
		"entry_list": entry_list,
		"count": entry_list.size(),
		"has_entries": not entries.is_empty(),
		"summary": {
			"income_label": "Receitas: %s" % BasePanelViewModel.format_money(income_total),
			"expense_label": "Despesas: %s" % BasePanelViewModel.format_money(expense_total),
			"balance_label": "Saldo: %s" % BasePanelViewModel.format_money(balance),
			"balance_color": balance_color,
			"income": income_total,
			"expense": expense_total,
			"balance": balance,
		},
	}
