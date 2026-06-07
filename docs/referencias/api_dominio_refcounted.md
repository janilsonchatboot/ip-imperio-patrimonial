---
tipo: referencia_tecnica
status: vigente
projeto: IP — Império Patrimonial
documento_normativo: true
modulos_relacionados: [1, 2, 6, 8, 11, 15, 17, 22]
ultima_atualizacao: 2026-06-06
---

# API de Domínio RefCounted e Fluxos Técnicos

Este documento descreve a API interna dos processadores de domínio do IP e registra diagramas de sequência para orientar desenvolvedores e IAs.

A regra central é:

```text
GameState guarda estado, coordena chamadas e emite eventos.
Classes RefCounted calculam regra de domínio e retornam Dictionary/Array.
UI, NPCs e outros módulos devem preferir fachadas públicas do GameState.
```

## Regras de Uso

- Processadores `RefCounted` não devem acessar UI.
- Processadores de domínio devem receber dados explícitos e retornar dados novos.
- Mutações persistentes acontecem no `GameState` ou em fachadas de fluxo que recebem/aplicam estado.
- UI não deve chamar processadores profundos quando já existir fachada pública no `GameState`.
- NPCs devem usar processadores de decisão/execução próprios, ou fachadas do `GameState`, para preservar limites e eventos.
- Métodos com prefixo `_` são privados do módulo e não fazem parte da API interna estável.

---

# Diagramas de Sequência

## Turno mensal — jogador

```mermaid
sequenceDiagram
    autonumber
    participant GS as GameState
    participant AR as AssetRevenueProcessor
    participant BOF as BusinessOperationFlowProcessor
    participant MCP as MonthlyCycleProcessor
    participant EP as EconomyProcessor
    participant PP as Participant
    participant GP as GovernanceProcessor
    participant BP as BankProcessor
    participant EB as EventBus
    participant P as Persistence

    GS->>GS: _process_monthly_game_cycle()
    GS->>GS: get_monthly_active_map_lots()
    GS->>GS: recalculate_regional_population_demand()
    GS->>AR: recalculate_participant_asset_revenues(player, ...)
    AR-->>GS: participant atualizado + lot_updates
    GS->>BOF: process_monthly_operations(player, npcs, date, month, year)
    BOF-->>GS: participantes atualizados + lot_updates + eventos operacionais
    GS->>MCP: process_player_monthly_cycle(player, gross_revenue, monthly_costs, ...)
    MCP->>PP: calculate_monthly_property_tax(player)
    MCP->>PP: calculate_taxable_property_value(player)
    MCP->>EP: generate_monthly_bills(...)
    EP-->>MCP: pending_bills[]
    MCP->>PP: add_pending_bill(player, bill)
    MCP->>PP: get_pending_bills_total(player)
    MCP->>EP: process_monthly_cycle(cash, income_sources, expense_sources)
    EP-->>MCP: economy_result
    MCP->>PP: add_cash(player, monthly_result)
    MCP->>PP: record_transaction(player, transaction)
    MCP-->>GS: monthly_result + bills + economy_result
    GS->>EB: pending_bills_generated
    GS->>BP: process_monthly_collection(player, ...)
    BP-->>GS: participante + eventos de cobrança
    GS->>GP: process_monthly_governance(player, npcs, rules, month, year)
    GP-->>GS: multas, estados legais e participantes atualizados
    GS->>EB: governance_fine_applied / governance_legal_state_changed
    GS->>EB: month_processed
    GS->>P: save_json(autosave_path, snapshot)
```

## Turno mensal — NPCs

