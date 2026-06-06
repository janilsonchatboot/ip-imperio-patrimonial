## PopulationNewsConnector — Conecta eventos de População à Gazeta
##
## Monitora o evento regional_population_updated e publica notícias na
## Gazeta quando mudanças significativas ocorrem:
##   - Bairro atinge ocupação ≥ 90%
##   - Bairro cai para ocupação ≤ 30%
##   - População cruza marcos de 100, 500, 1000, 5000 habitantes
##   - Score de crescimento atinge nível "Alto" (≥ 0.5) ou "Crítico" (≥ 1.0)
##   - Primeira vez que um bairro recebe população
##   - Bairro atinge superávit ou déficit crítico de empregos (Step D)
##   - Bairro atinge score de degradação crítico (Step E)
##   - Bairro melhora significativamente o score de degradação (Step E)
##   - Bairro muda vocação dinâmica por demanda, turismo, logística ou degradação (Step G)
##
## Uso: Instanciado pelo GameState na inicialização.

extends RefCounted

const IMPORTANCE_HIGH := 3
const IMPORTANCE_MEDIUM := 2
const IMPORTANCE_LOW := 1

var _previous_population: Dictionary = {}
var _milestones_tracked: Dictionary = {}  # neighborhood_id: [crossed_milestones]

func start() -> void:
	"""Registra os ouvintes de eventos. Deve ser chamado após EventBus estar pronto."""
	EventBus.subscribe("regional_population_updated", _on_regional_population_updated)

func stop() -> void:
	"""Remove ouvintes."""
	EventBus.unsubscribe("regional_population_updated", _on_regional_population_updated)

func _on_regional_population_updated(data: Dictionary) -> void:
	"""Callback do evento regional_population_updated."""
	if not _gazeta_available():
		return

	var regions: Dictionary = data.get("regions", {})
	if regions.is_empty():
		return

	var gazeta_node = _get_gazeta()

	for region_id in regions.keys():
		var current: Dictionary = regions.get(region_id, {})
		if current.is_empty():
			continue

		var previous: Dictionary = _previous_population.get(region_id, {})
		var neighborhood_name := str(current.get("neighborhood_name", region_id))

		_check_occupancy_change(region_id, neighborhood_name, current, previous, gazeta_node)
		_check_population_milestone(region_id, neighborhood_name, current, gazeta_node)
		_check_growth_threshold(region_id, neighborhood_name, current, previous, gazeta_node)
		_check_jobs_threshold(region_id, neighborhood_name, current, previous, gazeta_node)
		_check_decay_change(region_id, neighborhood_name, current, previous, gazeta_node)
		_check_vocation_change(region_id, neighborhood_name, current, previous, gazeta_node)

	_previous_population = regions.duplicate(true)

func _check_occupancy_change(
	_region_id: String,
	neighborhood_name: String,
	current: Dictionary,
	previous: Dictionary,
	gazeta_node
) -> void:
	"""Publica notícia se a ocupação cruzou limiares críticos."""
	var current_occupancy := float(current.get("occupancy_rate", 0.0))
	var previous_occupancy := float(previous.get("occupancy_rate", 0.0))
	var capacity := int(current.get("population_capacity", 0))

	if capacity <= 0:
		return

	if previous_occupancy < 0.9 and current_occupancy >= 0.9:
		_publish_news(
			gazeta_node,
			"Bairro %s atinge ocupação quase total" % neighborhood_name,
			"O bairro %s atingiu %.0f%% de ocupação residencial. A região está praticamente lotada, \
aquecendo o mercado imobiliário local e valorizando os imóveis da região." % [
				neighborhood_name,
				current_occupancy * 100.0
			],
			"populacao",
			IMPORTANCE_HIGH
		)

	if previous_occupancy > 0.3 and current_occupancy <= 0.3:
		_publish_news(
			gazeta_node,
			"Bairro %s registra baixa ocupação" % neighborhood_name,
			"O bairro %s está com apenas %.0f%% de ocupação. A região enfrenta esvaziamento \
populacional, o que pode reduzir o valor dos imóveis e a demanda comercial." % [
				neighborhood_name,
				current_occupancy * 100.0
			],
			"populacao",
			IMPORTANCE_HIGH
		)

