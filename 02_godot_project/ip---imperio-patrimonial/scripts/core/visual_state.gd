class_name VisualState
extends RefCounted

## Módulo de estado visual de lotes.
##
## Contém toda a lógica de validação, normalização e definição de
## estados visuais. Usado pelo GameState como orquestrador.
##
## Uso:
##   VisualState.is_valid("ativo_concluido")  # true
##   VisualState.get_default("owned", "casa", "")  # "ativo_concluido"

const VALID_STATES: Array[String] = [
	"terreno_vazio",
	"obra_em_andamento",
	"ativo_concluido",
	"area_anexada",
	"area_anexada_concluida",
	"premium_reformado",
	"degradado_abandonado",
	"em_leilao_publico",
	"em_leilao_privado",
	"em_leilao_forcado",
	"em_leilao_concessao",
	"interditado",
	"em_recuperacao",
	"bloqueado"
]

## Verifica se um estado visual é válido.
static func is_valid(visual_state: String) -> bool:
	return visual_state in VALID_STATES

## Retorna o estado visual padrão com base no status, building e planned.
static func get_default(
	status: String,
	building_id: String,
	planned_building_id: String
) -> String:
	match status:
		"blocked":
			return "bloqueado"
		"in_auction":
			return "em_leilao_publico"
		"under_construction":
			return "obra_em_andamento"
	
	if not planned_building_id.is_empty():
		return "obra_em_andamento"
	if not building_id.is_empty():
		return "ativo_concluido"
	return "terreno_vazio"

## Normaliza um estado visual: retorna o atual se válido, senão o padrão.
static func normalize(lot: Dictionary) -> String:
	var current: String = str(lot.get("visual_state", ""))
	if is_valid(current):
		return current
	
	return get_default(
		str(lot.get("status", "")),
		str(lot.get("building_type", "")),
		str(lot.get("planned_building_type", ""))
	)
