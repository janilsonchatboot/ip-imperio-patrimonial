extends GutTest

const Participant := preload("res://scripts/participants/participant.gd")

func test_property_types_loaded_from_csv():
	var building_ids := GameState.get_all_building_ids()

	assert_true(building_ids.size() >= 10)
	assert_true(building_ids.has("casa_simples"))

	var casa_simples := GameState.get_building_data("casa_simples")
	assert_true(casa_simples.get("name") == "Casa Simples")
	assert_true(float(casa_simples.get("cost")) == 85000.0)
	assert_true(float(casa_simples.get("market_value")) == 309375.0)
	assert_true(float(casa_simples.get("monthly_revenue")) == 1546.875)
	assert_true(float(casa_simples.get("monthly_cost")) == 1237.5)
	assert_true(float(casa_simples.get("monthly_income")) == 309.375)

func test_stocks_loaded_from_csv_and_dividend_formula():
	var tickers := GameState.get_all_stock_tickers()

	assert_true(tickers.size() >= 10)
	assert_true(tickers.has("ENIP3"))

	var energia := GameState.get_stock_data("ENIP3")
	assert_true(energia.get("name") == "Energia Imperial")
	assert_true(float(energia.get("annual_dividend_yield")) == 0.08)
	assert_true(abs(GameState.calculate_monthly_dividend(10000.0, 0.08) - 66.6667) < 0.01)

func test_upt_rules_loaded_from_csv():
	var lot_types := GameState.get_upt_lot_types()

	assert_true(lot_types.size() >= 5)
	assert_true(GameState.get_upt_lot_data("lot_small").get("upt_value") == 2)
	assert_true(GameState.get_upt_lot_data("lot_strategic").get("upt_value") == 12)
	assert_true(GameState.can_build_on_lot("casa_simples", 1))
	assert_true(GameState.can_build_on_lot("casa_media", 2))
	assert_true(not GameState.can_build_on_lot("hotel_pequeno", 8))
	assert_true(GameState.can_build_on_lot("hotel_pequeno", 12))
	assert_true(abs(GameState.calculate_map_share_percent(10) - 0.1667) < 0.001)

func test_neighborhoods_loaded_and_lot_config_uses_regional_data():
	var neighborhood_ids := GameState.get_all_neighborhood_ids()

	assert_true(neighborhood_ids.size() >= 20)
	assert_true(neighborhood_ids.has("porto_azul"))
	assert_true(neighborhood_ids.has("praia_bela"))

	var praia := GameState.get_neighborhood_data("praia_bela")
	assert_true(praia.get("location_class") == "S")
	assert_true(praia.get("vocation") == "turismo_hotelaria")

	var first_lot := GameState.create_lot_config(0, 0)
	assert_true(first_lot.get("lot_id") == "Lot_00_00")
	assert_true(not str(first_lot.get("neighborhood_id")).is_empty())
	assert_true(not str(first_lot.get("location_class")).is_empty())
	assert_true(not str(first_lot.get("regional_vocation")).is_empty())
	assert_true(float(first_lot.get("price")) > 0.0)
	assert_true(int(first_lot.get("upt_capacity")) > 0)
	assert_true(first_lot.get("status") == "available")

	var locked_lot := GameState.create_lot_config(0, 3)
	assert_true(locked_lot.get("status") == "blocked")

func test_population_and_demand_rules_loaded_from_csv():
	var population_rules := GameState.get_population_rules()
	var demand_rules := GameState.get_demand_rules()
	var occupancy_rules := GameState.get_occupancy_rules()
	var urban_growth_rules := GameState.get_urban_growth_rules()

	assert_true(float(population_rules.get("people_per_unit", {}).get("value")) == 4.0)
	assert_true(float(population_rules.get("max_occupancy_rate", {}).get("value")) == 0.98)
	assert_true(float(demand_rules.get("commercial_population_divisor", {}).get("value")) == 1000.0)
	assert_true(float(occupancy_rules.get("degraded", {}).get("occupancy_factor")) == 0.0)
	assert_true(float(urban_growth_rules.get("population_growth_weight", {}).get("value")) == 0.001)

func test_map_upt_summary_and_region_unlock_rules():
	var original_map_lots := GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var map_summary := GameState.get_map_upt_summary()
	assert_true(int(map_summary.get("lot_count")) == 64)
	assert_true(int(map_summary.get("available_lots")) == 3)
	assert_true(int(map_summary.get("blocked_lots")) == 61)
	assert_true(int(map_summary.get("upt_total")) > 0)

	var locked_lot := GameState.create_lot_config(0, 3)
	var neighborhood_id := str(locked_lot.get("neighborhood_id"))
	var region_summary := GameState.get_region_upt_summary(neighborhood_id)
	assert_true(int(region_summary.get("lot_count")) > 0)
	assert_true(int(region_summary.get("upt_total")) >= int(region_summary.get("upt_occupied")))

	var unlocked := GameState.unlock_next_lots_for_region(neighborhood_id, 1)
	assert_true(unlocked.size() == 1)
	assert_true(GameState.get_lot_state(unlocked[0]).get("status") == "available")

	GameState.map_lots = original_map_lots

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

	var history := EventBus.get_event_history()
	assert_true(history.size() == 1)
	assert_true(history[0].get("name") == "lot_visual_state_changed")
	assert_true(history[0].get("data", {}).get("reason") == "teste_degradacao")

	EventBus.clear_event_history()
	GameState.map_lots = original_map_lots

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
	var degraded_summary := GameState.get_regional_population_summary(neighborhood_id)
	assert_true(int(degraded_summary.get("population")) == 0)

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

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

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

