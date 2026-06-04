extends RefCounted
## CivicLandmarkProcessor — marcos civicos por populacao regional.
##
## Mantem a regra de surgimento fora do GameState. O processador recebe o
## snapshot regional e devolve quais marcos informativos o Imperio deve criar.

const POPULATION_THRESHOLD := 5000

const LANDMARK_DEFINITIONS := {
	"biblical_monument": {
		"kind": "biblical_monument",
		"name": "Monumento da Biblia Crista",
		"type_label": "Marco cultural e civico",
		"anchor_x": 0.22,
		"anchor_z": 0.30,
		"construction_history": "Erguido quando a cidade alcancou 5.000 habitantes, como simbolo de gratidao, fe e memoria cultural da comunidade.",
		"origin_reason": "Aparece quando o bairro ganha escala populacional suficiente para receber seus primeiros marcos civicos.",
		"city_function": "Marco cultural e comunitario; aumenta identidade local, atrai visitantes e fortalece a memoria publica.",
		"neighborhood_effect": "Referencia visual, turismo cultural leve e reputacao social positiva.",
		"event_context": "A Gazeta registra a chegada dos primeiros marcos civicos do bairro."
	},
	"christian_church": {
		"kind": "christian_church",
		"name": "Igreja Crista da Cruz Vazia",
		"type_label": "Marco comunitario cristao",
		"anchor_x": 0.78,
		"anchor_z": 0.30,
		"construction_history": "Primeira igreja crista do bairro, criada junto ao crescimento da comunidade.",
		"origin_reason": "Surge quando moradores ja formam uma comunidade estavel e passam a ter vida local mais ativa.",
		"city_function": "Espaco comunitario, eventos locais e leitura cultural do bairro; a cruz vazia representa que Jesus ressuscitou.",
		"neighborhood_effect": "Fortalece coesao social, reputacao comunitaria e identidade territorial.",
		"event_context": "Cultos e encontros comunitarios passam a movimentar o bairro."
	},
	"imperial_police_station": {
		"kind": "imperial_police_station",
		"name": "Delegacia de Policiamento Imperial",
		"type_label": "Seguranca publica imperial",
		"anchor_x": 0.50,
		"anchor_z": 0.82,
		"construction_history": "Instalada pelo Governo Imperial quando o crescimento populacional exigiu presenca publica de seguranca.",
		"origin_reason": "Aparece para reforcar ordem publica, atendimento local e protecao de moradores e comerciantes.",
		"city_function": "Base de policiamento, viaturas, atendimento a ocorrencias e estabilidade institucional.",
		"neighborhood_effect": "Reduz risco urbano futuro e melhora a sensacao de ordem no bairro.",
		"event_context": "Viaturas e policiais passam a compor a rotina urbana local."
	}
}

static func sync_from_population(
	regional_population: Dictionary,
	existing_landmarks: Dictionary,
	reason: String = "population_sync",
	current_year: int = 1
) -> Dictionary:
	var updated := existing_landmarks.duplicate(true)
	var created: Array[Dictionary] = []

	for region_id_value in regional_population.keys():
		var region_id := str(region_id_value)
		var summary_value = regional_population.get(region_id, {})
		if typeof(summary_value) != TYPE_DICTIONARY:
			continue
		var summary: Dictionary = summary_value
		if int(summary.get("population", 0)) < POPULATION_THRESHOLD:
			continue

		if not updated.has(region_id):
			updated[region_id] = {}
		var region_landmarks: Dictionary = updated.get(region_id, {})
		for landmark_key in LANDMARK_DEFINITIONS.keys():
			var landmark_id := str(landmark_key)
			if region_landmarks.has(landmark_id):
				continue
			var definition: Dictionary = LANDMARK_DEFINITIONS.get(landmark_id, {})
			var landmark := _build_landmark(region_id, landmark_id, definition, summary, reason, current_year)
			region_landmarks[landmark_id] = landmark
			created.append(landmark.duplicate(true))
		updated[region_id] = region_landmarks

	return {
		"landmarks": updated,
		"created": created
	}

static func _build_landmark(
	region_id: String,
	landmark_id: String,
	definition: Dictionary,
	summary: Dictionary,
	reason: String,
	current_year: int
) -> Dictionary:
	var region_name := str(summary.get("neighborhood_name", region_id.replace("_", " ").capitalize()))
	return {
		"id": "%s_%s" % [region_id, landmark_id],
		"landmark_id": landmark_id,
		"node_name": "Landmark_%s_%s" % [region_id.capitalize().replace(" ", "_"), landmark_id.capitalize().replace(" ", "_")],
		"region_id": region_id,
		"region_name": region_name,
		"kind": str(definition.get("kind", landmark_id)),
		"name": str(definition.get("name", landmark_id)),
		"type_label": str(definition.get("type_label", "")),
		"population_trigger": POPULATION_THRESHOLD,
		"population_at_creation": int(summary.get("population", 0)),
		"created_reason": reason,
		"created_year": current_year,
		"construction_history": str(definition.get("construction_history", "")),
		"origin_reason": str(definition.get("origin_reason", "")),
		"city_function": str(definition.get("city_function", "")),
		"neighborhood_effect": str(definition.get("neighborhood_effect", "")),
		"event_context": str(definition.get("event_context", "")),
		"anchor_x": float(definition.get("anchor_x", 0.5)),
		"anchor_z": float(definition.get("anchor_z", 0.5))
	}
