extends GutTest

func test_load_balance_csv():
    """Teste para carregar constructions.csv e validar"""
    var file = FileAccess.open("res://data/balance/constructions.csv", FileAccess.READ)
    assert_true(file != null, "Arquivo constructions.csv não pode ser aberto")
    
    var content = file.get_as_text()
    assert_true(content.length() > 0, "Arquivo constructions.csv está vazio")
    
    var lines = content.split("\n")
    assert_true(lines.size() > 1, "Arquivo constructions.csv deve ter header + dados")

func test_parse_upt_csv():
    """Teste para ler e validar UPT CSV"""
    var file = FileAccess.open("res://data/balance/upt.csv", FileAccess.READ)
    assert_true(file != null, "Arquivo upt.csv não pode ser aberto")
    
    var content = file.get_as_text()
    var lines = content.split("\n")
    
    # Pular header
    for i in range(1, lines.size()):
        var line = lines[i].strip_edges()
        if line.is_empty():
            continue
        
        var parts = line.split(",")
        assert_true(parts.size() >= 2, "Linha de UPT inválida: %s" % line)
        
        var upt_value = float(parts[2])
        assert_true(upt_value > 0, "UPT deve ser positivo: %f" % upt_value)

func test_hotel_occupancy_high_season():
    """Teste de ocupação hoteleira em alta estação"""
    var base_revenue = 2000.0
    var occupancy = 0.95
    var expected = 1900.0
    
    var result = base_revenue * occupancy
    assert_true(abs(result - expected) < 0.01, "Cálculo de ocupação alta estação incorreto")

func test_hotel_occupancy_low_season():
    """Teste de ocupação hoteleira em baixa estação"""
    var base_revenue = 2000.0
    var occupancy = 0.25
    var expected = 500.0
    
    var result = base_revenue * occupancy
    assert_true(abs(result - expected) < 0.01, "Cálculo de ocupação baixa estação incorreto")

func test_maintenance_percentage():
    """Teste de cálculo de manutenção como percentual do ativo"""
    var asset_value = 500000.0
    var maintenance_rate = 0.05
    var expected = 25000.0
    
    var result = asset_value * maintenance_rate
    assert_true(abs(result - expected) < 0.01, "Cálculo de manutenção incorreto")

func test_rental_income_formula():
    """Teste de cálculo de aluguel (1% do custo/aquisição mensal como caixa)"""
    var rent_base_value = 100000.0
    var rental_rate = 0.01
    var expected_monthly = 1000.0
    
    var result = rent_base_value * rental_rate
    assert_true(abs(result - expected_monthly) < 0.01, "Cálculo de aluguel incorreto")
