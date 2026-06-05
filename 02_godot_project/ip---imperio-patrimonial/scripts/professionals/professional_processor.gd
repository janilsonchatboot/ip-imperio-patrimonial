extends RefCounted

# ProfessionalProcessor — Catálogo e regras de Profissionais
#
# Módulo 17 — gerencia tipos de profissional, validação de contratação,
# cálculo de bônus e lógica de custos mensais.
#
# Padrão RefCounted estático (Módulo 6):
# recebe dados, processa regras, retorna resultados para o GameState aplicar.
#
# GameState chama:
#   load_professional_types() — na inicialização
#   get_professional_type() — consulta tipo individual
#   can_hire_professional() — valida contratação
#   get_professionals_for_level() — lista disponíveis por nível

const Participant := preload("res://scripts/participants/participant.gd")
const PARTICIPANTS_CSV := "res://data/balance/professional_types.csv"

const PERSON_FIRST_NAMES := [
	"Helena",
	"Otavio",
	"Livia",
	"Marcos",
	"Clara",
	"Rafael",
	"Beatriz",
	"Ana",
	"Camila",
	"Renato",
	"Isadora",
	"Mateus",
	"Laura",
	"Vitor",
	"Sofia",
	"Caio",
]

const PERSON_LAST_NAMES := [
	"Monteiro",
	"Vasconcelos",
	"Alencar",
	"Duarte",
	"Figueiredo",
	"Barros",
	"Cavalcanti",
	"Nogueira",
	"Medeiros",
	"Siqueira",
	"Valenca",
	"Tavares",
]

# ═══════════════════════════════════════════════════════════
# API Pública
# ═══════════════════════════════════════════════════════════

## Carrega o catálogo de profissionais do CSV.
## Retorna: Dictionary { "tipo_id": {dados}, ... }
static func load_professional_types() -> Dictionary:
	var types: Dictionary = {}
	var file := FileAccess.open(PARTICIPANTS_CSV, FileAccess.READ)
	if file == null:
		push_warning("ProfessionalProcessor: CSV nao encontrado: %s" % PARTICIPANTS_CSV)
		return types

	# Pula cabeçalho
	var header := file.get_csv_line()
	if header.is_empty():
		return types

	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.is_empty() or line.size() < 7:
			continue

		var entry := {
			"id": str(line[0]).strip_edges(),
			"name": str(line[1]).strip_edges(),
			"category": str(line[2]).strip_edges(),
			"level": int(line[3]),
			"monthly_cost": float(line[4]),
			"operational_bonus": int(line[5]),
			"investment_bonus": int(line[6]),
			"required_player_level": int(line[7]) if line.size() > 7 else 1,
			"requires_accountant": bool(int(line[8])) if line.size() > 8 else false,
			"description": str(line[9]).strip_edges().trim_prefix("\"").trim_suffix("\"") if line.size() > 9 else ""
		}
		entry["person_name"] = build_person_name(str(entry["id"]))
		types[entry["id"]] = entry

	file.close()
	return types

## Retorna um tipo de profissional pelo ID.
static func get_professional_type(professional_types: Dictionary, type_id: String) -> Dictionary:
	return professional_types.get(type_id, {})

## Valida se um participante pode contratar um profissional.
##
## Parâmetros:
##   participant: Dictionary — dados do participante
##   professional_type: Dictionary — tipo do profissional (do catálogo)
##   professional_types: Dictionary — catálogo completo
##
## Retorna:
##   {
##     "allowed": bool,
##     "reason": String  # vazio se permitido
##   }
static func can_hire_professional(
	participant: Dictionary,
	professional_type: Dictionary,
	professional_types: Dictionary
) -> Dictionary:
	if professional_type.is_empty():
		return {"allowed": false, "reason": "Tipo de profissional inexistente."}

	var participant_level := int(participant.get("level", 1))
	var required_player_level := int(professional_type.get("required_player_level", 1))

	# Verifica nível mínimo do participante
	if participant_level < required_player_level:
		return {"allowed": false, "reason": "Nivel insuficiente. Requer nivel %d (atual: %d)." % [required_player_level, participant_level]}

	# Verifica se já contratou este tipo
	var professionals: Array = participant.get("professionals", [])
	var type_id := str(professional_type.get("id", ""))
	for prof in professionals:
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		if str(prof.get("type_id", "")) == type_id:
			return {"allowed": false, "reason": "Profissional ja contratado."}

	# Verifica se pode pagar (opcional, GameState decide)
	var monthly_cost := float(professional_type.get("monthly_cost", 0.0))
	var cash := float(participant.get("cash", 0.0))

	return {"allowed": true, "reason": ""}

## Lista profissionais disponíveis para um dado nível de participante.
## Retorna: Array de dicionários do catálogo.
static func get_professionals_for_level(
	professional_types: Dictionary,
	participant_level: int
) -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for ptype in professional_types.values():
		if typeof(ptype) != TYPE_DICTIONARY:
			continue
		if int(ptype.get("required_player_level", 1)) <= participant_level:
			available.append(ptype.duplicate(true))
	return available

## Calcula o custo mensal total de profissionais de um participante.
static func calculate_total_cost(participant: Dictionary, professional_types: Dictionary) -> float:
	var total := 0.0
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var type_id := str(prof.get("type_id", ""))
		var ptype: Dictionary = professional_types.get(type_id, {})
		total += float(ptype.get("monthly_cost", prof.get("monthly_cost", 0.0)))
	return total