func _check_population_milestone(
	region_id: String,
	neighborhood_name: String,
	current: Dictionary,
	gazeta_node
) -> void:
	"""Publica notícia quando a população cruza marcos significativos."""
	var population := int(current.get("population", 0))
	if population <= 0:
		return

	if not _milestones_tracked.has(region_id):
		_milestones_tracked[region_id] = []

	var milestones := [100, 500, 1000, 5000, 10000]
	var crossed: Array = []
	var tracked: Array = _milestones_tracked[region_id]

	for m in milestones:
		if population >= m and not tracked.has(m):
			crossed.append(m)
			tracked.append(m)

	_milestones_tracked[region_id] = tracked

	for milestone in crossed:
		var importance := IMPORTANCE_LOW
		if milestone >= 5000:
			importance = IMPORTANCE_HIGH
		elif milestone >= 1000:
			importance = IMPORTANCE_MEDIUM

		_publish_news(
			gazeta_node,
			"Bairro %s ultrapassa %d habitantes" % [neighborhood_name, milestone],
			"O bairro %s acaba de atingir a marca de %d habitantes, consolidando-se como \
uma região cada vez mais relevante no mapa urbano do Império." % [
				neighborhood_name,
				milestone
			],
			"populacao",
			importance
		)

func _check_growth_threshold(
	_region_id: String,
	neighborhood_name: String,
	current: Dictionary,
	previous: Dictionary,
	gazeta_node
) -> void:
	"""Publica notícia se o score de crescimento mudou de patamar."""
	var current_growth := float(current.get("urban_growth_score", 0.0))
	var previous_growth := float(previous.get("urban_growth_score", 0.0))

	if previous_growth < 0.5 and current_growth >= 0.5:
		_publish_news(
			gazeta_node,
			"Crescimento acelerado no bairro %s" % neighborhood_name,
			"O bairro %s apresenta crescimento urbano acelerado (score %.2f). \
Novas construções e aumento populacional indicam que a região está em plena expansão, \
atraindo investimentos e novos moradores." % [
				neighborhood_name,
				current_growth
			],
			"populacao",
			IMPORTANCE_MEDIUM
		)

	if previous_growth >= 0.5 and current_growth < 0.3:
		_publish_news(
			gazeta_node,
			"Bairro %s perde ritmo de crescimento" % neighborhood_name,
			"O crescimento urbano no bairro %s perdeu força (score %.2f). \
A região pode estar enfrentando estagnação ou saturação do mercado imobiliário local." % [
				neighborhood_name,
				current_growth
			],
			"populacao",
			IMPORTANCE_MEDIUM
		)

func _check_decay_change(
	_region_id: String,
	neighborhood_name: String,
	current: Dictionary,
	previous: Dictionary,
	gazeta_node
) -> void:
	"""Publica notícia se o score de degradação mudou significativamente."""
	var current_decay := float(current.get("decay_score", 0.0))
	var previous_decay := float(previous.get("decay_score", 0.0))
	var critical_threshold := 0.3
	var significant_change := 0.1

	# Degradação atingiu nível crítico
	if previous_decay < critical_threshold and current_decay >= critical_threshold:
		_publish_news(
			gazeta_node,
			"Bairro %s em degradação crítica" % neighborhood_name,
			"O bairro %s atingiu nível crítico de degradação (%.0f%%). Imóveis abandonados e \
baixa ocupação estão comprometendo a atratividade da região. Investimentos em recuperação \
são necessários para evitar o colapso urbano." % [
				neighborhood_name,
				current_decay * 100.0
			],
			"populacao",
			IMPORTANCE_HIGH
		)

	# Degradação piorou significativamente
	if current_decay > previous_decay + significant_change and current_decay < critical_threshold:
		_publish_news(
			gazeta_node,
			"Bairro %s mostra sinais de degradação" % neighborhood_name,
			"O bairro %s apresenta aumento no índice de degradação (%.0f%%). A presença de \
imóveis abandonados e a queda na ocupação estão afetando o mercado imobiliário local." % [
				neighborhood_name,
				current_decay * 100.0
			],
			"populacao",
			IMPORTANCE_MEDIUM
		)

	# Recuperação significativa
	if previous_decay > current_decay + significant_change:
		_publish_news(
			gazeta_node,
			"Bairro %s em recuperação urbana" % neighborhood_name,
			"O bairro %s apresentou melhora significativa no índice de degradação \
(caiu de %.0f%% para %.0f%%). Investimentos em recuperação de imóveis e aumento \
da ocupação estão trazendo nova vida à região." % [
				neighborhood_name,
				previous_decay * 100.0,
				current_decay * 100.0
			],
			"populacao",
			IMPORTANCE_MEDIUM
		)

