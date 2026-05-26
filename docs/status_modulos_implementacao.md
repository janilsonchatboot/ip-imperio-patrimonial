# Status dos Módulos — Implementação Atual

Data: 2026-05-26

Este documento compara os módulos definidos na documentação com o que já existe no projeto Godot/dados/testes.

## Contagem após organização

| Fonte | Quantidade | Observação |
|---|---:|---|
| `11_modulos/MODULOS_OFICIAIS_IP.md` | 24 módulos | Referência canônica vigente. |
| `11_modulos/ARVORE_DE_MODULOS.md` | 24 módulos | Reorganizada para seguir a taxonomia oficial. |
| `docs/modulos/` | 24 arquivos de módulo | Um arquivo individual por módulo oficial. |
| `docs/submodulos/` | 24 índices de módulo | Núcleo, Participantes, Mapa e NPCs têm detalhamento avançado; módulos 4-13 e 15-24 têm base documental inicial. |
| `docs/regras/` | 12 arquivos temáticos + índice | Regras transversais derivadas de `01_documentacao/REGRAS_GERAIS_IP.md`. |
| `02_godot_project/ip---imperio-patrimonial/addons/gut/` | 1 addon | GUT v9.6.0 instalado e habilitado no projeto Godot. |
| `01_documentacao/DOCUMENTACAO_MESTRE_IP.md` | 23 módulos numerados | Documento histórico maior; deve ser lido junto da taxonomia oficial. |

Referência de prioridade atual: `11_modulos/MODULOS_OFICIAIS_IP.md` com 24 módulos.

Consolidação aplicada:

- `Precificação, Avaliação e Negociação` foi preservado dentro de `Terrenos, Imóveis e Construções` e `Leilões Públicos, Privados e Mercado Secundário`.
- `Transportes e Logística` foi preservado dentro de `Mapa, Regiões e UPT`, `Turismo e Hotelaria` e `Utilidades e Serviços Essenciais`.
- `Áudio e Ambientação` foi preservado dentro de `Interface, Gráficos e Manual do Jogador`.
- `Multiplayer Futuro` permanece como módulo 24 e fora do MVP.
- `01_documentacao/REGRAS_GERAIS_IP.md` consolida regras operacionais sem criar novos módulos oficiais.

## Submódulos e itens internos

No Documento Mestre, apenas alguns módulos têm seção explícita chamada `Submódulos`:

| Módulo | Submódulos explícitos |
|---|---:|
| Núcleo do Jogo | 7 |
| Participantes, Jogador e Progressão | 8 |
| Mapa, Regiões e UPT | 10 |
| Gazeta Patrimonial | Módulo oficial 20. No Documento Mestre, a seção interna 23 concentra Notícias, Reportagens e Entrevistas; a referência antiga a módulo 19 foi corrigida como erro de numeração. |

Na `ARVORE_DE_MODULOS.md`, os itens internos foram reorganizados sob os 24 módulos oficiais. A pasta `docs/submodulos/` agora possui índice para todos os 24 módulos oficiais.

### Módulo 1 — Núcleo do Jogo

Submódulos oficiais do Núcleo:

| # | Submódulo | Status |
|---:|---|---|
| 1 | Calendário e tempo do jogo | Parcial |
| 2 | Ciclos mensais | Parcial |
| 3 | Ciclos anuais | Parcial |
| 4 | Eventos globais | Parcial |
| 5 | Processador de renda, custos, impostos e obrigações | Parcial |
| 6 | Barramento de eventos entre módulos | Parcial |
| 7 | Sistema de salvamento/carregamento | Parcial |

Documentação individual dos submódulos do Núcleo:

- `docs/submodulos/nucleo/01_calendario_tempo.md`
- `docs/submodulos/nucleo/02_ciclos_mensais.md`
- `docs/submodulos/nucleo/03_ciclos_anuais.md`
- `docs/submodulos/nucleo/04_eventos_globais.md`
- `docs/submodulos/nucleo/05_processador_economico.md`
- `docs/submodulos/nucleo/06_barramento_eventos.md`
- `docs/submodulos/nucleo/07_salvamento_carregamento.md`
- `docs/submodulos/nucleo/_index.md`
- `docs/regras/regras_nucleo.md`

