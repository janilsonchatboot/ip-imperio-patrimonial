extends RefCounted

static func process_monthly_cash_flow(cash: float, monthly_net_income: float) -> Dictionary:
	var income_received: float = max(monthly_net_income, 0.0)
	var expense_paid: float = abs(min(monthly_net_income, 0.0))

	return {
		"cash": cash + monthly_net_income,
		"monthly_result": monthly_net_income,
		"income_received": income_received,
		"expense_paid": expense_paid
	}

static func process_monthly_income(cash: float, monthly_income: float) -> Dictionary:
	return process_monthly_cash_flow(cash, monthly_income)