```mermaid
sequenceDiagram
    autonumber
    participant GS as GameState
    participant BOF as BusinessOperationFlowProcessor
    participant MCP as MonthlyCycleProcessor
    participant EP as EconomyProcessor
    participant NDP as NpcDecisionProcessor
    participant PP as Participant
    participant GP as GovernanceProcessor
    participant NAE as NpcActionExecutor
    participant EB as EventBus

    GS->>BOF: process_monthly_operations(player, npcs, date, month, year)
    BOF-->>GS: NPCs atualizados + lot_updates + eventos operacionais
    GS->>MCP: process_npc_monthly_cycle(npcs, tax_rules, month, year, date, cash_overrides)
    loop Para cada NPC
        MCP->>EP: process_monthly_cash_flow(cash, gross_revenue)
        EP-->>MCP: economy_result
        MCP->>PP: add_cash(npc, monthly_result)
        MCP->>EP: generate_monthly_bills(...)
        EP-->>MCP: pending_bills[]
        MCP->>PP: add_pending_bill(npc, bill)
        MCP->>NDP: decide_bill_payment(npc)
        NDP-->>MCP: payment_decision
        MCP->>PP: pay_pending_bill() / pay_pending_bills()
        MCP->>PP: record_transaction(npc, transaction)
    end
    MCP-->>GS: npcs atualizados + results
    GS->>GP: process_monthly_governance(player, npcs, rules, month, year)
    GP-->>GS: governança mensal
    GS->>NDP: plan_simple_monthly_actions(npcs, lots, ...)
    NDP-->>GS: action_plan
    GS->>NAE: execute_simple_monthly_action_plans(GameState, action_plan, max_actions)
    NAE-->>GS: npc_actions
    GS->>EB: npc_simple_actions_processed
    GS->>EB: month_processed
```

## Orquestrador fino — regra prática

```mermaid
sequenceDiagram
    autonumber
    participant UI as UI/NPC/Sistema
    participant GS as GameState
    participant DP as Processador RefCounted
    participant EB as EventBus

    UI->>GS: chama fachada pública
    GS->>GS: lê estado atual
    GS->>DP: passa dados explícitos
    DP-->>GS: retorna Dictionary/Array calculado
    GS->>GS: aplica estado retornado
    GS->>EB: emite evento oficial
    EB-->>UI: UI/notificações/Gazeta reagem
```

---

# API Interna de Domínio

## Núcleo mensal

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `MonthlyCycleProcessor` | `process_player_monthly_cycle(participant, gross_revenue, monthly_costs, net_worth, tax_rules, current_month, current_year, transaction_date, cash_revenue_override = -1.0)` | Participante do jogador, receita/custos, regras fiscais e data | `Dictionary` com `participant`, `economy_result`, `new_bills`, `pending_total`, `monthly_result`, `income_received`, `expense_paid` | Fechamento mensal financeiro do jogador |
| `MonthlyCycleProcessor` | `process_npc_monthly_cycle(npcs, tax_rules, current_month, current_year, transaction_date, cash_revenue_overrides = {})` | Lista de NPCs, regras fiscais, data e exceções de receita-caixa | `Dictionary` com `npcs` e `results` | Fechamento mensal financeiro de todos os NPCs |
| `MonthlyCycleProcessor` | `process_single_npc_monthly_cycle(npc, tax_rules, current_month, current_year, transaction_date, cash_revenue_override = -1.0)` | Um NPC e dados fiscais/mensais | `Dictionary` com participante atualizado, contas, decisão de pagamento e resultado mensal | Testes e fluxos pontuais de NPC |

## Economia

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `EconomyProcessor` | `process_monthly_cycle(cash, income_sources, expense_sources, additional_data = {})` | Caixa atual, fontes de receita e despesa | `Dictionary` com `cash`, `gross_income`, `total_expenses`, `monthly_result`, detalhes por fonte | Fechamento de fluxo financeiro por fontes explícitas |
| `EconomyProcessor` | `process_monthly_cash_flow(cash, monthly_net_income)` | Caixa e resultado mensal consolidado | Mesmo contrato de `process_monthly_cycle()` | Compatibilidade para fluxos simples |
| `EconomyProcessor` | `process_monthly_income(cash, monthly_income)` | Caixa e renda mensal | Mesmo contrato de `process_monthly_cash_flow()` | Compatibilidade retroativa |
| `EconomyProcessor` | `calculate_living_cost(participant_level, base_cost = 1621.0)` | Nível do participante | `float` arredondado | Custo de vida mensal |
| `EconomyProcessor` | `generate_monthly_bills(gross_income, monthly_costs, _net_worth, tax_rules, current_month, current_year, taxable_property_value = 0.0, participant_level = 1, property_tax_override = -1.0)` | Receita/custos, regras fiscais, base tributável e data | `Array[Dictionary]` de contas pendentes | Custo de vida, utilidades, IPTU e IR |

