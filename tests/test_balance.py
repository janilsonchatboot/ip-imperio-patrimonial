import pytest
import csv
import importlib.util
import json
from pathlib import Path
from decimal import Decimal

# Caminho base para dados de balanceamento
BALANCE_DATA_DIR = Path("data/balance")
CSV2JSON_PATH = Path("scripts/tools/csv2json.py")

BALANCE_CSV_SCHEMAS = {
    "constructions.csv": [
        "id", "type", "level", "upt_cost", "build_time_days", "base_cost",
        "base_monthly_revenue", "base_monthly_cost",
    ],
    "costs.csv": ["id", "category", "monthly_cost_multiplier", "description"],
    "credit_rules.csv": ["id", "description", "value"],
    "decay_rules.csv": ["id", "description", "value"],
    "demand_rules.csv": ["id", "description", "value"],
    "governance_rules.csv": ["id", "description", "value"],
    "jobs_rules.csv": ["id", "description", "value"],
    "neighborhoods.csv": [
        "id", "name", "inspiration", "location_class", "price_m2", "vocation",
        "zone", "market_demand", "tourism_factor",
    ],
    "occupancy_rules.csv": ["id", "visual_state", "occupancy_factor"],
    "population_rules.csv": ["id", "description", "value"],
    "professional_types.csv": [
        "id", "name", "category", "level", "monthly_cost", "operational_bonus",
        "investment_bonus", "required_level", "requires_accountant", "description",
    ],
    "property_types.csv": [
        "id", "name", "category", "business_size", "asset_level",
        "requires_accountant", "maturity_months", "initial_maturity",
        "base_failure_risk", "base_area_m2", "upt_cost", "class_hint",
        "type_multiplier", "construction_cost", "base_class_b_value",
        "base_monthly_rent", "rent_rate", "monthly_cost_rate",
        "tourism_sensitive", "visual_height", "color_offset", "construction_days",
        "fast_track_cost_multiplier", "fast_track_day_factor",
        "max_construction_crews", "min_lot_type", "allow_lot_annexation",
        "allowed_categories", "ideal_vocation", "recommended_class",
        "residential_capacity", "tourism_capacity", "commercial_capacity",
        "jobs_generated", "utility_consumption", "required_professional",
        "operation_regime", "failure_mode", "can_be_stock_asset",
        "strategic_asset_type",
    ],
    "region_adjacency.csv": ["from_region", "to_region", "access_type", "blocked_by", "priority"],
    "region_unlock_rules.csv": [
        "id", "region_id", "unlock_target", "requirement_type", "requirement_id",
        "required_value", "cost", "duration_days", "project_type", "area_release_percent",
    ],
    "region_upt_distribution.csv": [
        "neighborhood_id", "role", "upt_total", "playable_lots",
        "construction_min", "construction_max",
    ],
    "rent_rules.csv": ["id", "description", "factor_type", "value"],
    "revenues.csv": ["id", "category", "formula_notes"],
    "road_infrastructure.csv": [
        "neighborhood_id", "road_access", "street_quality", "main_access",
        "local_road_type", "main_road_type", "unlock_road_type", "logistics_access",
    ],
    "stocks.csv": [
        "id", "ticker", "name", "sector", "initial_price",
        "annual_dividend_yield", "risk", "volatility", "notes",
    ],
    "tax_rules.csv": ["id", "description", "value"],
    "upt.csv": ["id", "name", "upt_value", "max_building_upt", "map_share_percent", "description"],
    "urban_growth_rules.csv": ["id", "description", "value"],
}


def read_csv_rows(path: Path) -> tuple[list[str], list[dict[str, str]]]:
    with path.open(newline="", encoding="utf-8") as csv_file:
        reader = csv.DictReader(csv_file)
        rows = list(reader)
        return list(reader.fieldnames or []), rows


def load_csv2json_module():
    spec = importlib.util.spec_from_file_location("ip_csv2json", CSV2JSON_PATH)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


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


def test_balance_csv_schema_contracts_are_explicit():
    """Garantir contrato mínimo de colunas dos CSVs canônicos."""
    csv_names = {path.name for path in BALANCE_DATA_DIR.glob("*.csv")}
    assert csv_names == set(BALANCE_CSV_SCHEMAS.keys())

    for csv_name, expected_columns in BALANCE_CSV_SCHEMAS.items():
        columns, rows = read_csv_rows(BALANCE_DATA_DIR / csv_name)
        assert columns == expected_columns, f"Schema inesperado em {csv_name}"
        assert rows, f"{csv_name} deve conter ao menos uma linha"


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


def _quantize_money(value: Decimal) -> Decimal:
    return value.quantize(Decimal("0.01"))


def _is_salary_based_residential(row: dict[str, str]) -> bool:
    return row["id"] == "casa_simples" or row["id"].startswith("kitnet") or row["id"].startswith("condominio")


