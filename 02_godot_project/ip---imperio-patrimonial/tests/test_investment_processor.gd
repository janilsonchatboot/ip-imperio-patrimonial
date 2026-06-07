extends GutTest

const InvestmentProcessor := preload("res://scripts/core/investment_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const UtilityServiceProcessor := preload("res://scripts/core/utility_service_processor.gd")

var stock_enip := {
	"id": "energia_imperial",
	"ticker": "ENIP3",
	"name": "Energia Imperial",
	"sector": "energia",
	"initial_price": 36.0,
	"annual_dividend_yield": 0.085,
	"risk": "low_medium",
	"volatility": 0.14
}

var stock_agua := {
	"id": "aguas_do_reino",
	"ticker": "AGUA3",
	"name": "Aguas do Reino",
	"sector": "saneamento",
	"initial_price": 25.0,
	"annual_dividend_yield": 0.060,
	"risk": "low",
	"volatility": 0.10
}

var stock_conecta := {
	"id": "conecta_ip",
	"ticker": "CONE3",
	"name": "Conecta IP",
	"sector": "telecom",
	"initial_price": 40.0,
	"annual_dividend_yield": 0.070,
	"risk": "medium",
	"volatility": 0.20
}

var stock_gas := {
	"id": "gas_imperial",
	"ticker": "GASI3",
	"name": "Gas Imperial",
	"sector": "gas",
	"initial_price": 24.0,
	"annual_dividend_yield": 0.050,
	"risk": "medium",
	"volatility": 0.18
}

var stock_coleta := {
	"id": "coleta_real",
	"ticker": "COLE3",
	"name": "Coleta Real",
	"sector": "coleta",
	"initial_price": 16.0,
	"annual_dividend_yield": 0.035,
	"risk": "low_medium",
	"volatility": 0.16
}

func test_buy_stock_creates_holding_and_updates_cash() -> void:
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	var result := InvestmentProcessor.buy_stock(participant, stock_enip, 100, "Ano 1, Mes 1, Dia 1")

	assert_true(bool(result.get("ok", false)))
	var updated: Dictionary = result.get("participant", {})
	assert_almost_eq(float(updated.get("cash", 0.0)), 6400.0, 0.01)

	var holding := InvestmentProcessor.get_holding_for_ticker(updated, "ENIP3")
	assert_eq(int(holding.get("quantity", 0)), 100)
	assert_almost_eq(float(holding.get("market_value", 0.0)), 3600.0, 0.01)
	assert_almost_eq(float(holding.get("monthly_dividend", 0.0)), 25.5, 0.01)

func test_buy_stock_merges_existing_holding() -> void:
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	var first := InvestmentProcessor.buy_stock(participant, stock_enip, 20, "Ano 1, Mes 1, Dia 1")
	var second := InvestmentProcessor.buy_stock(first.get("participant", {}), stock_enip, 30, "Ano 1, Mes 1, Dia 1")

	assert_true(bool(second.get("ok", false)))
	var holding := InvestmentProcessor.get_holding_for_ticker(second.get("participant", {}), "ENIP3")
	assert_eq(int(holding.get("quantity", 0)), 50)

func test_sell_stock_reduces_position_and_adds_cash() -> void:
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	var bought := InvestmentProcessor.buy_stock(participant, stock_enip, 100, "Ano 1, Mes 1, Dia 1")
	var sold := InvestmentProcessor.sell_stock(bought.get("participant", {}), stock_enip, 40, "Ano 1, Mes 1, Dia 2")

	assert_true(bool(sold.get("ok", false)))
	var updated: Dictionary = sold.get("participant", {})
	assert_almost_eq(float(updated.get("cash", 0.0)), 7840.0, 0.01)
	var holding := InvestmentProcessor.get_holding_for_ticker(updated, "ENIP3")
	assert_eq(int(holding.get("quantity", 0)), 60)

func test_sell_stock_rejects_quantity_above_position() -> void:
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	var bought := InvestmentProcessor.buy_stock(participant, stock_enip, 10, "Ano 1, Mes 1, Dia 1")
	var sold := InvestmentProcessor.sell_stock(bought.get("participant", {}), stock_enip, 20, "Ano 1, Mes 1, Dia 2")

	assert_false(bool(sold.get("ok", false)))
	assert_true(str(sold.get("reason", "")).contains("Quantidade maior"))

func test_stock_quantity_limit_blocks_excess_purchase() -> void:
	var participant := Participant.create_player(50000.0, 0.0, 50000.0)
	var result := InvestmentProcessor.buy_stock(participant, stock_enip, 1001, "Ano 1, Mes 1, Dia 1")

	assert_false(bool(result.get("ok", false)))
	assert_true(str(result.get("reason", "")).contains("1000 por empresa"))

func test_stock_quantity_limit_is_per_ticker() -> void:
	var participant := Participant.create_player(100000.0, 0.0, 100000.0)
	var first := InvestmentProcessor.buy_stock(participant, stock_enip, 1000, "Ano 1, Mes 1, Dia 1")
	var second := InvestmentProcessor.buy_stock(first.get("participant", {}), stock_agua, 1000, "Ano 1, Mes 1, Dia 1")

	assert_true(bool(first.get("ok", false)))
	assert_true(bool(second.get("ok", false)))
	assert_eq(InvestmentProcessor.get_total_stock_quantity(second.get("participant", {})), 2000)

func test_npc_uses_same_stock_quantity_rule() -> void:
	var npc := Participant.create_npc("npc_investidor", "NPC Investidor", 50000.0, "conservador")
	var result := InvestmentProcessor.buy_stock(npc, stock_agua, 1000, "Ano 1, Mes 1, Dia 1")
	var excess := InvestmentProcessor.buy_stock(result.get("participant", {}), stock_agua, 1, "Ano 1, Mes 1, Dia 1")

	assert_true(bool(result.get("ok", false)), "NPC deve poder comprar ate 1000 papeis por empresa se tiver caixa")
	assert_false(bool(excess.get("ok", false)), "NPC tambem deve respeitar limite de 1000 por empresa")
	assert_true(str(excess.get("reason", "")).contains("1000 por empresa"))

func test_market_summary_totals_holdings() -> void:
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	var bought := InvestmentProcessor.buy_stock(participant, stock_enip, 50, "Ano 1, Mes 1, Dia 1")
	var summary := InvestmentProcessor.build_market_summary(bought.get("participant", {}), {"ENIP3": stock_enip})

	assert_eq(int(summary.get("total_quantity", 0)), 50)
	assert_almost_eq(float(summary.get("total_market_value", 0.0)), 1800.0, 0.01)
	assert_almost_eq(float(summary.get("total_monthly_dividend", 0.0)), 12.75, 0.01)

func test_dynamic_stock_catalog_values_utilities_from_city_growth() -> void:
	var empty_catalog := InvestmentProcessor.build_dynamic_stock_catalog(
		{"ENIP3": stock_enip, "AGUA3": stock_agua},
		{},
		_market_building_types(),
		{}
	)
	var active_catalog := InvestmentProcessor.build_dynamic_stock_catalog(
		{"ENIP3": stock_enip, "AGUA3": stock_agua},
		_market_lots(80, "casa_simples"),
		_market_building_types(),
		{"nova_esperanca": {
			"population": 320,
			"commercial_demand_index": 5.0,
			"service_demand_index": 4.0,
			"jobs_generated": 0
		}}
	)

	assert_gt(float(active_catalog["ENIP3"].get("current_price", 0.0)), float(empty_catalog["ENIP3"].get("current_price", 0.0)), "Energia deve valorizar com mais prédios e consumo")
	assert_gt(float(active_catalog["ENIP3"].get("annual_dividend_yield", 0.0)), float(empty_catalog["ENIP3"].get("annual_dividend_yield", 0.0)), "Energia deve pagar mais dividendos com carga urbana")
	assert_gt(float(active_catalog["AGUA3"].get("current_price", 0.0)), float(empty_catalog["AGUA3"].get("current_price", 0.0)), "Água/saneamento deve valorizar com moradores e casas")
	assert_true(str(active_catalog["ENIP3"].get("market_driver_summary", "")).contains("predios"), "Papel deve carregar resumo do fator urbano")
	assert_true(bool(active_catalog["ENIP3"].get("listed_from_start", false)), "Papel de utilidade deve existir desde o inicio")
	assert_eq(str(active_catalog["ENIP3"].get("initial_controller_id", "")), "imperio", "Empresa de utilidade deve iniciar controlada pelo Imperio")
	assert_eq(str(active_catalog["ENIP3"].get("current_controller_id", "")), "imperio", "Controle inicial do papel deve permanecer com o Imperio")

func test_city_market_metrics_splits_service_loads_by_usage_profile() -> void:
	var residential_metrics := InvestmentProcessor.calculate_city_market_metrics(
		_market_lots(40, "casa_simples"),
		_market_building_types(),
		{"nova_esperanca": {"population": 160, "commercial_demand_index": 1.0, "service_demand_index": 1.0}}
	)
	var commercial_metrics := InvestmentProcessor.calculate_city_market_metrics(
		_market_lots(20, "mercado_bairro"),
		_market_building_types(),
		{"nova_esperanca": {"population": 80, "commercial_demand_index": 9.0, "service_demand_index": 7.0}}
	)
	var residential_loads: Dictionary = residential_metrics.get("service_loads", {})
	var commercial_loads: Dictionary = commercial_metrics.get("service_loads", {})
	var commercial_financials: Dictionary = commercial_metrics.get("service_financials", {})

	assert_gt(float(residential_loads.get("agua", 0.0)), float(residential_loads.get("telecom", 0.0)), "Residencial deve puxar mais agua que telecom")
	assert_gt(float(commercial_loads.get("telecom", 0.0)), float(commercial_loads.get("agua", 0.0)), "Comercio deve puxar telecom acima de agua")
	assert_gt(float(commercial_financials.get("telecom", {}).get("monthly_revenue", 0.0)), 0.0, "Telecom deve gerar estimativa tarifaria")
	assert_gt(float(commercial_financials.get("coleta", {}).get("fiscalization_pressure", 0.0)), 0.0, "Coleta deve carregar pressao de fiscalizacao")

func test_utility_service_processor_assigns_territorial_coverage() -> void:
	var metrics := UtilityServiceProcessor.calculate_city_market_metrics(
		_market_lots_by_neighborhood({
			"bairro_a": 20,
			"bairro_b": 18,
			"bairro_c": 16,
			"bairro_d": 14
		}, "casa_simples"),
		_market_building_types(),
		{
			"bairro_a": {"population": 240, "commercial_demand_index": 3.0, "service_demand_index": 2.0},
			"bairro_b": {"population": 210, "commercial_demand_index": 2.5, "service_demand_index": 2.0},
			"bairro_c": {"population": 180, "commercial_demand_index": 2.0, "service_demand_index": 1.5},
			"bairro_d": {"population": 150, "commercial_demand_index": 1.5, "service_demand_index": 1.2}
		}
	)
	var energy_coverage: Dictionary = UtilityServiceProcessor.get_service_coverage(metrics, "energia")
	var gas_coverage: Dictionary = UtilityServiceProcessor.get_service_coverage(metrics, "gas")

	assert_eq(int(energy_coverage.get("coverage_target", 0)), 2)
	assert_eq((energy_coverage.get("neighborhood_ids", []) as Array).size(), 2)
	assert_eq(int(gas_coverage.get("coverage_target", 0)), 3)
	assert_eq((gas_coverage.get("neighborhood_ids", []) as Array).size(), 3)
	assert_ne(energy_coverage.get("neighborhood_ids", []), gas_coverage.get("neighborhood_ids", []))
	assert_gt(float(energy_coverage.get("service_load", 0.0)), 0.0)

func test_telecom_stock_uses_service_specific_demand() -> void:
	var empty_catalog := InvestmentProcessor.build_dynamic_stock_catalog(
		{"CONE3": stock_conecta},
		{},
		_market_building_types(),
		{}
	)
	var active_catalog := InvestmentProcessor.build_dynamic_stock_catalog(
		{"CONE3": stock_conecta},
		_market_lots(35, "mercado_bairro"),
		_market_building_types(),
		{"nova_esperanca": {
			"population": 220,
			"commercial_demand_index": 11.0,
			"service_demand_index": 9.0,
			"jobs_generated": 420
		}}
	)
	var conecta: Dictionary = active_catalog.get("CONE3", {})

	assert_gt(float(conecta.get("current_price", 0.0)), float(empty_catalog.get("CONE3", {}).get("current_price", 0.0)), "Telecom deve valorizar com comercio, servicos e empregos")
	assert_eq(str(conecta.get("service_driver", "")), "telecom", "Papel de telecom deve declarar o servico condutor")
	assert_gt(float(conecta.get("service_load", 0.0)), 0.0, "Papel deve carregar carga especifica de telecom")
	assert_gt(float(conecta.get("service_financials", {}).get("monthly_margin", 0.0)), 0.0, "Papel deve expor margem tarifaria estimada do servico")

func test_gas_and_waste_stocks_cover_essential_concession_services() -> void:
	var empty_catalog := InvestmentProcessor.build_dynamic_stock_catalog(
		{"GASI3": stock_gas, "COLE3": stock_coleta},
		{},
		_market_building_types(),
		{}
	)
	var active_catalog := InvestmentProcessor.build_dynamic_stock_catalog(
		{"GASI3": stock_gas, "COLE3": stock_coleta},
		_market_lots_by_neighborhood({
			"bairro_a": 14,
			"bairro_b": 12,
			"bairro_c": 10,
			"bairro_d": 8
		}, "mercado_bairro"),
		_market_building_types(),
		{"bairro_a": {
			"population": 260,
			"commercial_demand_index": 10.0,
			"service_demand_index": 8.0,
			"jobs_generated": 360
		}, "bairro_b": {
			"population": 220,
			"commercial_demand_index": 8.0,
			"service_demand_index": 6.0,
			"jobs_generated": 280
		}, "bairro_c": {
			"population": 180,
			"commercial_demand_index": 6.0,
			"service_demand_index": 5.0,
			"jobs_generated": 220
		}, "bairro_d": {
			"population": 140,
			"commercial_demand_index": 4.0,
			"service_demand_index": 3.0,
			"jobs_generated": 160
		}}
	)
	var gas: Dictionary = active_catalog.get("GASI3", {})
	var coleta: Dictionary = active_catalog.get("COLE3", {})

	assert_eq(str(gas.get("service_driver", "")), "gas", "Papel de gas deve declarar gas como servico condutor")
	assert_eq(str(coleta.get("service_driver", "")), "coleta", "Papel de coleta deve declarar coleta como servico condutor")
	assert_eq(int(gas.get("service_coverage_target", 0)), 3, "Gas deve atender 3 bairros por area de atuacao")
	assert_eq(int(coleta.get("service_coverage_target", 0)), 2, "Coleta deve atender 2 bairros nesta primeira regra")
	assert_eq((gas.get("service_coverage_neighborhood_ids", []) as Array).size(), 3, "Gas deve listar bairros cobertos")
	var gas_asset := InvestmentProcessor.build_stock_asset(gas, 10)
	assert_eq(int(gas_asset.get("service_coverage_target", 0)), 3, "Papel comprado deve nascer com cobertura territorial")
	assert_gt(float(gas.get("current_price", 0.0)), float(empty_catalog.get("GASI3", {}).get("current_price", 0.0)), "Gas deve valorizar com comercio, moradores e carga urbana")
	assert_gt(float(coleta.get("current_price", 0.0)), float(empty_catalog.get("COLE3", {}).get("current_price", 0.0)), "Coleta deve valorizar com predios, comercio e moradores")
	assert_gt(float(gas.get("service_financials", {}).get("monthly_margin", 0.0)), 0.0, "Gas deve expor margem tarifaria estimada")
	assert_gt(float(coleta.get("service_financials", {}).get("fiscalization_pressure", 0.0)), 0.0, "Coleta deve expor pressao de fiscalizacao")

func test_market_asset_recalculation_updates_stock_and_concession_income() -> void:
	var dynamic_stocks := InvestmentProcessor.build_dynamic_stock_catalog(
		{"ENIP3": stock_enip},
		_market_lots_by_neighborhood({
			"bairro_a": 60,
			"bairro_b": 40,
			"bairro_c": 20
		}, "casa_simples"),
		_market_building_types(),
		{"bairro_a": {
			"population": 400,
			"commercial_demand_index": 6.0,
			"service_demand_index": 5.0,
			"jobs_generated": 0
		}, "bairro_b": {
			"population": 320,
			"commercial_demand_index": 5.0,
			"service_demand_index": 4.0,
			"jobs_generated": 0
		}, "bairro_c": {
			"population": 240,
			"commercial_demand_index": 4.0,
			"service_demand_index": 3.0,
			"jobs_generated": 0
		}}
	)
	var dynamic_concessions := InvestmentProcessor.build_dynamic_concession_catalog(
		{"energia_urbana": {
			"id": "energia_urbana",
			"name": "Concessao de Energia Urbana",
			"service_type": "energia",
			"minimum_bid": 450000.0,
			"market_value": 900000.0,
			"monthly_revenue": 8500.0,
			"monthly_cost": 3200.0
		}},
		_market_lots_by_neighborhood({
			"bairro_a": 60,
			"bairro_b": 40,
			"bairro_c": 20
		}, "casa_simples"),
		_market_building_types(),
		{"bairro_a": {
			"population": 400,
			"commercial_demand_index": 6.0,
			"service_demand_index": 5.0,
			"jobs_generated": 0
		}, "bairro_b": {
			"population": 320,
			"commercial_demand_index": 5.0,
			"service_demand_index": 4.0,
			"jobs_generated": 0
		}, "bairro_c": {
			"population": 240,
			"commercial_demand_index": 4.0,
			"service_demand_index": 3.0,
			"jobs_generated": 0
		}}
	)
	var participant := Participant.create_player(1000000.0, 0.0, 1000000.0)
	participant["assets"] = [
		InvestmentProcessor.build_stock_asset(stock_enip, 100),
		{
			"id": "concession_energia",
			"type": "concession",
			"concession_id": "energia_urbana",
			"name": "Concessao de Energia Urbana",
			"purchase_price": 450000.0,
			"market_value": 900000.0,
			"monthly_revenue": 8500.0,
			"monthly_cost": 3200.0,
			"monthly_income": 5300.0
		}
	]

	var result := InvestmentProcessor.recalculate_participant_market_assets(participant, dynamic_stocks, dynamic_concessions)
	var updated: Dictionary = result.get("participant", {})
	var holding := InvestmentProcessor.get_holding_for_ticker(updated, "ENIP3")
	var concession: Dictionary = {}
	for asset_value in updated.get("assets", []):
		if typeof(asset_value) == TYPE_DICTIONARY and str((asset_value as Dictionary).get("type", "")) == "concession":
			concession = asset_value
			break

	assert_eq(int(result.get("updated_assets", 0)), 2, "Papel e concessão devem ser recalculados")
	assert_gt(float(holding.get("current_price", 0.0)), float(stock_enip.get("initial_price", 0.0)), "Holding deve receber preço dinâmico")
	assert_gt(float(holding.get("monthly_dividend", 0.0)), 25.5, "Holding deve receber dividendo maior com economia urbana")
	assert_gt(float(concession.get("monthly_income", 0.0)), 5300.0, "Concessão deve lucrar mais com a cidade usando seus serviços")
	assert_gt(float(concession.get("market_value", 0.0)), 900000.0, "Concessão deve valorizar com demanda urbana")
	assert_eq(int(concession.get("service_coverage_target", 0)), 2, "Concessao de energia deve carregar cobertura territorial de 2 bairros")
	assert_eq((concession.get("service_coverage_neighborhood_ids", []) as Array).size(), 2, "Concessao deve listar bairros de atuacao")

func _market_building_types() -> Dictionary:
	return {
		"casa_simples": {
			"id": "casa_simples",
			"category": "residential",
			"utility_consumption": 2,
			"residential_capacity": 4,
			"commercial_capacity": 0,
			"tourism_capacity": 0,
			"jobs_generated": 0,
			"monthly_revenue": 1317.5,
			"monthly_income": 850.0
		},
		"mercado_bairro": {
			"id": "mercado_bairro",
			"category": "commercial",
			"utility_consumption": 8,
			"residential_capacity": 0,
			"commercial_capacity": 100,
			"tourism_capacity": 0,
			"jobs_generated": 12,
			"monthly_revenue": 4200.0,
			"monthly_income": 2800.0
		}
	}

func _market_lots(count: int, building_id: String) -> Dictionary:
	var lots := {}
	for index in range(count):
		lots["Lot_%03d" % index] = {
			"lot_id": "Lot_%03d" % index,
			"neighborhood_id": "nova_esperanca",
			"building_type": building_id,
			"visual_state": "ativo_concluido",
			"monthly_revenue": 1317.5,
			"monthly_income": 850.0
		}
	return lots

func _market_lots_by_neighborhood(neighborhood_counts: Dictionary, building_id: String) -> Dictionary:
	var lots := {}
	var index := 0
	for neighborhood_id_value in neighborhood_counts.keys():
		var neighborhood_id := str(neighborhood_id_value)
		for region_index in range(int(neighborhood_counts.get(neighborhood_id_value, 0))):
			lots["Lot_%03d" % index] = {
				"lot_id": "Lot_%03d" % index,
				"neighborhood_id": neighborhood_id,
				"building_type": building_id,
				"visual_state": "ativo_concluido",
				"monthly_revenue": 1317.5,
				"monthly_income": 850.0,
				"region_index": region_index
			}
			index += 1
	return lots