## Governança

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `GovernanceFlowProcessor` | `process_monthly_governance(player, npcs, rules, month, year)` | Jogador, NPCs, regras e data | `Dictionary` com `player`, `npcs`, `events` e resultado bruto | Aplicar governança mensal sem concentrar montagem de NPCs/eventos no `GameState` |
| `GovernanceProcessor` | `process_monthly_governance(player_participant, npc_participants, rules, month, year)` | Jogador, NPCs, regras e data | `Dictionary` com resultado do jogador e lista de NPCs | Multas, reputação institucional e estados legais no mês |
| `GovernanceProcessor` | `try_regularize_participant(participant, rules = {})` | Participante e regras opcionais | `Dictionary` com `participant`, `regularized`, estados e razão | Regularização após quitar pendências |

## Desenvolvimento regional

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `RegionalDevelopmentFlowProcessor` | `build_strategic_landmark_catalog(civic_landmarks_built)` | Marcos cívicos construídos | `Array[Dictionary]` de marcos base + regionais | Catálogo visual de marcos estratégicos |
| `RegionalDevelopmentFlowProcessor` | `recalculate_population_demand(source_lots, neighborhoods, building_types, population_rules, demand_rules, urban_growth_rules, occupancy_rules, previous_regional_population, jobs_rules, decay_rules, civic_landmarks_built, strategic_landmark_projects, date_text, current_day, current_month, current_year, reason)` | Mapa, catálogos regionais, regras e estado anterior | `Dictionary` com população regional, marcos/projetos atualizados, resultado e `events` | Recalcular população, demanda, vocação dinâmica e marcos sem engrossar o `GameState` |
| `RegionalDevelopmentFlowProcessor` | `sync_civic_landmarks_from_population(regional_population, civic_landmarks_built, strategic_landmark_projects, map_lots, date_text, current_day, current_month, current_year, reason)` | População regional e estado de marcos | `Dictionary` com marcos/projetos atualizados e `events` | Criar marcos cívicos e iniciar projetos derivados |
| `RegionalDevelopmentFlowProcessor` | `sync_strategic_landmark_projects(map_lots, strategic_landmark_projects, civic_landmarks_built, date_text, current_day, current_month, current_year, reason)` | Mapa, projetos e catálogo regional | `Dictionary` com projetos, `sync_result` e `events` | Sincronizar projetos estratégicos disponíveis |
| `RegionalDevelopmentFlowProcessor` | `process_strategic_landmark_progress(strategic_landmark_projects, date_text)` | Projetos e data | `Dictionary` com projetos e `progress_result` | Avanço diário de obras estratégicas |

## Participantes

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `Participant` | `create_player(cash, monthly_income, net_worth)` | Dados iniciais | `Dictionary` | Criar jogador em testes/bootstrap |
| `Participant` | `create_npc(participant_id, name, starting_cash, personality_id = "")` | Identidade e caixa | `Dictionary` | Criar NPC em testes/catálogos |
| `Participant` | `refresh_financials(participant)` | Participante | Participante atualizado | Recalcular patrimônio, receitas, custos e nível |
| `Participant` | `add_cash(participant, amount)` / `spend_cash(participant, amount)` | Participante e valor | Participante atualizado | Movimentação de caixa |
| `Participant` | `add_asset(participant, asset)` / `remove_asset_by_id(participant, asset_id)` | Participante e ativo | Participante atualizado | Carteira patrimonial |
| `Participant` | `record_transaction(participant, transaction)` | Participante e lançamento | Participante atualizado | Extrato financeiro |
| `Participant` | `add_pending_bill(participant, bill)` | Participante e conta | Participante atualizado | Obrigações mensais |
| `Participant` | `pay_pending_bills(participant)` / `pay_pending_bill(participant, bill_index)` | Participante e seleção | `Dictionary` de pagamento | UI de contas, NPCs e regularização |
| `Participant` | `get_pending_bills_total(participant)` | Participante | Totais por tipo e total geral | Painéis, governança e alertas |
| `Participant` | `can_start_operation(participant, operation_type, current_active = 0, quantity = 1)` | Participante, operação, contagem e quantidade | `Dictionary` com `allowed` e `reason` | Bloquear crédito, concessões, leilões e investimentos |