Nenhum submódulo do Núcleo está completo ainda. O núcleo já sustenta o MVP, mas ainda precisa processar obrigações completas, ciclo diário de obras/leilões/vencimentos, ciclo anual/sazonal e lista final de eventos oficiais.

### Módulo 2 — Participantes, Jogador e Progressão

Documentação individual criada em `docs/submodulos/participantes/`:

- `01_perfil_jogador.md`
- `02_perfil_npcs.md`
- `03_caixa_fluxo_financeiro.md`
- `04_patrimonio_liquido.md`
- `05_renda_liquida_mensal.md`
- `06_niveis_progressao.md`
- `07_limites_operacionais.md`
- `08_estado_legal_reputacional.md`

Correção aplicada: o arquivo `docs/modulos/participantes.md` usa agora o nome oficial `Participantes, Jogador e Progressão`.

Implementação consolidada nesta rodada:

- `GameState.player` é a fonte real do jogador.
- `GameState.npcs` possui 12 NPCs iniciais com personalidades únicas e alinhadas ao Módulo 14.
- Participantes possuem caixa, renda, patrimônio, ativos, dívidas, profissionais, reputação, estado legal, restrições e extrato.
- Save/load persiste jogador e NPCs.
- Compra de terreno e construção registram ativos e transações.
- Renda mensal e patrimônio líquido podem ser derivados do portfólio do participante.
- Fechamento mensal processa jogador e NPCs.
- Limites operacionais de leilão comum consideram nível, profissionais e estado legal.
- Reputação institucional bloqueia concessões e leilões institucionais, mas não leilão comum por si só.
- Bloqueios iniciais retornam motivo para leilões, papéis, crédito e concessões.
- Primeiro ciclo econômico de NPC implementado: Antônio Valença (`npc_001`, imobiliário/patrimonialista) pode escolher lote público, abrir leilão, dar lance e iniciar construção em lote privado vazio após vencer.
- Teste GUT de 6 meses valida o ciclo do NPC: leilão, vitória, construção, conclusão de obra, renda mensal e aumento de patrimônio.
- `data/participants/progression_rules.json` registra a tabela estruturada inicial de níveis, limites, reputação e estados legais.

Ainda falta no Módulo 2:

- expandir ações econômicas reais dos NPCs além do ciclo inicial de lote, leilão e construção;
- UI/catálogo de profissionais;
- integração dos bloqueios com leilões, investimentos, crédito e concessões reais;
- transições automáticas de estado legal;
- extrato financeiro com tela, filtros e relatórios por período;
- remoção dos ajustes manuais quando ativos, dívidas e investimentos estiverem todos persistidos;
- persistência completa do portfólio jogável junto do mapa.

### Módulo 3 — Mapa, Regiões e UPT

Documentação individual criada em `docs/submodulos/mapa/`:

- `_index.md`
- `01_regioes_bairros.md`
- `02_terrenos_lotes.md`
- `03_upt_total_ocupada.md`
- `04_vocacao_regional.md`
- `05_classe_localizacao.md`
- `06_areas_bloqueadas.md`
- `07_infraestrutura_regional.md`
- `08_capacidade_residencial.md`
- `09_capacidade_turistica.md`
- `10_mapa_visual.md`
- `apoio_transportes_logistica.md`

Documentação ampliada nesta rodada com base na seção 7 do Documento Mestre:

