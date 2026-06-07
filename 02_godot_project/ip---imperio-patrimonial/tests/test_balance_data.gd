extends GutTest

const Participant := preload("res://scripts/participants/participant.gd")
const AuctionProcessor := preload("res://scripts/core/auction_processor.gd")
const RegionUnlockTestProcessor := preload("res://scripts/map/region_unlock_processor.gd")
const TerrainProcessor := preload("res://scripts/core/terrain_processor.gd")
const AssetVisualStateTestProcessor := preload("res://scripts/core/asset_visual_state_processor.gd")
const AssetRevenueProcessor := preload("res://scripts/core/asset_revenue_processor.gd")
const BusinessOperationProcessor := preload("res://scripts/core/business_operation_processor.gd")
const LocationVocationFitProcessor := preload("res://scripts/core/location_vocation_fit_processor.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")
const TourismSeasonProcessor := preload("res://scripts/core/tourism_season_processor.gd")
const PopulationSystem := preload("res://scripts/population/population_system.gd")
const InvestmentProcessor := preload("res://scripts/core/investment_processor.gd")
const NpcDecisionProcessor := preload("res://scripts/npcs/npc_decision_processor.gd")
const NpcRelationshipProcessor := preload("res://scripts/npcs/npc_relationship_processor.gd")

func test_property_types_loaded_from_csv():
	var building_ids := GameState.get_all_building_ids()

	assert_true(building_ids.size() >= 15)
	assert_true(building_ids.has("casa_simples"))
	assert_true(building_ids.has("kitnet_1_andar"))
	assert_true(building_ids.has("kitnet_2_andares"))
	assert_true(building_ids.has("kitnet_simples"))
	assert_true(building_ids.has("condominio_4_andares"))
	assert_true(building_ids.has("condominio_8_andares"))
	assert_true(building_ids.has("condominio_10_andares"))

	var casa_simples := GameState.get_building_data("casa_simples")
	assert_true(casa_simples.get("name") == "Casa Simples")
	assert_true(float(casa_simples.get("cost")) == 60000.0)
	assert_true(float(casa_simples.get("market_value")) == 225000.0)
	assert_true(abs(float(casa_simples.get("base_monthly_cash_rent")) - 486.3) < 0.01)
	assert_true(abs(float(casa_simples.get("monthly_property_tax")) - 112.5) < 0.01)
	assert_true(abs(float(casa_simples.get("monthly_revenue")) - 756.3) < 0.01)
	assert_true(abs(float(casa_simples.get("monthly_cost")) - 270.0) < 0.01)
	assert_true(abs(float(casa_simples.get("monthly_income")) - 486.3) < 0.01)
	assert_true(float(casa_simples.get("pass_through_cap_rate")) == 0.55)
	assert_true(str(casa_simples.get("cost_model")) == "residential_salary_utilities_fixed")
	assert_true(str(casa_simples.get("min_lot_type")) == "lot_micro")
	assert_true(str(casa_simples.get("operation_regime")) == "residential")
	assert_true(int(casa_simples.get("residential_capacity")) == 6)
	assert_true(abs(float(casa_simples.get("height")) - 0.95) < 0.01)
	assert_eq(int(casa_simples.get("construction_days")), 75)
	assert_eq(int(casa_simples.get("max_construction_crews")), 1)
	assert_false(bool(casa_simples.get("allow_lot_annexation", true)))
	assert_true(abs(float(casa_simples.get("monthly_revenue")) - (float(casa_simples.get("monthly_income")) + float(casa_simples.get("monthly_cost")))) < 0.01)

	var kitnet_1_andar := GameState.get_building_data("kitnet_1_andar")
	assert_true(float(kitnet_1_andar.get("cost")) == 50000.0)
	assert_true(int(kitnet_1_andar.get("residential_capacity")) == 4)
	assert_true(int(kitnet_1_andar.get("utility_consumption")) == 2)
	assert_true(abs(float(kitnet_1_andar.get("height")) - 0.75) < 0.01)
	assert_true(abs(float(kitnet_1_andar.get("monthly_income")) - 875.34) < 0.01)
	assert_true(abs(float(kitnet_1_andar.get("monthly_cost")) - 459.0) < 0.01)
	assert_true(abs(float(kitnet_1_andar.get("monthly_revenue")) - (float(kitnet_1_andar.get("monthly_income")) + float(kitnet_1_andar.get("monthly_cost")))) < 0.01)

	var kitnet_2_andares := GameState.get_building_data("kitnet_2_andares")
	assert_true(float(kitnet_2_andares.get("cost")) == 100000.0)
	assert_true(int(kitnet_2_andares.get("residential_capacity")) == 8)
	assert_true(int(kitnet_2_andares.get("utility_consumption")) == 4)
	assert_true(abs(float(kitnet_2_andares.get("height")) - 1.0) < 0.01)
	assert_true(abs(float(kitnet_2_andares.get("monthly_income")) - 1750.68) < 0.01)
	assert_true(abs(float(kitnet_2_andares.get("monthly_cost")) - 918.0) < 0.01)
	assert_true(abs(float(kitnet_2_andares.get("monthly_revenue")) - (float(kitnet_2_andares.get("monthly_income")) + float(kitnet_2_andares.get("monthly_cost")))) < 0.01)

	var kitnet_simples := GameState.get_building_data("kitnet_simples")
	assert_true(float(kitnet_simples.get("cost")) == 150000.0)
	assert_true(int(kitnet_simples.get("residential_capacity")) == 12)
	assert_true(int(kitnet_simples.get("utility_consumption")) == 6)
	assert_true(abs(float(kitnet_simples.get("height")) - 1.25) < 0.01)
	assert_true(abs(float(kitnet_simples.get("monthly_income")) - 2626.02) < 0.01)
	assert_true(abs(float(kitnet_simples.get("monthly_cost")) - 1377.0) < 0.01)
	assert_true(abs(float(kitnet_simples.get("monthly_revenue")) - 4003.02) < 0.01)
	assert_true(abs(float(kitnet_simples.get("monthly_revenue")) - (float(kitnet_simples.get("monthly_income")) + float(kitnet_simples.get("monthly_cost")))) < 0.01)

	var condominio_4 := GameState.get_building_data("condominio_4_andares")
	assert_true(str(condominio_4.get("name")) == "Condominio 4 Andares")
	assert_true(float(condominio_4.get("cost")) == 960000.0)
	assert_true(int(condominio_4.get("upt_cost")) == 2)
	assert_true(bool(condominio_4.get("allow_lot_annexation")))
	assert_true(int(condominio_4.get("residential_capacity")) == 48)
	assert_true(int(condominio_4.get("utility_consumption")) == 16)
	assert_true(abs(float(condominio_4.get("monthly_income")) - 13486.72) < 0.01)
	assert_true(abs(float(condominio_4.get("monthly_cost")) - 4320.0) < 0.01)
	assert_true(abs(float(condominio_4.get("monthly_revenue")) - 17806.72) < 0.01)
	assert_true(abs(float(condominio_4.get("monthly_revenue")) - (float(condominio_4.get("monthly_income")) + float(condominio_4.get("monthly_cost")))) < 0.01)

	var condominio_8 := GameState.get_building_data("condominio_8_andares")
	assert_true(int(condominio_8.get("residential_capacity")) == 96)
	assert_true(int(condominio_8.get("utility_consumption")) == 32)
	assert_true(abs(float(condominio_8.get("monthly_income")) - 26973.44) < 0.01)
	assert_true(abs(float(condominio_8.get("monthly_cost")) - 8640.0) < 0.01)

	var condominio_10 := GameState.get_building_data("condominio_10_andares")
	assert_true(int(condominio_10.get("residential_capacity")) == 120)
	assert_true(int(condominio_10.get("utility_consumption")) == 40)
	assert_true(abs(float(condominio_10.get("monthly_income")) - 33716.8) < 0.01)
	assert_true(abs(float(condominio_10.get("monthly_cost")) - 10800.0) < 0.01)

	var loja_pequena := GameState.get_building_data("loja_pequena")
	assert_true(float(loja_pequena.get("pass_through_cap_rate")) == 0.70)
	assert_true(str(loja_pequena.get("cost_model")) == "business_utilities_fixed_tax_separate")
	assert_true(str(loja_pequena.get("operation_regime")) == "day_business")
	assert_true(int(loja_pequena.get("commercial_capacity")) == 20)
	assert_true(int(loja_pequena.get("jobs_generated")) == 2)
	assert_true(abs(float(loja_pequena.get("height")) - 0.9) < 0.01)
	assert_true(abs(float(loja_pequena.get("monthly_income")) - 900.0) < 0.01)
	assert_true(abs(float(loja_pequena.get("monthly_cost")) - 630.0) < 0.01)
	assert_true(abs(float(loja_pequena.get("monthly_property_tax")) - 644.53) < 0.01)

	var hotel_pequeno := GameState.get_building_data("hotel_pequeno")
	assert_true(float(hotel_pequeno.get("pass_through_cap_rate")) == 0.70)
	assert_true(str(hotel_pequeno.get("cost_model")) == "business_utilities_fixed_tax_separate")
	assert_eq(int(hotel_pequeno.get("construction_days")), 360)
	assert_true(float(hotel_pequeno.get("fast_track_cost_multiplier")) > 1.0)
	assert_true(float(hotel_pequeno.get("fast_track_day_factor")) < 1.0)
	assert_true(str(hotel_pequeno.get("min_lot_type")) == "lot_strategic")
	assert_true(bool(hotel_pequeno.get("allow_lot_annexation")))
	assert_true(str(hotel_pequeno.get("operation_regime")) == "seasonal_tourism")
	assert_true(int(hotel_pequeno.get("tourism_capacity")) == 60)
	assert_true(str(hotel_pequeno.get("required_professional")) == "contador_n1")
	assert_true(abs(float(hotel_pequeno.get("monthly_cost")) - 8190.0) < 0.01)
	assert_true(abs(float(hotel_pequeno.get("monthly_property_tax")) - 14765.63) < 0.01)

func test_stocks_loaded_from_csv_and_dividend_formula():
	var tickers := GameState.get_all_stock_tickers()

	assert_true(tickers.size() >= 12)
	assert_true(tickers.has("ENIP3"))
	assert_true(tickers.has("GASI3"))
	assert_true(tickers.has("COLE3"))

	var energia := GameState.get_stock_data("ENIP3")
	assert_true(energia.get("name") == "Energia Imperial")
	assert_true(float(energia.get("initial_price")) == 36.0)
	assert_true(float(energia.get("base_annual_dividend_yield", energia.get("annual_dividend_yield"))) == 0.085)
	var gas := GameState.get_stock_data("GASI3")
	var coleta := GameState.get_stock_data("COLE3")
	var telecom := GameState.get_stock_data("CONE3")
	var seguradora := GameState.get_stock_data("SEGU3")
	assert_true(float(gas.get("initial_price")) == 24.0)
	assert_true(float(coleta.get("base_annual_dividend_yield", coleta.get("annual_dividend_yield"))) == 0.035)
	assert_true(float(telecom.get("initial_price")) == 40.0)
	assert_true(float(seguradora.get("base_annual_dividend_yield", seguradora.get("annual_dividend_yield"))) == 0.085)
	assert_true(str(gas.get("service_driver", "")) == "gas")
	assert_true(str(coleta.get("service_driver", "")) == "coleta")
	assert_true(abs(GameState.calculate_monthly_dividend(10000.0, 0.085) - 70.8333) < 0.01)

func test_selling_full_stock_position_removes_dividends_from_player_income():
	var original_player := GameState.player.duplicate(true)
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.regional_population = {}

	var buy_result := GameState.buy_player_stock("ENIP3", 10)
	assert_true(bool(buy_result.get("ok")))
	assert_true(float(GameState.player.get("monthly_income", 0.0)) > 0.0)

	var sell_result := GameState.sell_player_stock("ENIP3", 10)
	assert_true(bool(sell_result.get("ok")))
	assert_eq(InvestmentProcessor.get_stock_holdings(GameState.player).size(), 0)
	assert_eq(float(GameState.get_player_stock_market_summary().get("total_monthly_dividend", -1.0)), 0.0)
	assert_eq(float(GameState.player.get("monthly_income", -1.0)), 0.0)

	GameState.player = original_player
	GameState.regional_population = original_regional_population

func test_upt_rules_loaded_from_csv():
	var lot_types := GameState.get_upt_lot_types()

	assert_true(lot_types.size() >= 5)
	assert_true(GameState.get_upt_lot_data("lot_small").get("upt_value") == 2)
	assert_true(GameState.get_upt_lot_data("lot_strategic").get("upt_value") == 12)
	assert_true(GameState.can_build_on_lot("casa_simples", 1))
	assert_true(GameState.can_build_on_lot("casa_media", 2))
	assert_true(not GameState.can_build_on_lot("hotel_pequeno", 8))
	assert_true(GameState.can_build_on_lot("hotel_pequeno", 12))
	assert_true(abs(GameState.calculate_map_share_percent(10) - 0.0909) < 0.001)
	assert_true(abs(GameState.calculate_map_share_percent(11000) - 100.0) < 0.001)
	assert_true(abs(float(GameState.get_upt_lot_data("lot_micro").get("map_share_percent")) - 0.0091) < 0.0001)

func test_neighborhoods_loaded_and_lot_config_uses_regional_data():
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}

	var neighborhood_ids := GameState.get_all_neighborhood_ids()

	assert_true(neighborhood_ids.size() >= 20)
	assert_true(neighborhood_ids.has("porto_azul"))
	assert_true(neighborhood_ids.has("praia_bela"))

	var praia := GameState.get_neighborhood_data("praia_bela")
	assert_true(praia.get("location_class") == "S")
	assert_true(praia.get("vocation") == "turismo_hotelaria")

	GameState.ensure_map_lots_initialized()
	var first_lot := GameState.create_lot_config(0, 0)
	assert_true(first_lot.get("lot_id") == "Lot_00_00")
	assert_true(not str(first_lot.get("neighborhood_id")).is_empty())
	assert_true(first_lot.get("neighborhood_id") == GameState.get_initial_map_neighborhood_id())
	assert_true(not str(first_lot.get("location_class")).is_empty())
	assert_true(not str(first_lot.get("regional_vocation")).is_empty())
	assert_true(float(first_lot.get("price")) > 0.0)
	assert_true(int(first_lot.get("upt_capacity")) > 0)
	assert_true(first_lot.get("status") == "available")

	var locked_lot := GameState.create_lot_config(0, 3)
	assert_true(locked_lot.get("neighborhood_id") == GameState.get_initial_map_neighborhood_id())
	assert_true(locked_lot.get("status") == "available")

	GameState.map_lots = original_map_lots

func test_road_infrastructure_loaded_into_regions_and_lots():
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}

	var road_data := GameState.get_road_infrastructure()
	assert_eq(road_data.size(), 22)
	assert_true(road_data.has("nova_esperanca"))
	assert_true(road_data.has("porto_azul"))
	assert_eq(str(road_data.get("porto_azul", {}).get("unlock_road_type")), "via_portuaria")

	var nova_esperanca := GameState.get_neighborhood_data("nova_esperanca")
	assert_eq(str(nova_esperanca.get("road_access")), "local")
	assert_true(int(nova_esperanca.get("street_quality")) > 0)
	assert_true(nova_esperanca.has("main_access"))

	GameState.ensure_map_lots_initialized()
	var first_lot := GameState.create_lot_config(0, 0)
	assert_eq(str(first_lot.get("neighborhood_id")), "nova_esperanca")
	assert_eq(str(first_lot.get("road_access")), "local")
	assert_true(int(first_lot.get("street_quality")) > 0)
	assert_true(float(first_lot.get("road_value_factor")) > 0.0)
	assert_true(float(first_lot.get("road_demand_factor")) > 0.0)
	assert_true(float(first_lot.get("logistics_access_factor")) > 0.0)

	GameState.map_lots = original_map_lots

func test_initial_neighborhood_uses_contiguous_grid_block():
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var initial_region_id := GameState.get_initial_map_neighborhood_id()
	assert_eq(initial_region_id, "nova_esperanca")
	var initial_region_summary := GameState.get_region_upt_summary(initial_region_id)
	assert_true(int(initial_region_summary.get("lot_count")) >= 75)
	assert_true(int(initial_region_summary.get("lot_count")) <= 90)
	var initial_target_upt: int = max(1, int(ceil(float(initial_region_summary.get("upt_total", 0)) * 0.25)))

	for z in range(3):
		var lot := GameState.get_lot_state("Lot_00_%02d" % z)
		assert_eq(str(lot.get("neighborhood_id")), initial_region_id)
		assert_eq(str(lot.get("status")), "available")

	var next_lot := GameState.get_lot_state("Lot_00_03")
	assert_eq(str(next_lot.get("neighborhood_id")), initial_region_id)
	assert_eq(str(next_lot.get("status")), "available")

	var same_block_row_lot := GameState.get_lot_state("Lot_08_00")
	assert_eq(str(same_block_row_lot.get("neighborhood_id")), initial_region_id,
		"Bairro inicial deve ocupar bloco retangular, não só faixa comprida em uma coluna")
	var outside_block_lot := GameState.get_lot_state("Lot_00_08")
	assert_ne(str(outside_block_lot.get("neighborhood_id")), initial_region_id,
		"Bairro inicial deve terminar como retângulo/banda, não seguir indefinidamente no comprimento")

	GameState.map_lots = original_map_lots