func _check_jobs_threshold(
	_region_id: String,
	neighborhood_name: String,
	current: Dictionary,
	previous: Dictionary,
	gazeta_node
) -> void:
	"""Publica notícia se o mercado de trabalho regional mudou significativamente."""
	var current_jobs_balance := int(current.get("jobs_balance", 0))
	var previous_jobs_balance := int(previous.get("jobs_balance", 0))
	var current_generated := int(current.get("jobs_generated", 0))

	if current_generated <= 0:
		return

	# Superávit crítico: região tem muito mais trabalhadores que vagas
	if current_jobs_balance >= 20 and (previous_jobs_balance < 20 or previous.is_empty()):
		_publish_news(
			gazeta_node,
			"Bairro %s tem excedente de mão-de-obra" % neighborhood_name,
			"O bairro %s registra um excedente de %d trabalhadores em relação às vagas disponíveis. \
Isso indica que muitos moradores precisam se deslocar para outras regiões em busca de trabalho, \
o que pode aquecer o setor de transportes e serviços nas áreas vizinhas." % [
				neighborhood_name,
				current_jobs_balance
			],
			"populacao",
			IMPORTANCE_MEDIUM
		)

	# Déficit crítico: região tem mais vagas que trabalhadores locais
	if current_jobs_balance <= -20 and (previous_jobs_balance > -20 or previous.is_empty()):
		var deficit: int = abs(current_jobs_balance)
		_publish_news(
			gazeta_node,
			"Bairro %s atrai trabalhadores de outras regiões" % neighborhood_name,
			"O bairro %s possui %d vagas de trabalho não preenchidas por moradores locais. \
Trabalhadores de bairros vizinhos estão sendo atraídos para suprir a demanda, \
gerando fluxo regional e movimentando a economia local." % [
				neighborhood_name,
				deficit
			],
			"populacao",
			IMPORTANCE_MEDIUM
		)

func _check_vocation_change(
	_region_id: String,
	neighborhood_name: String,
	current: Dictionary,
	previous: Dictionary,
	gazeta_node
) -> void:
	"""Publica notícia quando o bairro muda de vocação dinâmica."""
	var current_vocation := str(current.get("dynamic_regional_vocation", current.get("regional_vocation", "")))
	var previous_vocation := str(previous.get("dynamic_regional_vocation", previous.get("regional_vocation", "")))
	if previous_vocation.is_empty() or current_vocation.is_empty() or previous_vocation == current_vocation:
		return

	_publish_news(
		gazeta_node,
		"Bairro %s muda vocação econômica" % neighborhood_name,
		"O bairro %s passou de %s para %s. A mudança acompanha o retrato urbano recente \
de demanda, empregos, turismo, logística e degradação regional." % [
			neighborhood_name,
			previous_vocation,
			current_vocation
		],
		"populacao",
		IMPORTANCE_MEDIUM
	)

func _publish_news(
	gazeta_node,
	title: String,
	body: String,
	source_module: String,
	importance: int
) -> void:
	"""Publica uma notícia na Gazeta se o nó existir."""
	if gazeta_node == null:
		return
	if not gazeta_node.has_method("publish_news"):
		return

	gazeta_node.publish_news(
		"noticia",
		title,
		body,
		source_module,
		[],
		importance,
		true
	)

static func _gazeta_available() -> bool:
	return _get_gazeta() != null

static func _get_gazeta():
	if Engine.has_singleton("Gazeta"):
		return Engine.get_singleton("Gazeta")
	return null