func test_npc_simple_action_enters_public_land_auction():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var actions: Array = GameState.process_npc_simple_actions(1)
	assert_true(actions.size() == 1)
	assert_true(actions[0].get("action") == "entered_public_land_auction")
	assert_true(str(actions[0].get("npc_id", "")) == "npc_001")

	var auction_id: String = str(actions[0].get("auction_id", ""))
	var auction: Dictionary = GameState.get_auction_state(auction_id)
	assert_true(str(auction.get("status", "")) == "active")
	assert_true(str(auction.get("highest_bidder_id", "")) == "npc_001")
	assert_true(str(GameState.get_lot_state(str(actions[0].get("lot_id", ""))).get("status", "")) == "in_auction")

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

func test_npc_simple_action_starts_construction_after_auction_win():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var auction_actions: Array = GameState.process_npc_simple_actions(1)
	assert_true(auction_actions.size() == 1)
	var auction_id: String = str(auction_actions[0].get("auction_id", ""))
	var final_result: Dictionary = GameState.finalize_auction(auction_id)
	assert_true(bool(final_result.get("ok")))
	assert_true(str(final_result.get("auction", {}).get("winner_id", "")) == "npc_001")

	var construction_actions: Array = GameState.process_npc_simple_actions(1)
	assert_true(construction_actions.size() == 1)
	assert_true(construction_actions[0].get("action") == "started_construction")

	var lot_id: String = str(construction_actions[0].get("lot_id", ""))
	var lot: Dictionary = GameState.get_lot_state(lot_id)
	assert_true(str(lot.get("owner_id", "")) == "npc_001")
	assert_true(lot.get("status") == "under_construction")
	assert_true(not str(lot.get("planned_building_type", "")).is_empty())

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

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
				if str(action.get("action", "")) == "entered_public_land_auction":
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
	assert_true(float(npc.get("net_worth", 0.0)) > 250000.0)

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
	var market_value := float(casa_simples.get("market_value"))
	var monthly_income := float(casa_simples.get("monthly_income"))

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
	assert_true(GameState.player_net_worth == float(original_player.get("net_worth")) - lot_price - construction_cost + lot_price + market_value)
	assert_true(GameState.player_monthly_income > float(original_player.get("monthly_income")))

	GameState.player = original_player
	GameState.map_lots = original_map_lots

func test_public_land_auction_lifecycle():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var lot_price := float(GameState.get_lot_state(lot_id).get("price"))
	var auction_result := GameState.start_public_land_auction(lot_id)
	assert_true(bool(auction_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("status") == "in_auction")

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	assert_true(not auction_id.is_empty())
	assert_true(not GameState.place_auction_bid(auction_id, "player", lot_price - 1.0).get("ok"))
	assert_true(not GameState.place_auction_bid(auction_id, "player", lot_price - 0.5).get("ok"))

	var bid_result := GameState.place_auction_bid(auction_id, "player", lot_price)
	assert_true(bool(bid_result.get("ok")))
	assert_true(GameState.get_auction_state(auction_id).get("highest_bidder_id") == "player")

	var final_result := GameState.finalize_auction(auction_id)
	assert_true(bool(final_result.get("ok")))
	assert_true(GameState.get_lot_state(lot_id).get("status") == "owned")
	assert_true(GameState.get_lot_state(lot_id).get("owner_id") == "player")
	assert_true(GameState.player_cash == float(original_player.get("cash")) - lot_price)

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_npcs_can_cover_public_land_auction_bid():
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.map_lots = {}
	GameState.auctions = {}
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

func test_public_land_auction_deadline_closes_without_bids():
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.auctions = {}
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

func test_public_land_auction_duration_depends_on_location_class():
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
	assert_true(int(auction.get("duration_days")) == 3)
	assert_true(float(auction.get("minimum_increment")) == 1.0)

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions

func test_late_auction_bid_extends_deadline():
	var original_player := GameState.player.duplicate(true)
	var original_day := GameState.current_day
	var original_month := GameState.current_month
	var original_year := GameState.current_year
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_auctions := GameState.get_auctions_snapshot()

	GameState.current_day = 1
	GameState.current_month = 1
	GameState.current_year = 1
	GameState.map_lots = {}
	GameState.auctions = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	var lot_price := float(GameState.get_lot_state(lot_id).get("price"))
	var auction_result := GameState.start_public_land_auction(lot_id)
	var auction_id := str(auction_result.get("auction", {}).get("id", ""))

	var bid_result := GameState.place_auction_bid(auction_id, "player", lot_price)
	assert_true(bool(bid_result.get("ok")))
	assert_true(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 2)

	var day_one := GameState.advance_day()
	assert_true(day_one.get("finalized_auctions", []).is_empty())
	assert_true(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 1)

	var day_two := GameState.advance_day()
	assert_true(day_two.get("finalized_auctions", []).size() == 1)
	assert_true(GameState.get_auction_state(auction_id).get("status") == "closed")
	assert_true(GameState.get_lot_state(lot_id).get("owner_id") == "player")

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