func test_monthly_active_map_lots_excludes_blocked_inactive_lots():
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var active_lots: Dictionary = GameState.get_monthly_active_map_lots()
	var map_summary: Dictionary = GameState.get_map_upt_summary()

	assert_eq(active_lots.size(), int(map_summary.get("available_lots", 0)))
	assert_true(active_lots.has("Lot_00_00"))
	assert_true(active_lots.has("Lot_00_01"))
	assert_true(active_lots.has("Lot_00_02"))
	assert_true(active_lots.has("Lot_00_03"))
	assert_false(active_lots.has("Lot_00_08"))

	var owned_lot := GameState.get_lot_state("Lot_00_08")
	owned_lot["status"] = "owned"
	owned_lot["owner_id"] = "player"
	GameState.update_lot_state(owned_lot)

	var active_after_owner: Dictionary = GameState.get_monthly_active_map_lots()
	assert_true(active_after_owner.has("Lot_00_08"))

	GameState.map_lots = original_map_lots

func test_population_and_demand_rules_loaded_from_csv():
	var population_rules := GameState.get_population_rules()
	var demand_rules := GameState.get_demand_rules()
	var occupancy_rules := GameState.get_occupancy_rules()
	var urban_growth_rules := GameState.get_urban_growth_rules()

	assert_true(float(population_rules.get("people_per_unit", {}).get("value")) == 4.0)
	assert_true(float(population_rules.get("max_occupancy_rate", {}).get("value")) == 0.98)
	assert_true(float(demand_rules.get("commercial_population_divisor", {}).get("value")) == 1000.0)
	assert_true(float(occupancy_rules.get("degraded", {}).get("occupancy_factor")) == 0.35)
	assert_true(float(urban_growth_rules.get("population_growth_weight", {}).get("value")) == 0.001)

func test_map_upt_summary_and_region_unlock_rules():
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var map_summary := GameState.get_map_upt_summary()
	assert_true(int(map_summary.get("lot_count")) == GameState.DEFAULT_MAP_GRID_WIDTH * GameState.DEFAULT_MAP_GRID_DEPTH)
	assert_true(int(map_summary.get("available_lots")) >= 1)
	assert_true(int(map_summary.get("blocked_lots")) == int(map_summary.get("lot_count")) - int(map_summary.get("available_lots")))
	assert_true(int(map_summary.get("upt_total")) > 0)
	var initial_region_id := GameState.get_initial_map_neighborhood_id()
	var initial_region_summary := GameState.get_region_upt_summary(initial_region_id)
	assert_eq(str(initial_region_summary.get("neighborhood_id")), "nova_esperanca")
	assert_true(int(initial_region_summary.get("available_lots")) > 3)
	assert_true(int(initial_region_summary.get("available_lots")) <= int(initial_region_summary.get("lot_count")))
	var initial_target_upt: int = max(1, int(ceil(float(initial_region_summary.get("upt_total", 0)) * 0.25)))
	assert_true(_get_available_upt_for_region(GameState.get_map_lots_snapshot(), initial_region_id) >= initial_target_upt)

	var locked_lot := GameState.create_lot_config(0, 3)
	var neighborhood_id := str(locked_lot.get("neighborhood_id"))
	var region_summary := GameState.get_region_upt_summary(neighborhood_id)
	assert_true(int(region_summary.get("lot_count")) > 0)
	assert_true(int(region_summary.get("upt_total")) >= int(region_summary.get("upt_occupied")))

	var unlocked := GameState.unlock_next_lots_for_region(neighborhood_id, 1)
	assert_true(unlocked.size() == 1)
	assert_true(GameState.get_lot_state(unlocked[0]).get("status") == "available")

	GameState.map_lots = original_map_lots

func test_region_unlock_releases_twenty_five_percent_area_by_cheapest_lots():
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var target_neighborhood_id: String = _find_region_with_multiple_blocked_lots()
	assert_false(target_neighborhood_id.is_empty())

	var snapshot_before: Dictionary = GameState.get_map_lots_snapshot()
	var blocked_before: Array[Dictionary] = _get_blocked_lots_for_region(snapshot_before, target_neighborhood_id)
	var total_upt: int = _get_total_upt_for_region(snapshot_before, target_neighborhood_id)
	var target_upt: int = max(1, int(ceil(float(total_upt) * 0.25)))
	var expected_ids: Array[String] = _get_expected_unlock_ids_for_upt_target(blocked_before, target_upt)

	var unlocked: Array[String] = GameState.unlock_next_area_batch_for_region(target_neighborhood_id)

	assert_eq(unlocked, expected_ids, "Desbloqueio de bairro deve começar pelo setor inicial compacto e depois priorizar lotes baratos/ruins")
	assert_true(_get_total_upt_for_lot_ids(unlocked) >= target_upt)
	for lot_id in unlocked:
		assert_eq(GameState.get_lot_state(str(lot_id)).get("status"), "available")

	GameState.map_lots = original_map_lots

func test_region_unlock_rule_files_reference_existing_neighborhoods():
	var neighborhood_ids := GameState.get_all_neighborhood_ids()
	var adjacency_rows := _load_csv_rows_for_test("res://data/balance/region_adjacency.csv")
	var unlock_rows := _load_csv_rows_for_test("res://data/balance/region_unlock_rules.csv")

	assert_true(adjacency_rows.size() >= 10)
	assert_true(unlock_rows.size() >= 10)

	for row in adjacency_rows:
		assert_true(neighborhood_ids.has(str(row.get("from_region"))))
		assert_true(neighborhood_ids.has(str(row.get("to_region"))))
		assert_false(str(row.get("access_type")).is_empty())
		assert_false(str(row.get("blocked_by")).is_empty())

	for row in unlock_rows:
		assert_true(neighborhood_ids.has(str(row.get("region_id"))))
		assert_true(neighborhood_ids.has(str(row.get("unlock_target"))))
		assert_false(str(row.get("requirement_type")).is_empty())
		assert_false(str(row.get("project_type")).is_empty())

func test_region_upt_distribution_v03_density_totals():
	var neighborhood_ids := GameState.get_all_neighborhood_ids()
	var rows := _load_csv_rows_for_test("res://data/balance/region_upt_distribution.csv")
	var total_upt := 0
	var total_lots := 0
	var total_construction_min := 0
	var total_construction_max := 0
	var ids := {}

	assert_eq(rows.size(), 22)

	for row in rows:
		var neighborhood_id := str(row.get("neighborhood_id"))
		ids[neighborhood_id] = true
		assert_true(neighborhood_ids.has(neighborhood_id))
		assert_false(str(row.get("role")).is_empty())
		total_upt += int(row.get("upt_total"))
		total_lots += int(row.get("playable_lots"))
		total_construction_min += int(row.get("construction_min"))
		total_construction_max += int(row.get("construction_max"))

	assert_eq(total_upt, 11000)
	assert_eq(total_lots, 1990)
	assert_eq(total_construction_min, 1250)
	assert_eq(total_construction_max, 1590)
	assert_true(ids.has("centro_imperial"))
	assert_true(ids.has("nova_esperanca"))

func test_region_unlock_rules_keep_twenty_five_percent_release_default():
	var unlock_rows := _load_csv_rows_for_test("res://data/balance/region_unlock_rules.csv")

	for row in unlock_rows:
		assert_eq(float(row.get("area_release_percent")), 0.25)
		assert_true(float(row.get("required_value")) >= 0.0)
		assert_true(float(row.get("cost")) >= 0.0)
		assert_true(int(row.get("duration_days")) >= 0)

func test_region_unlock_processor_evaluates_maturity_project():
	var rules := {
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"unlock_target": "r2",
			"requirement_type": "maturity",
			"requirement_id": "upt_occupied_percent",
			"required_value": 0.50,
			"cost": 0.0,
			"duration_days": 0,
			"project_type": "natural_growth",
			"area_release_percent": 0.25
		}
	}
	var adjacency_rows: Array[Dictionary] = [{
		"from_region": "r1",
		"to_region": "r2",
		"access_type": "land_growth",
		"blocked_by": "initial_maturity",
		"priority": 1
	}]
	var summaries := {
		"r1": {"neighborhood_name": "Regiao 1", "upt_total": 100, "upt_occupied": 50, "available_lots": 1, "owned_lots": 1, "blocked_lots": 0},
		"r2": {"neighborhood_name": "Regiao 2", "upt_total": 100, "upt_occupied": 0, "available_lots": 0, "owned_lots": 0, "blocked_lots": 5}
	}
	var participant := Participant.create_player(1000.0, 0.0, 1000.0)

	var projects := RegionUnlockTestProcessor.get_available_projects(rules, adjacency_rows, summaries, {}, participant, {})

	assert_eq(projects.size(), 1)
	assert_eq(str(projects[0].get("id")), "unlock_r1_r2")
	assert_eq(float(projects[0].get("area_release_percent")), 0.25)

func test_region_unlock_visual_states_explain_release_stage():
	var rules := {
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"unlock_target": "r2",
			"requirement_type": "maturity",
			"requirement_id": "upt_occupied_percent",
			"required_value": 0.25,
			"cost": 0.0,
			"duration_days": 0,
			"project_type": "natural_growth",
			"area_release_percent": 0.25
		},
		"unlock_r2_r3": {
			"id": "unlock_r2_r3",
			"region_id": "r2",
			"unlock_target": "r3",
			"requirement_type": "maturity",
			"requirement_id": "upt_occupied_percent",
			"required_value": 0.25,
			"cost": 0.0,
			"duration_days": 0,
			"project_type": "natural_growth",
			"area_release_percent": 0.25
		}
	}
	var adjacency_rows: Array[Dictionary] = [
		{"from_region": "r1", "to_region": "r2", "access_type": "land_growth", "blocked_by": "initial_maturity", "priority": 1},
		{"from_region": "r2", "to_region": "r3", "access_type": "land_growth", "blocked_by": "initial_maturity", "priority": 2}
	]
	var summaries := {
		"r1": {"neighborhood_name": "Regiao 1", "upt_total": 100, "upt_occupied": 10, "available_lots": 3, "owned_lots": 1, "blocked_lots": 6},
		"r2": {"neighborhood_name": "Regiao 2", "upt_total": 100, "upt_occupied": 0, "available_lots": 0, "owned_lots": 0, "blocked_lots": 10},
		"r3": {"neighborhood_name": "Regiao 3", "upt_total": 100, "upt_occupied": 0, "available_lots": 0, "owned_lots": 0, "blocked_lots": 10}
	}
	var participant := Participant.create_player(1000.0, 0.0, 1000.0)

	var states := RegionUnlockTestProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, {})

	assert_eq(str(states.get("r1")), "partial")
	assert_eq(str(states.get("r2")), "preview")
	assert_eq(str(states.get("r3")), "blocked")

	summaries["r1"]["upt_occupied"] = 25
	states = RegionUnlockTestProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, {})

	assert_eq(str(states.get("r1")), "project_source")
	assert_eq(str(states.get("r2")), "project_available")

	var active_projects := {
		"unlock_r1_r2": {
			"id": "unlock_r1_r2",
			"region_id": "r1",
			"unlock_target": "r2",
			"status": "active"
		}
	}
	states = RegionUnlockTestProcessor.get_region_visual_states(rules, adjacency_rows, summaries, {}, participant, active_projects)

	assert_eq(str(states.get("r1")), "project_source")
	assert_eq(str(states.get("r2")), "project_active")

func test_game_state_starts_region_unlock_project_and_unlocks_target_batch():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	var original_projects: Dictionary = GameState.get_region_unlock_projects_snapshot()
	var original_regional_population: Dictionary = GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.region_unlock_projects = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()
	var updated_player := GameState.player.duplicate(true)
	updated_player["reputation"] = updated_player.get("reputation", {}).duplicate(true)
	updated_player["reputation"]["institutional"] = 70
	GameState.player = updated_player
	EventBus.clear_event_history()

	var target_before := GameState.get_region_upt_summary("alto_do_farol")
	assert_true(int(target_before.get("blocked_lots", 0)) > 0)

	var result := GameState.start_region_unlock_project("unlock_centro_farol")

	assert_true(bool(result.get("ok")))
	assert_eq(result.get("completed", []).size(), 1)
	var unlocked_lots: Array = result.get("completed", [])[0].get("unlocked_lots", [])
	assert_true(unlocked_lots.size() > 0)
	for lot_id in unlocked_lots:
		assert_eq(GameState.get_lot_state(str(lot_id)).get("status"), "available")

	var event_names := []
	for event in EventBus.get_event_history():
		event_names.append(str(event.get("name", "")))
	assert_true(event_names.has("region_unlock_project_started"))
	assert_true(event_names.has("region_unlocked"))
	assert_true(event_names.has("regional_infrastructure_updated"))

	EventBus.clear_event_history()
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.region_unlock_projects = original_projects
	GameState.regional_population = original_regional_population

func test_game_state_manifest_interest_unlocks_blocked_lot_and_records_history():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots: Dictionary = GameState.get_map_lots_snapshot()
	var original_interest_history: Array = GameState.get_lot_interest_history_snapshot()
	GameState.map_lots = {}
	GameState.lot_interest_history = []
	GameState.ensure_map_lots_initialized()
	var updated_player := GameState.player.duplicate(true)
	updated_player["reputation"] = updated_player.get("reputation", {}).duplicate(true)
	updated_player["reputation"]["institutional"] = 100
	GameState.player = updated_player
	EventBus.clear_event_history()

	var target_lot_id := ""
	for lot_id in GameState.get_map_lots_snapshot().keys():
		if str(GameState.get_lot_state(str(lot_id)).get("status", "")) == "blocked":
			target_lot_id = str(lot_id)
			break
	assert_false(target_lot_id.is_empty(), "Mapa deve ter lote bloqueado para manifestação de interesse")

	var result := GameState.manifest_interest_in_lot(target_lot_id)

	assert_true(bool(result.get("unlocked")), "Reputação alta deve liberar lote bloqueado")
	assert_eq(str(GameState.get_lot_state(target_lot_id).get("status", "")), "available")
	var history := GameState.get_lot_interest_history_snapshot()
	assert_eq(history.size(), 1)
	var entry: Dictionary = history[0]
	assert_eq(str(entry.get("lot_id", "")), target_lot_id)
	assert_true(bool(entry.get("unlocked", false)))
	assert_eq(str(entry.get("lot_status_after", "")), "available")

	var event_names := []
	for event in EventBus.get_event_history():
		event_names.append(str(event.get("name", "")))
	assert_true(event_names.has("locked_lot_interest_registered"))
	assert_true(event_names.has("lot_visual_state_changed"))

	EventBus.clear_event_history()
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.lot_interest_history = original_interest_history

func test_lot_visual_state_defaults_and_transitions():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "terreno_vazio")

	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "em_leilao_publico")

	GameState.auctions = {}
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()
	var purchase_result := GameState.purchase_lot(lot_id)
	assert_true(bool(purchase_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "terreno_vazio")

	var construction_result := GameState.start_construction_on_lot(lot_id, "casa_simples")
	assert_true(bool(construction_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "obra_em_andamento")

	while int(GameState.get_lot_state(lot_id).get("construction_days_remaining", 0)) > 0:
		GameState.advance_day()

	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "ativo_concluido")

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_lot_visual_state_change_emits_event_and_validates_state():
	var original_map_lots := GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()
	EventBus.clear_event_history()

	var lot_id := "Lot_00_00"
	var invalid_result := GameState.set_lot_visual_state(lot_id, "estado_inexistente", "teste")
	assert_true(not bool(invalid_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "terreno_vazio")

	var result := GameState.set_lot_visual_state(lot_id, "degradado_abandonado", "teste_degradacao")
	assert_true(bool(result.get("ok")))
	assert_true(result.get("previous_visual_state") == "terreno_vazio")
	assert_true(result.get("visual_state") == "degradado_abandonado")
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "degradado_abandonado")

	var annex_result := GameState.set_lot_visual_state(lot_id, "area_anexada", "teste_anexacao")
	assert_true(bool(annex_result.get("ok")))
	assert_true(annex_result.get("previous_visual_state") == "degradado_abandonado")
	assert_true(annex_result.get("visual_state") == "area_anexada")
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "area_anexada")

	var completed_annex_result := GameState.set_lot_visual_state(lot_id, "area_anexada_concluida", "teste_anexacao_concluida")
	assert_true(bool(completed_annex_result.get("ok")))
	assert_true(completed_annex_result.get("previous_visual_state") == "area_anexada")
	assert_true(completed_annex_result.get("visual_state") == "area_anexada_concluida")
	assert_true(GameState.get_lot_state(lot_id).get("visual_state") == "area_anexada_concluida")

	var history := EventBus.get_event_history()
	assert_true(history.size() == 3)
	assert_true(history[0].get("name") == "lot_visual_state_changed")
	assert_true(history[0].get("data", {}).get("reason") == "teste_degradacao")
	assert_true(history[1].get("name") == "lot_visual_state_changed")
	assert_true(history[1].get("data", {}).get("reason") == "teste_anexacao")
	assert_true(history[2].get("name") == "lot_visual_state_changed")
	assert_true(history[2].get("data", {}).get("reason") == "teste_anexacao_concluida")

	EventBus.clear_event_history()
	GameState.map_lots = original_map_lots

