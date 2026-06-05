---
tipo: modulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
modulo_nome: Núcleo do Jogo
documento_normativo: true
implementacao: parcial_funcional
---

# Módulo 1 — Núcleo do Jogo

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/submodulos/nucleo/_index|Submódulos — Núcleo]]
- [[docs/regras/_index|Índice de Regras]]
- [[docs/regras/regras_nucleo|Regras do Núcleo]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]
- [[PAINEL_IP|PAINEL_IP]]

---

# Responsabilidade

Controlar a base operacional do jogo **IP — Império Patrimonial**.

O Núcleo do Jogo coordena:

- tempo do jogo;
- avanço diário;
- ciclos mensais;
- ciclos anuais;
- processamento periódico;
- eventos globais;
- barramento de eventos;
- salvamento;
- carregamento;
- autosave;
- orquestração entre módulos.

O Núcleo coordena o funcionamento geral do jogo, mas não deve concentrar regras específicas dos demais módulos.

## Implementação técnica atual

- `GameState.gd` segue como fachada/autoload: mantém estado global, expõe APIs públicas, coordena processadores e emite eventos.
- `Calendar`, `MonthlyCycleProcessor`, `AnnualCycleProcessor`, `EconomyProcessor`, `AssetRevenueProcessor` e demais processadores concentram regras periódicas.
- `DataTableLoader` centraliza leitura de CSVs e conversão básica de valores, evitando parsing genérico dentro do `GameState`.
- `PropertyCatalogProcessor` deriva custo, valor, renda, IPTU, custo mensal, UPT e campos visuais do catálogo `property_types.csv`.
- Regras de domínio recentes foram movidas para processadores: decisões de lance de NPC em `NpcDecisionProcessor`, contratação/demissão em `ProfessionalProcessor` e cálculo derivado de imóveis em `PropertyCatalogProcessor`.

---

# Regra arquitetural principal

Regra central do projeto:

```text
GameState é orquestrador, não depósito de lógica.
```

O [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]] pode:

- manter estado global;
- expor APIs públicas;
- coordenar fluxo;
- chamar processadores;
- aplicar resultados no estado;
- emitir eventos;
- acionar save/load;
- sincronizar módulos.

O `GameState` não deve concentrar regra detalhada de:

- bancos;
- crédito;
- leilões;
- governança;
- profissionais;
- população;
- demanda;
- construção;
- receita de ativos;
- NPCs;
- penalidades;
- reputação;
- Gazeta;
- interface.

Essas regras devem ficar em processadores, módulos especializados, dados externos ou documentos próprios.

---

# Regra consolidada

O Núcleo do Jogo é o motor central do projeto.

Ele controla:

- calendário;
- avanço de dia;
- virada de mês;
- virada de ano;
- processamento econômico periódico;
- eventos globais;
- persistência;
- comunicação entre módulos.

O Núcleo deve **orquestrar**, não substituir os módulos especializados.

Regras específicas devem permanecer em seus módulos próprios:

| Área | Módulo responsável |
|---|---|
| Ocupação hoteleira | [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]] |
| Decisão de NPC | [[docs/modulos/npcs|Módulo 14 — NPCs]] |
| Crédito e cobrança | [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]] |
| Reputação | [[docs/modulos/reputacao|Módulo 19 — Reputação]] |
| Títulos e filantropia | [[docs/modulos/filantropia_titulos|Módulo 18 — Filantropia e Títulos]] |
| Concessões | [[docs/modulos/utilidades|Módulo 10 — Utilidades]] |
| Papéis e dividendos | [[docs/modulos/investimentos|Módulo 12 — Investimentos]] |
| Governança | [[docs/modulos/governanca|Módulo 15 — Governança]] |
| Penalidades | [[docs/modulos/penalidades|Módulo 16 — Penalidades]] |
| Interface | [[docs/modulos/interface|Módulo 22 — Interface]] |

O Núcleo deve chamar processadores, expor APIs ou emitir eventos para que cada módulo reaja no momento correto.

---

# Submódulos oficiais