def _salary_based_residential_rent(row: dict[str, str], rent_rules: dict[str, Decimal]) -> Decimal:
    salary_base = rent_rules["minimum_salary_base"]
    building_id = row["id"]
    capacity = Decimal(row["residential_capacity"])
    if building_id == "casa_simples":
        rent_rate = rent_rules["simple_house_salary_rent_rate"]
        people_per_unit = max(Decimal("1"), capacity)
    elif building_id.startswith("condominio"):
        rent_rate = rent_rules["condo_salary_rent_rate"]
        people_per_unit = max(Decimal("1"), rent_rules["condo_people_per_unit"])
    else:
        rent_rate = rent_rules["kitnet_salary_rent_rate"]
        people_per_unit = max(Decimal("1"), rent_rules["kitnet_people_per_unit"])
    total_units = max(Decimal("1"), capacity / people_per_unit)
    return _quantize_money(total_units * salary_base * rent_rate)


def test_property_types_csv_rent_uses_current_rent_rules():
    """Validar regra atual de aluguel-caixa: residencial por salario, demais por CSV"""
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
    _, rent_rule_rows = read_csv_rows(BALANCE_DATA_DIR / "rent_rules.csv")
    tax_rules = {row["id"]: Decimal(row["value"]) for row in tax_rows}
    rent_rules = {row["id"]: Decimal(row["value"]) for row in rent_rule_rows}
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
        if _is_salary_based_residential(row):
            assert rent == _salary_based_residential_rent(row, rent_rules)
        else:
            assert rent > 0
        if row["category"] == "residential":
            assert Decimal(row["monthly_cost_rate"]) == Decimal("0.0012")
            assert tax_rules["residential_property_tax_weak_annual_rate"] == Decimal("0.006")
            assert tax_rules["residential_property_tax_mid_annual_rate"] == Decimal("0.006")
            assert tax_rules["residential_property_tax_strong_annual_rate"] == Decimal("0.006")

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
    assert occupancy["degradado_abandonado"] == Decimal("0.35")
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
    """Simular 60 meses de aluguel-caixa de uma Casa Simples"""
    _, rows = read_csv_rows(BALANCE_DATA_DIR / "property_types.csv")
    _, rent_rule_rows = read_csv_rows(BALANCE_DATA_DIR / "rent_rules.csv")
    casa_simples = next(row for row in rows if row["id"] == "casa_simples")
    rent_rules = {row["id"]: Decimal(row["value"]) for row in rent_rule_rows}

    sale_market_value = Decimal("90186.00")
    monthly_rent = Decimal(casa_simples["base_monthly_rent"])
    monthly_cost = Decimal("270.00")
    monthly_property_tax = sale_market_value * Decimal("0.006") / Decimal("12")
    gross_monthly_rent = monthly_rent + monthly_cost + monthly_property_tax
    net_monthly_income = gross_monthly_rent - monthly_cost - monthly_property_tax
    accumulated_cash = net_monthly_income * Decimal("60")

    assert monthly_rent == _salary_based_residential_rent(casa_simples, rent_rules)
    assert monthly_cost.quantize(Decimal("0.01")) == Decimal("270.00")
    assert monthly_property_tax.quantize(Decimal("0.01")) == Decimal("45.09")
    assert net_monthly_income.quantize(Decimal("0.01")) == Decimal("486.30")
    assert accumulated_cash.quantize(Decimal("0.01")) == Decimal("29178.00")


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

    assert accumulated_60_months.quantize(Decimal("0.01")) == Decimal("14250.00")


def test_godot_balance_csvs_mirror_root_balance_data():
    """Garantir que os CSVs usados pelo Godot estão sincronizados com a raiz"""
    godot_balance_dir = Path("02_godot_project/ip---imperio-patrimonial/data/balance")
    csv_names = sorted(BALANCE_CSV_SCHEMAS.keys())

    for csv_name in csv_names:
        root_file = BALANCE_DATA_DIR / csv_name
        godot_file = godot_balance_dir / csv_name
        assert godot_file.exists(), f"Arquivo espelhado ausente no Godot: {godot_file}"
        assert godot_file.read_text(encoding="utf-8") == root_file.read_text(encoding="utf-8")


def test_generated_json_balance_files_are_current_from_canonical_csvs():
    """Garantir que JSONs gerados não viram fonte paralela desatualizada."""
    csv2json = load_csv2json_module()
    json_dir = BALANCE_DATA_DIR / "json"

    for csv_name in sorted(BALANCE_CSV_SCHEMAS.keys()):
        csv_path = BALANCE_DATA_DIR / csv_name
        json_path = json_dir / f"{csv_path.stem}.json"
        assert json_path.exists(), f"JSON gerado ausente: {json_path}"
        generated_data = csv2json.csv_to_data(str(csv_path))
        saved_data = json.loads(json_path.read_text(encoding="utf-8"))
        assert saved_data == generated_data, f"{json_path} deve ser regenerado a partir de {csv_path}"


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