func test_monthly_asset_visual_state_processor_degrades_and_recovers_assets():
	var map_lots := {
		"Lot_DECAY_00": {
			"lot_id": "Lot_DECAY_00",
			"status": "owned",
			"owner_id": "player",
			"building_type": "casa_simples",
			"visual_state": "ativo_concluido",
			"neighborhood_id": "nova_esperanca"
		},
		"Lot_RECOVERY_00": {
			"lot_id": "Lot_RECOVERY_00",
			"status": "owned",
			"owner_id": "player",
			"building_type": "casa_simples",
			"visual_state": "em_recuperacao",
			"neighborhood_id": "nova_esperanca"
		}
	}
	var participant := Participant.create_player(100000.0, 0.0, 100000.0)
	participant = Participant.add_asset(participant, {
		"id": "Lot_DECAY_00_casa_simples",
		"type": "building",
		"building_type": "casa_simples",
		"landplot_id": "Lot_DECAY_00",
		"visual_state": "ativo_concluido",
		"market_value": 300000.0,
		"monthly_revenue": 1200.0,
		"monthly_income": 850.0
	})
	participant = Participant.add_asset(participant, {
		"id": "Lot_RECOVERY_00_casa_simples",
		"type": "building",
		"building_type": "casa_simples",
		"landplot_id": "Lot_RECOVERY_00",
		"visual_state": "em_recuperacao",
		"market_value": 300000.0,
		"monthly_revenue": 800.0,
		"monthly_income": 550.0
	})

	var degraded_result := AssetVisualStateTestProcessor.process_monthly_visual_states(
		map_lots,
		participant,
		[],
		{"nova_esperanca": {"decay_score": 0.35, "occupancy_rate": 0.80, "population_capacity": 10}},
		{"decay_critical_threshold": {"value": 0.30}},
		"Ano 1, Mês 1, Dia 30"
	)
	var degraded_lots: Dictionary = degraded_result.get("map_lots", {})
	assert_eq(str(degraded_lots["Lot_DECAY_00"].get("visual_state", "")), "degradado_abandonado")
	assert_eq(str(degraded_lots["Lot_RECOVERY_00"].get("visual_state", "")), "em_recuperacao")
	assert_eq((degraded_result.get("changes", []) as Array).size(), 1)
	var degraded_player: Dictionary = degraded_result.get("player", {})
	var degraded_assets: Array = degraded_player.get("assets", [])
	assert_eq(str((degraded_assets[0] as Dictionary).get("visual_state", "")), "degradado_abandonado")

	var recovery_result := AssetVisualStateTestProcessor.process_monthly_visual_states(
		map_lots,
		participant,
		[],
		{"nova_esperanca": {"decay_score": 0.05, "occupancy_rate": 0.70, "population_capacity": 10}},
		{"decay_critical_threshold": {"value": 0.30}},
		"Ano 1, Mês 2, Dia 30"
	)
	var recovered_lots: Dictionary = recovery_result.get("map_lots", {})
	assert_eq(str(recovered_lots["Lot_DECAY_00"].get("visual_state", "")), "ativo_concluido")
	assert_eq(str(recovered_lots["Lot_RECOVERY_00"].get("visual_state", "")), "ativo_concluido")
	assert_eq((recovery_result.get("changes", []) as Array).size(), 1)

func test_regional_population_and_demand_are_derived_from_residential_buildings():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()
	EventBus.clear_event_history()

	var lot_id := "Lot_00_00"
	var neighborhood_id := str(GameState.get_lot_state(lot_id).get("neighborhood_id"))
	var empty_summary := GameState.get_regional_population_summary(neighborhood_id)
	assert_true(int(empty_summary.get("population_capacity")) == 0)
	assert_true(int(empty_summary.get("population")) == 0)

	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "casa_simples").get("ok")))

	var summary := GameState.get_regional_population_summary(neighborhood_id)
	assert_true(int(summary.get("population_capacity")) > 0)
	assert_true(int(summary.get("population")) > 0)
	assert_true(float(summary.get("occupancy_rate")) > 0.0)
	assert_true(float(summary.get("commercial_demand_index")) >= float(summary.get("market_demand")))

	var degraded_result := GameState.set_lot_visual_state(lot_id, "degradado_abandonado", "teste_populacao")
	assert_true(bool(degraded_result.get("ok")))
	GameState.recalculate_asset_revenues_from_regional_demand("teste_estado_visual")
	var degraded_lot := GameState.get_lot_state(lot_id)
	assert_eq(float(degraded_lot.get("visual_revenue_factor", -1.0)), 0.35)
	assert_true(float(degraded_lot.get("monthly_income", -1.0)) > 0.0)
	var player_assets: Array = GameState.player.get("assets", [])
	var building_asset := {}
	for asset_data in player_assets:
		if typeof(asset_data) == TYPE_DICTIONARY and str((asset_data as Dictionary).get("landplot_id", "")) == lot_id:
			building_asset = asset_data
			break
	assert_eq(str(building_asset.get("visual_state", "")), "degradado_abandonado")
	var degraded_summary := GameState.get_regional_population_summary(neighborhood_id)
	assert_true(int(degraded_summary.get("population")) > 0)

	var history := EventBus.get_event_history()
	var found_update := false
	for event in history:
		if event.get("name") == "regional_population_updated":
			found_update = true
			break
	assert_true(found_update)

	EventBus.clear_event_history()
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_commercial_revenue_depends_on_regional_demand():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var commercial_lot_id := "Lot_00_00"
	var commercial_base_revenue := float(GameState.get_building_data("loja_pequena").get("monthly_revenue"))
	assert_true(bool(GameState.purchase_lot(commercial_lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(commercial_lot_id, "loja_pequena").get("ok")))

	var commercial_lot := GameState.get_lot_state(commercial_lot_id)
	assert_true(float(commercial_lot.get("demand_revenue_factor")) < 1.0)
	assert_true(float(commercial_lot.get("monthly_revenue")) < commercial_base_revenue)
	assert_true(str(commercial_lot.get("cost_model")) == "business_utilities_fixed_tax_separate")
	assert_true(
		abs(
			float(commercial_lot.get("monthly_cost"))
			- float(commercial_lot.get("monthly_income")) * float(commercial_lot.get("pass_through_cap_rate"))
		) < 0.01
	)
	assert_true(float(commercial_lot.get("monthly_property_tax")) > 0.0)

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_sector_demands_and_dynamic_vocation_are_calculated_by_region():
	var neighborhoods := {
		"praia_bela": GameState.get_neighborhood_data("praia_bela"),
		"porto_azul": GameState.get_neighborhood_data("porto_azul")
	}
	var lots := {
		"Lot_TOUR_00": {
			"neighborhood_id": "praia_bela",
			"building_type": "hotel_pequeno",
			"visual_state": "ativo_concluido",
			"market_demand": 1.4,
			"location_class": "S"
		},
		"Lot_LOG_00": {
			"neighborhood_id": "porto_azul",
			"building_type": "mercado_bairro",
			"visual_state": "ativo_concluido",
			"market_demand": 1.1,
			"location_class": "A"
		}
	}
	var urban_rules := GameState.get_urban_growth_rules()
	urban_rules["vocation_change_growth_threshold"] = {"value": 0.1}
	var summaries := PopulationSystem.calculate_regional_summaries(
		lots,
		neighborhoods,
		GameState.building_types,
		GameState.get_population_rules(),
		GameState.get_demand_rules(),
		urban_rules,
		GameState.get_occupancy_rules(),
		{},
		GameState.jobs_rules,
		GameState.get_decay_rules()
	)
	var praia_summary: Dictionary = summaries.get("praia_bela", {})
	var porto_summary: Dictionary = summaries.get("porto_azul", {})

	assert_true(float(praia_summary.get("tourism_demand_index", 0.0)) > float(praia_summary.get("market_demand", 0.0)))
	assert_eq(str(praia_summary.get("dominant_demand_sector", "")), "tourism")
	assert_eq(str(praia_summary.get("dynamic_regional_vocation", "")), "turismo_em_expansao")
	assert_true(bool(praia_summary.get("vocation_changed", false)))
	assert_true(float(porto_summary.get("logistics_demand_index", 0.0)) > float(porto_summary.get("market_demand", 0.0)))
	assert_true((porto_summary.get("service_sector_demand", {}) as Dictionary).has("logistics"))

func test_population_uses_declared_residential_capacity_from_catalog():
	var neighborhoods := {"nova_esperanca": GameState.get_neighborhood_data("nova_esperanca")}
	var lots := {
		"Lot_POP_KITNET": {
			"neighborhood_id": "nova_esperanca",
			"building_type": "kitnet_simples",
			"visual_state": "ativo_concluido",
			"market_demand": 1.0,
			"location_class": "C"
		}
	}
	var summaries := PopulationSystem.calculate_regional_summaries(
		lots,
		neighborhoods,
		GameState.building_types,
		GameState.get_population_rules(),
		GameState.get_demand_rules(),
		GameState.get_urban_growth_rules(),
		GameState.get_occupancy_rules(),
		{},
		GameState.jobs_rules,
		GameState.get_decay_rules()
	)
	var summary: Dictionary = summaries.get("nova_esperanca", {})
	assert_eq(int(summary.get("population_capacity", 0)), 12)

func test_tourism_revenue_depends_on_tourism_regional_demand():
	var hotel := GameState.get_building_data("hotel_pequeno")
	var asset := {
		"id": "Lot_TOUR_REVENUE_hotel_pequeno",
		"type": "building",
		"building_type": "hotel_pequeno",
		"category": "tourism",
		"landplot_id": "Lot_TOUR_REVENUE",
		"neighborhood_id": "praia_bela",
		"upt_occupied": int(hotel.get("upt_cost", 1))
	}
	var low_regional := {
		"praia_bela": {
			"market_demand": 0.5,
			"commercial_demand_index": 0.5,
			"service_demand_index": 0.5,
			"tourism_demand_index": 0.4
		}
	}
	var high_regional := {
		"praia_bela": {
			"market_demand": 1.3,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"tourism_demand_index": 18.0
		}
	}
	var low_factor := AssetRevenueProcessor.calculate_asset_revenue_demand_factor(
		asset,
		hotel,
		low_regional,
		GameState.get_demand_rules()
	)
	var high_factor := AssetRevenueProcessor.calculate_asset_revenue_demand_factor(
		asset,
		hotel,
		high_regional,
		GameState.get_demand_rules()
	)

	assert_true(low_factor < 1.0)
	assert_true(high_factor > low_factor)
	assert_true(high_factor > 1.0)

func test_tourism_monthly_seasonality_changes_hotel_income():
	var hotel := GameState.get_building_data("hotel_pequeno")
	var base_income := 10000.0
	var participant := Participant.refresh_financials({
		"id": "player",
		"name": "Jogador",
		"type": "player",
		"cash": 1000000.0,
		"assets": [{
			"id": "Lot_SEASON_hotel_pequeno",
			"type": "building",
			"name": "Hotel Sazonal",
			"building_type": "hotel_pequeno",
			"category": "tourism",
			"landplot_id": "Lot_SEASON",
			"neighborhood_id": "praia_bela",
			"monthly_income": base_income,
			"monthly_cost": 2000.0,
			"monthly_property_tax": 500.0,
			"monthly_revenue": 12500.0,
			"tourism_capacity": int(hotel.get("tourism_capacity", 0)),
			"operation_regime": "seasonal_tourism"
		}],
		"debts": [],
		"financial_ledger": []
	})
	var high_result := TourismSeasonProcessor.apply_monthly_seasonality_to_participant(
		participant,
		{"hotel_pequeno": hotel},
		{"praia_bela": {"tourism_demand_index": 6.5, "market_demand": 1.2}},
		TourismSeasonProcessor.get_month_profile(1)
	)
	var low_result := TourismSeasonProcessor.apply_monthly_seasonality_to_participant(
		participant,
		{"hotel_pequeno": hotel},
		{"praia_bela": {"tourism_demand_index": 6.5, "market_demand": 1.2}},
		TourismSeasonProcessor.get_month_profile(4)
	)
	var high_asset: Dictionary = high_result.get("participant", {}).get("assets", [])[0]
	var low_asset: Dictionary = low_result.get("participant", {}).get("assets", [])[0]

	assert_true(float(high_asset.get("monthly_income", 0.0)) > base_income)
	assert_true(float(low_asset.get("monthly_income", 0.0)) < base_income)
	assert_true(float(high_asset.get("monthly_income", 0.0)) > float(low_asset.get("monthly_income", 0.0)))
	assert_eq(str(high_asset.get("tourism_season", "")), "alta_temporada")
	assert_true(float(high_asset.get("tourism_suppressed_demand_index", 0.0)) > 0.0)
	assert_true((high_result.get("lot_updates", {}) as Dictionary).has("Lot_SEASON"))

func test_game_state_applies_monthly_tourism_seasonality_to_asset_and_lot():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.npcs.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.regional_population.duplicate(true)
	var original_month := GameState.current_month
	var hotel := GameState.get_building_data("hotel_pequeno")
	var base_income := 10000.0
	GameState.player = Participant.refresh_financials({
		"id": "player",
		"name": "Jogador",
		"type": "player",
		"cash": 1000000.0,
		"assets": [{
			"id": "Lot_GS_TOUR_hotel_pequeno",
			"type": "building",
			"name": "Hotel do Ciclo",
			"building_type": "hotel_pequeno",
			"category": "tourism",
			"landplot_id": "Lot_GS_TOUR",
			"neighborhood_id": "praia_bela",
			"monthly_income": base_income,
			"monthly_cost": 2000.0,
			"monthly_property_tax": 500.0,
			"monthly_revenue": 12500.0,
			"tourism_capacity": int(hotel.get("tourism_capacity", 0)),
			"operation_regime": "seasonal_tourism"
		}],
		"debts": [],
		"financial_ledger": []
	})
	GameState.npcs = []
	GameState.map_lots = {
		"Lot_GS_TOUR": {
			"id": "Lot_GS_TOUR",
			"status": "owned",
			"owner": "player",
			"neighborhood_id": "praia_bela",
			"monthly_income": base_income,
			"monthly_revenue": 12500.0
		}
	}
	GameState.regional_population = {
		"praia_bela": {"tourism_demand_index": 6.5, "market_demand": 1.2}
	}
	GameState.current_month = 1

	var summary := GameState._apply_monthly_tourism_seasonality()
	var updated_asset: Dictionary = GameState.player.get("assets", [])[0]
	var updated_lot: Dictionary = GameState.map_lots.get("Lot_GS_TOUR", {})

	assert_eq(int(summary.get("player_updated_assets", 0)), 1)
	assert_eq(str(summary.get("season", "")), "alta_temporada")
	assert_true(float(updated_asset.get("monthly_income", 0.0)) > base_income)
	assert_eq(str(updated_lot.get("tourism_season", "")), "alta_temporada")
	assert_true(float(updated_lot.get("tourism_occupancy_factor", 0.0)) > 0.90)

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population
	GameState.current_month = original_month

func test_real_estate_values_and_rents_follow_local_growth():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var neighborhood_id := str(GameState.get_lot_state(lot_id).get("neighborhood_id"))
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "casa_simples").get("ok")))

	var base_lot := GameState.get_lot_state(lot_id)
	var base_land_value := float(base_lot.get("price", 0.0))
	var base_building_value := float(base_lot.get("building_market_value", 0.0))
	var base_rent := float(base_lot.get("monthly_income", 0.0))

	GameState.regional_population[neighborhood_id] = {
		"population": 5200,
		"population_capacity": 5600,
		"occupancy_rate": 0.93,
		"commercial_demand_index": 3.0,
		"service_demand_index": 2.8,
		"urban_growth_score": 0.85,
		"jobs_balance": 450,
		"decay_score": 0.0
	}
	var recalc_result := GameState.recalculate_asset_revenues_from_regional_demand("teste_valorizacao_imobiliaria")
	var valued_lot := GameState.get_lot_state(lot_id)
	var valued_building_value := float(valued_lot.get("building_market_value", 0.0))
	var valued_land_value := float(valued_lot.get("market_value", 0.0))
	var monthly_recalc_rent := float(valued_lot.get("monthly_income", 0.0))

	assert_true(int(recalc_result.get("player_updated_assets", 0)) >= 2)
	assert_true(float(valued_lot.get("valuation_factor", 0.0)) > 1.0)
	assert_true(valued_building_value > base_building_value, "Prédio deve valorizar com crescimento local")
	assert_true(valued_land_value > base_land_value, "Terreno deve valorizar com crescimento local")
	assert_true(abs(monthly_recalc_rent - 452.26) < 0.01, "Casa simples deve seguir ocupacao regional no recálculo mensal")

	var annual_rent_result := GameState._apply_annual_rent_valuation()
	var annual_valued_lot := GameState.get_lot_state(lot_id)
	var annual_valued_rent := float(annual_valued_lot.get("monthly_income", 0.0))
	assert_eq(int(annual_rent_result.get("player_updated_rents", 0)), 0)
	assert_eq(annual_valued_rent, monthly_recalc_rent, "Casa simples nao deve entrar na valorizacao anual comum de aluguel")

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_real_estate_valuation_uses_neighborhood_growth_and_decay():
	var land_asset := {
		"id": "Lot_VAL_RULE",
		"type": "land",
		"neighborhood_id": "bairro_valorizacao",
		"location_class": "B",
		"market_value": 100000.0,
		"base_market_value": 100000.0
	}
	var neutral_high_demand := {
		"bairro_valorizacao": {
			"population": 12000,
			"occupancy_rate": 1.0,
			"commercial_demand_index": 4.0,
			"service_demand_index": 4.0,
			"jobs_balance": 6000,
			"urban_growth_score": 0.0,
			"decay_score": 0.0
		}
	}
	var growing_neighborhood := neutral_high_demand.duplicate(true)
	growing_neighborhood["bairro_valorizacao"]["urban_growth_score"] = 0.80
	var degraded_neighborhood := neutral_high_demand.duplicate(true)
	degraded_neighborhood["bairro_valorizacao"]["urban_growth_score"] = 0.0
	degraded_neighborhood["bairro_valorizacao"]["decay_score"] = 0.60

	var neutral_factor := RealEstateValuationProcessor.calculate_real_estate_valuation_factor(land_asset, {}, neutral_high_demand)
	var growth_factor := RealEstateValuationProcessor.calculate_real_estate_valuation_factor(land_asset, {}, growing_neighborhood)
	var decay_factor := RealEstateValuationProcessor.calculate_real_estate_valuation_factor(land_asset, {}, degraded_neighborhood)

	assert_eq(neutral_factor, 1.0, "Demanda, populacao e empregos altos nao devem valorizar imovel sem valorizacao do bairro")
	assert_true(growth_factor > neutral_factor, "Valorizacao do bairro deve valorizar imovel")
	assert_true(decay_factor < neutral_factor, "Degradacao da area deve desvalorizar imovel")