| # | Submódulo | Documento | Status | Implementação atual |
|---:|---|---|---|---|
| 1 | Calendário e tempo do jogo | [[docs/submodulos/nucleo/01_calendario_tempo|1.1 — Calendário e tempo do jogo]] | Parcial funcional | [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]] controla dia, mês, ano, hora e minuto visíveis; segundos ficam internos para cálculo |
| 2 | Ciclos mensais | [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]] | Parcial funcional | [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState.advance_day()]] detecta virada de mês e delega o fechamento financeiro para [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|monthly_cycle_processor.gd]] |
| 3 | Ciclos anuais | [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos anuais]] | Parcial funcional | `Calendar.advance_day()` detecta virada de ano, [[02_godot_project/ip---imperio-patrimonial/scripts/core/annual_cycle_processor.gd|AnnualCycleProcessor]] consolida resumo anual e `GameState` emite `year_started` |
| 4 | Eventos globais | [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]] | Parcial funcional | Eventos como `game_started`, `day_started`, `month_processed`, `year_started` e `game_loaded` |
| 5 | Processador de renda, custos, impostos e obrigações | [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]] | Parcial funcional | [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]] processa fluxo mensal e obrigações |
| 6 | Barramento de eventos entre módulos | [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]] | Parcial funcional | [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]] distribui eventos entre sistemas |
| 7 | Sistema de salvamento/carregamento | [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]] | Parcial funcional | [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]] salva/carrega JSON e [[02_godot_project/ip---imperio-patrimonial/scripts/core/game_state_snapshot_processor.gd|GameStateSnapshotProcessor]] monta/hidrata o snapshot |

---

# Estado atual

Status geral: **parcial funcional**.

O Núcleo já possui base ativa para:

- calendário diário;
- mês de 30 dias;
- ano de 12 meses;
- avanço de dia;
- virada mensal;
- virada anual;
- `AnnualCycleProcessor` para resumo estrutural anual do jogador, NPCs, mapa, contas e ranking patrimonial;
- `AnnualCycleProcessor` também transforma achados de auditoria anual em obrigações pendentes de governança e revisa prazos de concessões ativas sem renovar automaticamente contratos;
- processamento mensal;
- `MonthlyCycleProcessor` para fechamento financeiro mensal do jogador e NPCs;
- `BalanceCatalogLoader` para carregar catálogos CSV de balanceamento sem deixar o `GameState` concentrar leitura de dados;
- `GameStateSnapshotProcessor` para montar e hidratar save/load de jogador, NPCs, mapa, leilões e Gazeta;
- `GameState.advance_day()` refatorado como orquestrador curto, delegando calendário, construções, leilões, expansão territorial, ciclo mensal, governança e emissão de eventos para etapas privadas/processadores especializados;
- geração de contas pendentes;
- pagamento de contas;
- cobrança bancária mensal;
- eventos globais;
- EventBus;
- save/load;
- autosave mensal;
- integração com jogador;
- integração com NPCs;
- integração com leilões;
- integração com construções;
- integração com Gazeta;
- integração com notificações;
- integração com interface;
- HUD com data completa e comando manual de avanço de dia.

Ainda estão pendentes ou parciais:

- ciclo anual avançado com defesa/acordo institucional, renovação/cassação de concessões, reputação anual profunda e UI dedicada;
- ciclo sazonal;
- calendário turístico;
- lista oficial final de eventos;
- payload padronizado para eventos;
- histórico de eventos avançado;
- UI de fechamento mensal;
- UI de fechamento anual;
- controles avançados de tempo, como pausa, aceleração e avanço automático;
- redução adicional de lógica acumulada no `GameState`.

---

# Implementação relacionada

## Arquivos centrais

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]

## Processadores de domínio

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/annual_cycle_processor.gd|annual_cycle_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|monthly_cycle_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|construction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

## Sistemas integrados

- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/ui_manager.gd|ui_manager.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/gazeta/gazeta.gd|gazeta.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/population_system.gd|population_system.gd]]

---

# Arquitetura atual

O Núcleo opera em camadas:

```text
GameState
→ orquestra estado global e fluxo principal

Calendar
→ controla data e flags temporais

Processadores de domínio
→ calculam regras especializadas

MonthlyCycleProcessor
→ processa fechamento mensal financeiro do jogador e NPCs

AnnualCycleProcessor
→ consolida resumo anual e ranking patrimonial básico

Participant
→ aplica caixa, patrimônio, dívidas, reputação e transações

EventBus
→ distribui eventos

Persistence
→ salva e carrega estado

UI / NotificationManager / Gazeta
→ reagem ao estado e aos eventos
```

---

# Fluxo diário

O avanço diário é o coração do ciclo operacional.

Fluxo esperado:

```text
GameState.advance_day()
→ EventBus.emit("day_started")
→ Calendar.advance_day()
→ processa obras
→ processa prazos de leilões
→ se virou mês, processa ciclo mensal
→ se virou ano, processa ciclo anual
→ EventBus.emit("day_ended")
```

O avanço diário já afeta:

- obras;
- leilões;
- eventos globais;
- detecção de virada de mês;
- detecção de virada de ano.

Relacionado:

- [[docs/submodulos/nucleo/01_calendario_tempo|1.1 — Calendário e Tempo do Jogo]]

---

# Fluxo mensal

A virada mensal ocorre quando o calendário avança do dia 30 para o dia 1.

Fluxo atual:

```text
Calendar.advance_day()
→ detecta virada de mês
→ GameState.advance_day()
→ recalcula população/demanda regional
→ recalcula receitas de ativos
→ calcula receita bruta e custos mensais
→ MonthlyCycleProcessor.process_player_monthly_cycle()
→ EconomyProcessor gera custo de vida, contas e processa fluxo de caixa
→ Participant aplica pending_bills, caixa e transação mensal
→ BankProcessor.process_monthly_collection()
→ MonthlyCycleProcessor.process_npc_monthly_cycle()
→ NPCs processam renda, contas automáticas e ações simples
→ autosave mensal
→ EventBus.emit("month_processed")
```

O ciclo mensal já processa:

- receitas de ativos;
- demanda regional;
- contas pendentes;
- custo de vida;
- IPTU;
- utilidades;
- IR;
- fluxo de caixa;
- cobrança bancária;
- ações simples de NPCs;
- autosave;
- evento `month_processed`.

Relacionado:

- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos Mensais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador Econômico]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]

---

# Fluxo anual

A virada anual ocorre quando o mês avança de 12 para 1.

Estado atual:

- ano é incrementado;
- `AnnualCycleProcessor` gera resumo anual;
- evento `year_started` é emitido com payload estruturado;
- fechamento anual avançado ainda é pendente.

Fluxo atual:

```text
Calendar.advance_day()
→ detecta mudança de ano
→ GameState.advance_day()
→ AnnualCycleProcessor.process_annual_cycle()
→ EventBus.emit("year_started", annual_result)
→ UI/Gazeta/Notificações podem reagir ao resumo anual
→ autosave mensal registra estado pós-fechamento
```

Relacionado:

- [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos Anuais]]

---

# Eventos globais

Eventos globais já existentes ou esperados:

## Eventos de ciclo

- `game_started`
- `game_loaded`
- `day_started`
- `day_ended`
- `month_processed`
- `year_started`

## Eventos de lotes e construções

- `lot_purchased`
- `construction_started`
- `construction_progress_updated`
- `building_constructed`
- `lot_visual_state_changed`

## Eventos de leilão

- `public_land_auction_started`
- `auction_bid_placed`
- `npc_auction_bids_processed`
- `auction_deadlines_processed`
- `auction_finalized`

## Eventos de NPCs

- `npc_simple_actions_processed`

## Eventos de população, demanda e receita

- `regional_population_updated`
- `asset_revenues_recalculated`

## Eventos de economia, contas e crédito

- `pending_bills_generated`
- `bills_paid`
- `credit_analysis_completed`
- `loan_granted`
- `financing_granted`
- `loan_installment_paid`
- `loan_installment_missed`
- `loan_paid_off`
- `loan_defaulted`
- `loan_late_fee_applied`
- `monthly_collection_processed`