## Ativos e receita diária

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `AssetRevenueFlowProcessor` | `process_daily_business_revenues(player, npcs, building_types, date_text)` | Jogador, NPCs, catálogo e data | `Dictionary` com jogador/NPCs atualizados e resumo de renda diária | Entrada diária de caixa de negócios comerciais sem engrossar o `GameState` |
| `AssetRevenueFlowProcessor` | `calculate_monthly_cash_revenue_after_daily_sales(participant, building_types, gross_revenue)` | Participante, catálogo e receita bruta mensal | `float` | Evitar pagamento mensal duplicado de comércios com caixa diário |
| `AssetRevenueFlowProcessor` | `recalculate_city_asset_market(player, npcs, map_lots, building_types, regional_population, demand_rules, rent_rules, occupancy_rules, stock_catalog, concession_catalog, reason = "manual")` | Estado patrimonial da cidade, regras e catálogos de mercado | `Dictionary` com `player`, `npcs`, `map_lots` e `summary` | Recalcular receitas, valores dos lotes e mercado de papéis/concessões fora do `GameState` |
| `AssetRevenueFlowProcessor` | `recalculate_investment_market(player, npcs, dynamic_stocks, dynamic_concessions, reason = "manual")` | Participantes e catálogos dinâmicos | `Dictionary` com participantes atualizados e `summary` | Atualizar carteira de papéis/concessões sem duplicar regra na fachada |
| `AssetRevenueProcessor` | `recalculate_participant_asset_revenues(participant, building_types, regional_population, demand_rules, rent_rules = {})` | Participante, catálogo e demanda regional | `Dictionary` com participante, `updated_assets` e `lot_updates` | Reprecificação e renda de ativos |
| `AssetRevenueProcessor` | `calculate_daily_business_monthly_revenue(participant, building_types)` | Participante e catálogo | `float` | Separar caixa diário de comércios no ciclo mensal |
| `AssetRevenueProcessor` | `process_daily_business_revenues(participant, building_types, transaction_date, days_per_month = 30.0)` | Participante, catálogo e data | `Dictionary` com participante, renda diária e detalhes | Entrada diária de caixa de negócios comerciais |
| `AssetRevenueProcessor` | `is_daily_cash_business_asset(asset, building_data)` | Ativo e dados do prédio | `bool` | Identificar negócio com caixa diário |
| `AssetRevenueProcessor` | `calculate_asset_revenue_demand_factor(asset, building_data, regional_population, demand_rules)` | Ativo, prédio e região | `float` | Mostrar/depurar impacto de demanda |
| `AssetRevenueProcessor` | `calculate_asset_maturity_revenue_factor(asset)` | Ativo | `float` | Mostrar/depurar maturidade |
| `AssetRevenueProcessor` | `advance_asset_maturity(asset)` | Ativo | Ativo atualizado | Progressão mensal de maturidade |

## Turismo e sazonalidade

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `TourismSeasonProcessor` | `get_month_profile(month)` | Mês 1-12 | `Dictionary` com mês, nome, temporada, ocupação e motivo | UI, relatórios e ciclo mensal/anual de turismo |
| `TourismSeasonProcessor` | `build_annual_seasonality_summary(year)` | Ano do jogo | `Dictionary` com meses, ocupação média, alta/baixa temporada e versão de regra | Payload anual e Gazeta |
| `TourismSeasonProcessor` | `apply_monthly_tourism_seasonality(player, npcs, map_lots, building_types, regional_population, month)` | Participantes, mapa, catálogo, demanda regional e mês | `Dictionary` com jogador/NPCs atualizados, updates de lotes e resumo mensal | Aplicar sazonalidade turística no ciclo mensal do `GameState` |
| `TourismSeasonProcessor` | `apply_monthly_seasonality_to_participant(participant, building_types, regional_population, month_profile)` | Um participante, catálogo, demanda regional e perfil mensal | `Dictionary` com participante atualizado, contadores, lotes e demanda reprimida | Testes, NPCs e fluxos pontuais de ativos turísticos |
| `TourismSeasonProcessor` | `is_tourism_asset(asset, building_data)` | Ativo e dados do prédio | `bool` | Identificar hotéis, pousadas e ativos `seasonal_tourism` |

