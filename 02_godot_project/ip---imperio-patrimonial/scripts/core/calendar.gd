extends RefCounted

const DAYS_PER_MONTH := 30
const MONTHS_PER_YEAR := 12

static func advance_day(day: int, month: int, year: int) -> Dictionary:
	var next_day := day + 1
	var next_month := month
	var next_year := year
	var month_changed := false
	var year_changed := false

	if next_day > DAYS_PER_MONTH:
		next_day = 1
		next_month += 1
		month_changed = true

	if next_month > MONTHS_PER_YEAR:
		next_month = 1
		next_year += 1
		year_changed = true

	return {
		"day": next_day,
		"month": next_month,
		"year": next_year,
		"month_changed": month_changed,
		"year_changed": year_changed
	}

static func format_date(day: int, month: int, year: int) -> String:
	return "Ano %d, Mês %d, Dia %d" % [year, month, day]

static func format_time(hour: int, minute: int = 0, second: int = 0) -> String:
	return "%02d:%02d" % [clampi(hour, 0, 23), clampi(minute, 0, 59)]

static func format_date_time(day: int, month: int, year: int, hour: int, minute: int = 0, second: int = 0) -> String:
	return "%s %s" % [format_date(day, month, year), format_time(hour, minute, second)]
