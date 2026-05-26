extends Node

func test_property_types_loaded_from_csv():
	var building_ids := GameState.get_all_building_ids()

	assert(building_ids.size() >= 10)
	assert(building_ids.has("casa_simples"))

	var casa_simples := GameState.get_building_data("casa_simples")
	assert(casa_simples.get("name") == "Casa Simples")
	assert(float(casa_simples.get("cost")) == 85000.0)
	assert(float(casa_simples.get("market_value")) == 309375.0)
	assert(float(casa_simples.get("monthly_revenue")) == 1546.875)
	assert(float(casa_simples.get("monthly_cost")) == 1237.5)
	assert(float(casa_simples.get("monthly_income")) == 309.375)

func test_stocks_loaded_from_csv_and_dividend_formula():
	var tickers := GameState.get_all_stock_tickers()

	assert(tickers.size() >= 10)
	assert(tickers.has("ENIP3"))

	var energia := GameState.get_stock_data("ENIP3")
	assert(energia.get("name") == "Energia Imperial")
	assert(float(energia.get("annual_dividend_yield")) == 0.08)
	assert(abs(GameState.calculate_monthly_dividend(10000.0, 0.08) - 66.6667) < 0.01)

func test_upt_rules_loaded_from_csv():
	var lot_types := GameState.get_upt_lot_types()

	assert(lot_types.size() >= 5)
	assert(GameState.get_upt_lot_data("lot_small").get("upt_value") == 2)
	assert(GameState.get_upt_lot_data("lot_strategic").get("upt_value") == 12)
	assert(GameState.can_build_on_lot("casa_simples", 1))
	assert(GameState.can_build_on_lot("casa_media", 2))
	assert(not GameState.can_build_on_lot("hotel_pequeno", 8))
	assert(GameState.can_build_on_lot("hotel_pequeno", 12))
	assert(abs(GameState.calculate_map_share_percent(10) - 0.1667) < 0.001)

func test_neighborhoods_loaded_and_lot_config_uses_regional_data():
	var neighborhood_ids := GameState.get_all_neighborhood_ids()

	assert(neighborhood_ids.size() >= 20)
	assert(neighborhood_ids.has("porto_azul"))
	assert(neighborhood_ids.has("praia_bela"))

	var praia := GameState.get_neighborhood_data("praia_bela")
	assert(praia.get("location_class") == "S")
	assert(praia.get("vocation") == "turismo_hotelaria")

	var first_lot := GameState.create_lot_config(0, 0)
	assert(first_lot.get("lot_id") == "Lot_00_00")
	assert(not str(first_lot.get("neighborhood_id")).is_empty())
	assert(not str(first_lot.get("location_class")).is_empty())
	assert(not str(first_lot.get("regional_vocation")).is_empty())
	assert(float(first_lot.get("price")) > 0.0)
	assert(int(first_lot.get("upt_capacity")) > 0)
	assert(first_lot.get("status") == "available")

	var locked_lot := GameState.create_lot_config(0, 3)
	assert(locked_lot.get("status") == "blocked")

func test_population_and_demand_rules_loaded_from_csv():
	var population_rules := GameState.get_population_rules()
	var demand_rules := GameState.get_demand_rules()
	var occupancy_rules := GameState.get_occupancy_rules()
	var urban_growth_rules := GameState.get_urban_growth_rules()

	assert(float(population_rules.get("people_per_unit", {}).get("value")) == 4.0)
	assert(float(population_rules.get("max_occupancy_rate", {}).get("value")) == 0.98)
	assert(float(demand_rules.get("commercial_population_divisor", {}).get("value")) == 1000.0)
	assert(float(occupancy_rules.get("degraded", {}).get("occupancy_factor")) == 0.0)
	assert(float(urban_growth_rules.get("population_growth_weight", {}).get("value")) == 0.001)