## Terrenos e obras

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `ConstructionFlowProcessor` | `process_daily_progress(map_lots, player, npcs, building_types, date_text)` | Mapa, participantes, catálogo e data | `Dictionary` com `map_lots`, `player`, `npcs`, `construction_result` e `events` | Processar progresso diário e conclusão de obras sem engrossar o `GameState` |
| `TerrainFlowProcessor` | `purchase_lot(lot_id, lot, participant, participant_id, date_text)` | Lote, participante e data | Resultado padronizado com lote, participante, evento e `updated_lots` | Compra direta de terreno pela fachada |
| `TerrainFlowProcessor` | `construct_on_lot(lot_id, lot, building_data, building_id, participant, participant_id, date_text)` | Lote, construção, participante e data | Resultado padronizado com evento e motivo de recálculo | Construção direta concluída |
| `TerrainFlowProcessor` | `start_construction_on_lot(lot_id, lot, map_lots, building_data, building_id, participant, participant_id, date_text)` | Lote principal, mapa, construção e participante | Resultado padronizado com lotes anexados/reservados | Início de obra com suporte a anexação |
| `TerrainFlowProcessor` | `demolish_building_on_lot(primary_lot_id, lot, map_lots, participant, participant_id, date_text)` | Lote primário, mapa e participante | Resultado padronizado com evento e motivo de recálculo | Demolição e liberação de lotes anexados |
| `TerrainFlowProcessor` | `reform_building_on_lot(primary_lot_id, lot, map_lots, building_data, building_id, participant, participant_id, date_text)` | Lote primário, mapa, construção alvo e participante | Resultado padronizado com obra de reforma | Reforma com possível anexação |
| `TerrainFlowProcessor` | `fast_track_construction_on_lot(lot_id, lot, building_data, building_id, participant, participant_id, date_text)` | Obra ativa, construção e participante | Resultado padronizado com prazo reduzido e evento | Aceleração paga de obra |
| `TerrainProcessor` | `get_building_lot_group(primary_lot, map_lots, building_data, participant_id, check_planned_building = true)` | Lote, mapa e construção | Grupo de lotes/UPT | Prévia de anexação para UI/NPC |
| `TerrainProcessor` | `get_demolition_quote(lot)` / `get_reform_cost(lot, building_data)` | Lote e construção alvo | Custo | Cotações de demolição/reforma |

## Valorização imobiliária

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `RealEstateValuationFlowProcessor` | `apply_annual_rent_valuation(player, npcs, building_types, regional_population, demand_rules, rent_rules, occupancy_rules)` | Jogador, NPCs, catálogo, retrato regional e regras | `Dictionary` com `player`, `npcs`, `lot_updates` e contadores | Revisão anual de aluguel/valorização sem engrossar o `GameState` |
| `RealEstateValuationProcessor` | `apply_annual_rent_valuation(participant, building_types, regional_population, rent_rules = {})` | Participante, catálogo e retrato regional | `Dictionary` com participante e contagem | Atualizar base anual de aluguel de um participante |
| `RealEstateValuationProcessor` | `recalculate_participant_land_values(participant, regional_population)` | Participante e retrato regional | `Dictionary` com participante, contagem e `lot_updates` | Recalcular valor de terrenos físicos |
| `RealEstateValuationProcessor` | `calculate_real_estate_valuation_factor(asset, building_data, regional_population)` | Ativo, construção e retrato regional | `float` | Inspecionar fator de valorização local |

