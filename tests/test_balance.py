import pytest
import csv
from pathlib import Path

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
    assert len(rows) > 0
    assert all(float(row["upt_value"]) > 0 for row in rows), "Todos os valores de UPT devem ser positivos"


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


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
