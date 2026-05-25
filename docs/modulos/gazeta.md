# Módulo 20 — Jornal / Gazeta Patrimonial

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 23.

Observação: o Documento Mestre usa a seção interna 23 para tratar da Gazeta. A numeração oficial do módulo é 20, conforme `11_modulos/MODULOS_OFICIAIS_IP.md` e `11_modulos/ARVORE_DE_MODULOS.md`.

## Responsabilidade

Publicar notícias, reportagens, entrevistas, comunicados, rivalidades públicas, eventos econômicos e narrativa do mundo.

## Regras consolidadas

- A Gazeta é a camada narrativa pública do jogo.
- Ela recebe eventos de vários módulos e devolve narrativa/feedback ao jogador.
- Deve cobrir leilões, economia, avisos públicos, concessões, eventos, falências, mudanças regionais, prisões, títulos, rivalidades, grandes obras, escândalos, parcerias e projetos sociais.
- Notícias são objetivas e curtas.
- Reportagens são narrativas e destacadas.
- Entrevistas e falas públicas dão voz a NPCs, autoridades e jogador.
- NPCs podem provocar rivais, agradecer parceiros, comemorar vitórias, comentar mercado e reforçar personalidade.
- Reputação, rivalidade e parceria influenciam tom, visibilidade e tipo de publicação.
- Notificações devem avisar o jogador quando uma publicação importante for criada.

## Entidade sugerida

`NewsItem` deve representar notícias, reportagens, entrevistas e comunicados.

Campos mínimos:

| Campo | Uso |
|---|---|
| `id` | Identificador único |
| `type` | `noticia`, `reportagem`, `entrevista` ou `comunicado` |
| `title` | Manchete |
| `body` | Texto publicado |
| `date` | Data do jogo |
| `participants` | Jogador, NPCs, empresas ou órgãos envolvidos |
| `importance` | Peso para UI/notificação |
| `source_module` | Módulo de origem |
| `visible` | Se aparece na Gazeta |

## MVP

No MVP, a Gazeta deve começar simples, com notícias automáticas curtas para:

- leilão aberto;
- leilão vencido;
- construção concluída;
- falência;
- título social;
- multa ou penalidade importante.

Jornal narrativo avançado, entrevistas complexas, variação textual por personalidade e escândalos ficam para o pós-MVP.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Notícias | `01_noticias.md` |
| 2 | Reportagens | `02_reportagens.md` |
| 3 | Entrevistas | `03_entrevistas.md` |
| 4 | Comunicados | `04_comunicados.md` |
| 5 | Rivalidades públicas | `05_rivalidades_publicas.md` |
| 6 | Eventos econômicos e sociais | `06_eventos_economicos_sociais.md` |
| 7 | Narrativa do mundo | `07_narrativa_mundo.md` |

## Implementação atual

- Parcial.
- `Gazeta` foi criado como autoload em `scripts/gazeta/gazeta.gd`.
- `Gazeta.news_items` mantém a fila de publicações `NewsItem`.
- `Gazeta.publish_news()` cria notícia, reportagem, entrevista ou comunicado com campos mínimos.
- A fila da Gazeta entra no snapshot/save-load em `GameState.gazeta.news_items`.
- Gatilhos automáticos iniciais existem para leilão público aberto, leilão finalizado, compra direta de lote e construção concluída.
- Rivalidades e falas públicas dos NPCs já estão documentadas como requisito.
- Regras consolidadas em `docs/regras/regras_gazeta.md`.

## Pendências principais

- Criar painel/UI da Gazeta.
- Criar gatilhos por título, prisão, falência, multa, parceria, turismo, concessão e escândalo.
- Criar modelos de texto por tipo de evento.
- Integrar com notificações para publicações importantes.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