## Operação de negócios

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `BusinessOperationFlowProcessor` | `process_monthly_operations(player, npcs, date_text, month, year)` | Jogador, NPCs e data do ciclo mensal | `Dictionary` com `player`, `npcs`, `lot_updates`, contadores e `events` | Orquestrar operação mensal de negócios sem engrossar o `GameState` |
| `BusinessOperationProcessor` | `process_participant_operations(participant, date_text, month, year)` | Participante e data do ciclo mensal | `Dictionary` com `participant`, `updated_assets`, `lot_updates` e `events` | Check mensal de risco operacional de empreendimentos físicos |
| `BusinessOperationProcessor` | `calculate_operational_risk(asset, participant)` | Ativo físico e participante | `Dictionary` com score, status, motivo, cobertura profissional e modo de falha | UI, testes e depuração de risco operacional |
| `BusinessOperationProcessor` | `get_status_label(status)` | Status técnico (`stable`, `warning`, `critical`, `failed`) | Rótulo legível | Painéis e relatórios |

## Bancos e crédito

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `BankProcessor` | `analyze_credit(participant, rules, loan_amount = 0.0, guarantee_assets = [])` | Participante, regras, valor e garantias | Score, faixa, aprovação, juros e limite | UI bancária e decisão NPC |
| `BankProcessor` | `request_loan(participant, amount, term_months, rules, guarantee_assets = [])` | Participante, valor, prazo e regras | Contrato ou erro | Solicitação de empréstimo |
| `BankProcessor` | `request_financing(participant, total_amount, down_payment, term_months, rules, property_asset = {})` | Participante, valor total, entrada, prazo, regras e ativo | Contrato ou erro | Financiamento imobiliário |
| `BankProcessor` | `pay_installment(participant, contract, current_month, current_year)` | Participante, contrato e data | Participante atualizado + contrato/resultado | Pagamento manual/rotina |
| `BankProcessor` | `process_monthly_collection(participant, rules, month, year, is_player)` | Participante, regras, data e tipo | Participante atualizado + cobranças | Cobrança mensal |
| `BankProcessor` | `build_collection_events(participant_id, result)` | ID e resultado de cobrança | `Array[Dictionary]` de eventos | Emissão pelo `GameState` |
| `BankProcessor` | `calculate_total_debt(participant)` | Participante | `float` | Painéis financeiros |
| `BankProcessor` | `get_active_contracts(participant)` | Participante | `Array[Dictionary]` | UI e relatórios |

## Utilidades

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `UtilityServiceProcessor` | `calculate_city_market_metrics(map_lots, building_types, regional_population)` | Mapa, catálogo de construções e retrato regional | `Dictionary` com carga global, carga por serviço, cobertura por bairro, tarifas, custos, margem, risco e fiscalização | Papéis, concessões e leitura técnica do Módulo 10 |
| `UtilityServiceProcessor` | `build_utility_service_summary(map_lots, building_types, regional_population)` | Mapa, catálogo e retrato regional | `Dictionary` resumido por serviço | UI, painéis e depuração de cobertura territorial |
| `UtilityServiceProcessor` | `get_service_coverage(metrics, service_type)` | Métricas e serviço | `Dictionary` com alvo, bairros atendidos, contagem e resumo | Exibir/usar área de atuação da concessionária |
| `UtilityServiceProcessor` | `get_service_load(metrics, service_type)` | Métricas e serviço | `float` | Mercado, concessões e risco por serviço |
| `UtilityServiceProcessor` | `get_service_financial(metrics, service_type)` | Métricas e serviço | `Dictionary` com tarifa, receita, custo, margem, risco e fiscalização | Mercado, concessões, Gazeta e futura fiscalização |
| `UtilityServiceProcessor` | `calculate_sector_score(sector, metrics)` / `calculate_concession_score(service_type, metrics)` | Setor/serviço e métricas | `float` | Precificar papéis e concessões por carga urbana |
| `GameState` | `get_utility_service_market_summary()` | Estado atual do jogo | `Dictionary` resumido por serviço | Fachada para UI e módulos consumidores |

