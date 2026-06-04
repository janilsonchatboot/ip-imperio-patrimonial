extends GutTest

const InvestmentProcessor := preload("res://scripts/core/investment_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

var stock_enip := {
	"id": "energia_imperial",
	"ticker": "ENIP3",
	"name": "Energia Imperial",
	"sector": "energia",
	"initial_price": 32.0,
	"annual_dividend_yield": 0.08,
	"risk": "low_medium",
	"volatility": 0.14
}

var stock_agua := {
	"id": "aguas_do_reino",
	"ticker": "AGUA3",
	"name": "Aguas do Reino",
	"sector": "saneamento",
	"initial_price": 28.0,
	"annual_dividend_yield": 0.065,
	"risk": "low",
	"volatility": 0.10
}

func test_buy_stock_creates_holding_and_updates_cash() -> void:
	var participant := Participant.create_player(10000.0, 0.0, 10000.0)
	var result := InvestmentProcessor.buy_stock(participant, stock_enip, 100, "Ano 1, Mes 1, Dia 1")

	assert_true(bool(result.get("ok", false)))
	var updated: Dictionary = result.get("participant", {})
	assert_almost_eq(float(updated.get("cash", 0.0)), 6800.0, 0.01)

	var holding := InvestmentProcessor.get_holding_for_ticker(updated, "ENIP3")
	assert_eq(int(holding.get("quantity", 0)), 100)
	assert_almost_eq(float(holding.get("market_value", 0.0)), 3200.0, 0.01)
	assert_almost_eq(float(holding.get("monthly_dividend", 0.0)), 21.3333, 0.01)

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
	assert_almost_eq(float(updated.get("cash", 0.0)), 8080.0, 0.01)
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
	assert_almost_eq(float(summary.get("total_market_value", 0.0)), 1600.0, 0.01)
	assert_almost_eq(float(summary.get("total_monthly_dividend", 0.0)), 10.6666, 0.01)
