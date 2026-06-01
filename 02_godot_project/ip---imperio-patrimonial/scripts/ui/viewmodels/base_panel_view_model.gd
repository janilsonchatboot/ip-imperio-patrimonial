## BasePanelViewModel — Classe Base para ViewModels de Painéis
##
## Fornece métodos utilitários estáticos para formatação de dados
## que serão consumidos pelos painéis da UI.
##
## Uso:
##   var vm_data := LotPanelViewModel.build(lot_data, building_data)
##   %MyLabel.text = vm_data.title
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela
## - Painel (View) renderiza e emite intenção
## - Ação do jogador → GameState (não passa pelo ViewModel)

extends RefCounted
class_name BasePanelViewModel

# ═══════════════════════════════════════════
# Formatação Monetária
# ═══════════════════════════════════════════

## Formata valor como moeda no padrão brasileiro (R$ 1.234,56).
static func format_money(value: float) -> String:
	var abs_value: float = absf(value)
	var sign: String = "-" if value < 0.0 else ""

	var int_part: int = int(floor(abs_value))
	var dec_part: int = int(round((abs_value - float(int_part)) * 100.0))

	# Formata parte inteira com separadores de milhar
	var int_str: String = str(int_part)
	var formatted_int: String = ""
	var len: int = int_str.length()
	for i: int in range(len):
		if i > 0 and (len - i) % 3 == 0:
			formatted_int += "."
		formatted_int += int_str[i]

	return "%sR$ %s,%02d" % [sign, formatted_int, dec_part]

## Formata valor como moeda curta (R$ 1.234).
static func format_money_short(value: float) -> String:
	if absf(value) >= 1000000.0:
		return "R$ %.1fM" % (value / 1000000.0)
	elif absf(value) >= 1000.0:
		return "R$ %.1fK" % (value / 1000.0)
	return format_money(value)

# ═══════════════════════════════════════════
# Formatação Percentual
# ═══════════════════════════════════════════

## Formata valor como percentual (12,34%).
static func format_percent(value: float) -> String:
	return "%.2f%%" % value

# ═══════════════════════════════════════════
# Extração Segura de Dados
# ═══════════════════════════════════════════

## Extrai string de um Dictionary com fallback.
static func safe_string(data: Dictionary, key: String, fallback: String = "") -> String:
	if not data.has(key):
		return fallback
	var raw = data[key]
	if raw is String:
		return raw
	if raw is float or raw is int:
		return str(raw)
	return fallback

## Extrai float de um Dictionary com fallback.
static func safe_float(data: Dictionary, key: String, fallback: float = 0.0) -> float:
	if not data.has(key):
		return fallback
	var raw = data[key]
	if raw is float:
		return raw
	if raw is int:
		return float(raw)
	if raw is String:
		return float(raw)
	return fallback

## Extrai int de um Dictionary com fallback.
static func safe_int(data: Dictionary, key: String, fallback: int = 0) -> int:
	if not data.has(key):
		return fallback
	var raw = data[key]
	if raw is int:
		return raw
	if raw is float:
		return int(raw)
	if raw is String:
		return int(raw)
	return fallback

## Extrai bool de um Dictionary com fallback.
static func safe_bool(data: Dictionary, key: String, fallback: bool = false) -> bool:
	if not data.has(key):
		return fallback
	var raw = data[key]
	if raw is bool:
		return raw
	if raw is int:
		return raw != 0
	return fallback

# ═══════════════════════════════════════════
# Utilitários de Tradução/Status
# ═══════════════════════════════════════════

## Traduz status de lote para português.
static func translate_lot_status(status: String) -> String:
	match status:
		"available":
			return "Disponível"
		"owned":
			return "Comprado"
		"blocked":
			return "Bloqueado"
		"in_auction":
			return "Em leilão"
		"under_construction":
			return "Obra em andamento"
		_:
			return status.capitalize()

## Traduz estado visual para português.
static func translate_visual_state(visual_state: String) -> String:
	match visual_state:
		"terreno_vazio":
			return "Terreno vazio"
		"obra_em_andamento":
			return "Obra em andamento"
		"ativo_concluido":
			return "Ativo concluído"
		"premium_reformado":
			return "Premium/reformado"
		"degradado_abandonado":
			return "Degradado/abandonado"
		"em_leilao_publico", "em_leilao_privado", "em_leilao_forcado", "em_leilao_concessao":
			return "Em leilão"
		"em_leilao_privado_aguardando_vendedor":
			return "Aguardando vendedor"
		"interditado":
			return "Interditado"
		"em_recuperacao":
			return "Em recuperação"
		"bloqueado":
			return "Bloqueado"
		_:
			return visual_state.capitalize()

## Traduz ID de proprietário para exibição.
static func translate_owner(owner_id: String) -> String:
	if owner_id.is_empty():
		return "Império"
	if owner_id == "player":
		return "Jogador"
	return owner_id