## Investimentos

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `InvestmentFlowProcessor` | `buy_player_stock(player, stock_data, ticker, quantity, date_text)` | Jogador, papel, quantidade e data | Resultado de compra com participante e evento pronto | Compra de papéis pela fachada do `GameState` |
| `InvestmentFlowProcessor` | `sell_player_stock(player, stock_data, ticker, quantity, date_text)` | Jogador, papel, quantidade e data | Resultado de venda com participante e evento pronto | Venda de papéis pela fachada do `GameState` |
| `InvestmentProcessor` | `build_market_summary(participant, stock_catalog)` | Participante e catálogo dinâmico | `Dictionary` de carteira/mercado | UI de Carteira e Bolsa Imperial |

## Profissionais

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `ProfessionalProcessor` | `load_professional_types()` | CSV padrão | `Dictionary` de tipos | Bootstrap e testes |
| `ProfessionalProcessor` | `get_professional_type(professional_types, type_id)` | Catálogo e tipo | `Dictionary` | UI de detalhes |
| `ProfessionalProcessor` | `can_hire_professional(participant, professional_type, professional_types)` | Participante, tipo e catálogo | `Dictionary` de elegibilidade | Botão contratar e NPC |
| `ProfessionalProcessor` | `get_professionals_for_level(professional_types, level)` | Catálogo e nível | `Array[Dictionary]` | Listagem por nível |
| `ProfessionalProcessor` | `calculate_total_cost(participant, professional_types)` | Participante e catálogo | `float` | Fechamento mensal |
| `ProfessionalProcessor` | `calculate_operational_bonus(participant, professional_types)` | Participante e catálogo | `int` | Limites operacionais |
| `ProfessionalProcessor` | `calculate_investment_bonus(participant, professional_types)` | Participante e catálogo | `int` | Investimentos e carteira |
| `ProfessionalProcessor` | `hire_professional_for_participant(participant, type_id, professional_types)` | Participante, tipo e catálogo | `Dictionary` com participante/erro | Contratação |
| `ProfessionalProcessor` | `fire_professional_from_participant(participant, type_id)` | Participante e tipo | `Dictionary` com participante/erro | Demissão |
| `ProfessionalProcessor` | `has_accountant(participant)` / `has_manager(participant)` | Participante | `bool` | Governança e requisitos de ativos |
| `ProfessionalProcessor` | `get_hired_categories(participant)` | Participante | `Array[String]` | UI e governança |

## NPCs

| Classe | Função | Entrada principal | Retorno | Usar para |
|---|---|---|---|---|
| `NpcRelationshipProcessor` | `load_relationship_rules(path)` | Caminho JSON | `Dictionary` de regras | Bootstrap do `GameState` e testes |
| `NpcRelationshipProcessor` | `ensure_relationship_state(npc, rules = {})` | NPC e regras | NPC com `relationship_with_player` normalizado | Hidratar NPCs antigos ou dados parciais |
| `NpcRelationshipProcessor` | `apply_player_event(npc, event_id, rules, date_text = "", context = {})` | NPC, evento, regras, data e contexto | `Dictionary` com NPC atualizado, delta, score e estado | Rivalidade/parceria por evento explícito |
| `NpcRelationshipProcessor` | `process_auction_finalized(npcs, auction_result, rules, date_text = "")` | NPCs, resultado de leilão, regras e data | `Dictionary` com `npcs` e `updates` | Atualizar relação quando jogador e NPC disputam leilão |

---

# Contrato Para Novos Processadores

Ao criar uma nova classe de domínio:

```gdscript
extends RefCounted

static func process_something(input_data: Dictionary, rules: Dictionary = {}) -> Dictionary:
	var updated := input_data.duplicate(true)
	# calcular regra sem acessar UI/autoload se possível
	return {
		"ok": true,
		"data": updated,
		"events": []
	}
```

Critérios:

- Entradas explícitas.
- Retorno serializável em `Dictionary`/`Array`.
- Sem dependência direta de cena.
- Sem emissão direta de evento quando o `GameState` puder emitir.
- Teste GUT focado no processador.
- Documentar a função nesta página quando virar API usada por UI, NPCs ou outro módulo.

---

# Documentos Relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|Contexto para IA]]
- [[01_documentacao/REGRAS_GERAIS_IP|Regras Gerais IP]]
- [[docs/modulos/nucleo|Módulo 1 — Núcleo]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
