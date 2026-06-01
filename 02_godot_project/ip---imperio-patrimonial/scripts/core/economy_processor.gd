extends RefCounted

# EconomyProcessor — Coordenador econômico mensal
# Segue o padrão RefCounted estático (Módulo 6):
# recebe dados, processa, retorna resultado.
# GameState orquestra a chamada e armazena o resultado.

# Estrutura de entrada para processamento mensal
# Novos módulos (impostos, dívidas, multas, profissionais, utilidades)
# devem adicionar suas fontes nos dicionários income_sources / expense_sources.

static func process_monthly_cycle(
	cash: float,
	income_sources: Dictionary,
	expense_sources: Dictionary,
	additional_data: Dictionary = {}
) -> Dictionary:
	var gross_income := 0.0
	var total_expenses := 0.0
	var income_detail := {}
	var expense_detail := {}

	# Processa todas as fontes de receita
	for source_id in income_sources:
		var amount := float(income_sources[source_id])
		if amount > 0.0:
			gross_income += amount
			income_detail[source_id] = amount

	# Processa todas as fontes de despesa
	for source_id in expense_sources:
		var amount := float(expense_sources[source_id])
		if amount > 0.0:
			total_expenses += amount
			expense_detail[source_id] = amount

	var net_result: float = gross_income - total_expenses
	var new_cash: float = cash + net_result
	var income_received: float = max(net_result, 0.0)
	var expense_paid: float = abs(min(net_result, 0.0))

	return {
		"cash": new_cash,
		"gross_income": gross_income,
		"total_expenses": total_expenses,
		"net_result": net_result,
		"monthly_result": net_result,
		"income_received": income_received,
		"expense_paid": expense_paid,
		"income_detail": income_detail,
		"expense_detail": expense_detail,
		"additional_data": additional_data
	}

# Wrapper compatível retroativo
# Processa fluxo mensal consolidado (receita - custo) como fonte única.
# Útil enquanto novos módulos ainda não fornecem fontes separadas.
static func process_monthly_cash_flow(cash: float, monthly_net_income: float) -> Dictionary:
	var income_sources := {}
	var expense_sources := {}

	if monthly_net_income >= 0.0:
		income_sources["consolidated"] = monthly_net_income
	else:
		expense_sources["consolidated"] = abs(monthly_net_income)

	return process_monthly_cycle(cash, income_sources, expense_sources)

static func process_monthly_income(cash: float, monthly_income: float) -> Dictionary:
	return process_monthly_cash_flow(cash, monthly_income)

static func calculate_living_cost(participant_level: int, base_cost: float = 1621.0) -> float:
	var level: int = max(1, participant_level)
	var cost := base_cost
	for current_level in range(2, level + 1):
		var multiplier := 1.3 if current_level <= 3 else 1.5
		cost *= multiplier
	return _round_to(cost, 2)

# Gera custo de vida, utilidades e impostos a partir da receita e base tributavel.
# Retorna um array de dicionarios, cada um representando uma conta a pagar.
# O GameState orquestra a adicao dessas contas ao pending_bills do participante.
static func generate_monthly_bills(
	gross_income: float,
	monthly_costs: float,
	_net_worth: float,
	tax_rules: Dictionary,
	current_month: int,
	current_year: int,
	taxable_property_value: float = 0.0,
	participant_level: int = 1,
	property_tax_override: float = -1.0
) -> Array[Dictionary]:
	var bills: Array[Dictionary] = []

	# 1. Custo de vida pessoal, separado de imposto e operacao patrimonial.
	var living_cost := calculate_living_cost(participant_level)
	if living_cost > 0.0:
		bills.append({
			"type": "living_cost",
			"category": "personal",
			"amount": living_cost,
			"month": current_month,
			"year": current_year,
			"recipient_id": "personal_living",
			"recipient_name": "Custo de Vida",
			"paid": false,
			"generated_at": "monthly_cycle",
			"description": "Custo de vida pessoal mensal"
		})

	# 2. Custos operacionais (utilidades: agua, luz, internet, saneamento)
	if monthly_costs > 0.0:
		bills.append({
			"type": "utility",
			"category": "operational",
			"amount": monthly_costs,
			"month": current_month,
			"year": current_year,
			"recipient_id": "utility_companies",
			"recipient_name": "Concessionarias (Energia, Agua, Telecom)",
			"paid": false,
			"generated_at": "monthly_cycle",
			"description": "Custos operacionais de utilidades"
		})

	# 3. IPTU (imposto predial e territorial urbano)
	var property_tax_rate: float = float(tax_rules.get("property_tax_rate", {}).get("value", 0.0003))
	var property_tax: float = property_tax_override if property_tax_override >= 0.0 else taxable_property_value * property_tax_rate
	if property_tax > 0.0:
		bills.append({
			"type": "property_tax",
			"category": "tax",
			"amount": property_tax,
			"month": current_month,
			"year": current_year,
			"recipient_id": "city_hall",
			"recipient_name": "Prefeitura / Imperio",
			"paid": false,
			"generated_at": "monthly_cycle",
			"description": "IPTU - Imposto Predial e Territorial Urbano"
		})

	# 4. Imposto de Renda (se aplicavel)
	var income_tax_rate: float = float(tax_rules.get("income_tax_rate", {}).get("value", 0.10))
	var tax_free_threshold: float = float(tax_rules.get("tax_free_threshold", {}).get("value", 5000.0))
	if gross_income > tax_free_threshold:
		var income_tax: float = gross_income * income_tax_rate
		bills.append({
			"type": "income_tax",
			"category": "tax",
			"amount": income_tax,
			"month": current_month,
			"year": current_year,
			"recipient_id": "imperial_tax_authority",
			"recipient_name": "Agencia Tributaria Imperial",
			"paid": false,
			"generated_at": "monthly_cycle",
			"description": "Imposto de Renda sobre receita bruta"
		})

	return bills

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
