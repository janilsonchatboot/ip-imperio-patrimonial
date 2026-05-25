extends RefCounted

static func process_monthly_income(cash: float, monthly_income: float) -> Dictionary:
	var income_received: float = max(monthly_income, 0.0)

	return {
		"cash": cash + income_received,
		"income_received": income_received
	}
