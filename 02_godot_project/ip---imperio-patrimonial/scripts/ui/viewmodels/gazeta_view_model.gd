## GazetaViewModel — ViewModel da Gazeta Patrimonial
##
## Transforma dados crus das notícias em dados prontos
## para o GazetaPanel renderizar.
##
## Regras:
## - ViewModel NÃO abre/fecha painéis
## - ViewModel NÃO altera estado de jogo
## - ViewModel só transforma dados crus em dados prontos para tela

extends RefCounted
class_name GazetaViewModel

# ═══════════════════════════════════════════
# Constants — Tipos de Notícia
# ═══════════════════════════════════════════

const TYPE_CONFIG := {
	"noticia": {
		"icon": "📰",
		"label": "Notícia",
		"color": Color(0.8, 0.7, 0.5),
	},
	"reportagem": {
		"icon": "📝",
		"label": "Reportagem",
		"color": Color(0.5, 0.7, 0.9),
	},
	"entrevista": {
		"icon": "🎙️",
		"label": "Entrevista",
		"color": Color(0.7, 0.5, 0.9),
	},
	"comunicado": {
		"icon": "📢",
		"label": "Comunicado",
		"color": Color(0.9, 0.6, 0.3),
	},
	"alerta": {
		"icon": "⚠️",
		"label": "Alerta",
		"color": Color(0.9, 0.3, 0.3),
	},
}

# ═══════════════════════════════════════════
# Public API
# ═══════════════════════════════════════════

## Constrói dados prontos para o GazetaPanel.
##
## [param articles] Array de Dictionaries com notícias.
##   Cada article: { "id": String, "type": String, "title": String,
##                   "excerpt": String, "body": String,
##                   "date": String, "importance": int,
##                   "publisher": String }
##
## [return] Dictionary formatado.
static func build(articles: Array, max_preview: int = 50) -> Dictionary:
	var article_list: Array[Dictionary] = []
	var alert_count: int = 0
	var recent_count: int = 0

	for article: Dictionary in articles:
		var article_type: String = BasePanelViewModel.safe_string(article, "type", "noticia")
		var title: String = BasePanelViewModel.safe_string(article, "title", "Sem título")
		var excerpt: String = BasePanelViewModel.safe_string(article, "excerpt", "")
		var body: String = BasePanelViewModel.safe_string(article, "body", "")
		var date: String = BasePanelViewModel.safe_string(article, "date", "---")
		var importance: int = BasePanelViewModel.safe_int(article, "importance", 1)
		var publisher: String = BasePanelViewModel.safe_string(article, "publisher", "Gazeta Imperial")

		var cfg: Dictionary = TYPE_CONFIG.get(article_type, {
			"icon": "📰",
			"label": article_type.capitalize(),
			"color": Color(0.6, 0.6, 0.6),
		})

		# Usa excerpt ou trecho do body
		var preview: String = excerpt
		if preview.is_empty() and not body.is_empty():
			preview = body.substr(0, max_preview)
			if body.length() > max_preview:
				preview += "..."

		if article_type == "alerta":
			alert_count += 1

		# Importância visual (estrelas ou indicador)
		var importance_icon: String = ""
		for i in range(importance):
			importance_icon += "★"

		article_list.append({
			"id": BasePanelViewModel.safe_string(article, "id", ""),
			"type": article_type,
			"type_icon": str(cfg.get("icon", "📰")),
			"type_label": str(cfg.get("label", article_type.capitalize())),
			"type_color": cfg.get("color", Color(0.6, 0.6, 0.6)),
			"title": title,
			"preview": preview,
			"body": body,
			"date": date,
			"importance": importance,
			"importance_icon": importance_icon,
			"publisher": publisher,
		})

	# Ordena: mais recentes primeiro (por data inversa)
	article_list.sort_custom(func(a, b): return a.date > b.date)

	recent_count = mini(article_list.size(), 10)

	return {
		"article_list": article_list,
		"count": article_list.size(),
		"alert_count": alert_count,
		"recent_count": recent_count,
		"has_articles": not articles.is_empty(),
		"empty_text": "Nenhuma notícia publicada.",
		"gazeta_title": "Gazeta Patrimonial — Edição do Império",
	}