- UPT como métrica abstrata de ocupação territorial.
- Referência de 5.000 UPT residenciais/econômicas, 1.000 UPT estruturais e 6.000 UPT totais.
- Mapa inspirado em Natal/RN com nomes fictícios e identidade própria.
- Regras de áreas desbloqueáveis: poucos terrenos liberados por vez, idealmente 3, começando pelos menos estratégicos.
- Campos planejados para `Region` e `LandPlot`.
- Separação entre estrutura territorial do Módulo 3 e aquisição/construção do Módulo 4.
- Implementação inicial em código: lotes recebem bairro, classe, vocação, zona, tipo de lote, preço calculado e status bloqueado/disponível.
- Agregação inicial de UPT por mapa/região e desbloqueio gradual por região/interesse.
- `neighborhoods.csv` alinhado à imagem de referência do mapa base, com 22 bairros fictícios: Porto Azul, Nova Redinha, Dunas do Sol, Jardim Potengi, Mar Serena, Mirante Azul, Vale Verde, Rio Claro, Lagoa Clara, Alto do Farol, Centro Imperial, Jardim das Palmeiras, Bela Enseada, Costa Clara, Praia Bela, Vila Atlântica, Morada do Vento, Parque dos Coqueiros, Ponta Dourada, Nova Esperança, Recanto das Pontes e Distrito das Dunas.
- Submódulos alinhados à lista 7.6 do Documento Mestre: Capacidade residencial e Capacidade turística agora são documentos separados; Transportes/Logística ficou como documento de apoio.

## Status por módulo oficial

