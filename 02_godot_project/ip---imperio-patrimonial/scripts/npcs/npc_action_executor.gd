## NpcActionExecutor — Execução de ações planejadas de NPCs (Módulo 14)
##
## Recebe planos gerados pelo NpcDecisionProcessor e aplica as mudanças reais
## através da fachada pública do GameState. Mantém a decisão no processador e
## reduz o GameState a uma chamada de orquestração.

extends RefCounted

static func execute_simple_monthly_action_plans(game_state: Node, action_plan: Dictionary, max_actions: int = 2) -> Array:
	var actions: Array = []
	_execute_hire_plans(game_state, action_plan.get("hire_plans", []), actions)
	if max_actions <= 0:
		return actions

	_execute_economic_plans(game_state, action_plan.get("economic_plans", []), actions, max_actions)
	return actions

static func _execute_hire_plans(game_state: Node, hire_plans: Array, actions: Array) -> void:
	for hire_plan_data in hire_plans:
		if typeof(hire_plan_data) != TYPE_DICTIONARY:
			continue
		var hire_plan: Dictionary = hire_plan_data
		var hire_result: Dictionary = game_state.hire_professional(
			str(hire_plan.get("professional_type", "")),
			str(hire_plan.get("npc_id", ""))
		)
		if bool(hire_result.get("ok", false)):
			actions.append({
				"npc_id": str(hire_plan.get("npc_id", "")),
				"npc_name": str(hire_plan.get("npc_name", "")),
				"action": "hired_professional",
				"professional_type": str(hire_plan.get("professional_type", "")),
				"professional_name": hire_result.get("professional", {}).get("name", ""),
				"monthly_cost": hire_result.get("monthly_cost", 0.0)
			})

static func _execute_economic_plans(game_state: Node, economic_plans: Array, actions: Array, max_actions: int) -> void:
	for economic_plan_data in economic_plans:
		if actions.size() >= max_actions:
			break
		if typeof(economic_plan_data) != TYPE_DICTIONARY:
			continue

		var economic_plan: Dictionary = economic_plan_data
		var npc_id := str(economic_plan.get("npc_id", ""))
		if npc_id.is_empty():
			continue

		if str(economic_plan.get("action", "")) == "start_construction":
			_execute_construction_plan(game_state, economic_plan, npc_id, actions)
			continue
		if str(economic_plan.get("action", "")) == "fast_track_construction":
			_execute_fast_track_construction_plan(game_state, economic_plan, npc_id, actions)
			continue
		if str(economic_plan.get("action", "")) == "start_private_sale":
			_execute_private_sale_plan(game_state, economic_plan, npc_id, actions)
			continue

		_execute_public_land_auction_plan(game_state, economic_plan, npc_id, actions)

static func _execute_construction_plan(game_state: Node, economic_plan: Dictionary, npc_id: String, actions: Array) -> void:
	var plan: Dictionary = economic_plan.get("plan", {})
	var construction_result: Dictionary = game_state.start_construction_on_lot(
		str(plan.get("lot_id", "")),
		str(plan.get("building_id", "")),
		npc_id
	)
	if not bool(construction_result.get("ok", false)):
		return

	actions.append({
		"npc_id": npc_id,
		"npc_name": str(economic_plan.get("npc_name", npc_id)),
		"action": "started_construction",
		"lot_id": str(plan.get("lot_id", "")),
		"building_id": str(plan.get("building_id", "")),
		"construction": construction_result
	})

static func _execute_fast_track_construction_plan(game_state: Node, economic_plan: Dictionary, npc_id: String, actions: Array) -> void:
	var plan: Dictionary = economic_plan.get("plan", {})
	var lot_id: String = str(plan.get("lot_id", ""))
	var fast_track_result: Dictionary = game_state.fast_track_construction_on_lot(lot_id, npc_id)
	if not bool(fast_track_result.get("ok", false)):
		return

	actions.append({
		"npc_id": npc_id,
		"npc_name": str(economic_plan.get("npc_name", npc_id)),
		"action": "fast_tracked_construction",
		"lot_id": lot_id,
		"building_id": str(plan.get("building_id", "")),
		"cost": float(fast_track_result.get("cost", 0.0)),
		"reduced_days": int(fast_track_result.get("reduced_days", 0)),
		"construction": fast_track_result
	})

static func _execute_private_sale_plan(game_state: Node, economic_plan: Dictionary, npc_id: String, actions: Array) -> void:
	var plan: Dictionary = economic_plan.get("plan", {})
	var lot_id: String = str(plan.get("lot_id", ""))
	var sale_result: Dictionary = game_state.start_private_sale_auction(
		lot_id,
		npc_id,
		float(plan.get("asking_price", 0.0))
	)
	if not bool(sale_result.get("ok", false)):
		return

	var auction: Dictionary = sale_result.get("auction", {})
	actions.append({
		"npc_id": npc_id,
		"npc_name": str(economic_plan.get("npc_name", npc_id)),
		"action": "started_private_sale",
		"lot_id": lot_id,
		"auction_id": str(auction.get("id", "")),
		"asking_price": float(auction.get("asking_price", 0.0)),
		"reason": str(plan.get("reason", "")),
		"auction": auction
	})

static func _execute_public_land_auction_plan(game_state: Node, economic_plan: Dictionary, npc_id: String, actions: Array) -> void:
	var plan: Dictionary = economic_plan.get("plan", {})
	var lot_id: String = str(plan.get("lot_id", ""))
	var auction_result: Dictionary = game_state.start_public_land_auction(lot_id, npc_id)
	if not bool(auction_result.get("ok", false)):
		return

	var auction: Dictionary = auction_result.get("auction", {})
	var auction_id: String = str(auction.get("id", ""))

	actions.append({
		"npc_id": npc_id,
		"npc_name": str(economic_plan.get("npc_name", npc_id)),
		"action": "started_public_land_auction",
		"lot_id": lot_id,
		"building_id": str(plan.get("building_id", "")),
		"auction_id": auction_id,
		"bid_amount": 0.0,
		"minimum_bid": float(auction.get("minimum_bid", 0.0)),
		"score": float(plan.get("score", 0.0)),
		"auction": game_state.get_auction_state(auction_id)
	})