func test_map_upt_summary_and_region_unlock_rules():
	var original_map_lots := GameState.get_map_lots_snapshot()
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()

	var map_summary := GameState.get_map_upt_summary()
	assert(int(map_summary.get("lot_count")) == 64)
	assert(int(map_summary.get("available_lots")) == 3)
	assert(int(map_summary.get("blocked_lots")) == 61)
	assert(int(map_summary.get("upt_total")) > 0)

	var locked_lot := GameState.create_lot_config(0, 3)
	var neighborhood_id := str(locked_lot.get("neighborhood_id"))
	var region_summary := GameState.get_region_upt_summary(neighborhood_id)
	assert(int(region_summary.get("lot_count")) > 0)
	assert(int(region_summary.get("upt_total")) >= int(region_summary.get("upt_occupied")))

	var unlocked := GameState.unlock_next_lots_for_region(neighborhood_id, 1)
	assert(unlocked.size() == 1)
	assert(GameState.get_lot_state(unlocked[0]).get("status") == "available")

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
	assert(GameState.get_lot_state(lot_id).get("visual_state") == "terreno_vazio")

	var auction_result := GameState.start_public_land_auction(lot_id)
	assert(bool(auction_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("visual_state") == "em_leilao_publico")

	GameState.auctions = {}
	GameState.map_lots = {}
	GameState.ensure_map_lots_initialized()
	var purchase_result := GameState.purchase_lot(lot_id)
	assert(bool(purchase_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("visual_state") == "terreno_vazio")

	var construction_result := GameState.start_construction_on_lot(lot_id, "casa_simples")
	assert(bool(construction_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("visual_state") == "obra_em_andamento")

	while int(GameState.get_lot_state(lot_id).get("construction_days_remaining", 0)) > 0:
		GameState.advance_day()

	assert(GameState.get_lot_state(lot_id).get("visual_state") == "ativo_concluido")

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
	assert(not bool(invalid_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("visual_state") == "terreno_vazio")

	var result := GameState.set_lot_visual_state(lot_id, "degradado_abandonado", "teste_degradacao")
	assert(bool(result.get("ok")))
	assert(result.get("previous_visual_state") == "terreno_vazio")
	assert(result.get("visual_state") == "degradado_abandonado")
	assert(GameState.get_lot_state(lot_id).get("visual_state") == "degradado_abandonado")

	var history := EventBus.get_event_history()
	assert(history.size() == 1)
	assert(history[0].get("name") == "lot_visual_state_changed")
	assert(history[0].get("data", {}).get("reason") == "teste_degradacao")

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
	assert(int(empty_summary.get("population_capacity")) == 0)
	assert(int(empty_summary.get("population")) == 0)

	assert(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert(bool(GameState.construct_on_lot(lot_id, "casa_simples").get("ok")))

	var summary := GameState.get_regional_population_summary(neighborhood_id)
	assert(int(summary.get("population_capacity")) > 0)
	assert(int(summary.get("population")) > 0)
	assert(float(summary.get("occupancy_rate")) > 0.0)
	assert(float(summary.get("commercial_demand_index")) >= float(summary.get("market_demand")))

	var degraded_result := GameState.set_lot_visual_state(lot_id, "degradado_abandonado", "teste_populacao")
	assert(bool(degraded_result.get("ok")))
	var degraded_summary := GameState.get_regional_population_summary(neighborhood_id)
	assert(int(degraded_summary.get("population")) == 0)

	var history := EventBus.get_event_history()
	var found_update := false
	for event in history:
		if event.get("name") == "regional_population_updated":
			found_update = true
			break
	assert(found_update)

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
	assert(bool(GameState.purchase_lot(commercial_lot_id).get("ok")))
	assert(bool(GameState.construct_on_lot(commercial_lot_id, "loja_pequena").get("ok")))

	var commercial_lot := GameState.get_lot_state(commercial_lot_id)
	assert(float(commercial_lot.get("demand_revenue_factor")) < 1.0)
	assert(float(commercial_lot.get("monthly_revenue")) < commercial_base_revenue)

	GameState.player = original_player
	GameState.map_lots = original_map_lots
	GameState.regional_population = original_regional_population

func test_business_catalog_size_and_maturity_fields_are_loaded():
	var loja := GameState.get_building_data("loja_pequena")
	var mercado := GameState.get_building_data("mercado_bairro")

	assert(loja.get("business_size") == "pequeno")
	assert(not bool(loja.get("requires_accountant")))
	assert(int(loja.get("maturity_months")) == 6)
	assert(float(loja.get("initial_maturity")) == 30.0)

	assert(mercado.get("business_size") == "medio")
	assert(bool(mercado.get("requires_accountant")))
	assert(int(mercado.get("asset_level")) == 2)

func test_commercial_business_matures_monthly():
	var original_player := GameState.player.duplicate(true)
	var original_map_lots := GameState.get_map_lots_snapshot()
	var original_regional_population := GameState.get_regional_population_snapshot()
	GameState.map_lots = {}
	GameState.regional_population = {}
	GameState.ensure_map_lots_initialized()

	var lot_id := "Lot_00_00"
	assert(bool(GameState.purchase_lot(lot_id).get("ok")))
	assert(bool(GameState.construct_on_lot(lot_id, "loja_pequena").get("ok")))

	var first_maturity := float(GameState.get_lot_state(lot_id).get("business_maturity"))
	GameState.recalculate_asset_revenues_from_regional_demand("teste_maturacao")
	var second_maturity := float(GameState.get_lot_state(lot_id).get("business_maturity"))
	assert(second_maturity > first_maturity)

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
	assert(actions.size() == 1)
	assert(actions[0].get("action") == "entered_public_land_auction")
	assert(str(actions[0].get("npc_id", "")) == "npc_001")

	var auction_id: String = str(actions[0].get("auction_id", ""))
	var auction: Dictionary = GameState.get_auction_state(auction_id)
	assert(str(auction.get("status", "")) == "active")
	assert(str(auction.get("highest_bidder_id", "")) == "npc_001")
	assert(str(GameState.get_lot_state(str(actions[0].get("lot_id", ""))).get("status", "")) == "in_auction")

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
	assert(auction_actions.size() == 1)
	var auction_id: String = str(auction_actions[0].get("auction_id", ""))
	var final_result: Dictionary = GameState.finalize_auction(auction_id)
	assert(bool(final_result.get("ok")))
	assert(str(final_result.get("auction", {}).get("winner_id", "")) == "npc_001")

	var construction_actions: Array = GameState.process_npc_simple_actions(1)
	assert(construction_actions.size() == 1)
	assert(construction_actions[0].get("action") == "started_construction")

	var lot_id: String = str(construction_actions[0].get("lot_id", ""))
	var lot: Dictionary = GameState.get_lot_state(lot_id)
	assert(str(lot.get("owner_id", "")) == "npc_001")
	assert(lot.get("status") == "under_construction")
	assert(not str(lot.get("planned_building_type", "")).is_empty())

	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
	GameState.npcs = original_npcs

func test_npc_monthly_income_preserves_npcs_without_income():
	var original_npcs := GameState.get_npc_participants_snapshot()
	GameState.npcs = [Participant.create_npc("npc_zero_income", "NPC Sem Renda", 100000.0, "conservador")]

	GameState._process_npc_monthly_income()
	assert(GameState.npcs.size() == 1)
	assert(str(GameState.npcs[0].get("id", "")) == "npc_zero_income")

	GameState.npcs = original_npcs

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

	assert(GameState.can_afford(lot_price))
	var purchase_result := GameState.purchase_lot(lot_id)
	assert(bool(purchase_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("status") == "owned")
	assert(GameState.get_lot_state(lot_id).get("owner_id") == "player")

	assert(GameState.can_afford(construction_cost))
	var construction_result := GameState.construct_on_lot(lot_id, "casa_simples")
	assert(bool(construction_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("building_type") == "casa_simples")

	assert(GameState.player_cash == float(original_player.get("cash")) - lot_price - construction_cost)
	assert(GameState.player_net_worth == float(original_player.get("net_worth")) - lot_price - construction_cost + lot_price + market_value)
	assert(GameState.player_monthly_income == float(original_player.get("monthly_income")) + monthly_income)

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
	assert(bool(auction_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("status") == "in_auction")

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	assert(not auction_id.is_empty())
	assert(not GameState.place_auction_bid(auction_id, "player", lot_price - 1.0).get("ok"))
	assert(not GameState.place_auction_bid(auction_id, "player", lot_price - 0.5).get("ok"))

	var bid_result := GameState.place_auction_bid(auction_id, "player", lot_price)
	assert(bool(bid_result.get("ok")))
	assert(GameState.get_auction_state(auction_id).get("highest_bidder_id") == "player")

	var final_result := GameState.finalize_auction(auction_id)
	assert(bool(final_result.get("ok")))
	assert(GameState.get_lot_state(lot_id).get("status") == "owned")
	assert(GameState.get_lot_state(lot_id).get("owner_id") == "player")
	assert(GameState.player_cash == float(original_player.get("cash")) - lot_price)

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
	assert(bool(auction_result.get("ok")))

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var npc_result := GameState.process_npc_auction_bids(auction_id, 2)
	assert(bool(npc_result.get("ok")))
	assert(npc_result.get("bids", []).size() > 0)
	assert(str(GameState.get_auction_state(auction_id).get("highest_bidder_id", "")).begins_with("npc_"))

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
	assert(bool(auction_result.get("ok")))

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	assert(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 1)

	var day_one := GameState.advance_day()
	assert(day_one.get("finalized_auctions", []).size() == 1)
	assert(GameState.get_auction_state(auction_id).get("status") == "closed_no_bids")
	assert(GameState.get_lot_state(lot_id).get("status") == "available")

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
	assert(bool(auction_result.get("ok")))

	var auction: Dictionary = auction_result.get("auction", {})
	assert(int(auction.get("duration_days")) == 3)
	assert(float(auction.get("minimum_increment")) == 1.0)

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
	assert(bool(bid_result.get("ok")))
	assert(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 2)

	var day_one := GameState.advance_day()
	assert(day_one.get("finalized_auctions", []).is_empty())
	assert(int(GameState.get_auction_state(auction_id).get("days_remaining")) == 1)

	var day_two := GameState.advance_day()
	assert(day_two.get("finalized_auctions", []).size() == 1)
	assert(GameState.get_auction_state(auction_id).get("status") == "closed")
	assert(GameState.get_lot_state(lot_id).get("owner_id") == "player")

	GameState.player = original_player
	GameState.current_day = original_day
	GameState.current_month = original_month
	GameState.current_year = original_year
	GameState.map_lots = original_map_lots
	GameState.auctions = original_auctions