## Eventos da Gazeta

- `gazeta_news_published`

Relacionado:

- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos Globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

---

# Save/load

O sistema de persistência atual usa:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|Persistence]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]]

O estado salvo atualmente inclui:

- dia;
- mês;
- ano;
- jogador;
- NPCs;
- participantes;
- mapa/lotes;
- leilões;
- notícias da Gazeta;
- campos legados de caixa, patrimônio e renda mensal.

Autosave:

- `GameState.autosave_enabled`;
- `GameState.autosave_path`;
- autosave automático na virada de mês.

Relacionado:

- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e Carregamento]]

---

# Integrações principais

| Módulo | Integração com o Núcleo |
|---|---|
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Caixa, patrimônio, renda, dívidas, reputação e transações |
| [[docs/modulos/mapa|Módulo 3 — Mapa]] | Lotes, regiões e UPT |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Obras, construções, estados visuais e ativos |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Recalcular demanda regional e efeitos em receitas |
| [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação e Localização]] | Peso territorial nas decisões e receitas |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Receita e maturidade de ativos |
| [[docs/modulos/turismo|Módulo 9 — Turismo]] | Sazonalidade e calendário turístico futuros |
| [[docs/modulos/utilidades|Módulo 10 — Utilidades]] | Contas, serviços essenciais e concessões futuras |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Cobrança mensal, contratos, inadimplência e eventos |
| [[docs/modulos/leiloes|Módulo 13 — Leilões]] | Prazos, lances, finalização e eventos |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Ações simples, competição, ciclo econômico e pagamento automático |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Obrigações, multas e reputação institucional |
| [[docs/modulos/penalidades|Módulo 16 — Penalidades]] | Penalidades futuras e restrições |
| [[docs/modulos/profissionais|Módulo 17 — Profissionais]] | Bônus, custos e efeitos mensais |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Efeitos reputacionais por eventos |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Notícias automáticas e eventos narrativos |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas visíveis ao jogador |
| [[docs/modulos/interface|Módulo 22 — Interface]] | HUD, painéis e atualização visual |

---

# APIs públicas importantes do GameState

O [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]] expõe APIs usadas por UI, testes e módulos.

Exemplos:

## Tempo e ciclo

- `advance_day()`
- `get_current_date()`

## Contas do jogador

- `get_player_pending_bills()`
- `get_player_pending_bills_total()`
- `pay_player_pending_bills()`

## Crédito e banco

- `analyze_credit()`
- `request_loan()`
- `request_financing()`
- `get_player_active_loans()`
- `get_player_total_debt()`
- `get_player_complete_financial_summary()`

## Save/load

- `save_game()`
- `load_game()`

Essas APIs devem permanecer estáveis quando forem usadas pela UI e pelos testes.

---

# Regras de organização interna

## Processadores

Sempre que uma regra crescer, ela deve ser movida para processador ou módulo próprio.

Exemplos:

| Área | Processador |
|---|---|
| Economia mensal | [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|EconomyProcessor]] |
| Crédito e cobrança | [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]] + [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_flow_processor.gd|BankFlowProcessor]] |
| Catálogos de balanceamento | [[02_godot_project/ip---imperio-patrimonial/scripts/core/balance_catalog_loader.gd|BalanceCatalogLoader]] |
| Snapshot save/load | [[02_godot_project/ip---imperio-patrimonial/scripts/core/game_state_snapshot_processor.gd|GameStateSnapshotProcessor]] |
| Leilões | [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|AuctionProcessor]] |
| Construções | [[02_godot_project/ip---imperio-patrimonial/scripts/core/construction_processor.gd|ConstructionProcessor]] |
| Receita de ativos | [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|AssetRevenueProcessor]] |
| Governança | [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|GovernanceProcessor]] |

## EventBus

Comunicação entre módulos deve usar eventos quando houver desacoplamento real.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de Eventos]]

## Dados externos