## Calcula o bônus operacional (limite de leilões) de todos os profissionais contratados.
static func calculate_operational_bonus(participant: Dictionary, professional_types: Dictionary) -> int:
	var total := 0
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var type_id := str(prof.get("type_id", ""))
		var ptype: Dictionary = professional_types.get(type_id, {})
		total += int(ptype.get("operational_bonus", 0))
	return total

## Calcula o bônus de investimento (limite de ações) de todos os profissionais contratados.
static func calculate_investment_bonus(participant: Dictionary, professional_types: Dictionary) -> int:
	var total := 0
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var type_id := str(prof.get("type_id", ""))
		var ptype: Dictionary = professional_types.get(type_id, {})
		total += int(ptype.get("investment_bonus", 0))
	return total

## Cria um dicionário de profissional contratado (para adicionar ao array do participant).
## Retorna o dicionário que será inserido via Participant.add_professional().
static func create_hired_professional(professional_type: Dictionary) -> Dictionary:
	return {
		"type_id": str(professional_type.get("id", "")),
		"name": str(professional_type.get("name", "")),
		"person_name": str(professional_type.get("person_name", build_person_name(str(professional_type.get("id", ""))))),
		"category": str(professional_type.get("category", "")),
		"level": int(professional_type.get("level", 1)),
		"monthly_cost": float(professional_type.get("monthly_cost", 0.0)),
		"operational_bonus": int(professional_type.get("operational_bonus", 0)),
		"investment_bonus": int(professional_type.get("investment_bonus", 0)),
		"hired_date": "",
		"active": true
	}

static func build_person_name(type_id: String) -> String:
	var seed := int(type_id.hash())
	if seed < 0:
		seed = -seed
	var first: String = str(PERSON_FIRST_NAMES[seed % PERSON_FIRST_NAMES.size()])
	var last: String = str(PERSON_LAST_NAMES[int(seed / PERSON_FIRST_NAMES.size()) % PERSON_LAST_NAMES.size()])
	return "%s %s" % [first, last]

## Aplica contratação de profissional em um participante.
## Retorna participante atualizado e metadados para GameState persistir/emitir evento.
static func hire_professional_for_participant(
	participant: Dictionary,
	professional_type: Dictionary,
	professional_types: Dictionary,
	transaction: Dictionary
) -> Dictionary:
	if professional_type.is_empty():
		return {"ok": false, "reason": "Tipo de profissional inexistente."}
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente."}

	var validation := can_hire_professional(participant, professional_type, professional_types)
	if not bool(validation.get("allowed", false)):
		return {"ok": false, "reason": str(validation.get("reason", "Contratacao nao permitida."))}

	var monthly_cost := float(professional_type.get("monthly_cost", 0.0))
	var cash := float(participant.get("cash", 0.0))
	if cash < monthly_cost:
		return {"ok": false, "reason": "Caixa insuficiente para pagar o profissional (R$ %.2f/mes)." % monthly_cost}

	var hired := create_hired_professional(professional_type)
	var updated := Participant.add_professional(participant, hired)
	if not transaction.is_empty():
		updated = Participant.record_transaction(updated, transaction)

	return {
		"ok": true,
		"participant": updated,
		"professional_type": str(professional_type.get("id", "")),
		"professional_name": str(hired.get("person_name", professional_type.get("name", ""))),
		"professional": hired,
		"monthly_cost": monthly_cost
	}

## Remove um profissional contratado de um participante.
## Retorna participante atualizado e metadados para GameState persistir/emitir evento.
static func fire_professional_from_participant(participant: Dictionary, type_id: String) -> Dictionary:
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente."}

	var professionals: Array = participant.get("professionals", []).duplicate(true)
	var removed := false
	var removed_cost := 0.0
	var removed_name := ""

	for i in range(professionals.size() - 1, -1, -1):
		var prof = professionals[i]
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		if str(prof.get("type_id", "")) == type_id:
			removed_cost = float(prof.get("monthly_cost", 0.0))
			removed_name = str(prof.get("person_name", prof.get("name", type_id)))
			professionals.remove_at(i)
			removed = true
			break

	if not removed:
		return {"ok": false, "reason": "Profissional nao encontrado entre os contratados.", "type_id": type_id}

	var updated := participant.duplicate(true)
	updated["professionals"] = professionals
	updated = Participant.refresh_financials(updated)

	return {
		"ok": true,
		"participant": updated,
		"professional_type": type_id,
		"professional_name": removed_name,
		"monthly_cost": removed_cost
	}

## Verifica se um participante possui contador contratado.
static func has_accountant(participant: Dictionary) -> bool:
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		if str(prof.get("category", "")) == "contador":
			return true
	return false

## Verifica se um participante possui gerente contratado.
static func has_manager(participant: Dictionary) -> bool:
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		if str(prof.get("category", "")) == "gerente":
			return true
	return false

## Retorna lista de categorias de profissionais que um participante possui.
static func get_hired_categories(participant: Dictionary) -> Array[String]:
	var categories: Array[String] = []
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var cat := str(prof.get("category", ""))
		if not cat.is_empty() and not categories.has(cat):
			categories.append(cat)
	return categories
