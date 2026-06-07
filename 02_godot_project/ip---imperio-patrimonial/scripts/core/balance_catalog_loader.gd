## BalanceCatalogLoader — carregamento e normalização dos CSVs de balanceamento.
##
## Centraliza bootstrap de dados para manter o GameState como aplicador de
## catálogos, não como parser/normalizador de todos os módulos.

extends RefCounted

const BankProcessor := preload("res://scripts/core/bank_processor.gd")
const DataTableLoader := preload("res://scripts/core/data_table_loader.gd")
const ProfessionalProcessor := preload("res://scripts/professionals/professional_processor.gd")
const PropertyCatalogProcessor := preload("res://scripts/core/property_catalog_processor.gd")

static func load_catalogs(paths: Dictionary) -> Dictionary:
	var neighborhood_rows: Array[Dictionary] = DataTableLoader.load_csv_rows(str(paths.get("neighborhoods", "")))
	var region_upt_distribution: Dictionary = DataTableLoader.load_csv_dictionary(str(paths.get("region_upt_distribution", "")), "neighborhood_id")
	var road_infrastructure: Dictionary = DataTableLoader.load_csv_dictionary(str(paths.get("road_infrastructure", "")), "neighborhood_id")
	_apply_region_upt_distribution_to_neighborhoods(neighborhood_rows, region_upt_distribution)
	_apply_road_infrastructure_to_neighborhoods(neighborhood_rows, road_infrastructure)

	var tax_rules: Dictionary = DataTableLoader.load_csv_dictionary(str(paths.get("tax_rules", "")), "id")
	var rent_rules: Dictionary = DataTableLoader.load_csv_dictionary(str(paths.get("rent_rules", "")), "id")
	var catalogs := {
		"rent_rules": rent_rules,
		"upt_lot_types": DataTableLoader.load_csv_dictionary(str(paths.get("upt", "")), "id"),
		"neighborhood_rows": neighborhood_rows,
		"region_upt_distribution": region_upt_distribution,
		"road_infrastructure": road_infrastructure,
		"neighborhoods": DataTableLoader.rows_to_dictionary(neighborhood_rows, "id"),
		"population_rules": DataTableLoader.load_csv_dictionary(str(paths.get("population_rules", "")), "id"),
		"demand_rules": DataTableLoader.load_csv_dictionary(str(paths.get("demand_rules", "")), "id"),
		"occupancy_rules": DataTableLoader.load_csv_dictionary(str(paths.get("occupancy_rules", "")), "id"),
		"urban_growth_rules": DataTableLoader.load_csv_dictionary(str(paths.get("urban_growth_rules", "")), "id"),
		"jobs_rules": DataTableLoader.load_csv_dictionary(str(paths.get("jobs_rules", "")), "id"),
		"decay_rules": DataTableLoader.load_csv_dictionary(str(paths.get("decay_rules", "")), "id"),
		"tax_rules": tax_rules,
		"credit_rules": BankProcessor._get_rules(),
		"governance_rules": DataTableLoader.load_csv_dictionary(str(paths.get("governance_rules", "")), "id"),
		"professional_types": ProfessionalProcessor.load_professional_types(),
		"region_adjacency_rows": DataTableLoader.load_csv_rows(str(paths.get("region_adjacency", ""))),
		"region_unlock_rules": DataTableLoader.load_csv_dictionary(str(paths.get("region_unlock_rules", "")), "id"),
		"building_types": PropertyCatalogProcessor.load_property_types(str(paths.get("property_types", "")), tax_rules, rent_rules),
		"stock_types": DataTableLoader.load_csv_dictionary(str(paths.get("stocks", "")), "ticker")
	}
	catalogs["errors"] = _build_catalog_errors(catalogs, paths)
	return catalogs

static func _apply_region_upt_distribution_to_neighborhoods(neighborhood_rows: Array[Dictionary], region_upt_distribution: Dictionary) -> void:
	if region_upt_distribution.is_empty():
		return

	for index in range(neighborhood_rows.size()):
		var row: Dictionary = neighborhood_rows[index].duplicate(true)
		var neighborhood_id: String = str(row.get("id", ""))
		var distribution: Dictionary = region_upt_distribution.get(neighborhood_id, {})
		if distribution.is_empty():
			continue
		row["upt_total_reference"] = int(distribution.get("upt_total", 0))
		row["playable_lots_reference"] = int(distribution.get("playable_lots", 0))
		row["construction_min_reference"] = int(distribution.get("construction_min", 0))
		row["construction_max_reference"] = int(distribution.get("construction_max", 0))
		neighborhood_rows[index] = row

static func _apply_road_infrastructure_to_neighborhoods(neighborhood_rows: Array[Dictionary], road_infrastructure: Dictionary) -> void:
	if road_infrastructure.is_empty():
		return

	for index in range(neighborhood_rows.size()):
		var row: Dictionary = neighborhood_rows[index].duplicate(true)
		var neighborhood_id: String = str(row.get("id", ""))
		var road_data: Dictionary = road_infrastructure.get(neighborhood_id, {})
		if road_data.is_empty():
			continue
		row["road_access"] = str(road_data.get("road_access", "local"))
		row["street_quality"] = int(road_data.get("street_quality", 50))
		row["main_access"] = int(road_data.get("main_access", 0))
		row["local_road_type"] = str(road_data.get("local_road_type", "rua_simples"))
		row["main_road_type"] = str(road_data.get("main_road_type", "avenida"))
		row["unlock_road_type"] = str(road_data.get("unlock_road_type", "rua_simples"))
		row["logistics_access"] = int(road_data.get("logistics_access", 0))
		neighborhood_rows[index] = row

static func _build_catalog_errors(catalogs: Dictionary, paths: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	_add_empty_catalog_error(errors, catalogs, "building_types", "Nenhum imóvel carregado de %s" % str(paths.get("property_types", "")))
	_add_empty_catalog_error(errors, catalogs, "stock_types", "Nenhuma ação carregada de %s" % str(paths.get("stocks", "")))
	_add_empty_catalog_error(errors, catalogs, "credit_rules", "Nenhuma regra de crédito carregada.")
	_add_empty_catalog_error(errors, catalogs, "upt_lot_types", "Nenhuma regra de UPT carregada de %s" % str(paths.get("upt", "")))
	_add_empty_catalog_error(errors, catalogs, "neighborhoods", "Nenhum bairro carregado de %s" % str(paths.get("neighborhoods", "")))
	_add_empty_catalog_error(errors, catalogs, "region_unlock_rules", "Nenhuma regra de desbloqueio regional carregada de %s" % str(paths.get("region_unlock_rules", "")))
	_add_empty_catalog_error(errors, catalogs, "road_infrastructure", "Nenhuma regra de malha viária carregada de %s" % str(paths.get("road_infrastructure", "")))
	return errors

static func _add_empty_catalog_error(errors: Array[String], catalogs: Dictionary, key: String, message: String) -> void:
	var value = catalogs.get(key, {})
	if typeof(value) == TYPE_DICTIONARY and (value as Dictionary).is_empty():
		errors.append(message)
