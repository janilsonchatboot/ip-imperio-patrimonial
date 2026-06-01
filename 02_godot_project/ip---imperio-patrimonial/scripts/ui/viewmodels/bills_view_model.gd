## BillsViewModel — ViewModel do Painel de Contas
##
## Transforma dados crus das contas pendentes em dados
## prontos para o BillsPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name BillsViewModel

# ═══════════════════════════════════════════
# Constants — Estilo
# ═══════════════════════════════════════════

## Ícones por tipo de conta.
const TYPE_ICONS := {
	"utility": "💡",
	"property_tax": "🏛️",
	"income_tax": "💰",
}

## Rótulos por tipo de conta.
const TYPE_LABELS := {
	"utility": "Utilidades",
	"property_tax": "IPTU",
	"income_tax": "Imposto de Renda",
}

## Cores por tipo de conta.
const TYPE_COLORS := {
	"utility": Color(0.3, 0.6, 1.0),
	"property_tax": Color(1.0, 0.6, 0.2),
	"income_tax": Color(1.0, 0.3, 0.3),
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o BillsPanel.
##
## [param bills] Array de Dictionaries com contas pendentes.
##   Cada conta: { "id": String, "type": String, "description": String,
##                  "amount": float, "due_day": int, "late_days": int }
## [param total_due] float — valor total devido.
## [param player_cash] float — caixa do jogador.
##
## [return] Dictionary formatado.
static func build(bills: Array, total_due: float = 0.0, player_cash: float = 0.0) -> Dictionary:
	var bill_items: Array[Dictionary] = []
	var late_count: int = 0
	var pending_count: int = 0

	for bill: Dictionary in bills:
		var bill_type: String = BasePanelViewModel.safe_string(bill, "type", "utility")
		var amount: float = BasePanelViewModel.safe_float(bill, "amount", 0.0)
		var late_days: int = BasePanelViewModel.safe_int(bill, "late_days", 0)
		var description: String = BasePanelViewModel.safe_string(bill, "description", "---")
		var due_day: int = BasePanelViewModel.safe_int(bill, "due_day", 0)

		var is_late: bool = late_days > 0
		var status_text: String = ""
		var status_color: Color = TYPE_COLORS.get(bill_type, Color.WHITE)

		if is_late:
			status_text = "%d dia(s) em atraso" % late_days
			late_count += 1
		else:
			status_text = "Vence dia %d" % due_day
			pending_count += 1

		bill_items.append({
			"type_icon": TYPE_ICONS.get(bill_type, "📄"),
			"type_label": TYPE_LABELS.get(bill_type, bill_type.capitalize()),
			"type_color": status_color,
			"description": description,
			"amount_label": BasePanelViewModel.format_money(amount),
			"amount": amount,
			"status_text": status_text,
			"is_late": is_late,
			"late_days": late_days,
		})

	# Ordena: atrasados primeiro, depois por data de vencimento
	bill_items.sort_custom(func(a, b): return a.late_days > b.late_days)

	var can_pay_all: bool = player_cash >= total_due and not bills.is_empty()
	var empty: bool = bills.is_empty()

	return {
		"bill_items": bill_items,
		"total_label": "Total devido: %s" % BasePanelViewModel.format_money(total_due),
		"total_amount": total_due,
		"count": bill_items.size(),
		"late_count": late_count,
		"pending_count": pending_count,
		"can_pay_all": can_pay_all,
		"is_empty": empty,
		"empty_text": "Nenhuma conta pendente.",
		"cash_label": "Caixa: %s" % BasePanelViewModel.format_money(player_cash),
	}