Regras de balanceamento devem ficar em JSON/CSV quando fizer sentido.

Exemplos:

- `data/balance/*`
- `data/npcs/*`
- `data/participants/*`

---

# Implementado nesta fase/documentação

Este documento consolida:

- Núcleo como módulo 1 oficial;
- submódulos 1.1 a 1.7;
- regra de `GameState` como orquestrador;
- integração com processadores de domínio;
- integração com ciclos mensal/anual;
- integração com eventos;
- integração com save/load;
- integração com bancos, leilões, NPCs, governança, Gazeta e UI;
- status real do MVP;
- pendências principais;
- critério de conclusão.

---

# Pendências macro

- Expandir ciclo mensal para:
  - custos detalhados;
  - dívidas avançadas;
  - multas;
  - manutenção;
  - obrigações específicas por módulo.
- Criar UI para visualizar e pagar `pending_bills` individualmente.
- Expandir ciclo anual para:
  - balanço anual detalhado;
  - rankings avançados;
  - auditorias;
  - títulos;
  - valorização e depreciação;
  - concessões.
- Criar ciclo sazonal para:
  - turismo;
  - demanda regional;
  - eventos especiais;
  - alta/baixa temporada.
- Definir lista final de eventos oficiais do MVP.
- Padronizar payload dos eventos principais.
- Definir política de histórico do `EventBus`.
- Expandir save/load para:
  - investimentos;
  - notificações importantes;
  - governança avançada;
  - concessões;
  - casos legais;
  - histórico de eventos relevante.
- Reduzir gradualmente concentração de regras no `GameState`.
- Extrair ou consolidar regras restantes de:
  - leilões;
  - lotes;
  - NPCs;
  - construções;
  - cobrança;
  - governança.

---

# Critério de conclusão

O Módulo 1 será considerado completo quando:

- calendário suportar ciclos diário, mensal, anual e sazonal;
- processador periódico cobrir renda, custos, impostos, dívidas, multas, manutenção e obrigações;
- eventos globais forem registrados de forma rastreável;
- payloads principais forem padronizados;
- save/load preservar data, jogador, NPCs, lotes, construções, investimentos, eventos e obrigações relevantes;
- autosave for confiável;
- outros módulos conseguirem reagir via `EventBus` sem acoplamento direto;
- `GameState` permanecer como orquestrador fino;
- regras de negócio ficarem nos módulos especializados;
- UI conseguir exibir ciclos, contas, eventos e estado financeiro;
- testes cobrirem avanço diário, mensal, anual, eventos, save/load e processamento periódico.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_ui_panels.gd|test_ui_panels.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Estado validado do projeto

Estado validado mais recente:

- **163/163 testes GUT passando**
- **863 asserts**
- **20 testes Python / pytest**
- Godot headless inicializando sem erro.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status geral

| Área | Status |
|---|---|
| Calendário diário | Parcial funcional |
| Mês de 30 dias | Implementado |
| Ano de 12 meses | Implementado |
| Virada de mês | Parcial funcional |
| Virada de ano | Parcial |
| Processamento econômico | Parcial funcional |
| Pending bills | Implementado |
| Pagamento de contas | Parcial funcional |
| Cobrança bancária mensal | Implementado |
| Eventos globais | Parcial funcional |
| EventBus | Parcial funcional |
| Histórico técnico de eventos | Parcial funcional |
| Save/load | Parcial funcional |
| Autosave mensal | Implementado |
| Integração com NPCs | Parcial funcional |
| Integração com leilões | Parcial funcional |
| Integração com obras | Parcial funcional |
| Integração com Gazeta | Parcial funcional |
| Integração com notificações | Parcial funcional |
| Ciclo anual completo | Pendente |
| Ciclo sazonal | Pendente |
| Calendário turístico | Pendente |
| Lista final de eventos oficiais | Pendente |
| Payload padronizado de eventos | Pendente |
| UI de fechamento mensal | Pendente/parcial |
| UI de fechamento anual | Pendente |
| Orquestração fina do GameState | Em andamento |
