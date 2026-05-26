# Painel do Projeto IP — Império Patrimonial

## Documentação principal

- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|Documento Mestre]]
- [[01_documentacao/CONTEXTO_PARA_IA|Contexto para IA]]
- [[01_documentacao/PLANEJAMENTO_IP|Planejamento IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|Módulos Oficiais]]
- [[11_modulos/ARVORE_DE_MODULOS|Árvore de Módulos]]
- [[01_documentacao/REGRAS_GERAIS_IP|Regras Gerais IP]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]

## Índices de documentação

- [[docs/modulos/_index|Índice dos módulos]]
- [[docs/submodulos/_index|Índice dos submódulos]]
- [[docs/regras/_index|Índice de regras]]
- [[docs/modulos/nucleo|Módulo 1 — Núcleo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/mapa|Módulo 3 — Mapa]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos e Construções]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]

## Dados e regras

- [[data/npcs/personalities.json|NPCs — Personalidades]]
- [[data/npcs/personality_efficiencies.json|NPCs — Eficiências]]
- [[data/npcs/relationship_rules.json|NPCs — Rivalidade]]
- [[data/participants/progression_rules.json|Participantes — Progressão]]
- [[data/balance/neighborhoods.csv|Bairros e regiões]]
- [[data/balance/property_types.csv|Catálogo de imóveis]]
- [[data/balance/upt.csv|Regras de UPT]]

## Regras temáticas

- [[docs/regras/regras_leiloes|Leilões]]
- [[docs/regras/regras_npcs|NPCs]]
- [[docs/regras/regras_turismo|Turismo]]
- [[docs/regras/regras_governanca|Governança]]
- [[docs/regras/regras_profissionais|Profissionais]]
- [[docs/regras/regras_precificacao|Precificação]]
- [[docs/regras/regras_utilidades|Utilidades]]

## Desenvolvimento

- [[README|README]]
- [[issues_todo|Issues / TODO]]
- [[02_godot_project/ip---imperio-patrimonial/project.godot|Projeto Godot]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/lot_info_panel.gd|Painel de lote]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|Testes Godot / GUT]]
- [[tests/test_balance.py|Testes Python]]

## Foco atual

- Manter documentação e código alinhados ao estado real da árvore.
- Priorizar MVP jogável
- Manter compra, leilão público e construção centralizados no `GameState`
- Evoluir o NPC patrimonialista inicial depois do ciclo semestral já testado
- Criar notificações/Gazeta mínima para ações automáticas de NPC e leilões
- Avançar governança básica, obrigações e profissionais do MVP
- Manter o Codex/Copilot seguindo a documentação oficial

## Validação atual

- GUT: 48 testes, 290 asserts.
- Pytest: 20 testes.
- Godot headless inicializa sem erro.

## Ordem de consulta

1. [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
2. [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
3. [[01_documentacao/PLANEJAMENTO_IP|PLANEJAMENTO_IP]]
4. [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
5. Código atual do projeto