| # | Módulo oficial | Status | O que já existe |
|---:|---|---|---|
| 1 | Núcleo do Jogo | Parcial | `GameState`, tempo/dia/mês/ano, processamento mensal de fluxo líquido positivo/negativo, avanço diário de obras e prazos de leilões, `EventBus` com prevenção de inscrição duplicada e histórico simples, `Persistence`, save/load de participantes/mapa/leilões/Gazeta e regras consolidadas em `docs/regras/regras_nucleo.md`. GUT valida ciclos mensais, anuais, save/load e eventos. Ainda sem obrigações completas, notificações de vencimentos e ciclo anual/sazonal avançado. |
| 2 | Participantes, Jogador e Progressão | Parcial | `scripts/participants/participant.gd`, `GameState.player`, `GameState.npcs` com 12 NPCs iniciais, save/load de participantes, caixa, patrimônio/renda derivados, extrato financeiro básico com origem/ativo, processamento mensal de NPCs, tabela `data/participants/progression_rules.json`, níveis, limites, profissionais como bônus, reputação/estado legal e bloqueios iniciais. O primeiro ciclo de NPC já abre leilão de lote, dá lance, vence, constrói, conclui obra e recebe renda em teste de 6 meses. Ainda sem UI de profissionais e integração final com investimentos/crédito/concessões. |
| 3 | Mapa, Regiões e UPT | Parcial | Mapa 8x8, lotes clicáveis, `neighborhoods.csv`, `upt.csv`, lote ligado a bairro/classe/vocação/zona/tipo, preço calculado por bairro/classe/UPT/demanda, UPT por lote, resumo UPT por mapa/região, bloqueio por capacidade, 3 lotes iniciais liberados, desbloqueio gradual por região/interesse e save básico em `map.lots`. Ainda sem regiões visuais reais, sem UI de interesse/desbloqueio e sem histórico de desbloqueios. |
| 4 | Terrenos, Imóveis e Construções | Parcial | Compra de lote, construção instantânea de compatibilidade e obra em andamento por prazo centralizadas em `GameState.purchase_lot()`, `construct_on_lot()` e `start_construction_on_lot()`, com desconto de caixa, propriedade, ativos físicos em `Participant.assets`, extrato, UPT e estado do lote. `advance_day()` conclui obras. Regras consolidadas em `docs/regras/regras_terrenos.md`. Ainda sem venda, reforma, expansão, manutenção, abandono, interdição ou disputa privada. |
| 5 | Estados Visuais dos Ativos | Parcial | `visual_state` persistido em `GameState.map_lots`, `GameState.set_lot_visual_state()` com validação e evento `lot_visual_state_changed`, convenção visual procedural por cor no `Lot.gd`, obra em andamento com altura proporcional ao progresso, painel exibindo estado visual, dias e percentual da obra, estados ativos `terreno_vazio`, `obra_em_andamento`, `ativo_concluido`, `em_leilao_publico` e `bloqueado`, além de estados reservados para premium, degradação, leilões privados/forçados/concessão, interdição e recuperação. Ainda sem regras econômicas completas de manutenção, degradação, interdição e recuperação. |
| 6 | População, Demanda e Crescimento Urbano | Parcial | `GameState.regional_population` calcula resumo por bairro com população, capacidade residencial, ocupação, demanda comercial, demanda de serviços e score de crescimento urbano derivados dos lotes/construções. As regras iniciais usam `population_rules.csv`, `occupancy_rules.csv`, `demand_rules.csv` e `urban_growth_rules.csv`. `GameState.recalculate_asset_revenues_from_regional_demand()` já faz negócios comerciais comuns renderem conforme demanda regional. Snapshot/save inclui `map.regional_population` e o ciclo mensal emite `regional_population_updated`. Ainda sem UI, empregos, fluxo urbano, serviços/turismo/logística variáveis e crescimento/degradação por ciclo. |
| 7 | Vocação Regional e Localização | Parcial | `neighborhoods.csv` tem classe, vocação, demanda e fator turístico. Lotes já herdam bairro, classe, vocação e zona; classe/demanda/UPT já afetam preço do terreno. Ainda falta afetar renda, ocupação e recomendações por tipo de empreendimento. |
| 8 | Negócios e Catálogo de Ativos | Parcial | Catálogo inicial de imóveis/negócios em `property_types.csv` com porte, nível, exigência de contador, maturidade inicial, prazo de maturação e risco base. Negócios comerciais comuns já têm receita ajustada pela demanda regional e maturidade mensal. Ainda sem exigência ativa de profissionais, serviços/turismo/logística variáveis ou falência. |
| 9 | Turismo e Hotelaria | Parcial | Hotel/pousada em dados, fórmula básica e ocupação média simplificada. Ainda sem sazonalidade anual real, eventos ou demanda reprimida. |
| 10 | Utilidades e Serviços Essenciais | Parcial mínimo | `costs.csv` tem custos base; documentação de concessionárias existe. Ainda sem consumo, tarifas, concessões ou empresas operando. |
| 11 | Bancos, Crédito e Financiamentos | Não implementado | Apenas documentação. |
| 12 | Investimentos, Papéis e Dividendos | Parcial | `stocks.csv`, carregamento de ações no `GameState` e fórmula de dividendo mensal médio. Ainda sem carteira, compra/venda, preço dinâmico ou UI. |
| 13 | Leilões Públicos, Privados e Mercado Secundário | Parcial | `GameState.auctions`, criação de leilão público de terreno, lances com incremento mínimo, prazo por classe do lote, extensão simples no fim do prazo, encerramento automático diário, validação de caixa/limite operacional sem reputação limpa para leilão comum, cobertura simples por NPCs conforme caixa/limite/personalidade/localização, liquidação com transferência de terreno e controles básicos no painel do lote. NPCs simples já conseguem iniciar leilão público de lote, dar lance e arrematar no ciclo. Regra de leilão privado documentada: ao fim do prazo, melhor oferta aguarda decisão do vendedor. Ainda sem painel dedicado, rivalidade/parceria avançada, leilão privado executável, leilão forçado, concessões e notificações. |
| 14 | NPCs, Personalidades e Estratégias | Parcial | Documentação de separação entre participante e comportamento de NPC, 12 personalidades, tabela S/A/B/C/D, JSON de eficiência e regras de rivalidade/parceria. `GameState.npcs` cria 12 NPCs iniciais e o `npc_001` Antônio Valença roda um ciclo MVP patrimonialista: escolhe lote por score, abre leilão público, dá lance dentro do teto, arremata, inicia construção, conclui obra e recebe renda. O ciclo semestral está coberto por GUT. Ainda sem IA avançada, rivalidade/parceria operacional, Gazeta narrativa por fala pública, crédito, falência e estratégias completas por todas as personalidades. |
| 15 | Sistema de Governança Patrimonial | Não implementado | Apenas documentação. |
| 16 | Penalidades, Prisão e Gestão Assistida | Não implementado | Apenas documentação. |
| 17 | Profissionais, Habilidades e Educação | Não implementado | Apenas documentação. |
| 18 | Filantropia, Instituições Sociais e Títulos | Não implementado | Apenas documentação. |
| 19 | Reputação e Relacionamentos Institucionais | Não implementado | Apenas documentação. |
| 20 | Jornal / Gazeta Patrimonial | Parcial | `Gazeta` autoload criado com fila `news_items`, entidade `NewsItem` básica, snapshot/save-load e gatilhos automáticos para leilão aberto/finalizado, compra direta e construção. Ainda sem UI, notificações, templates avançados, filtro de repetição e gatilhos de título, multa, falência, parceria, turismo, concessão e escândalo. |
| 21 | Notificações, Eventos e Alertas | Não implementado | `EventBus` existe, mas ainda não há sistema de notificações/alertas para o jogador. |
| 22 | Interface, Gráficos e Manual do Jogador | Parcial | HUD principal e painel de lote. Ainda sem gráficos, relatórios, manual ou telas avançadas. |
| 23 | Finais, Vitória e Game Over | Não implementado | Apenas documentação. |
| 24 | Multiplayer Futuro | Não implementado | Apenas referência oficial futura. |

