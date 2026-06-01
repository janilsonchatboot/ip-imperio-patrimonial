import pytest
import csv
import json
from pathlib import Path
from decimal import Decimal

# Caminho base para dados de balanceamento
BALANCE_DATA_DIR = Path("data/balance")


def read_csv_rows(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open(newline="", encoding="utf-8") as csv_file:
        reader = csv.DictReader(csv_file)
        rows = list(reader)
        return list(reader.fieldnames or []), rows


def test_upt_csv_exists():
    """Verificar se upt.csv existe"""
    path = BALANCE_DATA_DIR / "upt.csv"
    assert path.exists(), f"Arquivo {path} não encontrado"


def test_upt_csv_valid():
    """Validar estrutura de upt.csv"""
    path = BALANCE_DATA_DIR / "upt.csv"
    columns, rows = read_csv_rows(path)
    assert "id" in columns
    assert "upt_value" in columns
    assert "max_building_upt" in columns
    assert "map_share_percent" in columns
    assert len(rows) > 0
    assert all(float(row["upt_value"]) > 0 for row in rows), "Todos os valores de UPT devem ser positivos"
    assert all(float(row["max_building_upt"]) <= float(row["upt_value"]) for row in rows)
    assert any(row["id"] == "lot_strategic" and int(row["upt_value"]) == 12 for row in rows)


def test_constructions_csv_valid():
    """Validar estrutura de constructions.csv"""
    path = BALANCE_DATA_DIR / "constructions.csv"
    if not path.exists():
        pytest.skip(f"Arquivo {path} não encontrado")

    columns, rows = read_csv_rows(path)
    required_cols = ["id", "type", "level", "base_cost", "base_monthly_revenue"]
    for col in required_cols:
        assert col in columns, f"Coluna '{col}' não encontrada em constructions.csv"

    assert all(float(row["base_cost"]) >= 0 for row in rows), "Custos devem ser >= 0"
    assert all(float(row["base_monthly_revenue"]) >= 0 for row in rows), "Receitas devem ser >= 0"


def test_costs_csv_valid():
    """Validar estrutura de costs.csv"""
    path = BALANCE_DATA_DIR / "costs.csv"
    if not path.exists():
        pytest.skip(f"Arquivo {path} não encontrado")

    columns, rows = read_csv_rows(path)
    assert "id" in columns
    assert "category" in columns
    assert len(rows) > 0


def test_revenues_csv_valid():
    """Validar estrutura de revenues.csv"""
    path = BALANCE_DATA_DIR / "revenues.csv"
    if not path.exists():
        pytest.skip(f"Arquivo {path} não encontrado")

    columns, rows = read_csv_rows(path)
    assert "id" in columns
    assert "category" in columns
    assert len(rows) > 0


def test_hotel_occupancy_formula():
    """Teste de fórmula de ocupação hoteleira (alta/baixa temporada)"""
    base_revenue = 2000.0
    occupancy_high = 0.9
    occupancy_low = 0.3

    revenue_high = base_revenue * occupancy_high
    revenue_low = base_revenue * occupancy_low

    assert revenue_high == 1800.0, "Cálculo de receita alta temporada incorreto"
    assert revenue_low == 600.0, "Cálculo de receita baixa temporada incorreto"


def test_maintenance_cost_calculation():
    """Teste de cálculo de manutenção (5% do valor do ativo)"""
    asset_value = 100000.0
    maintenance_rate = 0.05
    monthly_maintenance = asset_value * maintenance_rate

    assert monthly_maintenance == 5000.0, "Cálculo de manutenção incorreto"


def test_gazeta_autoload_and_script_exist():
    """Validar base MVP da Gazeta Patrimonial no Godot"""
    project_file = Path("02_godot_project/ip---imperio-patrimonial/project.godot")
    gazeta_script = Path("02_godot_project/ip---imperio-patrimonial/scripts/gazeta/gazeta.gd")

    assert project_file.exists()
    assert gazeta_script.exists()

    project_text = project_file.read_text(encoding="utf-8")
    script_text = gazeta_script.read_text(encoding="utf-8")

    assert 'Gazeta="*res://scripts/gazeta/gazeta.gd"' in project_text
    assert "func publish_news(" in script_text
    assert "func load_news_snapshot(" in script_text
    assert 'EventBus.subscribe("auction_finalized"' in script_text


def test_neighborhoods_csv_has_22_fictional_neighborhoods():
    """Validar 22 bairros fictícios inspirados em Natal/RN"""
    path = BALANCE_DATA_DIR / "neighborhoods.csv"
    columns, rows = read_csv_rows(path)

    required_cols = [
        "id",
        "name",
        "location_class",
        "price_m2",
        "vocation",
        "market_demand",
        "tourism_factor",
    ]
    for col in required_cols:
        assert col in columns, f"Coluna '{col}' não encontrada em neighborhoods.csv"

    assert len(rows) == 22
    assert len({row["id"] for row in rows}) == 22
    assert {row["location_class"] for row in rows}.issubset({"S", "A", "B", "C", "D"})
    assert all(float(row["price_m2"]) > 0 for row in rows)


def test_neighborhood_class_price_anchors():
    """Validar âncoras de preço por classe imobiliária"""
    _, rows = read_csv_rows(BALANCE_DATA_DIR / "neighborhoods.csv")
    prices_by_class = {}
    for row in rows:
        prices_by_class.setdefault(row["location_class"], set()).add(Decimal(row["price_m2"]))

    assert prices_by_class["S"] == {Decimal("11250")}
    assert prices_by_class["A"] == {Decimal("8440")}
    assert prices_by_class["B"] == {Decimal("6250")}
    assert prices_by_class["C"] == {Decimal("4690")}
    assert prices_by_class["D"] == {Decimal("3440")}


def test_property_types_csv_rent_uses_one_percent_rule():
    """Validar regra de aluguel-caixa mensal de 1% para todos os imóveis"""
    columns, rows = read_csv_rows(BALANCE_DATA_DIR / "property_types.csv")

    assert "upt_cost" in columns
    assert "construction_cost" in columns
    assert "base_class_b_value" in columns
    assert "business_size" in columns
    assert "asset_level" in columns
    assert "requires_accountant" in columns
    assert "maturity_months" in columns
    assert "initial_maturity" in columns
    assert len(rows) >= 10
    _, tax_rows = read_csv_rows(BALANCE_DATA_DIR / "tax_rules.csv")
    tax_rules = {row["id"]: Decimal(row["value"]) for row in tax_rows}
    property_tax_rate = tax_rules["property_tax_rate"]
    for row in rows:
        construction_cost = Decimal(row["construction_cost"])
        value = Decimal(row["base_class_b_value"])
        upt_cost = int(row["upt_cost"])
        rent_rate = Decimal(row["rent_rate"])
        rent = Decimal(row["base_monthly_rent"])

        assert upt_cost > 0
        assert construction_cost > 0
        assert construction_cost < value
        assert rent_rate == Decimal("0.01")
        assert rent == (construction_cost * rent_rate).quantize(Decimal("0.01"))
        cap_rate = Decimal("0.70") if row["category"] in {"commercial", "tourism", "hotel", "business"} and int(row["asset_level"]) <= 3 else Decimal("0.55")
        pass_through_total = (
            value * Decimal(row["monthly_cost_rate"])
            + value * property_tax_rate
        )
        assert pass_through_total <= rent * cap_rate

    by_id = {row["id"]: row for row in rows}
    assert by_id["loja_pequena"]["business_size"] == "pequeno"
    assert by_id["loja_pequena"]["requires_accountant"] == "false"
    assert Decimal(by_id["loja_pequena"]["initial_maturity"]) == Decimal("30")
    assert by_id["mercado_bairro"]["business_size"] == "medio"
    assert by_id["mercado_bairro"]["requires_accountant"] == "true"


def test_population_and_demand_rule_csvs_are_valid():
    """Validar regras iniciais do Módulo 6"""
    population_columns, population_rows = read_csv_rows(BALANCE_DATA_DIR / "population_rules.csv")
    demand_columns, demand_rows = read_csv_rows(BALANCE_DATA_DIR / "demand_rules.csv")
    occupancy_columns, occupancy_rows = read_csv_rows(BALANCE_DATA_DIR / "occupancy_rules.csv")
    growth_columns, growth_rows = read_csv_rows(BALANCE_DATA_DIR / "urban_growth_rules.csv")

    assert {"id", "description", "value"}.issubset(population_columns)
    assert {"id", "description", "value"}.issubset(demand_columns)
    assert {"id", "visual_state", "occupancy_factor"}.issubset(occupancy_columns)
    assert {"id", "description", "value"}.issubset(growth_columns)

    population = {row["id"]: Decimal(row["value"]) for row in population_rows}
    demand = {row["id"]: Decimal(row["value"]) for row in demand_rows}
    occupancy = {row["visual_state"]: Decimal(row["occupancy_factor"]) for row in occupancy_rows}

    assert population["people_per_unit"] == Decimal("4")
    assert population["max_occupancy_rate"] == Decimal("0.98")
    assert demand["empty_region_min_revenue_factor"] == Decimal("0.15")
    assert demand["full_demand_max_revenue_factor"] == Decimal("1.25")
    assert occupancy["ativo_concluido"] == Decimal("1")
    assert occupancy["degradado_abandonado"] == Decimal("0")
    assert len(growth_rows) >= 4


def test_rent_rules_csv_has_expected_base_and_factors():
    """Validar regra base de aluguel e fatores de demanda/ocupação"""
    _, rows = read_csv_rows(BALANCE_DATA_DIR / "rent_rules.csv")
    rules = {row["id"]: Decimal(row["value"]) for row in rows}

    assert rules["base_rent_rate"] == Decimal("0.01")
    assert rules["residential_demand_low"] < rules["residential_demand_normal"] < rules["residential_demand_high"]
    assert rules["commercial_demand_low"] < rules["commercial_demand_normal"] < rules["commercial_demand_high"]
    assert rules["tourism_low_low"] < rules["tourism_low_normal"] < rules["tourism_low_high"]
    assert rules["tourism_high_low"] < rules["tourism_high_normal"] <= rules["tourism_high_high"]


def test_stocks_csv_has_dividend_yield_ranges():
    """Validar ações fictícias e faixas iniciais de dividend yield"""
    columns, rows = read_csv_rows(BALANCE_DATA_DIR / "stocks.csv")

    required_cols = ["ticker", "name", "sector", "initial_price", "annual_dividend_yield", "risk"]
    for col in required_cols:
        assert col in columns, f"Coluna '{col}' não encontrada em stocks.csv"

    assert len(rows) >= 10
    assert len({row["ticker"] for row in rows}) == len(rows)
    assert all(Decimal("0") <= Decimal(row["annual_dividend_yield"]) <= Decimal("0.16") for row in rows)
    assert any(Decimal(row["annual_dividend_yield"]) >= Decimal("0.08") for row in rows)


def test_monthly_dividend_average_formula():
    """Validar dividendo mensal médio"""
    invested_value = Decimal("10000")
    annual_dividend_yield = Decimal("0.08")
    monthly_dividend = invested_value * annual_dividend_yield / Decimal("12")

    assert monthly_dividend.quantize(Decimal("0.01")) == Decimal("66.67")


def test_60_month_property_simulation():
    """Simular 60 meses de aluguel-caixa de um imóvel simples"""
    _, rows = read_csv_rows(BALANCE_DATA_DIR / "property_types.csv")
    casa_simples = next(row for row in rows if row["id"] == "casa_simples")

    market_value = Decimal(casa_simples["base_class_b_value"])
    construction_cost = Decimal(casa_simples["construction_cost"])
    monthly_rent = Decimal(casa_simples["base_monthly_rent"])
    monthly_cost = market_value * Decimal(casa_simples["monthly_cost_rate"])
    monthly_property_tax = market_value * Decimal("0.0001")
    gross_monthly_rent = monthly_rent + monthly_cost + monthly_property_tax
    net_monthly_income = gross_monthly_rent - monthly_cost - monthly_property_tax
    accumulated_cash = net_monthly_income * Decimal("60")

    assert monthly_rent == (construction_cost * Decimal("0.01")).quantize(Decimal("0.01"))
    assert (monthly_cost + monthly_property_tax) <= monthly_rent * Decimal("0.55")
    assert net_monthly_income.quantize(Decimal("0.01")) == Decimal("850.00")
    assert accumulated_cash.quantize(Decimal("0.01")) == Decimal("51000.00")


def test_upt_map_share_formula_and_building_fit():
    """Validar ocupação territorial em UPT contra mapa de 11.000 UPT"""
    _, property_rows = read_csv_rows(BALANCE_DATA_DIR / "property_types.csv")
    _, lot_rows = read_csv_rows(BALANCE_DATA_DIR / "upt.csv")

    property_upt = {row["id"]: int(row["upt_cost"]) for row in property_rows}
    lot_capacity = {row["id"]: int(row["upt_value"]) for row in lot_rows}

    assert property_upt["casa_simples"] == 1
    assert property_upt["hotel_pequeno"] == 12
    assert lot_capacity["lot_small"] == 2
    assert lot_capacity["lot_strategic"] == 12
    assert property_upt["casa_media"] <= lot_capacity["lot_small"]
    assert property_upt["hotel_pequeno"] > lot_capacity["lot_large"]
    assert property_upt["hotel_pequeno"] <= lot_capacity["lot_strategic"]
    assert (Decimal(property_upt["hotel_pequeno"]) / Decimal("11000") * Decimal("100")).quantize(Decimal("0.0001")) == Decimal("0.1091")


def test_60_month_stock_portfolio_simulation():
    """Simular 60 meses de dividendos médios de uma carteira fictícia"""
    _, rows = read_csv_rows(BALANCE_DATA_DIR / "stocks.csv")
    selected_tickers = {"BIMP3", "ENIP3", "AGUA3", "PETR3"}
    investment_per_stock = Decimal("10000")

    annual_dividends = sum(
        investment_per_stock * Decimal(row["annual_dividend_yield"])
        for row in rows
        if row["ticker"] in selected_tickers
    )
    accumulated_60_months = annual_dividends / Decimal("12") * Decimal("60")

    assert accumulated_60_months.quantize(Decimal("0.01")) == Decimal("15750.00")


def test_godot_balance_csvs_mirror_root_balance_data():
    """Garantir que os CSVs usados pelo Godot estão sincronizados com a raiz"""
    godot_balance_dir = Path("02_godot_project/ip---imperio-patrimonial/data/balance")
    csv_names = [
        "constructions.csv",
        "costs.csv",
        "demand_rules.csv",
        "neighborhoods.csv",
        "occupancy_rules.csv",
        "population_rules.csv",
        "property_types.csv",
        "rent_rules.csv",
        "revenues.csv",
        "region_adjacency.csv",
        "region_unlock_rules.csv",
        "region_upt_distribution.csv",
        "road_infrastructure.csv",
        "stocks.csv",
        "upt.csv",
        "urban_growth_rules.csv",
    ]

    for csv_name in csv_names:
        root_file = BALANCE_DATA_DIR / csv_name
        godot_file = godot_balance_dir / csv_name
        assert godot_file.exists(), f"Arquivo espelhado ausente no Godot: {godot_file}"
        assert godot_file.read_text(encoding="utf-8") == root_file.read_text(encoding="utf-8")


def test_generated_json_balance_files_exist_and_keep_types():
    """Validar JSONs gerados pelo conversor de balanceamento"""
    json_dir = BALANCE_DATA_DIR / "json"
    expected_json_names = {
        "constructions.json",
        "costs.json",
        "credit_rules.json",
        "decay_rules.json",
        "demand_rules.json",
        "governance_rules.json",
        "jobs_rules.json",
        "neighborhoods.json",
        "occupancy_rules.json",
        "population_rules.json",
        "professional_types.json",
        "property_types.json",
        "rent_rules.json",
        "revenues.json",
        "region_adjacency.json",
        "region_unlock_rules.json",
        "region_upt_distribution.json",
        "road_infrastructure.json",
        "stocks.json",
        "tax_rules.json",
        "upt.json",
        "urban_growth_rules.json",
    }

    assert {path.name for path in json_dir.glob("*.json")} == expected_json_names

    property_types = json.loads((json_dir / "property_types.json").read_text(encoding="utf-8"))
    casa_simples = next(row for row in property_types if row["id"] == "casa_simples")
    assert casa_simples["tourism_sensitive"] is False
    assert casa_simples["base_area_m2"] == 55
    assert casa_simples["rent_rate"] == 0.01

    region_distribution = json.loads((json_dir / "region_upt_distribution.json").read_text(encoding="utf-8"))
    assert sum(row["upt_total"] for row in region_distribution) == 11000
    assert sum(row["playable_lots"] for row in region_distribution) == 1990
    assert sum(row["construction_min"] for row in region_distribution) == 1250
    assert sum(row["construction_max"] for row in region_distribution) == 1590

    road_infrastructure = json.loads((json_dir / "road_infrastructure.json").read_text(encoding="utf-8"))
    assert len(road_infrastructure) == 22
    assert next(row for row in road_infrastructure if row["neighborhood_id"] == "porto_azul")["unlock_road_type"] == "via_portuaria"


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
