extends RefCounted

# TourismSeasonProcessor — annual tourism seasonality baseline.
#
# Module 9 owns the seasonality curve. AnnualCycleProcessor only aggregates
# this payload for reports, Gazeta and future tourism revenue rules.

const MONTH_NAMES: Array[String] = [
	"Janeiro",
	"Fevereiro",
	"Marco",
	"Abril",
	"Maio",
	"Junho",
	"Julho",
	"Agosto",
	"Setembro",
	"Outubro",
	"Novembro",
	"Dezembro"
]

static func build_annual_seasonality_summary(year: int) -> Dictionary:
	var months: Array[Dictionary] = []
	var occupancy_sum := 0.0
	var high_season_months := 0
	var low_season_months := 0

	for month in range(1, 13):
		var profile := get_month_profile(month)
		months.append(profile)
		var occupancy := float(profile.get("occupancy_factor", 0.0))
		occupancy_sum += occupancy
		if occupancy >= 0.75:
			high_season_months += 1
		elif occupancy <= 0.30:
			low_season_months += 1

	return {
		"year": year,
		"months": months,
		"average_occupancy_factor": occupancy_sum / 12.0,
		"high_season_months": high_season_months,
		"low_season_months": low_season_months,
		"rule_version": "tourism_seasonality_v0_1"
	}


static func get_month_profile(month: int) -> Dictionary:
	var normalized_month := clampi(month, 1, 12)
	var name := MONTH_NAMES[normalized_month - 1]
	match normalized_month:
		12, 1:
			return _profile(normalized_month, name, "alta_temporada", 0.95, "verao_fim_de_ano")
		2, 11:
			return _profile(normalized_month, name, "transicao_forte", 0.75, "pos_verao_ou_subida_fim_de_ano")
		6, 7:
			return _profile(normalized_month, name, "ferias_meio_ano", 0.50, "ferias_feriados")
		10:
			return _profile(normalized_month, name, "retomada", 0.45, "subida_para_fim_de_ano")
		_:
			return _profile(normalized_month, name, "baixa_temporada", 0.25, "baixa_estacao")


static func _profile(month: int, name: String, season: String, occupancy_factor: float, reason: String) -> Dictionary:
	return {
		"month": month,
		"name": name,
		"season": season,
		"occupancy_factor": occupancy_factor,
		"reason": reason
	}