## Base documental dos submódulos

Nesta rodada foi criada uma base documental inicial para os submódulos dos módulos 4 a 13 e 15 a 24:

- cada módulo recebeu `docs/submodulos/<modulo>/_index.md`;
- cada item da `ARVORE_DE_MODULOS.md` virou um arquivo individual de submódulo;
- cada submódulo registra objetivo, estado atual, integrações esperadas, pendências e critério de conclusão;
- os arquivos `docs/modulos/*.md` dos módulos 4-13 e 15-24 foram padronizados com responsabilidade, tabela de submódulos, implementação atual, pendências e critério de conclusão.

## Resumo numérico de implementação

| Status | Quantidade |
|---|---:|
| Parcial | 14 |
| Não implementado | 10 |
| Completo | 0 |

Nenhum módulo está completo. O projeto está corretamente em fase de MVP: núcleo, mapa, terrenos/construção, dados econômicos, UPT, interface mínima e testes já existem, mas ainda são fatias iniciais.

## O que existe no código

Scripts principais:

- `autoload/game_state.gd`
- `scripts/core/calendar.gd`
- `scripts/core/economy_processor.gd`
- `scripts/core/event_bus.gd`
- `scripts/core/persistence.gd`
- `scripts/participants/participant.gd`
- `scripts/main/main.gd`
- `scripts/map/map_generator.gd`
- `scripts/map/lot.gd`
- `scripts/ui/main_hud.gd`
- `scripts/ui/lot_info_panel.gd`
- `scripts/gazeta/gazeta.gd`

Addon de testes:

- `addons/gut/` — GUT v9.6.0.

Cenas principais:

- `scenes/main/Main.tscn`
- `scenes/map/Map.tscn`
- `scenes/map/LandPlot.tscn`
- `scenes/ui/MainHUD.tscn`
- `scenes/ui/LotInfoPanel.tscn`

Dados principais:

- `data/balance/neighborhoods.csv`
- `data/balance/property_types.csv`
- `data/balance/rent_rules.csv`
- `data/balance/stocks.csv`
- `data/balance/upt.csv`
- `data/balance/costs.csv`
- `data/balance/revenues.csv`
- `data/balance/constructions.csv`
- `data/balance/population_rules.csv`
- `data/balance/occupancy_rules.csv`
- `data/balance/demand_rules.csv`
- `data/balance/urban_growth_rules.csv`
- `data/balance/json/*.json`
- `data/npcs/personalities.json`
- `data/npcs/personality_efficiencies.json`
- `data/npcs/relationship_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/npcs/*.json`
- `data/participants/progression_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/participants/progression_rules.json`

Testes:

- `tests/test_balance.py`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance_advanced.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_revenue.gd`

Validações recentes:

- `godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit`
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit` — 48 testes, 290 asserts.
- `.venv/bin/python -m pytest -q`
- `git diff --check`
- `python3 -m json.tool spec/entities.json`
- `python3 -m json.tool data/participants/progression_rules.json`

## Próxima prioridade recomendada

Seguir pela ordem do MVP:

1. Criar notificações básicas para leilões, obras, renda e ações de NPC.
2. Exibir ações automáticas do NPC na Gazeta/UI.
3. Criar governança mínima com multa/obrigação simples.
4. Criar profissional mínimo com custo e bônus operacional.
5. Evoluir leilão privado e leilão forçado depois do leilão público básico.