func test_private_sale_button_reflects_neighborhood_valuation_and_decay():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var neighborhood_id := str(GameState.get_lot_state(lot_id).get("neighborhood_id"))
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "kitnet_2_andares").get("ok")))

	var base_asking_price := GameState.get_private_sale_asking_price(lot_id)
	GameState.regional_population[neighborhood_id] = {
		"population": 12000,
		"occupancy_rate": 1.0,
		"commercial_demand_index": 4.0,
		"service_demand_index": 4.0,
		"jobs_balance": 6000,
		"urban_growth_score": 0.80,
		"decay_score": 0.0
	}
	GameState.recalculate_asset_revenues_from_regional_demand("teste_botao_venda_valorizacao")
	var growth_asking_price := GameState.get_private_sale_asking_price(lot_id)
	assert_true(growth_asking_price > base_asking_price, "Botao de venda deve refletir valorizacao do bairro")

	GameState.regional_population[neighborhood_id]["urban_growth_score"] = 0.0
	GameState.regional_population[neighborhood_id]["decay_score"] = 0.60
	GameState.recalculate_asset_revenues_from_regional_demand("teste_botao_venda_degradacao")
	var decay_asking_price := GameState.get_private_sale_asking_price(lot_id)
	assert_true(decay_asking_price < growth_asking_price, "Botao de venda deve refletir degradacao da area")

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_asset_revenue_recalculation_uses_salary_based_kitnet_rent():
	var participant := Participant.create_player(250000.0, 0.0, 250000.0)
	var kitnet: Dictionary = GameState.get_building_data("kitnet_simples")
	var asset := {
		"id": "Lot_KITNET_00_kitnet_simples",
		"type": "building",
		"building_type": "kitnet_simples",
		"category": "residential",
		"landplot_id": "Lot_KITNET_00",
		"neighborhood_id": "nova_esperanca",
		"location_class": "D",
		"market_value": float(kitnet.get("market_value", 0.0)),
		"monthly_revenue": float(kitnet.get("monthly_revenue", 0.0)),
		"monthly_cost": float(kitnet.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(kitnet.get("monthly_property_tax", 0.0)),
		"monthly_income": float(kitnet.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var regional := {
		"nova_esperanca": {
			"population": 2000,
			"occupancy_rate": 0.85,
			"commercial_demand_index": 2.0,
			"service_demand_index": 2.0,
			"urban_growth_score": 0.6,
			"jobs_balance": 500,
			"decay_score": 0.0
		}
	}

	var first: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules()
	)
	var second: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		first.get("participant", participant),
		GameState.building_types,
		regional,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules()
	)
	var first_asset: Dictionary = (first.get("participant", {}).get("assets", [])[0] as Dictionary)
	var second_asset: Dictionary = (second.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_eq(float(first_asset.get("base_monthly_cash_rent", 0.0)), float(kitnet.get("base_monthly_cash_rent", 0.0)))
	assert_eq(float(second_asset.get("base_monthly_cash_rent", 0.0)), float(kitnet.get("base_monthly_cash_rent", 0.0)))
	assert_eq(float(second_asset.get("monthly_income", 0.0)), float(first_asset.get("monthly_income", 0.0)))
	assert_true(abs(float(second_asset.get("monthly_income", 0.0)) - 2188.35) < 0.01)
	assert_eq(str(second_asset.get("salary_rent_model", "")), "kitnet_salary_occupancy")
	assert_true(abs(float(second_asset.get("kitnet_occupied_units", 0.0)) - 5.0) < 0.01)
	assert_true(abs(float(second_asset.get("kitnet_utility_occupied_units", 0.0)) - 5.0) < 0.01)
	assert_true(abs(float(second_asset.get("kitnet_occupied_people", 0.0)) - 10.0) < 0.01)
	assert_true(abs(float(second_asset.get("monthly_cost", 0.0)) - 1147.5) < 0.01)
	assert_true(abs(float(second_asset.get("monthly_revenue", 0.0)) - (float(second_asset.get("monthly_income", 0.0)) + float(second_asset.get("monthly_cost", 0.0)) + float(second_asset.get("monthly_property_tax", 0.0)))) < 0.01)

func test_kitnet_rent_uses_minimum_salary_growth_and_occupancy_rate():
	var kitnet: Dictionary = GameState.get_building_data("kitnet_simples")
	var participant := Participant.create_player(250000.0, 0.0, 250000.0)
	var asset := {
		"id": "Lot_KITNET_50_kitnet_simples",
		"type": "building",
		"building_type": "kitnet_simples",
		"category": "residential",
		"landplot_id": "Lot_KITNET_50",
		"neighborhood_id": "nova_esperanca",
		"location_class": "D",
		"market_value": float(kitnet.get("market_value", 0.0)),
		"monthly_revenue": float(kitnet.get("monthly_revenue", 0.0)),
		"monthly_cost": float(kitnet.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(kitnet.get("monthly_property_tax", 0.0)),
		"monthly_income": float(kitnet.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var regional := {
		"nova_esperanca": {
			"occupancy_rate": 0.50,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		2
	)
	var updated_asset: Dictionary = (result.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_true(abs(float(updated_asset.get("minimum_salary_base_current", 0.0)) - 1750.68) < 0.01)
	assert_true(abs(float(updated_asset.get("kitnet_occupied_units", 0.0)) - 3.0) < 0.01)
	assert_true(abs(float(updated_asset.get("kitnet_occupied_people", 0.0)) - 6.0) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_income", 0.0)) - 1418.05) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_cost", 0.0)) - 688.5) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_revenue", 0.0)) - (float(updated_asset.get("monthly_income", 0.0)) + float(updated_asset.get("monthly_cost", 0.0)) + float(updated_asset.get("monthly_property_tax", 0.0)))) < 0.01)
	assert_false(updated_asset.has("annual_rent_valuation_factor"), "Kitnet nao deve entrar na valorizacao anual comum de aluguel")

func test_house_utilities_follow_people_count_without_changing_rent_rule():
	var house: Dictionary = GameState.get_building_data("casa_simples")
	var participant := Participant.create_player(250000.0, 0.0, 250000.0)
	var asset := {
		"id": "Lot_HOUSE_PEOPLE_casa_simples",
		"type": "building",
		"building_type": "casa_simples",
		"category": "residential",
		"landplot_id": "Lot_HOUSE_PEOPLE",
		"neighborhood_id": "nova_esperanca",
		"location_class": "D",
		"market_value": float(house.get("market_value", 0.0)),
		"monthly_revenue": float(house.get("monthly_revenue", 0.0)),
		"monthly_cost": float(house.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(house.get("monthly_property_tax", 0.0)),
		"monthly_income": float(house.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var regional_two_people := {
		"nova_esperanca": {
			"occupancy_rate": 2.0 / 6.0,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result_two: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional_two_people,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		1
	)
	var asset_two: Dictionary = (result_two.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_true(abs(float(asset_two.get("monthly_cost", 0.0)) - 270.0) < 0.01)
	assert_true(abs(float(asset_two.get("monthly_income", 0.0)) - 162.10) < 0.01)
	assert_true(abs(float(asset_two.get("residential_occupied_people", 0.0)) - 2.0) < 0.01)

	var regional_four_people := {
		"nova_esperanca": {
			"occupancy_rate": 4.0 / 6.0,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result_four: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional_four_people,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		1
	)
	var asset_four: Dictionary = (result_four.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_true(abs(float(asset_four.get("monthly_cost", 0.0)) - 540.0) < 0.01)
	assert_true(abs(float(asset_four.get("monthly_income", 0.0)) - 324.20) < 0.01)
	assert_true(abs(float(asset_four.get("residential_occupied_people", 0.0)) - 4.0) < 0.01)

	var regional_one_person := {
		"nova_esperanca": {
			"occupancy_rate": 0.20,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result_one: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional_one_person,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		1
	)
	var asset_one: Dictionary = (result_one.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_true(abs(float(asset_one.get("monthly_cost", 0.0)) - 135.0) < 0.01)
	assert_true(abs(float(asset_one.get("monthly_income", 0.0)) - 97.26) < 0.01)
	assert_true(abs(float(asset_one.get("residential_occupied_people", 0.0)) - 1.0) < 0.01)

func test_kitnet_rent_counts_whole_rented_unit_but_utilities_follow_people():
	var kitnet: Dictionary = GameState.get_building_data("kitnet_1_andar")
	var participant := Participant.create_player(250000.0, 0.0, 250000.0)
	var asset := {
		"id": "Lot_KITNET_1_PERSON_kitnet_1_andar",
		"type": "building",
		"building_type": "kitnet_1_andar",
		"category": "residential",
		"landplot_id": "Lot_KITNET_1_PERSON",
		"neighborhood_id": "nova_esperanca",
		"location_class": "D",
		"market_value": float(kitnet.get("market_value", 0.0)),
		"monthly_revenue": float(kitnet.get("monthly_revenue", 0.0)),
		"monthly_cost": float(kitnet.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(kitnet.get("monthly_property_tax", 0.0)),
		"monthly_income": float(kitnet.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var regional := {
		"nova_esperanca": {
			"occupancy_rate": 0.25,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		1
	)
	var updated_asset: Dictionary = (result.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_true(abs(float(updated_asset.get("kitnet_occupied_units", 0.0)) - 1.0) < 0.01)
	assert_true(abs(float(updated_asset.get("kitnet_utility_occupied_units", 0.0)) - 0.5) < 0.01)
	assert_true(abs(float(updated_asset.get("kitnet_occupied_people", 0.0)) - 1.0) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_income", 0.0)) - 437.67) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_cost", 0.0)) - 114.75) < 0.01)

func test_kitnet_utilities_charge_only_occupied_units():
	var kitnet: Dictionary = GameState.get_building_data("kitnet_simples")
	var participant := Participant.create_player(250000.0, 0.0, 250000.0)
	var asset := {
		"id": "Lot_KITNET_2_OF_6_kitnet_simples",
		"type": "building",
		"building_type": "kitnet_simples",
		"category": "residential",
		"landplot_id": "Lot_KITNET_2_OF_6",
		"neighborhood_id": "nova_esperanca",
		"location_class": "D",
		"market_value": float(kitnet.get("market_value", 0.0)),
		"monthly_revenue": float(kitnet.get("monthly_revenue", 0.0)),
		"monthly_cost": float(kitnet.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(kitnet.get("monthly_property_tax", 0.0)),
		"monthly_income": float(kitnet.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var regional := {
		"nova_esperanca": {
			"occupancy_rate": 2.0 / 6.0,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		1
	)
	var updated_asset: Dictionary = (result.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_true(abs(float(updated_asset.get("kitnet_occupied_units", 0.0)) - 2.0) < 0.01)
	assert_true(abs(float(updated_asset.get("kitnet_occupied_people", 0.0)) - 4.0) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_cost", 0.0)) - 459.0) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_income", 0.0)) - 875.34) < 0.01)

func test_condo_rent_uses_salary_base_per_occupied_apartment():
	var condo: Dictionary = GameState.get_building_data("condominio_4_andares")
	var participant := Participant.create_player(2500000.0, 0.0, 2500000.0)
	var asset := {
		"id": "Lot_CONDO_50_condominio_4_andares",
		"type": "building",
		"building_type": "condominio_4_andares",
		"category": "residential",
		"landplot_id": "Lot_CONDO_50",
		"neighborhood_id": "nova_esperanca",
		"location_class": "C",
		"market_value": float(condo.get("market_value", 0.0)),
		"monthly_revenue": float(condo.get("monthly_revenue", 0.0)),
		"monthly_cost": float(condo.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(condo.get("monthly_property_tax", 0.0)),
		"monthly_income": float(condo.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var regional := {
		"nova_esperanca": {
			"occupancy_rate": 0.50,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"urban_growth_score": 0.0,
			"jobs_balance": 0,
			"decay_score": 0.0
		}
	}
	var result: Dictionary = AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		GameState.building_types,
		regional,
		GameState.get_demand_rules(),
		GameState.rent_rules,
		GameState.get_occupancy_rules(),
		true,
		2
	)
	var updated_asset: Dictionary = (result.get("participant", {}).get("assets", [])[0] as Dictionary)
	assert_eq(str(updated_asset.get("salary_rent_model", "")), "condo_salary_occupancy")
	assert_true(abs(float(updated_asset.get("minimum_salary_base_current", 0.0)) - 1750.68) < 0.01)
	assert_true(abs(float(updated_asset.get("condo_total_apartments", 0.0)) - 16.0) < 0.01)
	assert_true(abs(float(updated_asset.get("condo_occupied_apartments", 0.0)) - 8.0) < 0.01)
	assert_true(abs(float(updated_asset.get("condo_occupied_people", 0.0)) - 24.0) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_income", 0.0)) - 7282.83) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_cost", 0.0)) - 2160.0) < 0.01)
	assert_true(abs(float(updated_asset.get("monthly_revenue", 0.0)) - (float(updated_asset.get("monthly_income", 0.0)) + float(updated_asset.get("monthly_cost", 0.0)) + float(updated_asset.get("monthly_property_tax", 0.0)))) < 0.01)
	assert_false(updated_asset.has("annual_rent_valuation_factor"), "Condominio nao deve entrar na valorizacao anual comum de aluguel")

func test_commercial_business_generates_daily_cash_without_monthly_duplicate():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "loja_pequena").get("ok")))
	var cash_after_build := GameState.player_cash
	var monthly_revenue := float(GameState.get_lot_state(lot_id).get("monthly_revenue", 0.0))
	var expected_daily_revenue: float = round((monthly_revenue / 30.0) * 100.0) / 100.0

	var day_result := GameState.advance_day()
	assert_false(bool(day_result.get("month_changed", false)))
	assert_almost_eq(float(day_result.get("daily_business_income", {}).get("player_income", 0.0)), expected_daily_revenue, 0.01)
	assert_almost_eq(GameState.player_cash, cash_after_build + expected_daily_revenue, 0.01)

	GameState.current_day = 30
	var cash_before_month_close := GameState.player_cash
	var month_result := GameState.advance_day()
	assert_true(bool(month_result.get("month_changed", false)))
	assert_almost_eq(float(month_result.get("daily_business_income", {}).get("player_income", 0.0)), expected_daily_revenue, 0.01)
	assert_almost_eq(float(month_result.get("monthly_result", 0.0)), 0.0, 0.01)
	assert_almost_eq(GameState.player_cash, cash_before_month_close + expected_daily_revenue, 0.01)

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func _find_region_with_multiple_blocked_lots() -> String:
	var summaries := GameState.get_all_region_upt_summaries()
	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		if int(summary.get("blocked_lots", 0)) >= 2:
			return str(neighborhood_id)
	return ""

func _get_blocked_lots_for_region(map_lots: Dictionary, neighborhood_id: String) -> Array[Dictionary]:
	var lots: Array[Dictionary] = []
	var bounds: Dictionary = _get_region_grid_bounds_for_test(map_lots, neighborhood_id)
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var lot_data: Dictionary = lot
		if str(lot_data.get("neighborhood_id", "")) == neighborhood_id and str(lot_data.get("status", "")) == "blocked":
			var lot_copy: Dictionary = lot_data.duplicate(true)
			lot_copy["_release_sector_rank"] = _get_release_sector_rank_for_test(lot_copy, bounds)
			lots.append(lot_copy)
	lots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sector_a: int = int(a.get("_release_sector_rank", 0))
		var sector_b: int = int(b.get("_release_sector_rank", 0))
		if sector_a != sector_b:
			return sector_a < sector_b

		var class_a: int = _get_release_class_rank_for_test(str(a.get("location_class", "C")))
		var class_b: int = _get_release_class_rank_for_test(str(b.get("location_class", "C")))
		if class_a != class_b:
			return class_a < class_b

		var price_a := float(a.get("price", 0.0))
		var price_b := float(b.get("price", 0.0))
		if not is_equal_approx(price_a, price_b):
			return price_a < price_b
		return str(a.get("lot_id", "")) < str(b.get("lot_id", ""))
	)
	return lots

func _get_region_grid_bounds_for_test(map_lots: Dictionary, neighborhood_id: String) -> Dictionary:
	var bounds := {"ok": false, "min_x": 0, "min_z": 0}
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var lot_data: Dictionary = lot
		if str(lot_data.get("neighborhood_id", "")) != neighborhood_id:
			continue
		var grid_x: int = int(lot_data.get("grid_x", 0))
		var grid_z: int = int(lot_data.get("grid_z", 0))
		if not bool(bounds.get("ok", false)):
			bounds["ok"] = true
			bounds["min_x"] = grid_x
			bounds["min_z"] = grid_z
			continue
		bounds["min_x"] = mini(int(bounds["min_x"]), grid_x)
		bounds["min_z"] = mini(int(bounds["min_z"]), grid_z)
	return bounds

func _get_release_sector_rank_for_test(lot: Dictionary, bounds: Dictionary) -> int:
	if not bool(bounds.get("ok", false)):
		return 0
	var local_x: int = maxi(0, int(lot.get("grid_x", 0)) - int(bounds.get("min_x", 0)))
	var local_z: int = maxi(0, int(lot.get("grid_z", 0)) - int(bounds.get("min_z", 0)))
	var sector_x: int = int(floor(float(local_x) / 4.0))
	var sector_z: int = int(floor(float(local_z) / 4.0))
	return sector_x + sector_z * 100

func _get_release_class_rank_for_test(location_class: String) -> int:
	match location_class:
		"D":
			return 0
		"C":
			return 1
		"B":
			return 2
		"A":
			return 3
		"S":
			return 4
	return 2

func _get_total_upt_for_region(map_lots: Dictionary, neighborhood_id: String) -> int:
	var total := 0
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var lot_data: Dictionary = lot
		if str(lot_data.get("neighborhood_id", "")) == neighborhood_id:
			total += int(lot_data.get("upt_capacity", 0))
	return total

func _get_available_upt_for_region(map_lots: Dictionary, neighborhood_id: String) -> int:
	var total := 0
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var lot_data: Dictionary = lot
		if str(lot_data.get("neighborhood_id", "")) != neighborhood_id:
			continue
		if str(lot_data.get("status", "")) != "available":
			continue
		total += int(lot_data.get("upt_capacity", 0))
	return total

func _get_expected_unlock_ids_for_upt_target(blocked_lots: Array[Dictionary], target_upt: int) -> Array[String]:
	var ids: Array[String] = []
	var released_upt := 0
	for lot in blocked_lots:
		if released_upt >= target_upt:
			break
		ids.append(str(lot.get("lot_id", "")))
		released_upt += int(lot.get("upt_capacity", 0))
	return ids

func _get_total_upt_for_lot_ids(lot_ids: Array[String]) -> int:
	var total := 0
	for lot_id in lot_ids:
		total += int(GameState.get_lot_state(lot_id).get("upt_capacity", 0))
	return total

func test_business_catalog_size_and_maturity_fields_are_loaded():
	var loja := GameState.get_building_data("loja_pequena")
	var mercado := GameState.get_building_data("mercado_bairro")

	assert_true(loja.get("business_size") == "pequeno")
	assert_true(not bool(loja.get("requires_accountant")))
	assert_true(int(loja.get("maturity_months")) == 6)
	assert_true(float(loja.get("initial_maturity")) == 30.0)

	assert_true(mercado.get("business_size") == "medio")
	assert_true(bool(mercado.get("requires_accountant")))
	assert_true(int(mercado.get("asset_level")) == 2)

func test_commercial_business_matures_monthly():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "loja_pequena").get("ok")))

	var first_maturity := float(GameState.get_lot_state(lot_id).get("business_maturity"))
	GameState.recalculate_asset_revenues_from_regional_demand("teste_maturacao")
	var second_maturity := float(GameState.get_lot_state(lot_id).get("business_maturity"))
	assert_true(second_maturity > first_maturity)

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_business_operation_processor_fails_high_risk_business():
	var participant := Participant.create_player(100000.0, 0.0, 100000.0)
	participant["assets"] = [
		{
			"id": "asset_fail",
			"type": "building",
			"building_type": "mercado_bairro",
			"category": "commercial",
			"landplot_id": "Lot_FAIL",
			"monthly_revenue": 1000.0,
			"monthly_cost": 300.0,
			"monthly_property_tax": 50.0,
			"monthly_income": 650.0,
			"base_failure_risk": 0.50,
			"failure_risk": 0.50,
			"location_risk_factor": 1.15,
			"demand_revenue_factor": 0.20,
			"business_maturity": 10.0,
			"maturity_months": 12,
			"requires_accountant": true,
			"visual_state": "ativo_concluido"
		}
	]

	var result := BusinessOperationProcessor.process_participant_operations(participant, "Ano 1, Mês 1, Dia 1", 1, 1)
	var updated_asset: Dictionary = result.get("participant", {}).get("assets", [])[0]

	assert_eq(str(updated_asset.get("operational_status", "")), BusinessOperationProcessor.STATUS_FAILED)
	assert_eq(str(updated_asset.get("visual_state", "")), BusinessOperationProcessor.FAILED_VISUAL_STATE)
	assert_eq(float(updated_asset.get("monthly_revenue", -1.0)), 0.0)
	assert_eq(float(updated_asset.get("monthly_income", 0.0)), -350.0)
	assert_true((result.get("events", []) as Array).size() == 1)
	assert_true((result.get("lot_updates", {}) as Dictionary).has("Lot_FAIL"))

func test_business_operation_professional_reduces_risk_and_accelerates_maturity():
	var asset := {
		"id": "asset_pro",
		"type": "building",
		"building_type": "mercado_bairro",
		"category": "commercial",
		"landplot_id": "Lot_PRO",
		"monthly_revenue": 1000.0,
		"monthly_cost": 300.0,
		"monthly_property_tax": 50.0,
		"monthly_income": 650.0,
		"base_failure_risk": 0.16,
		"failure_risk": 0.16,
		"location_risk_factor": 1.0,
		"demand_revenue_factor": 1.0,
		"business_maturity": 50.0,
		"maturity_months": 12,
		"requires_accountant": true,
		"visual_state": "ativo_concluido"
	}
	var participant_without_professional := Participant.create_player(100000.0, 0.0, 100000.0)
	participant_without_professional["assets"] = [asset.duplicate(true)]
	var participant_with_professional := participant_without_professional.duplicate(true)
	participant_with_professional["professionals"] = [
		{
			"type_id": "contador_n1",
			"category": "contador",
			"monthly_cost": 1500.0
		}
	]

	var no_prof_risk := BusinessOperationProcessor.calculate_operational_risk(asset, participant_without_professional)
	var with_prof_risk := BusinessOperationProcessor.calculate_operational_risk(asset, participant_with_professional)
	var result := BusinessOperationProcessor.process_participant_operations(participant_with_professional, "Ano 1, Mês 1, Dia 1", 1, 1)
	var updated_asset: Dictionary = result.get("participant", {}).get("assets", [])[0]

	assert_true(float(with_prof_risk.get("risk_score", 1.0)) < float(no_prof_risk.get("risk_score", 0.0)))
	assert_true(float(updated_asset.get("business_maturity", 0.0)) > 50.0)
	assert_true(bool(updated_asset.get("operational_professional_covered", false)))

func test_game_state_monthly_business_operations_updates_lot_and_emits_event():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_event_history := EventBus.get_event_history().duplicate(true)

	GameState.player = Participant.create_player(100000.0, 0.0, 100000.0)
	GameState.player["assets"] = [
		{
			"id": "asset_fail_state",
			"type": "building",
			"building_type": "mercado_bairro",
			"category": "commercial",
			"landplot_id": "Lot_STATE_FAIL",
			"monthly_revenue": 1000.0,
			"monthly_cost": 300.0,
			"monthly_property_tax": 50.0,
			"monthly_income": 650.0,
			"base_failure_risk": 0.50,
			"failure_risk": 0.50,
			"location_risk_factor": 1.15,
			"demand_revenue_factor": 0.20,
			"business_maturity": 10.0,
			"maturity_months": 12,
			"requires_accountant": true,
			"visual_state": "ativo_concluido"
		}
	]
	GameState.npcs = []
	GameState.map_lots = {
		"Lot_STATE_FAIL": {
			"lot_id": "Lot_STATE_FAIL",
			"owner_id": "player",
			"status": "owned",
			"building_type": "mercado_bairro",
			"visual_state": "ativo_concluido"
		}
	}

	var result := GameState._process_monthly_business_operations()
	var event_names: Array[String] = []
	for event in EventBus.get_event_history():
		if typeof(event) != TYPE_DICTIONARY:
			continue
		event_names.append(str(event.get("name", "")))

	assert_eq(int(result.get("player_updated_assets", 0)), 1)
	assert_eq(str(GameState.get_lot_state("Lot_STATE_FAIL").get("operational_status", "")), BusinessOperationProcessor.STATUS_FAILED)
	assert_eq(str(GameState.get_lot_state("Lot_STATE_FAIL").get("visual_state", "")), BusinessOperationProcessor.FAILED_VISUAL_STATE)
	assert_true(event_names.has("business_operation_failed"))

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	EventBus._event_history = original_event_history

func test_npc_simple_action_enters_public_land_auction():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_professional_types := GameState.professional_types.duplicate(true)
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = [Participant.create_npc("npc_001", "Antônio Valença", 250000.0, "imobiliario_patrimonialista")]
	GameState.professional_types = {}
	GameState.ensure_map_lots_initialized()

	var actions: Array = GameState.process_npc_simple_actions(1)
	assert_true(actions.size() == 1)
	assert_true(actions[0].get("action") == "started_public_land_auction")
	var npc_id: String = str(actions[0].get("npc_id", ""))
	assert_true(npc_id == "npc_001")

	var auction_id: String = str(actions[0].get("auction_id", ""))
	var auction: Dictionary = GameState.get_auction_state(auction_id)
	assert_true(str(auction.get("status", "")) == "active")
	assert_true(str(auction.get("highest_bidder_id", "")).is_empty())
	assert_true(str(GameState.get_lot_state(str(actions[0].get("lot_id", ""))).get("status", "")) == "in_auction")

	var bid_result: Dictionary = GameState.process_npc_auction_bids(auction_id, 1)
	assert_true(bool(bid_result.get("ok")))
	assert_true(bid_result.get("bids", []).size() == 1)
	assert_true(str(GameState.get_auction_state(auction_id).get("highest_bidder_id", "")) == npc_id)

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
	GameState.professional_types = original_professional_types

func test_npc_simple_action_starts_construction_after_auction_win():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_professional_types := GameState.professional_types.duplicate(true)
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = [Participant.create_npc("npc_001", "Antônio Valença", 250000.0, "imobiliario_patrimonialista")]
	GameState.professional_types = {}
	GameState.ensure_map_lots_initialized()

	var auction_actions: Array = GameState.process_npc_simple_actions(1)
	assert_true(auction_actions.size() == 1)
	var npc_id: String = str(auction_actions[0].get("npc_id", ""))
	var auction_id: String = str(auction_actions[0].get("auction_id", ""))
	assert_true(bool(GameState.process_npc_auction_bids(auction_id, 1).get("ok")))
	GameState.auctions[auction_id]["days_remaining"] = 0
	var final_result: Dictionary = GameState.finalize_auction(auction_id)
	assert_true(bool(final_result.get("ok")))
	assert_true(str(final_result.get("auction", {}).get("winner_id", "")) == npc_id)

	var construction_actions: Array = GameState.process_npc_simple_actions(1)
	assert_true(construction_actions.size() == 1)
	assert_true(construction_actions[0].get("action") == "started_construction")

	var lot_id: String = str(construction_actions[0].get("lot_id", ""))
	var lot: Dictionary = GameState.get_lot_state(lot_id)
	assert_true(str(lot.get("owner_id", "")) == npc_id)
	assert_true(lot.get("status") == "under_construction")
	assert_true(not str(lot.get("planned_building_type", "")).is_empty())

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
	GameState.professional_types = original_professional_types

func test_player_auction_win_updates_npc_relationship_memory():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_autosave := GameState.autosave_enabled

	GameState.autosave_enabled = false
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.npcs = [Participant.create_npc("npc_001", "Antônio Valença", 500000.0, "agressivo_leiloes")]
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var auction_result := GameState.start_public_land_auction("Lot_00_00")
	assert_true(bool(auction_result.get("ok", false)))
	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var minimum_bid := float(GameState.get_auction_state(auction_id).get("minimum_bid", 0.0))

	assert_true(bool(GameState.place_auction_bid(auction_id, "npc_001", minimum_bid).get("ok")))
	var player_bid := float(AuctionProcessor.get_required_bid(GameState.get_auction_state(auction_id)))
	assert_true(bool(GameState.place_auction_bid(auction_id, "player", player_bid).get("ok")))

	GameState.auctions[auction_id]["days_remaining"] = 0
	var final_result := GameState.finalize_auction(auction_id)
	assert_true(bool(final_result.get("ok", false)))
	assert_eq(str(final_result.get("auction", {}).get("winner_id", "")), "player")
	assert_eq((final_result.get("relationship_updates", []) as Array).size(), 1)

	var updated_npc := GameState.get_npc_participants_snapshot()[0]
	var relationship: Dictionary = updated_npc.get("relationship_with_player", {})
	assert_eq(int(relationship.get("score", 0)), -18)
	assert_eq(str(relationship.get("last_event", "")), "player_wins_important_auction_against_npc")
	assert_eq((updated_npc.get("relationship_event_memory", []) as Array).size(), 1)

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
	GameState.autosave_enabled = original_autosave

func test_npc_monthly_income_preserves_npcs_without_income():
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.npcs = [Participant.create_npc("npc_zero_income", "NPC Sem Renda", 100000.0, "conservador")]

	GameState._process_npc_monthly_income()
	assert_true(GameState.npcs.size() == 1)
	assert_true(str(GameState.npcs[0].get("id", "")) == "npc_zero_income")

	GameState.npcs = original_npcs

func test_npc_six_month_cycle_auctions_builds_and_receives_income():
	var original_day: int = GameState.current_day
	var original_month: int = GameState.current_month
	var original_year: int = GameState.current_year
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_regional_population := GameState.regional_population.duplicate(true)

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(250000.0, 0.0, 250000.0)
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.regional_population = {}
	GameState.npcs = [Participant.create_npc("npc_001", "Antônio Valença", 250000.0, "imobiliario_patrimonialista")]
	GameState.ensure_map_lots_initialized()

	var month_events: Array = []
	var auction_action_count: int = 0
	var construction_action_count: int = 0
	var finalized_auction_count: int = 0
	var completed_construction_count: int = 0

	for _day_index in range(180):
		var result: Dictionary = GameState.advance_day()
		finalized_auction_count += result.get("finalized_auctions", []).size()
		completed_construction_count += result.get("completed_constructions", []).size()
		if bool(result.get("month_changed", false)):
			month_events.append(result)
			for action in result.get("npc_actions", []):
				if str(action.get("action", "")) == "started_public_land_auction":
					auction_action_count += 1
				if str(action.get("action", "")) == "started_construction":
					construction_action_count += 1

	var npc: Dictionary = GameState.get_npc_participants_snapshot()[0]
	var built_lots: Array = []
	for lot in GameState.get_map_lots_snapshot().values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("owner_id", "")) == "npc_001" and not str(lot.get("building_type", "")).is_empty():
			built_lots.append(lot)

	assert_true(month_events.size() == 6)
	assert_true(auction_action_count >= 1)
	assert_true(finalized_auction_count >= 1)
	assert_true(construction_action_count >= 1)
	assert_true(completed_construction_count >= 1)
	assert_true(built_lots.size() >= 1)
	assert_true(float(npc.get("gross_monthly_revenue", 0.0)) > 0.0)
	assert_true(float(npc.get("monthly_income", 0.0)) > 0.0)
	assert_true(float(npc.get("net_worth", 0.0)) > 0.0)

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
	GameState.regional_population = original_regional_population

func test_purchase_and_building_accounting_rules():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var lot_price := float(GameState.get_lot_state(lot_id).get("price"))
	var casa_simples := GameState.get_building_data("casa_simples")
	var construction_cost := float(casa_simples.get("cost"))

	assert_true(GameState.can_afford(lot_price))
	var purchase_result := GameState.purchase_lot(lot_id)
	assert_true(bool(purchase_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("status") == "owned")
	assert_true(GameState.get_lot_state(lot_id).get("owner_id") == "player")

	assert_true(GameState.can_afford(construction_cost))
	var construction_result := GameState.construct_on_lot(lot_id, "casa_simples")
	assert_true(bool(construction_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("building_type") == "casa_simples")

	assert_true(GameState.player_cash == float(original_player.get("cash")) - lot_price - construction_cost)
	assert_true(GameState.player_net_worth == Participant.calculate_net_worth(GameState.player))
	assert_true(Participant.calculate_asset_value(GameState.player) >= GameState.get_private_sale_asking_price(lot_id))
	assert_true(GameState.player_monthly_income > float(original_player.get("monthly_income")))

	GameState.player = original_player
	GameState.map_lots = original_map_lots

func test_kitnet_private_sale_value_is_property_tax_base():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var building := GameState.get_building_data("kitnet_2_andares")
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert_true(bool(GameState.construct_on_lot(lot_id, "kitnet_2_andares").get("ok")))

	var built_lot := GameState.get_lot_state(lot_id)
	var sale_market_value := float(built_lot.get("sale_market_value", 0.0))
	var asking_price := GameState.get_private_sale_asking_price(lot_id)
	var built_monthly_property_tax := float(built_lot.get("monthly_property_tax", 0.0))
	var expected_built_property_tax: float = sale_market_value * 0.006 / 12.0
	assert_true(abs(sale_market_value - asking_price) < 0.01)
	assert_true(sale_market_value < float(building.get("market_value", 0.0)))
	assert_true(abs(built_monthly_property_tax - expected_built_property_tax) < 0.01)

	GameState.recalculate_asset_revenues_from_regional_demand("teste_iptu_valor_venda_privada")
	var monthly_recalculated_lot := GameState.get_lot_state(lot_id)
	assert_true(abs(float(monthly_recalculated_lot.get("monthly_property_tax", 0.0)) - built_monthly_property_tax) < 0.01, "IPTU deve ficar fixo durante o ano fiscal")

	GameState.recalculate_asset_revenues_from_regional_demand("teste_reavaliacao_anual_iptu", true, false)
	var valued_lot := GameState.get_lot_state(lot_id)
	var valued_sale_market_value := float(valued_lot.get("sale_market_value", 0.0))
	var monthly_property_tax := float(valued_lot.get("monthly_property_tax", 0.0))
	var expected_property_tax: float = valued_sale_market_value * 0.006 / 12.0
	assert_true(abs(valued_sale_market_value - GameState.get_private_sale_asking_price(lot_id)) < 0.01)
	assert_true(abs(float(valued_lot.get("taxable_market_value", 0.0)) - valued_sale_market_value) < 0.01)
	assert_true(abs(monthly_property_tax - expected_property_tax) < 0.01)
	assert_eq(int(valued_lot.get("property_tax_year", 0)), GameState.current_year)
	assert_true(abs(float(valued_lot.get("annual_property_tax_amount", 0.0)) - (monthly_property_tax * 12.0)) < 0.01)
	assert_true(monthly_property_tax < float(building.get("monthly_property_tax", 0.0)), "IPTU da kitnet deve seguir valor de venda privada, nao market_value inflado do catalogo")

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_terrain_processor_purchase_and_start_construction_state():
	var participant := Participant.create_player(250000.0, 0.0, 250000.0)
	var lot := {
		"lot_id": "Lot_TERRAIN",
		"status": "available",
		"price": 50000.0,
		"owner_id": "",
		"visual_state": "terreno_vazio",
		"neighborhood_id": "bairro_teste",
		"location_class": "B",
		"regional_vocation": "residencial",
		"lot_type_id": "lot_small",
		"upt_capacity": 2,
		"upt_occupied": 0
	}
	var purchase := TerrainProcessor.purchase_lot(lot, participant, "player", "Ano 1, Mês 1, Dia 1")
	assert_true(bool(purchase.get("ok")))
	assert_true(str(purchase.get("lot", {}).get("status", "")) == "owned")
	assert_true(str(purchase.get("lot", {}).get("owner_id", "")) == "player")
	assert_true(float(purchase.get("participant", {}).get("cash", 0.0)) == 200000.0)

	var building := GameState.get_building_data("casa_simples")
	var construction := TerrainProcessor.start_construction_on_lot(
		purchase.get("lot", {}),
		building,
		"casa_simples",
		purchase.get("participant", {}),
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(construction.get("ok")))
	assert_true(str(construction.get("lot", {}).get("status", "")) == "under_construction")
	assert_true(str(construction.get("lot", {}).get("planned_building_type", "")) == "casa_simples")
	assert_true(int(construction.get("construction_days", 0)) > 0)

func test_terrain_processor_groups_owned_lots_for_larger_construction():
	var participant := Participant.create_player(300000.0, 0.0, 300000.0)
	var map_lots := {
		"Lot_GROUP_00": {
			"lot_id": "Lot_GROUP_00",
			"grid_x": 0,
			"grid_z": 0,
			"status": "owned",
			"price": 30000.0,
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"neighborhood_id": "nova_esperanca",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		},
		"Lot_GROUP_01": {
			"lot_id": "Lot_GROUP_01",
			"grid_x": 1,
			"grid_z": 0,
			"status": "owned",
			"price": 31000.0,
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"neighborhood_id": "nova_esperanca",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		},
		"Lot_GROUP_02": {
			"lot_id": "Lot_GROUP_02",
			"grid_x": 2,
			"grid_z": 0,
			"status": "owned",
			"price": 32000.0,
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"neighborhood_id": "nova_esperanca",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		}
	}
	var building: Dictionary = GameState.get_building_data("casa_media")
	var preview: Dictionary = TerrainProcessor.get_building_lot_group(
		map_lots["Lot_GROUP_00"],
		map_lots,
		building,
		"player"
	)
	assert_true(bool(preview.get("ok")))
	assert_eq(int(preview.get("required_upt", 0)), 2)
	assert_eq(int(preview.get("total_upt", 0)), 2)
	assert_eq((preview.get("lot_ids", []) as Array).size(), 2)

	var construction: Dictionary = TerrainProcessor.start_construction_on_lot_group(
		map_lots["Lot_GROUP_00"],
		map_lots,
		building,
		"casa_media",
		participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(construction.get("ok")))
	var updated_lots: Dictionary = construction.get("updated_lots", {})
	assert_eq(updated_lots.size(), 2)
	assert_eq(str(updated_lots["Lot_GROUP_00"].get("status", "")), "under_construction")
	assert_eq(str(updated_lots["Lot_GROUP_00"].get("planned_building_type", "")), "casa_media")
	assert_eq(int(updated_lots["Lot_GROUP_00"].get("combined_upt_capacity", 0)), 2)
	assert_eq(int(updated_lots["Lot_GROUP_00"].get("building_upt_occupied", 0)), 2)
	assert_eq(str(updated_lots["Lot_GROUP_01"].get("reserved_by_lot_id", "")), "Lot_GROUP_00")
	assert_eq(str(updated_lots["Lot_GROUP_01"].get("visual_state", "")), "area_anexada")
	assert_false(TerrainProcessor.get_building_lot_group(updated_lots["Lot_GROUP_01"], updated_lots, building, "player").get("ok"))
	assert_eq(float(construction.get("participant", {}).get("cash", 0.0)), 300000.0 - float(building.get("cost", 0.0)))

	var apartment: Dictionary = GameState.get_building_data("apartamento_medio")
	var apartment_preview: Dictionary = TerrainProcessor.get_building_lot_group(
		map_lots["Lot_GROUP_00"],
		map_lots,
		apartment,
		"player"
	)
	assert_false(bool(apartment_preview.get("ok")))
	assert_true(str(apartment_preview.get("reason", "")).contains("Lote Pequeno"))

	var mercado_lots := {}
	for coords in [[0, 0], [1, 0], [0, 1], [1, 1], [2, 0]]:
		var x: int = coords[0]
		var z: int = coords[1]
		var lot_id := "Lot_MARKET_%02d_%02d" % [x, z]
		mercado_lots[lot_id] = {
			"lot_id": lot_id,
			"grid_x": x,
			"grid_z": z,
			"status": "owned",
			"price": 32000.0,
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"neighborhood_id": "nova_esperanca",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		}
	var mercado: Dictionary = GameState.get_building_data("mercado_bairro")
	var mercado_preview: Dictionary = TerrainProcessor.get_building_lot_group(
		mercado_lots["Lot_MARKET_00_00"],
		mercado_lots,
		mercado,
		"player"
	)
	assert_true(bool(mercado_preview.get("ok")))
	assert_eq(int(mercado_preview.get("required_upt", 0)), 4)
	assert_eq(int(mercado_preview.get("total_upt", 0)), 4)
	assert_eq((mercado_preview.get("lot_ids", []) as Array).size(), 4)
	assert_false((mercado_preview.get("lot_ids", []) as Array).has("Lot_MARKET_02_00"), "Anexação não deve atravessar rua local entre quadras")

func test_terrain_processor_demolishes_building_and_releases_linked_lots():
	var building: Dictionary = GameState.get_building_data("casa_media")
	var participant := Participant.create_player(300000.0, 0.0, 300000.0)
	var asset := {
		"id": "Lot_DEMOLISH_00_casa_media",
		"type": "building",
		"landplot_id": "Lot_DEMOLISH_00",
		"market_value": float(building.get("market_value", 0.0)),
		"monthly_revenue": float(building.get("monthly_revenue", 0.0)),
		"monthly_cost": float(building.get("monthly_cost", 0.0)),
		"monthly_income": float(building.get("monthly_income", 0.0))
	}
	participant = Participant.add_asset(participant, asset)
	var map_lots := {
		"Lot_DEMOLISH_00": {
			"lot_id": "Lot_DEMOLISH_00",
			"status": "owned",
			"owner_id": "player",
			"building_type": "casa_media",
			"visual_state": "ativo_concluido",
			"building_cost": float(building.get("cost", 0.0)),
			"building_market_value": float(building.get("market_value", 0.0)),
			"monthly_revenue": float(building.get("monthly_revenue", 0.0)),
			"monthly_cost": float(building.get("monthly_cost", 0.0)),
			"monthly_income": float(building.get("monthly_income", 0.0)),
			"upt_capacity": 1,
			"upt_occupied": 1,
			"building_upt_occupied": 2,
			"combined_upt_capacity": 2,
			"linked_lot_ids": ["Lot_DEMOLISH_00", "Lot_DEMOLISH_01"]
		},
		"Lot_DEMOLISH_01": {
			"lot_id": "Lot_DEMOLISH_01",
			"status": "owned",
			"owner_id": "player",
			"visual_state": "area_anexada_concluida",
			"reserved_by_lot_id": "Lot_DEMOLISH_00",
			"reserved_for_building_type": "casa_media",
			"upt_capacity": 1,
			"upt_occupied": 1
		}
	}

	var demolition: Dictionary = TerrainProcessor.demolish_building_group(
		map_lots["Lot_DEMOLISH_00"],
		map_lots,
		participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(demolition.get("ok")))
	var updated_lots: Dictionary = demolition.get("updated_lots", {})
	assert_eq(str(updated_lots["Lot_DEMOLISH_00"].get("building_type", "")), "")
	assert_eq(str(updated_lots["Lot_DEMOLISH_00"].get("visual_state", "")), "terreno_vazio")
	assert_eq(int(updated_lots["Lot_DEMOLISH_00"].get("upt_occupied", -1)), 0)
	assert_eq(str(updated_lots["Lot_DEMOLISH_01"].get("reserved_by_lot_id", "")), "")
	assert_eq(str(updated_lots["Lot_DEMOLISH_01"].get("visual_state", "")), "terreno_vazio")
	assert_eq((demolition.get("participant", {}).get("assets", []) as Array).size(), 0)
	assert_true(float(demolition.get("cost", 0.0)) > 0.0)

func test_terrain_processor_reforms_simple_house_into_medium_house_with_annexed_lot():
	var simple: Dictionary = GameState.get_building_data("casa_simples")
	var medium: Dictionary = GameState.get_building_data("casa_media")
	var participant := Participant.create_player(300000.0, 0.0, 300000.0)
	participant = Participant.add_asset(participant, {
		"id": "Lot_REFORM_00_casa_simples",
		"type": "building",
		"landplot_id": "Lot_REFORM_00",
		"market_value": float(simple.get("market_value", 0.0)),
		"monthly_income": float(simple.get("monthly_income", 0.0))
	})
	var map_lots := {
		"Lot_REFORM_00": {
			"lot_id": "Lot_REFORM_00",
			"grid_x": 0,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"building_type": "casa_simples",
			"visual_state": "ativo_concluido",
			"building_cost": float(simple.get("cost", 0.0)),
			"building_market_value": float(simple.get("market_value", 0.0)),
			"monthly_revenue": float(simple.get("monthly_revenue", 0.0)),
			"monthly_cost": float(simple.get("monthly_cost", 0.0)),
			"monthly_income": float(simple.get("monthly_income", 0.0)),
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 1
		},
		"Lot_REFORM_01": {
			"lot_id": "Lot_REFORM_01",
			"grid_x": 1,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"building_type": "",
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		}
	}

	var preview: Dictionary = TerrainProcessor.get_reform_lot_group_preview(
		map_lots["Lot_REFORM_00"],
		map_lots,
		medium,
		"casa_media",
		"player"
	)
	assert_true(bool(preview.get("ok")))
	assert_eq((preview.get("lot_ids", []) as Array).size(), 2)

	var reform: Dictionary = TerrainProcessor.reform_building_group(
		map_lots["Lot_REFORM_00"],
		map_lots,
		medium,
		"casa_media",
		participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(reform.get("ok")))
	var updated_lots: Dictionary = reform.get("updated_lots", {})
	assert_eq(str(updated_lots["Lot_REFORM_00"].get("status", "")), "under_construction")
	assert_eq(str(updated_lots["Lot_REFORM_00"].get("building_type", "")), "")
	assert_eq(str(updated_lots["Lot_REFORM_00"].get("planned_building_type", "")), "casa_media")
	assert_eq(str(updated_lots["Lot_REFORM_00"].get("previous_building_type", "")), "casa_simples")
	assert_eq(str(updated_lots["Lot_REFORM_01"].get("reserved_by_lot_id", "")), "Lot_REFORM_00")
	assert_eq(int(updated_lots["Lot_REFORM_00"].get("combined_upt_capacity", 0)), 2)
	assert_eq(int(updated_lots["Lot_REFORM_00"].get("building_upt_occupied", 0)), 2)
	assert_eq((reform.get("participant", {}).get("assets", []) as Array).size(), 0)
	assert_true(float(reform.get("cost", 0.0)) < float(medium.get("cost", 0.0)))

func test_terrain_processor_reforms_kitnet_vertically_without_annexing_lot():
	var kitnet_1: Dictionary = GameState.get_building_data("kitnet_1_andar")
	var kitnet_2: Dictionary = GameState.get_building_data("kitnet_2_andares")
	var kitnet_3: Dictionary = GameState.get_building_data("kitnet_simples")
	var participant := Participant.create_player(300000.0, 0.0, 300000.0)
	participant = Participant.add_asset(participant, {
		"id": "Lot_KITNET_REFORM_00_kitnet_1_andar",
		"type": "building",
		"landplot_id": "Lot_KITNET_REFORM_00",
		"building_type": "kitnet_1_andar",
		"market_value": float(kitnet_1.get("market_value", 0.0)),
		"monthly_income": float(kitnet_1.get("monthly_income", 0.0))
	})
	var map_lots := {
		"Lot_KITNET_REFORM_00": {
			"lot_id": "Lot_KITNET_REFORM_00",
			"grid_x": 0,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"building_type": "kitnet_1_andar",
			"visual_state": "ativo_concluido",
			"building_cost": float(kitnet_1.get("cost", 0.0)),
			"building_market_value": float(kitnet_1.get("market_value", 0.0)),
			"monthly_revenue": float(kitnet_1.get("monthly_revenue", 0.0)),
			"monthly_cost": float(kitnet_1.get("monthly_cost", 0.0)),
			"monthly_income": float(kitnet_1.get("monthly_income", 0.0)),
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 1
		},
		"Lot_KITNET_REFORM_01": {
			"lot_id": "Lot_KITNET_REFORM_01",
			"grid_x": 1,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"building_type": "",
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		}
	}

	var preview_2: Dictionary = TerrainProcessor.get_reform_lot_group_preview(
		map_lots["Lot_KITNET_REFORM_00"],
		map_lots,
		kitnet_2,
		"kitnet_2_andares",
		"player"
	)
	assert_true(bool(preview_2.get("ok")))
	var preview_2_lot_ids: Array = preview_2.get("lot_ids", [])
	assert_eq(preview_2_lot_ids.size(), 1)
	assert_eq(str(preview_2_lot_ids[0]), "Lot_KITNET_REFORM_00")
	assert_true(bool(preview_2.get("vertical_reform", false)))
	assert_true(abs(TerrainProcessor.get_reform_cost(map_lots["Lot_KITNET_REFORM_00"], kitnet_2) - 50000.0) < 0.01)
	assert_true(abs(TerrainProcessor.get_reform_cost(map_lots["Lot_KITNET_REFORM_00"], kitnet_3) - 100000.0) < 0.01)

	var direct_reform: Dictionary = TerrainProcessor.reform_building_group(
		map_lots["Lot_KITNET_REFORM_00"],
		map_lots,
		kitnet_3,
		"kitnet_simples",
		participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(direct_reform.get("ok")))
	assert_true(abs(float(direct_reform.get("cost", 0.0)) - 100000.0) < 0.01)
	var updated_lots: Dictionary = direct_reform.get("updated_lots", {})
	assert_eq(updated_lots.size(), 1)
	assert_eq(str(updated_lots["Lot_KITNET_REFORM_00"].get("planned_building_type", "")), "kitnet_simples")
	assert_eq(str(updated_lots["Lot_KITNET_REFORM_00"].get("previous_building_type", "")), "kitnet_1_andar")
	var linked_lot_ids: Array = updated_lots["Lot_KITNET_REFORM_00"].get("linked_lot_ids", [])
	assert_eq(linked_lot_ids.size(), 1)
	assert_eq(str(linked_lot_ids[0]), "Lot_KITNET_REFORM_00")
	assert_eq(int(updated_lots["Lot_KITNET_REFORM_00"].get("combined_upt_capacity", 0)), 1)
	assert_eq(str(map_lots["Lot_KITNET_REFORM_01"].get("reserved_by_lot_id", "")), "")

func test_terrain_processor_reforms_condo_vertically_on_same_two_lots():
	var condo_4: Dictionary = GameState.get_building_data("condominio_4_andares")
	var condo_8: Dictionary = GameState.get_building_data("condominio_8_andares")
	var condo_10: Dictionary = GameState.get_building_data("condominio_10_andares")
	var participant := Participant.create_player(5000000.0, 0.0, 5000000.0)
	participant = Participant.add_asset(participant, {
		"id": "Lot_CONDO_REFORM_00_condominio_4_andares",
		"type": "building",
		"landplot_id": "Lot_CONDO_REFORM_00",
		"building_type": "condominio_4_andares",
		"market_value": float(condo_4.get("market_value", 0.0)),
		"monthly_income": float(condo_4.get("monthly_income", 0.0))
	})
	var map_lots := {
		"Lot_CONDO_REFORM_00": {
			"lot_id": "Lot_CONDO_REFORM_00",
			"grid_x": 0,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"building_type": "condominio_4_andares",
			"visual_state": "ativo_concluido",
			"building_cost": float(condo_4.get("cost", 0.0)),
			"building_market_value": float(condo_4.get("market_value", 0.0)),
			"monthly_revenue": float(condo_4.get("monthly_revenue", 0.0)),
			"monthly_cost": float(condo_4.get("monthly_cost", 0.0)),
			"monthly_income": float(condo_4.get("monthly_income", 0.0)),
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 1,
			"combined_upt_capacity": 2,
			"building_upt_occupied": 2,
			"linked_lot_ids": ["Lot_CONDO_REFORM_00", "Lot_CONDO_REFORM_01"]
		},
		"Lot_CONDO_REFORM_01": {
			"lot_id": "Lot_CONDO_REFORM_01",
			"grid_x": 1,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"visual_state": "area_anexada_concluida",
			"building_type": "",
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 1,
			"reserved_by_lot_id": "Lot_CONDO_REFORM_00",
			"reserved_for_building_type": "condominio_4_andares"
		},
		"Lot_CONDO_REFORM_02": {
			"lot_id": "Lot_CONDO_REFORM_02",
			"grid_x": 2,
			"grid_z": 0,
			"status": "owned",
			"owner_id": "player",
			"visual_state": "terreno_vazio",
			"building_type": "",
			"neighborhood_id": "nova_esperanca",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 0
		}
	}

	var preview_8: Dictionary = TerrainProcessor.get_reform_lot_group_preview(
		map_lots["Lot_CONDO_REFORM_00"],
		map_lots,
		condo_8,
		"condominio_8_andares",
		"player"
	)
	assert_true(bool(preview_8.get("ok")))
	var preview_lot_ids: Array = preview_8.get("lot_ids", [])
	assert_eq(preview_lot_ids.size(), 2)
	assert_eq(str(preview_lot_ids[0]), "Lot_CONDO_REFORM_00")
	assert_eq(str(preview_lot_ids[1]), "Lot_CONDO_REFORM_01")
	assert_true(bool(preview_8.get("vertical_reform", false)))
	assert_true(abs(TerrainProcessor.get_reform_cost(map_lots["Lot_CONDO_REFORM_00"], condo_8) - 960000.0) < 0.01)
	assert_true(abs(TerrainProcessor.get_reform_cost(map_lots["Lot_CONDO_REFORM_00"], condo_10) - 1440000.0) < 0.01)

	var direct_reform: Dictionary = TerrainProcessor.reform_building_group(
		map_lots["Lot_CONDO_REFORM_00"],
		map_lots,
		condo_10,
		"condominio_10_andares",
		participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(direct_reform.get("ok")))
	var updated_lots: Dictionary = direct_reform.get("updated_lots", {})
	assert_eq(updated_lots.size(), 2)
	assert_eq(str(updated_lots["Lot_CONDO_REFORM_00"].get("planned_building_type", "")), "condominio_10_andares")
	assert_eq(str(updated_lots["Lot_CONDO_REFORM_00"].get("previous_building_type", "")), "condominio_4_andares")
	assert_eq(str(updated_lots["Lot_CONDO_REFORM_01"].get("reserved_by_lot_id", "")), "Lot_CONDO_REFORM_00")
	assert_false(updated_lots.has("Lot_CONDO_REFORM_02"))

func test_terrain_processor_fast_tracks_active_construction():
	var participant := Participant.create_player(300000.0, 0.0, 300000.0)
	var lot := {
		"lot_id": "Lot_FAST",
		"status": "owned",
		"price": 30000.0,
		"owner_id": "player",
		"visual_state": "terreno_vazio",
		"neighborhood_id": "nova_esperanca",
		"location_class": "D",
		"regional_vocation": "residencial_inicial",
		"lot_type_id": "lot_micro",
		"upt_capacity": 1,
		"upt_occupied": 0
	}
	var building: Dictionary = GameState.get_building_data("casa_simples")
	var construction: Dictionary = TerrainProcessor.start_construction_on_lot(
		lot,
		building,
		"casa_simples",
		participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(construction.get("ok")))

	var started_lot: Dictionary = construction.get("lot", {})
	var started_participant: Dictionary = construction.get("participant", {})
	var quote: Dictionary = TerrainProcessor.get_construction_fast_track_quote(started_lot, building)
	assert_true(bool(quote.get("ok")))
	assert_eq(int(quote.get("remaining_days", 0)), 75)
	assert_eq(int(quote.get("new_remaining_days", 0)), 53)
	assert_eq(int(quote.get("reduced_days", 0)), 22)
	assert_eq(float(quote.get("cost", 0.0)), 15000.0)

	var accelerated: Dictionary = TerrainProcessor.fast_track_construction(
		started_lot,
		building,
		started_participant,
		"player",
		"Ano 1, Mês 1, Dia 1"
	)
	assert_true(bool(accelerated.get("ok")))
	assert_eq(int(accelerated.get("lot", {}).get("construction_days_remaining", 0)), 53)
	assert_eq(int(accelerated.get("lot", {}).get("construction_fast_tracks_used", 0)), 1)
	assert_eq(float(accelerated.get("participant", {}).get("cash", 0.0)), 300000.0 - 60000.0 - 15000.0)
	assert_false(bool(TerrainProcessor.get_construction_fast_track_quote(accelerated.get("lot", {}), building).get("ok")))

func test_npc_decision_can_plan_paid_construction_acceleration():
	var npc := Participant.create_npc("npc_fast", "NPC Fast", 250000.0, "empresarial")
	var building: Dictionary = GameState.get_building_data("casa_simples")
	var map_lots := {
		"Lot_NPC_FAST": {
			"lot_id": "Lot_NPC_FAST",
			"status": "under_construction",
			"owner_id": "npc_fast",
			"planned_building_type": "casa_simples",
			"construction_days_total": 75,
			"construction_days_remaining": 75,
			"construction_fast_tracks_used": 0,
			"building_cost": float(building.get("cost", 0.0)),
			"neighborhood_id": "nova_esperanca",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"lot_type_id": "lot_micro",
			"upt_capacity": 1,
			"upt_occupied": 1
		}
	}
	var plan: Dictionary = NpcDecisionProcessor.find_active_construction_fast_track_plan(
		npc,
		map_lots,
		{"casa_simples": building}
	)
	assert_false(plan.is_empty())
	assert_eq(str(plan.get("lot_id", "")), "Lot_NPC_FAST")
	assert_eq(str(plan.get("building_id", "")), "casa_simples")
	assert_eq(int(plan.get("reduced_days", 0)), 22)

func test_daily_construction_progress_emits_updated_lot_state():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var lot_id := "Lot_PROGRESS_00"
	var building: Dictionary = GameState.get_building_data("casa_media")

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.player = Participant.create_player(250000.0, 0.0, 250000.0)
	GameState.map_lots = {
		lot_id: {
			"lot_id": lot_id,
			"status": "under_construction",
			"owner_id": "player",
			"planned_building_type": "casa_media",
			"building_type": "",
			"construction_days_total": 120,
			"construction_days_remaining": 120,
			"building_cost": float(building.get("cost", 0.0)),
			"neighborhood_id": "nova_esperanca",
			"neighborhood_name": "Nova Esperanca",
			"location_class": "D",
			"regional_vocation": "residencial_inicial",
			"lot_type_id": "lot_micro",
			"upt_capacity": 2,
			"upt_occupied": 2
		}
	}
	GameState.auctions = {}
	EventBus.clear_event_history()

	var result: Dictionary = GameState.advance_day()
	var updated_lot: Dictionary = GameState.get_lot_state(lot_id)
	assert_eq(int(updated_lot.get("construction_days_remaining", 0)), 119)
	assert_eq(result.get("completed_constructions", []).size(), 0)

	var progress_event: Dictionary = {}
	for event in EventBus.get_event_history():
		if str(event.get("name", "")) == "construction_progress_updated":
			progress_event = event
	assert_false(progress_event.is_empty())
	var event_data: Dictionary = progress_event.get("data", {})
	var event_lots: Dictionary = event_data.get("updated_lots", {})
	assert_true(event_lots.has(lot_id))
	assert_eq(int(event_lots[lot_id].get("construction_days_remaining", 0)), 119)

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	EventBus.clear_event_history()

func test_public_land_auction_lifecycle():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = []
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var lot_price := float(GameState.get_lot_state(lot_id).get("price"))
	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("status") == "in_auction")

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var minimum_bid := float(auction_result.get("auction", {}).get("minimum_bid", 0.0))
	assert_true(not auction_id.is_empty())
	assert_true(minimum_bid < lot_price, "Lance inicial deve ser abaixo do valor cheio do terreno")
	assert_true(not GameState.place_auction_bid(auction_id, "player", minimum_bid - 1.0).get("ok"))
	assert_true(not GameState.place_auction_bid(auction_id, "player", minimum_bid - 0.5).get("ok"))

	var bid_result := GameState.place_auction_bid(auction_id, "player", minimum_bid)
	assert_true(bool(bid_result.get("ok")))
	assert_true(GameState.get_auction_state(auction_id).get("highest_bidder_id") == "player")
	assert_false(bool(GameState.finalize_auction(auction_id).get("ok")), "Leilao nao deve finalizar antes do prazo")

	var day_one := GameState.advance_day()
	assert_true(day_one.get("finalized_auctions", []).size() == 1)
	assert_true(GameState.get_lot_state(lot_id).get("status") == "owned")
	assert_true(GameState.get_lot_state(lot_id).get("owner_id") == "player")
	assert_true(GameState.player_cash == float(original_player.get("cash")) - minimum_bid)

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

func test_auction_processor_public_land_state_transitions():
	var lot := {
		"lot_id": "Lot_TEST",
		"status": "available",
		"price": 1000.0,
		"location_class": "S",
		"visual_state": "terreno_vazio"
	}
	var start := AuctionProcessor.start_public_land_auction({}, lot, "Lot_TEST", "player", "Ano 1, Mês 1, Dia 1")
	assert_true(bool(start.get("ok")))
	assert_true(str(start.get("lot", {}).get("status", "")) == "in_auction")

	var auctions: Dictionary = start.get("auctions", {})
	var auction_id := str(start.get("auction", {}).get("id", ""))
	assert_true(not auction_id.is_empty())
	assert_true(int(start.get("auction", {}).get("duration_days", 0)) == 1)
	assert_true(float(start.get("auction", {}).get("minimum_bid", 0.0)) == 700.0)

	var low_bid := AuctionProcessor.place_bid(auctions, auction_id, "player", 699.0, "Ano 1, Mês 1, Dia 1")
	assert_true(not bool(low_bid.get("ok")))

	var bid := AuctionProcessor.place_bid(auctions, auction_id, "player", 700.0, "Ano 1, Mês 1, Dia 1")
	assert_true(bool(bid.get("ok")))
	auctions = bid.get("auctions", auctions)
	assert_true(AuctionProcessor.get_active_purchase_auction_count(auctions, "player") == 1)

	var close := AuctionProcessor.finalize_with_winner(auctions, auction_id, start.get("lot", {}), "player")
	assert_true(bool(close.get("ok")))
	assert_true(str(close.get("auction", {}).get("status", "")) == "closed")
	assert_true(str(close.get("lot", {}).get("owner_id", "")) == "player")

func test_private_sale_accepts_bid_only_inside_one_day_deadline():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.npcs = [Participant.create_npc("npc_test_sale_buyer", "NPC Comprador", 300000.0)]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var purchase_result := GameState.purchase_lot(lot_id)
	assert_true(bool(purchase_result.get("ok")))

	var sale_result := GameState.start_private_sale_auction(lot_id, "player", 100000.0)
	assert_true(bool(sale_result.get("ok")))
	assert_eq(str(GameState.get_lot_state(lot_id).get("status", "")), "in_auction")
	var auction_id := str(sale_result.get("auction", {}).get("id", ""))
	assert_false(bool(GameState.place_auction_bid(auction_id, "player", 100000.0).get("ok")), "Vendedor nao deve dar lance no proprio ativo")

	var bid_result := GameState.place_auction_bid(auction_id, "npc_test_sale_buyer", 80000.0)
	assert_true(bool(bid_result.get("ok")))

	var accept_result := GameState.accept_private_sale_auction(auction_id)
	assert_true(bool(accept_result.get("ok")))
	assert_eq(str(GameState.get_auction_state(auction_id).get("status", "")), "closed")
	assert_eq(str(GameState.get_lot_state(lot_id).get("owner_id", "")), "npc_test_sale_buyer")
	assert_true(float(GameState.player.get("cash", 0.0)) > 500000.0)
	assert_true(GameState._get_npc_by_id("npc_test_sale_buyer").get("assets", []).size() >= 1)

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_private_sale_expires_after_one_day_without_seller_acceptance():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.npcs = [Participant.create_npc("npc_test_sale_buyer", "NPC Comprador", 300000.0)]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	var sale_result := GameState.start_private_sale_auction(lot_id, "player", 100000.0)
	assert_true(bool(sale_result.get("ok")))
	var auction_id := str(sale_result.get("auction", {}).get("id", ""))
	assert_eq(int(sale_result.get("auction", {}).get("duration_days", 0)), 1)
	assert_true(bool(GameState.place_auction_bid(auction_id, "npc_test_sale_buyer", 80000.0).get("ok")))

	var day_result := GameState.advance_day()
	assert_true(day_result.get("finalized_auctions", []).size() >= 1)
	assert_eq(str(GameState.get_auction_state(auction_id).get("status", "")), "expired")
	assert_eq(str(GameState.get_lot_state(lot_id).get("owner_id", "")), "player")
	assert_false(bool(GameState.accept_private_sale_auction(auction_id).get("ok")), "Venda expirada nao pode ser aceita depois do prazo")
	assert_true(GameState._get_npc_by_id("npc_test_sale_buyer").get("assets", []).is_empty())

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_npc_private_sale_accepts_player_bid():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.npcs = [Participant.create_npc("npc_test_seller", "NPC Vendedor", 300000.0)]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_01"
	var npc_purchase := GameState.purchase_lot(lot_id, "npc_test_seller")
	assert_true(bool(npc_purchase.get("ok")))
	var sale_result := GameState.start_private_sale_auction(lot_id, "npc_test_seller", 90000.0)
	assert_true(bool(sale_result.get("ok")))

	var auction_id := str(sale_result.get("auction", {}).get("id", ""))
	var bid_result := GameState.place_auction_bid(auction_id, "player", 72000.0)
	assert_true(bool(bid_result.get("ok")))
	assert_false(bool(GameState.place_auction_bid(auction_id, "npc_test_seller", 90000.0).get("ok")), "NPC vendedor nao deve inflar o proprio leilao")

	var accept_result := GameState.accept_private_sale_auction(auction_id, "npc_test_seller")
	assert_true(bool(accept_result.get("ok")))
	assert_eq(str(GameState.get_lot_state(lot_id).get("owner_id", "")), "player")
	assert_true(float(GameState.player.get("cash", 0.0)) < 500000.0)

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_npc_can_bid_on_player_private_sale_when_opportunity_is_good():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.npcs = [
		Participant.create_npc("npc_private_buyer", "NPC Comprador", 300000.0, "imobiliario_patrimonialista"),
		Participant.create_npc("npc_private_competitor", "NPC Concorrente", 260000.0, "agressivo_leiloes")
	]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_02"
	assert_true(bool(GameState.purchase_lot(lot_id).get("ok")))
	var lot_price := float(GameState.get_lot_state(lot_id).get("price", 0.0))
	var sale_result := GameState.start_private_sale_auction(lot_id, "player", lot_price * 1.05)
	assert_true(bool(sale_result.get("ok")))

	var auction_id := str(sale_result.get("auction", {}).get("id", ""))
	var npc_result := GameState.process_npc_auction_bids(auction_id, 2)
	assert_true(bool(npc_result.get("ok")))
	assert_true(npc_result.get("bids", []).size() > 0)
	assert_false(str(GameState.get_auction_state(auction_id).get("highest_bidder_id", "")) == "player")

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_npc_simple_action_can_start_private_sale_when_cash_is_low():
	var original_player := GameState.player.duplicate(true)
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.player = Participant.create_player(500000.0, 0.0, 500000.0)
	GameState.npcs = [Participant.create_npc("npc_test_low_cash_seller", "NPC Sem Caixa", 120000.0)]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_02"
	assert_true(bool(GameState.purchase_lot(lot_id, "npc_test_low_cash_seller").get("ok")))
	var npc: Dictionary = GameState.npcs[0].duplicate(true)
	npc["cash"] = 5000.0
	GameState.npcs[0] = Participant.refresh_financials(npc)

	var actions: Array = GameState.process_npc_simple_actions(1)
	assert_eq(actions.size(), 1)
	assert_eq(str(actions[0].get("action", "")), "started_private_sale")
	var auction_id: String = str(actions[0].get("auction_id", ""))
	assert_eq(str(GameState.get_auction_state(auction_id).get("type", "")), "private_sale")
	assert_eq(str(GameState.get_auction_state(auction_id).get("seller_id", "")), "npc_test_low_cash_seller")
	assert_eq(str(GameState.get_lot_state(lot_id).get("status", "")), "in_auction")

	GameState.player = original_player
	GameState.npcs = original_npcs
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_npcs_can_cover_public_land_auction_bid():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = [Participant.create_npc("npc_001", "Antônio Valença", 250000.0, "imobiliario_patrimonialista")]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var npc_result := GameState.process_npc_auction_bids(auction_id, 2)
	assert_true(bool(npc_result.get("ok")))
	assert_true(npc_result.get("bids", []).size() > 0)
	assert_true(str(GameState.get_auction_state(auction_id).get("highest_bidder_id", "")).begins_with("npc_"))

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

func test_npc_rivalry_prioritizes_covering_player_auction_bid():
	var partner := Participant.create_npc("npc_partner", "NPC Parceiro", 250000.0, "agressivo_leiloes")
	partner["relationship_with_player"] = {"score": 80}
	var rival := Participant.create_npc("npc_rival", "NPC Rival", 250000.0, "agressivo_leiloes")
	rival["relationship_with_player"] = {"score": -80}
	var auction := {
		"id": "auction_relationship_test",
		"type": "public_land",
		"status": "active",
		"highest_bidder_id": "player",
		"current_bid": 70000.0,
		"minimum_bid": 70000.0,
		"minimum_increment": 1000.0
	}
	var lot := {
		"lot_id": "Lot_REL",
		"price": 100000.0,
		"market_value": 100000.0,
		"location_class": "B",
		"regional_vocation": "residencial_inicial"
	}

	var bid_plan := NpcDecisionProcessor.select_auction_bid_candidate(
		[partner, rival],
		auction,
		lot,
		{},
		{}
	)

	assert_eq(str(bid_plan.get("participant_id", "")), "npc_rival", "Rival declarado deve priorizar disputa direta contra lance do jogador")
	assert_true(float(bid_plan.get("score", 0.0)) > 0.0)

func test_npc_partnership_reduces_direct_bid_pressure_against_player():
	var neutral := Participant.create_npc("npc_neutral", "NPC Neutro", 250000.0, "agressivo_leiloes")
	var partner := Participant.create_npc("npc_partner", "NPC Parceiro", 250000.0, "agressivo_leiloes")
	partner["relationship_with_player"] = {"score": 80}
	var auction := {
		"id": "auction_relationship_pressure_test",
		"type": "public_land",
		"status": "active",
		"highest_bidder_id": "player",
		"current_bid": 70000.0,
		"minimum_bid": 70000.0,
		"minimum_increment": 1000.0
	}
	var lot := {
		"lot_id": "Lot_REL_PRESSURE",
		"price": 100000.0,
		"market_value": 100000.0,
		"location_class": "B",
		"regional_vocation": "residencial_inicial"
	}

	var neutral_plan := NpcDecisionProcessor.select_auction_bid_candidate(
		[neutral],
		auction,
		lot,
		{},
		{}
	)
	var partner_plan := NpcDecisionProcessor.select_auction_bid_candidate(
		[partner],
		auction,
		lot,
		{},
		{}
	)

	assert_true(float(neutral_plan.get("amount", 0.0)) > float(partner_plan.get("amount", 0.0)), "Parceiro deve cobrir com menos agressividade contra o jogador")
	assert_true(float(partner_plan.get("amount", 0.0)) >= 71000.0, "Parceria nao pode burlar incremento minimo do leilao")

func test_npcs_do_not_auto_cover_player_bid_at_deadline():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	var original_autosave := GameState.autosave_enabled

	GameState.autosave_enabled = false
	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = [Participant.create_npc("npc_001", "Antonio Valenca", 250000.0, "imobiliario_patrimonialista")]
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var minimum_bid := float(auction_result.get("auction", {}).get("minimum_bid", 0.0))
	assert_true(bool(GameState.place_auction_bid(auction_id, "player", minimum_bid).get("ok")))
	assert_eq(str(GameState.get_auction_state(auction_id).get("highest_bidder_id", "")), "player")

	var day_one := GameState.advance_day()
	assert_eq(day_one.get("finalized_auctions", []).size(), 1)
	assert_eq(str(GameState.get_auction_state(auction_id).get("winner_id", "")), "player")
	assert_eq(str(GameState.get_lot_state(lot_id).get("owner_id", "")), "player")

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs
	GameState.autosave_enabled = original_autosave

func test_public_land_auction_deadline_closes_without_bids():
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = []
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	assert_true(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 1)

	var day_one := GameState.advance_day()
	assert_true(day_one.get("finalized_auctions", []).size() == 1)
	assert_true(GameState.get_auction_state(auction_id).get("status") == "closed_no_bids")
	assert_true(GameState.get_lot_state(lot_id).get("status") == "available")

	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

func test_public_land_auction_duration_is_one_day_for_all_classes():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()

	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var lot := GameState.get_lot_state(lot_id)
	lot["location_class"] = "S"
	GameState.map_lots[lot_id] = lot.duplicate(true)

	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))

	var auction: Dictionary = auction_result.get("auction", {})
	assert_true(int(auction.get("duration_days")) == 1)
	assert_true(float(auction.get("minimum_increment")) == 1.0)

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_late_auction_bid_keeps_one_day_deadline():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.npcs = []
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var lot_price := float(GameState.get_lot_state(lot_id).get("price"))
	var auction_result := GameState.start_public_land_auction(lot_id)
	var auction_id := str(auction_result.get("auction", {}).get("id", ""))

	var bid_result := GameState.place_auction_bid(auction_id, "player", lot_price)
	assert_true(bool(bid_result.get("ok")))
	assert_true(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 1)

	var day_one := GameState.advance_day()
	assert_true(day_one.get("finalized_auctions", []).size() == 1)
	assert_true(GameState.get_auction_state(auction_id).get("status") == "closed")
	assert_true(GameState.get_lot_state(lot_id).get("owner_id") == "player")

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

func test_concession_auction_requires_eligible_participant_and_finalizes_as_asset():
	var original_player := GameState.player.duplicate(true)
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.auctions = {}
	GameState.player = Participant.refresh_financials({
		"id": "player",
		"name": "Jogador",
		"type": "player",
		"cash": 1000000.0,
		"assets": [],
		"debts": [],
		"level": Participant.LEVEL_SILVER,
		"monthly_income": 600000.0,
		"manual_monthly_revenue": 600000.0,
		"manual_net_worth_adjustment": 0.0,
		"reputation": {"institutional": 40.0, "business": 0.0, "social": 0.0},
		"legal_state": Participant.LEGAL_REGULAR,
		"restrictions": [],
		"financial_ledger": []
	})

	var start_result := GameState.start_concession_auction("energia_urbana")
	assert_true(bool(start_result.get("ok")), "Participante elegivel deve abrir leilao de concessao")
	var auction: Dictionary = start_result.get("auction", {})
	var auction_id := str(auction.get("id", ""))
	assert_eq(str(auction.get("type", "")), "concession")
	assert_eq(int(auction.get("duration_days", 0)), 1)
	assert_eq(str(auction.get("seller_id", "")), "imperio", "Concessao deve iniciar como ativo do Imperio")
	assert_eq(str(auction.get("initial_controller_id", "")), "imperio", "Controlador inicial da concessionaria deve ser o Imperio")
	assert_eq(str(auction.get("current_controller_id", "")), "imperio", "Antes do arremate, controlador atual deve ser o Imperio")
	assert_eq(str(auction.get("listed_ticker", "")), "ENIP3", "Concessao de energia deve estar ligada ao papel inicial da bolsa")

	var bid_result := GameState.place_auction_bid(auction_id, "player", float(auction.get("minimum_bid", 0.0)))
	assert_true(bool(bid_result.get("ok")))
	assert_false(bool(GameState.finalize_auction(auction_id).get("ok")), "Concessao nao deve finalizar antes do prazo")

	GameState.auctions[auction_id]["days_remaining"] = 0
	var final_result := GameState.finalize_auction(auction_id)
	assert_true(bool(final_result.get("ok")))
	assert_eq(str(final_result.get("auction", {}).get("winner_id", "")), "player")
	var assets: Array = GameState.player.get("assets", [])
	assert_eq(assets.size(), 1)
	assert_eq(str(assets[0].get("type", "")), "concession")
	assert_true(float(assets[0].get("monthly_income", 0.0)) > 0.0)
	assert_true((assets[0] as Dictionary).has("service_load"), "Ativo de concessao deve preservar carga do servico")
	assert_true((assets[0] as Dictionary).has("tariff_revenue_estimate"), "Ativo de concessao deve preservar estimativa tarifaria")
	assert_true((assets[0] as Dictionary).has("failure_risk"), "Ativo de concessao deve preservar risco de falha")
	assert_almost_eq(float(assets[0].get("service_load", -1.0)), float(auction.get("service_load", -2.0)), 0.01)
	assert_eq(str(assets[0].get("initial_controller_id", "")), "imperio")
	assert_eq(str(assets[0].get("previous_controller_id", "")), "imperio")
	assert_eq(str(assets[0].get("current_controller_id", "")), "player")
	assert_eq(str(assets[0].get("listed_ticker", "")), "ENIP3")

	GameState.player = original_player
	GameState.auctions = original_auctions

func test_concession_auction_blocks_dirty_or_low_level_participant():
	var original_player := GameState.player.duplicate(true)
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.auctions = {}
	GameState.player = Participant.refresh_financials({
		"id": "player",
		"name": "Jogador",
		"type": "player",
		"cash": 1000000.0,
		"assets": [],
		"debts": [],
		"level": Participant.LEVEL_BRONZE,
		"monthly_income": 100000.0,
		"manual_monthly_revenue": 100000.0,
		"manual_net_worth_adjustment": 0.0,
		"reputation": {"institutional": -50.0, "business": 0.0, "social": 0.0},
		"legal_state": Participant.LEGAL_REGULAR,
		"restrictions": [],
		"financial_ledger": []
	})

	var start_result := GameState.start_concession_auction("energia_urbana")
	assert_false(bool(start_result.get("ok")), "Concessao deve exigir nivel e reputacao institucional")

	GameState.player = original_player
	GameState.auctions = original_auctions

func test_location_vocation_fit_uses_dynamic_regional_vocation():
	var hotel_pequeno := GameState.get_building_data("hotel_pequeno")
	var lot := {
		"lot_id": "Lot_fit_good",
		"neighborhood_id": "praia_forte",
		"location_class": "A",
		"regional_vocation": "residencial_inicial",
		"market_demand": 1.0,
		"tourism_factor": 1.0
	}
	var regional_population := {
		"praia_forte": {
			"base_regional_vocation": "residencial_inicial",
			"dynamic_regional_vocation": "turismo_em_expansao",
			"tourism_demand_index": 3.0,
			"market_demand": 1.0
		}
	}

	var fit := LocationVocationFitProcessor.calculate_fit(lot, hotel_pequeno, regional_population)

	assert_eq(str(fit.get("band", "")), LocationVocationFitProcessor.BAND_GOOD)
	assert_eq(str(fit.get("dynamic_vocation", "")), "turismo_em_expansao")
	assert_true(str(fit.get("reason_label", "")).contains("vocação dinâmica"))
	assert_true(str(fit.get("reason_label", "")).contains("turismo em expansao"))
	assert_true(float(fit.get("revenue_factor", 1.0)) > 1.0)
	assert_true(float(fit.get("risk_factor", 1.0)) < 1.0)

func test_location_vocation_fit_marks_bad_mismatch():
	var hotel_pequeno := GameState.get_building_data("hotel_pequeno")
	var lot := {
		"lot_id": "Lot_fit_bad",
		"neighborhood_id": "interior_degradado",
		"location_class": "D",
		"regional_vocation": "residencial_inicial",
		"market_demand": 0.7,
		"tourism_factor": 0.4
	}
	var regional_population := {
		"interior_degradado": {
			"base_regional_vocation": "residencial_inicial",
			"dynamic_regional_vocation": "residencial_degradada",
			"tourism_demand_index": 0.5,
			"market_demand": 0.7
		}
	}

	var fit := LocationVocationFitProcessor.calculate_fit(lot, hotel_pequeno, regional_population)

	assert_eq(str(fit.get("band", "")), LocationVocationFitProcessor.BAND_BAD)
	assert_true(str(fit.get("reason_label", "")).contains("classe abaixo do ideal"))
	assert_true(str(fit.get("reason_label", "")).contains("vocação desalinhada"))
	assert_true(float(fit.get("revenue_factor", 1.0)) < 1.0)
	assert_true(float(fit.get("risk_factor", 1.0)) > 1.0)

func test_location_fit_updates_revenue_metadata_and_risk():
	var hotel_pequeno := GameState.get_building_data("hotel_pequeno")
	var asset := {
		"id": "asset_hotel_fit",
		"type": "building",
		"name": "Hotel Teste",
		"building_type": "hotel_pequeno",
		"landplot_id": "Lot_hotel_fit",
		"neighborhood_id": "praia_forte",
		"location_class": "A",
		"regional_vocation": "residencial_inicial",
		"market_demand": 1.0,
		"tourism_factor": 1.0,
		"business_maturity": 100.0,
		"base_failure_risk": float(hotel_pequeno.get("base_failure_risk", 0.18))
	}
	var participant := Participant.refresh_financials({
		"id": "npc_fit",
		"name": "NPC Fit",
		"type": "npc",
		"cash": 1000000.0,
		"assets": [asset],
		"debts": [],
		"financial_ledger": []
	})
	var regional_population := {
		"praia_forte": {
			"population": 5000.0,
			"occupancy_rate": 0.9,
			"base_regional_vocation": "residencial_inicial",
			"dynamic_regional_vocation": "turismo_em_expansao",
			"tourism_demand_index": 3.0,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"market_demand": 1.0
		}
	}

	var result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
		participant,
		{"hotel_pequeno": hotel_pequeno},
		regional_population,
		{},
		{},
		{},
		false
	)
	var updated_asset: Dictionary = result.get("participant", {}).get("assets", [])[0]

	assert_eq(str(updated_asset.get("location_fit_band", "")), LocationVocationFitProcessor.BAND_GOOD)
	assert_true(float(updated_asset.get("location_revenue_factor", 1.0)) > 1.0)
	assert_true(float(updated_asset.get("failure_risk", 1.0)) < float(updated_asset.get("base_failure_risk", 0.0)))

func test_residential_location_fit_does_not_change_monthly_revenue_factor():
	var casa_simples := GameState.get_building_data("casa_simples")
	var fit := {
		"score": 1.2,
		"revenue_factor": 1.12
	}

	assert_eq(AssetRevenueProcessor.calculate_location_revenue_factor(casa_simples, fit), 1.0)

func test_location_fit_affects_valuation_and_npc_score():
	var hotel_pequeno := GameState.get_building_data("hotel_pequeno")
	var good_lot := {
		"lot_id": "Lot_good_score",
		"neighborhood_id": "praia_forte",
		"location_class": "A",
		"regional_vocation": "residencial_inicial",
		"market_demand": 1.0,
		"tourism_factor": 1.0
	}
	var bad_lot := {
		"lot_id": "Lot_bad_score",
		"neighborhood_id": "interior_degradado",
		"location_class": "D",
		"regional_vocation": "residencial_inicial",
		"market_demand": 0.7,
		"tourism_factor": 0.4
	}
	var regional_population := {
		"praia_forte": {
			"population": 5000.0,
			"occupancy_rate": 0.9,
			"base_regional_vocation": "residencial_inicial",
			"dynamic_regional_vocation": "turismo_em_expansao",
			"tourism_demand_index": 3.0,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"market_demand": 1.0
		},
		"interior_degradado": {
			"population": 5000.0,
			"occupancy_rate": 0.9,
			"base_regional_vocation": "residencial_inicial",
			"dynamic_regional_vocation": "residencial_degradada",
			"tourism_demand_index": 0.5,
			"commercial_demand_index": 1.0,
			"service_demand_index": 1.0,
			"market_demand": 0.7
		}
	}
	var npc := {"id": "npc_tur", "personality_id": "turistico_hoteleiro"}

	var good_factor := RealEstateValuationProcessor.calculate_real_estate_valuation_factor(good_lot, hotel_pequeno, regional_population)
	var bad_factor := RealEstateValuationProcessor.calculate_real_estate_valuation_factor(bad_lot, hotel_pequeno, regional_population)
	var good_score := NpcDecisionProcessor.score_lot_building_fit(npc, good_lot, hotel_pequeno, regional_population)
	var bad_score := NpcDecisionProcessor.score_lot_building_fit(npc, bad_lot, hotel_pequeno, regional_population)

	assert_true(good_factor > bad_factor)
	assert_true(good_score > bad_score)

func _load_csv_rows_for_test(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	assert_not_null(file)
	if file == null:
		return []

	var headers := PackedStringArray(file.get_csv_line())
	var rows: Array[Dictionary] = []

	while not file.eof_reached():
		var values := PackedStringArray(file.get_csv_line())
		if values.size() == 0 or (values.size() == 1 and values[0].strip_edges().is_empty()):
			continue

		var row: Dictionary = {}
		for index in range(headers.size()):
			var value := ""
			if index < values.size():
				value = values[index]
			row[headers[index]] = _convert_csv_value_for_test(value)
		rows.append(row)

	return rows

func _convert_csv_value_for_test(value: String):
	var normalized := value.strip_edges()
	var lowered := normalized.to_lower()

	if lowered == "true":
		return true
	if lowered == "false":
		return false
	if normalized == "":
		return ""
	if normalized.is_valid_int():
		return int(normalized)
	if normalized.is_valid_float():
		return float(normalized)

	return normalized
