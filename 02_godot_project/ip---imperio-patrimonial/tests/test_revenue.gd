extends GutTest

func _calculate_hotel_revenue(base_monthly_revenue: float, occupancy_percent: float) -> float:
    return base_monthly_revenue * occupancy_percent

func test_hotel_revenue_high_season():
    var base = 2000.0
    var occupancy = 0.9
    var rev = _calculate_hotel_revenue(base, occupancy)
    assert_true(floats_equal(rev, 1800.0))

func test_hotel_revenue_low_season():
    var base = 2000.0
    var occupancy = 0.3
    var rev = _calculate_hotel_revenue(base, occupancy)
    assert_true(floats_equal(rev, 600.0))

func floats_equal(a: float, b: float, eps: float = 0.001) -> bool:
    return abs(a - b) <= eps
