## RegionViewModel — ViewModel do Painel Regional
##
## Transforma dados crus de população, demanda e crescimento
## regional em dados prontos para o RegionInfoPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name RegionViewModel

# ═══════════════════════════════════════════
# Constants — Cores
# ═══════════════════════════════════════════

## Cores para as barras de progresso.
const BAR_COLORS := {
	"population": Color(0.3, 0.5, 0.9),
	"commerce_demand": Color(0.8, 0.6, 0.3),
	"service_demand": Color(0.8, 0.6, 0.3),
	"employment": Color(0.3, 0.8, 0.5),
	"growth": Color(0.3, 0.8, 0.5),
	"decay": Color(0.9, 0.3, 0.3),
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o RegionInfoPanel.
##
## [param regions] Dictionary mapeando nome do bairro -> dados.
##   Ex: { "Centro": { "population_pct": 68.0, "population": 3400,
##                      "capacity": 5000, "employment": 1240,
##                      "commerce_demand": 82.0, "service_demand": 74.0,
##                      "growth_pct": 4.2, "decay_pct": 12.0 } }
##
## [return] Dictionary formatado.
static func build(regions: Dictionary) -> Dictionary:
	var region_list: Array[Dictionary] = []
	var total_population: int = 0
	var total_employment: int = 0
	var region_count: int = 0

	for region_name: String in regions.keys():
		var data: Dictionary = regions[region_name] as Dictionary
		if data.is_empty():
			continue

		var population: int = BasePanelViewModel.safe_int(data, "population", 0)
		var capacity: int = BasePanelViewModel.safe_int(data, "capacity", 1)
		var population_pct: float = BasePanelViewModel.safe_float(data, "population_pct", float(population) / float(max(capacity, 1)) * 100.0)
		var employment: int = BasePanelViewModel.safe_int(data, "employment", 0)
		var commerce_demand: float = BasePanelViewModel.safe_float(data, "commerce_demand", 0.0)
		var service_demand: float = BasePanelViewModel.safe_float(data, "service_demand", 0.0)
		var growth_pct: float = BasePanelViewModel.safe_float(data, "growth_pct", 0.0)
		var decay_pct: float = BasePanelViewModel.safe_float(data, "decay_pct", 0.0)
		var location_class: String = BasePanelViewModel.safe_string(data, "location_class", "---")

		total_population += population
		total_employment += employment
		region_count += 1

		region_list.append({
			"name": region_name,
			"class": location_class,
			"population": population,
			"capacity": capacity,
			"population_pct": clampf(population_pct, 0.0, 100.0),
			"population_label": "%d / %d" % [population, capacity],
			"population_bar_color": BAR_COLORS.population,
			"employment": employment,
			"employment_label": str(employment),
			"employment_bar_color": BAR_COLORS.employment,
			"commerce_demand": clampf(commerce_demand, 0.0, 100.0),
			"commerce_demand_label": "%s" % BasePanelViewModel.format_percent(commerce_demand),
			"commerce_bar_color": BAR_COLORS.commerce_demand,
			"service_demand": clampf(service_demand, 0.0, 100.0),
			"service_demand_label": "%s" % BasePanelViewModel.format_percent(service_demand),
			"service_bar_color": BAR_COLORS.service_demand,
			"growth_pct": growth_pct,
			"growth_label": "%+.1f%%" % growth_pct,
			"growth_color": Color(0.3, 0.9, 0.3) if growth_pct >= 0 else Color(0.9, 0.3, 0.3),
			"decay_pct": decay_pct,
			"decay_label": "%s" % BasePanelViewModel.format_percent(decay_pct),
			"decay_color": Color(0.9, 0.3, 0.3) if decay_pct > 0 else Color(0.3, 0.9, 0.3),
		})

	# Ordena por população decrescente
	region_list.sort_custom(func(a, b): return a.population > b.population)

	return {
		"region_list": region_list,
		"count": region_count,
		"total_population": total_population,
		"total_population_label": "População total: %d" % total_population,
		"total_employment": total_employment,
		"total_employment_label": "Empregos totais: %d" % total_employment,
		"has_regions": not regions.is_empty(),
		"empty_text": "Nenhuma região disponível.",
	}
