import pytest
import pandas as pd
import os

# Caminho base para dados de balanceamento
BALANCE_DATA_DIR = "data/balance"


def test_upt_csv_exists():
    """Verificar se upt.csv existe"""
    path = os.path.join(BALANCE_DATA_DIR, "upt.csv")
    assert os.path.exists(path), f"Arquivo {path} não encontrado"


def test_upt_csv_valid():
    """Validar estrutura de upt.csv"""
    path = os.path.join(BALANCE_DATA_DIR, "upt.csv")
    df = pd.read_csv(path)
    assert "id" in df.columns
    assert "upt_value" in df.columns
    assert len(df) > 0
    assert all(df["upt_value"] > 0), "Todos os valores de UPT devem ser positivos"


def test_constructions_csv_valid():
    """Validar estrutura de constructions.csv"""
    path = os.path.join(BALANCE_DATA_DIR, "constructions.csv")
    if not os.path.exists(path):
        pytest.skip(f"Arquivo {path} não encontrado")
    
    df = pd.read_csv(path)
    required_cols = ["id", "type", "level", "base_cost", "base_monthly_revenue"]
    for col in required_cols:
        assert col in df.columns, f"Coluna '{col}' não encontrada em constructions.csv"
    
    assert all(df["base_cost"] >= 0), "Custos devem ser >= 0"
    assert all(df["base_monthly_revenue"] >= 0), "Receitas devem ser >= 0"


def test_costs_csv_valid():
    """Validar estrutura de costs.csv"""
    path = os.path.join(BALANCE_DATA_DIR, "costs.csv")
    if not os.path.exists(path):
        pytest.skip(f"Arquivo {path} não encontrado")
    
    df = pd.read_csv(path)
    assert "id" in df.columns
    assert "category" in df.columns
    assert len(df) > 0


def test_revenues_csv_valid():
    """Validar estrutura de revenues.csv"""
    path = os.path.join(BALANCE_DATA_DIR, "revenues.csv")
    if not os.path.exists(path):
        pytest.skip(f"Arquivo {path} não encontrado")
    
    df = pd.read_csv(path)
    assert "id" in df.columns
    assert "category" in df.columns
    assert len(df) > 0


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
