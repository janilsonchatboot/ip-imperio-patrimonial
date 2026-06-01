# 📋 Sumário Técnico Completo da Conversa
## IP — Império Patrimonial (Godot 4.6.3)

> **Data:** Junho/2025
> **Propósito:** Análise, validação e teste do protótipo funcional do jogo de simulação imobiliária ambientado no Brasil Império
> **Resultado Final:** ✅ **69/69 testes GUT passando** com **399+ asserts** em **8 arquivos de teste**

---

## 1. Visão Geral da Conversa

A conversa progrediu através de **6 fases principais**, evoluindo da análise completa do código até correções finas de UI:

| Fase | Foco | Resultado Principal |
|------|------|-------------------|
| **1. Análise Inicial** | Leitura completa da arquitetura do código | Entendimento de GameState (~1200 linhas), UI panels, sistema NPC, módulos econômicos |
| **2. Verificação** | Execução da suíte de testes pré-existente | 48 testes originais passando |
| **3. Testes de Ciclo (6 meses)** | Criação de testes de validação de ciclo completo | 61 testes no total (13 novos), validando interação NPC, leilões, construção, economia |
| **4. Sistema de Abas (PanelManager + PanelTab)** | Implementação do gerenciador central de painéis | 2 novos componentes: PanelManager (~150 linhas) e PanelTab (~110 linhas) |
| **5. Depuração de UI (Sobreposição, Tabs, Transparência)** | Correção de overlap entre painéis, abas duplicadas, painel regional escondendo | 3 rodadas de correções em panel_manager.gd, panel_tab.gd, lot_info_panel.gd, main_hud.gd |
| **6. Testes de Interação entre Painéis** | Testes simulando fluxo de clique | 69 testes no total (8 novos), 399 asserts, cobrindo reuso de abas, atualização de título, ordenação |

---

## 2. Stack Técnico

| Tecnologia | Versão | Uso |
|------------|--------|-----|
| Godot Engine | **4.6.3 stable** | Engine do jogo |
| GDScript | Godot 4.x | Toda lógica do jogo e UI |
| GUT (Godot Unit Test) | **9.6.0** | Framework de testes |
| CSV | — | Dados de balanceamento (12 arquivos em `data/balance/`) |
| JSON | — | Save/Load via `persistence.gd` |

### Estrutura de Diretórios (Godot Project)

```
02_godot_project/ip---imperio-patrimonial/
├── autoload/
│   └── game_state.gd          # ~1200 linhas — Orquestrador central (autoload)
├── scripts/
│   ├── core/
│   │   ├── calendar.gd        # RefCounted estático — Avanço de data
│   │   ├── economy_processor.gd # RefCounted estático — Finanças mensais
│   │   ├── event_bus.gd       # Autoload — Sistema de eventos pub/sub
│   │   └── persistence.gd     # Save/Load JSON
│   ├── participants/
│   │   └── participant.gd     # RefCounted — Entidade base (player/NPC)
│   ├── population/
│   │   ├── population_system.gd     # Cálculos regionais (Steps A, E)
│   │   ├── regional_decay.gd        # Step E — Decaimento urbano
│   │   ├── regional_jobs.gd         # Step D — Empregos
│   │   └── population_news_connector.gd # Notícias populacionais
│   ├── ui/
│   │   ├── main_hud.gd             # HUD principal (top-left, 330×195)
│   │   ├── lot_info_panel.gd       # Painel de lote (right side, ~500×480)
│   │   ├── regional_info_panel.gd  # Painel regional (850×500)
│   │   ├── panel_manager.gd        # Gerenciador de abas (tab bar)
│   │   └── panel_tab.gd            # Aba individual (HBoxContainer)
│   ├── main/
│   │   └── main.gd
│   ├── map/
│   │   ├── lot.gd
│   │   └── map_generator.gd
│   └── gazeta/
│       └── gazeta.gd
├── scenes/
│   ├── ui/
│   │   ├── MainHUD.tscn
│   │   └── LotInfoPanel.tscn
│   ├── map/
│   │   └── Map.tscn
│   └── core/
│       └── Main.tscn
├── tests/
│   ├── test_balance_data.gd         # 22 testes — Core logic, NPC, auctions
│   ├── test_full_screen_functions.gd # 13 testes — 6-month cycles, UI panels
│   ├── test_core_systems.gd         # 8 testes — Calendar, economy, events
│   ├── test_participants.gd         # 9 testes — Participant creation, levels
│   ├── test_balance.gd              # 1 teste — Aritmética simples
│   ├── test_balance_advanced.gd     # 6 testes — CSV parsing, formulas
│   ├── test_revenue.gd              # 2 testes — Hotel revenue formulas
│   └── test_panel_interaction.gd    # 8 testes — Panel tab reuse, stacking
└── data/balance/
    ├── property_types.csv           # 12+ building types
    ├── stocks.csv                   # 10+ stocks
    ├── rent_rules.csv, upt.csv, neighborhoods.csv (20+ bairros)
    ├── population_rules.csv, demand_rules.csv
    ├── occupancy_rules.csv, urban_growth_rules.csv
    ├── jobs_rules.csv, decay_rules.csv (8 regras)
    └── constructions.csv
```

---

## 3. Arquitetura do Jogo

### 3.1 GameState.gd — O Orquestrador

**Princípio arquitetural (Módulo 6+):** `GameState` **não contém lógica de domínio inline**. Ele orquestra chamando módulos `RefCounted` estáticos.

**Responsabilidades:**
- Gerenciar estado: `current_day`, `current_month`, `current_year`
- Manter `player` e `npcs` (arrays de dicionários de participantes)
- Manter `map_lots` (grid 8×8 = 64 lotes)
- Manter `auctions` (dicionário de leilões ativos)
- Manter `regional_population` (dados calculados por bairro)
- Coordenar `advance_day()` mensalmente
- Emitir eventos via `EventBus`
- Save/Load via `Persistence`
- Carregar dados CSV de balanceamento (12 arquivos)

**Fluxo de `advance_day()`:**
1. Emite `day_started`
2. `Calendar.advance_day()` calcula nova data (30 dias/mês, 12 meses/ano)
3. Processa progresso de construções (`_process_construction_progress`)
4. Processa prazos de leilões (`_process_auction_deadlines`)
5. **Se mudou de mês:**
   a. Recalcula população/demanda regional (`recalculate_regional_population_demand`)
   b. Recalcula receitas de ativos por demanda regional
   c. Monta `income_sources` e `expense_sources`
   d. Chama `EconomyProcessor.process_monthly_cycle()`
   e. Adiciona resultado ao caixa do jogador
   f. Processa NPCs (`_process_npc_monthly_income`)
   g. Processa ações de NPCs (`process_npc_simple_actions`)
   h. Autosave
   i. Emite `month_processed`
6. Se mudou de ano: emite `year_started`
7. Emite `day_ended`

### 3.2 Core Modules (RefCounted Estáticos)

#### Calendar
```gdscript
static func advance_day(day: int, month: int, year: int) -> Dictionary
# Retorna: {day, month, year, month_changed, year_changed}
```

#### EconomyProcessor
```gdscript
static func process_monthly_cycle(
    cash: float,
    income_sources: Dictionary,   # {"aluguel_casa": 1500.0}
    expense_sources: Dictionary,  # {"condominio": 500.0} ← POSITIVOS sempre!
    additional_data: Dictionary = {}
) -> Dictionary
# Retorna: {cash, gross_income, total_expenses, net_result, monthly_result,
#           income_received, expense_paid, income_detail, expense_detail}
```

**⚠️ Regra crítica:** `expense_sources` deve conter valores **POSITIVOS** — o processador soma e subtrai. Se passar `-500.0`, a condição `if amount > 0.0` falha e a despesa é ignorada.

#### EventBus (Autoload)
```gdscript
func subscribe(event_name: String, listener: Callable) -> void
func unsubscribe(event_name: String, listener: Callable) -> void
func emit(event_name: String, data = null) -> void
func get_event_history() -> Array[Dictionary]     # buffer circular, 200 entradas
func clear_event_history() -> void
```

### 3.3 Participant.gd — Entidade Base

**Métodos principais (todos estáticos):**
- `create_player(cash, monthly_income, net_worth) -> Dictionary`
- `create_npc(id, name, cash, personality_id) -> Dictionary`
- `spend_cash(participant, amount) -> Dictionary` (com `transaction_ok` flag)
- `add_cash(participant, amount) -> Dictionary`
- `add_asset(participant, asset) -> Dictionary`
- `add_debt(participant, debt) -> Dictionary`
- `refresh_financials(participant) -> Dictionary`
- `calculate_level(monthly_income) -> int`
- `get_operational_limits(participant) -> Dictionary`
- `can_start_operation(participant, operation_type, current_active, quantity) -> Dictionary`

**Níveis:**
| Nível | Renda Mensal Mínima | Leilões | Ações |
|-------|-------------------|---------|-------|
| Aprendiz (1) | — | 1 | 100 |
| Bronze (2) | R$ 100.000 | 2 | 500 |
| Prata (3) | R$ 500.000 | 3 | 5000* |
| Ouro (4) | R$ 1.000.000 | 3 | 1000 |

*Com bônus profissional

### 3.4 UI Panels

| Painel | Arquivo | Cena | Posição | Tamanho |
|--------|---------|------|---------|---------|
| **MainHUD** | `main_hud.gd` | `MainHUD.tscn` | (20, 20) | 330×195 |
| **LotInfoPanel** | `lot_info_panel.gd` | `LotInfoPanel.tscn` | anchor_right=1, left=-520, top=20, right=-20 | ~500×480 |
| **RegionalInfoPanel** | `regional_info_panel.gd` | (criado via script) | (10, 60) | **850×500** ⚠️ |
| **PanelManager** | `panel_manager.gd` | (criado via script) | topo, offset_left=360 | 30px altura |
| **PanelTab** | `panel_tab.gd` | (criado via script) | dentro do PanelManager | 26px altura |

### 3.5 NPCs (12 iniciais)

| ID | Nome | Personalidade | Caixa |
|----|------|--------------|-------|
| npc_001 | Antônio Valença | imobiliario_patrimonialista | 250K |
| npc_002 | Beatriz Monteiro | empresarial | 350K |
| npc_003 | Carlos Dantas | investidor | 300K |
| npc_004 | Dra. Helena Fontes | institucional | 280K |
| npc_005 | Marina Albuquerque | filantropo | 240K |
| npc_006 | Roberto Leiloeiro | agressivo_leiloes | 260K |
| npc_007 | Sérgio Prudente | conservador | 220K |
| npc_008 | Vitor Saldanha | especulador | 230K |
| npc_009 | Lúcia Andrade | gestor_organizado | 320K |
| npc_010 | Mauro Risco | problematico_legal | 180K |
| npc_011 | Clara do Mar | turistico_hoteleiro | 300K |
| npc_012 | Eduardo Infra | concessionario_infraestrutura | 450K |

---

## 4. Suíte de Testes (69 testes, 399+ asserts)

### 4.1 `test_balance_data.gd` — 22 Testes

**Foco:** Dados de balanceamento, lógica central, ciclo NPC, leilões, contabilidade

| Teste | O que valida |
|-------|-------------|
| `test_property_types_loaded_from_csv` | 12+ building types, casa_simples cost=R$85K, market=R$309K |
| `test_stocks_loaded_from_csv_and_dividend_formula` | 10+ tickers, ENIP3 dividend yield 8% |
| `test_upt_rules_loaded_from_csv` | upt_value por tipo, can_build_on_lot |
| `test_neighborhoods_loaded_and_lot_config_uses_regional_data` | 20+ bairros, classes, vocações, preços |
| `test_population_and_demand_rules_loaded_from_csv` | people_per_unit=4, max_occupancy=0.98 |
| `test_map_upt_summary_and_region_unlock_rules` | 64 lotes, 3 disponíveis, 61 bloqueados |
| `test_lot_visual_state_defaults_and_transitions` | terreno_vazio → em_leilao → obra → concluído |
| `test_lot_visual_state_change_emits_event_and_validates_state` | Evento emitido, valida estado inválido |
| `test_regional_population_and_demand_are_derived_from_residential_buildings` | População calculada após construção |
| `test_commercial_revenue_depends_on_regional_demand` | demand_revenue_factor < 1.0 em região vazia |
| `test_business_catalog_size_and_maturity_fields_are_loaded` | tamanho, maturidade, risco |
| `test_commercial_business_matures_monthly` | Maturidade aumenta após recálculo |
| `test_npc_simple_action_enters_public_land_auction` | NPC entra em leilão |
| `test_npc_simple_action_starts_construction_after_auction_win` | NPC constrói após vencer leilão |
| `test_npc_monthly_income_preserves_npcs_without_income` | NPC sem renda não quebra |
| `test_npc_six_month_cycle_auctions_builds_and_receives_income` | **6 meses completos**: NPC compra, constrói, recebe renda |
| `test_purchase_and_building_accounting_rules` | Caixa, patrimônio, renda após compra+construção |
| `test_public_land_auction_lifecycle` | Criação, lance, finalização |
| `test_npcs_can_cover_public_land_auction_bid` | NPCs cobrem lances |
| `test_public_land_auction_deadline_closes_without_bids` | Leilão expira sem lances |
| `test_public_land_auction_duration_depends_on_location_class` | Classe S = 3 dias |
| `test_late_auction_bid_extends_deadline` | Bid estende prazo em 2 dias |

### 4.2 `test_full_screen_functions.gd` — 13 Testes

**Foco:** Ciclos de 6 meses, UI panels, análise de sobreposição visual

| Teste | O que valida |
|-------|-------------|
| `test_six_month_cycle_full_game_state` | 180 dias → mês 7, 6 processamentos, 360 eventos, income > 0 |
| `test_six_month_cycle_with_npc_interaction` | NPCs em leilões e construções por 6 meses |
| `test_economy_processor_monthly_cycle_detailed` | Múltiplas fontes, expense values POSITIVOS |
| `test_calendar_whole_six_month_cycle` | Calendar puro: 6 meses em 180 dias |
| `test_game_state_snapshot_after_six_months` | Snapshot + save + load após 6 meses |
| `test_event_system_after_six_months` | Histórico ≤ 200 entradas |
| `test_all_getters_return_valid_data` | 15 getters da UI validados |
| `test_main_hud_scene_exists` | 6 labels + 1 button |
| `test_lot_info_panel_scene_exists` | 13 child nodes |
| `test_regional_info_panel_script_exists` | Script instancia com scroll |
| `test_panel_manager_functionality` | show, toggle, close, close_all |
| `test_panel_tab_types` | Setup com IMÓVEL/REGIÃO |
| `test_ui_panel_positions_no_critical_overlap` | Análise documental de sobreposição |

### 4.3 `test_core_systems.gd` — 8 Testes

**Foco:** Calendar, EconomyProcessor, GameState.advance_day(), EventBus

### 4.4 `test_participants.gd` — 9 Testes

**Foco:** Criação de participantes, níveis, finanças, reputação, restrições legais

### 4.5 `test_balance.gd` — 1 Teste

Aritmética simples (1+1==2)

### 4.6 `test_balance_advanced.gd` — 6 Testes

CSV parsing, ocupação hoteleira, manutenção, fórmula de aluguel

### 4.7 `test_revenue.gd` — 2 Testes

Fórmulas de receita de hotel (alta/baixa temporada)

### 4.8 `test_panel_interaction.gd` — 8 Testes

**Foco:** Reutilização de abas, atualização de título, ordenação, painel sobreposto

| Teste | O que valida | Asserts |
|-------|-------------|:-------:|
| `test_show_same_lot_panel_reuses_tab` | Clicar 2× no mesmo lote = 1 aba (não duplica) | 2 |
| `test_show_different_lots_updates_title_not_duplicates` | Clicar em lote diferente = atualiza título, sem nova aba | 3 |
| `test_tab_bar_position_after_hud` | offset_left >= 350 (após HUD, que vai até 350) | 2 |
| `test_open_lot_then_region_keeps_both_tabs` | Ambos os painéis ficam visíveis simultaneamente | 3 |
| `test_close_region_keeps_lot_panel` | Fechar região não fecha o painel de lote | 3 |
| `test_panel_tab_set_title_updates_button_text` | set_title() atualiza panel_title e botão | 1 |
| `test_panel_manager_update_title_changes_tab_text` | update_panel_title() propagado para a aba | 2 |
| `test_tabs_ordered_left_to_right` | Abas mantêm ordem de criação (esquerda→direita) | 3 |
| **Total** | | **19** |

---

## 5. Sistema de Abas (PanelManager + PanelTab)

### 5.1 PanelManager API Pública

| Método | Descrição |
|--------|-----------|
| `show_panel(panel_id, panel_type, panel_title, panel_control)` | Abre painel ou reativa se já existe |
| `toggle_panel(panel_id, panel_type, panel_title, panel_control)` | Alterna visibilidade; cria se não existe |
| `close_panel(panel_id)` | Fecha painel e remove aba |
| `close_all()` | Fecha todos os painéis |
| `is_panel_visible(panel_id) -> bool` | Verifica visibilidade |
| `has_open_panels() -> bool` | True se algum painel estiver aberto |
| `update_panel_title(panel_id, p_type, p_title)` | Atualiza título da aba existente |

### 5.2 PanelTab API

| Método | Descrição |
|--------|-----------|
| `setup(p_id, p_type, p_title)` | Configura ID, tipo e título |
| `set_open_state(state)` | Alterna visual aberto/fechado |
| `set_title(p_type, p_title)` | Atualiza texto do botão principal |

**Sinais:** `tab_clicked(panel_id)`, `close_requested(panel_id)`

### 5.3 Cores por Tipo de Painel

| Tipo | Cor de Fundo | Cor do Texto | Uso |
|------|:------------:|:------------:|-----|
| **IMÓVEL** | `(0.15, 0.25, 0.55)` | `(0.6, 0.8, 1.0)` | LotInfoPanel |
| **REGIÃO** | `(0.15, 0.50, 0.20)` | `(0.5, 1.0, 0.5)` | RegionalInfoPanel |
| **GAZETA** | `(0.55, 0.25, 0.10)` | `(1.0, 0.7, 0.4)` | Futuro |
| **EXTRATO** | `(0.35, 0.18, 0.45)` | `(0.8, 0.6, 1.0)` | Futuro |

### 5.4 Arquitetura do Sistema de Abas

```
Main (Node3D)
  └→ UI (CanvasLayer)
       ├→ PanelManager (Control) ← Barra de abas no topo
       │   └→ TabBar (HBoxContainer)
       │       ├→ PanelTab [IMÓVEL: Lot_00_00]
       │       ├→ PanelTab [REGIÃO: Resumo]
       │       └→ ...
       ├→ MainHUD (PanelContainer)
       │   └→ [Botão "📊 Regiões"]
       ├→ RegionalInfoPanel (PanelContainer) ← Irmão do MainHUD
       └→ LotInfoPanel (PanelContainer)
```

**Decisões de Design:**
- PanelManager **não é Autoload** — instanciado como filho de CanvasLayer em `main.gd`
- Tabs **não reparenteiam** painéis — cada painel mantém posição/ancoragem original
- Painéis **recebem referência** via injeção: `panel_manager_ref`
- `_bring_panel_to_front()` ajusta apenas o índice `move_child()` no CanvasLayer

---

## 6. Problemas Encontrados e Soluções

### Problema 1: Type Inference Errors em GDScript
**Issues:** `var hud := MainHUDScene.instantiate()` → `"Cannot infer the type"`
**Solução:** Usar `var hud: Node = MainHUDScene.instantiate()` — tipo explícito

### Problema 2: `await` em Modo Headless
**Issues:** `await get_viewport().process_frame` em headless lança `"Invalid access to property"`
**Solução:** Remover todos os `await` de testes headless-compatible

### Problema 3: Lambda Scope no EventBus
**Issues:** Lambda captura `day_events` por valor (nunca incrementa)
**Solução:** Declarar variáveis de rastreamento no nível do script + método nomeado:
```gdscript
var _day_events := 0
func _on_day_started(_d): _day_events += 1
EventBus.subscribe("day_started", _on_day_started)
```

### Problema 4: EconomyProcessor — Valores de Despesa
**Issues:** `expense_sources` com valores negativos são ignorados (`if amount > 0.0`)
**Solução:** Todos os valores de `expense_sources` devem ser **positivos**

### 🔴 Problema 5: Dynamic Panel IDs Criando Abas Duplicadas
**Issues:** `_panel_id = "lot_%s" % lot_id` gerava IDs únicos por lote (`"lot_Lot_00_00"`, `"lot_Lot_00_01"`), criando uma nova aba para cada clique
**Solução:** 
- `lot_info_panel.gd`: `_panel_id = "lot_info"` (constante) — PanelManager reusa a aba existente
- `lot_info_panel.gd`: Chamada adicional `panel_manager_ref.update_panel_title()` após `show_panel()` para atualizar o texto da aba

### 🔴 Problema 6: Panel Overlap ao Alternar Regiões
**Issues:** Abrir "Regiões" deixava o painel de lote visível por baixo, causando sobreposição de texto
**Solução (3 rodadas de correção):**
1. ❌ Esconder `LotInfoPanel` — rejeitado (painel IMÓVEL não interfere)
2. ✅ **Esconder `MainHUD`** (`visible = false`) — é o painel da esquerda que fica atrás do regional

### 🔴 Problema 7: RegionalPanel Desaparecendo Junto com HUD
**Issues:** RegionalInfoPanel era filho de MainHUD via `add_child()` — ao esconder o HUD, o painel regional também sumia
**Solução:** Mudar de `add_child()` para `parent.add_child()` em `_create_regional_info_panel()`, fazendo dele **irmão** do MainHUD no mesmo CanvasLayer

### 🔴 Problema 8: Tab Bar Sobrepondo HUD
**Issues:** `offset_left = 200` — tabs começavam no meio do HUD (que vai até x=350)
**Solução:** Mudar para `offset_left = 360`

### 🟡 Problema 9: PanelTab Usando Iteração para Update Visual
**Issues:** `_update_visual()` iterava sobre todos os filhos do `_bg` para encontrar botões
**Solução:** Armazenar referências diretas a `_main_btn` e `_close_btn`

### 🟡 Problema 10: Testes com Base Type Errada
**Issues:** Testes usavam `PanelContainer` para mocks mas tentavam acessar `panel_type`/`panel_title` (inexistentes)
**Solução:** Mudar mocks para `Control` nodes (que PanelManager aceita como `panel_control: Control`)

---

## 7. Operações de Arquivos

### Arquivos Criados

| Arquivo | Propósito |
|---------|-----------|
| `01_documentacao/SUMMARY_CONVERSA_COMPLETO.md` | **Este documento** — sumário completo da conversa |
| `tests/test_panel_interaction.gd` | 8 testes de interação entre painéis (tab reuse, título, ordenação) |
| `scripts/ui/panel_manager.gd` | Gerenciador central de abas (~150 linhas, sessão anterior) |
| `scripts/ui/panel_tab.gd` | Componente de aba individual (~110 linhas, sessão anterior) |
| `scripts/population/regional_decay.gd` | Step E — Degradação urbana (~180 linhas, sessão anterior) |

### Arquivos Modificados

| Arquivo | Mudanças |
|---------|----------|
| `scripts/ui/panel_manager.gd` | `offset_left` 200→360; adicionado método `update_panel_title()` |
| `scripts/ui/panel_tab.gd` | Armazenados `_main_btn` e `_close_btn` como referências diretas; adicionado `set_title()` |
| `scripts/ui/main_hud.gd` | `_toggle_regional_panel()` agora esconde **MainHUD** (`visible=false`); `_create_regional_info_panel()` adiciona painel como **irmão** (`parent.add_child`) em vez de filho |
| `scripts/ui/lot_info_panel.gd` | `_panel_id` mudou de dinâmico (`"lot_%s" % lot_id`) para fixo (`"lot_info"`); adicionada chamada `update_panel_title()` após `show_panel()` |
| `scripts/main/main.gd` | (Sessão anterior) Adicionado PanelManager como filho de CanvasLayer; injeção de referência |

---

## 8. Padrões de Código Estabelecidos

### Padrão de Módulo Estático (Módulo 6 em diante)
```gdscript
extends RefCounted
# Sem variáveis de instância persistentes
# Todos os métodos são estáticos (static func)
# Recebe dados, processa, retorna resultado
# GameState orquestra chamadas e armazena estado
```

### Módulos que Seguem Este Padrão
| Módulo | Arquivo | Status |
|--------|---------|:------:|
| PopulationSystem | `scripts/population/population_system.gd` | ✅ |
| RegionalJobs | `scripts/population/regional_jobs.gd` | ✅ |
| RegionalDecay | `scripts/population/regional_decay.gd` | ✅ |
| PopulationNewsConnector | `scripts/population/population_news_connector.gd` | ✅ |

### GameState como Orquestrador
- GameState **não contém lógica de domínio inline**
- Chama módulos, armazena estado, emite eventos via `EventBus`
- UI e NewsConnector reagem a eventos — nunca chamam GameState diretamente para lógica

### Padrão de Injeção de Dependência (UI)
```gdscript
# main.gd — criação e injeção
var panel_manager := PanelManager.new()
ui_layer.add_child(panel_manager)
panel_manager.offset_bottom = 30
lot_info_panel.panel_manager_ref = panel_manager
main_hud.set_panel_manager(panel_manager, lot_info_panel)
```

### Padrão de Evento: Subscribe/Unsubscribe
```gdscript
EventBus.subscribe("event_name", _callback)
# ... run code that triggers event ...
EventBus.unsubscribe("event_name", _callback)
```

### Padrão de Teste: Preservação de Estado
```gdscript
var original_value := GameState.current_day
# ... modify GameState, run test ...
GameState.current_day = original_value  # restore
```

---

## 9. Problemas de Layout Identificados

### 9.1 RegionalInfoPanel — CRÍTICO ⚠️
**Dimensões:** `custom_minimum_size = Vector2(850, 500)` — Painel enorme
**Posição:** `position = Vector2(10, 60)` — Canto superior esquerdo
**Sobreposição:** SIM — Sobre MainHUD (20..350, 20..215) e tudo mais
**Arquivo:** `scripts/ui/regional_info_panel.gd` — Constantes `PANEL_WIDTH := 850`, `PANEL_HEIGHT := 500`
**Ação necessária:** Reduzir para ~400×300 OU posicionar abaixo do HUD (y ≥ 215)

### 9.2 LotInfoPanel em Viewports Pequenas — BAIXO
**Posicionamento:** `anchor_right = 1.0`, `left = -520` — Em viewports < 890px de largura, invade o lado esquerdo
**Ação necessária:** Considerar layout responsivo ou viewport mínima de 1280×720

---

## 10. Eventos do Sistema

| Evento | Emissor | Receptor |
|--------|---------|----------|
| `regional_population_updated` | GameState | RegionalInfoPanel, PopulationNewsConnector |
| `month_processed` | GameState | PopulationNewsConnector (indireto) |
| `building_constructed` | GameState | GameState (trigga recálculo) |
| `construction_progress_updated` | GameState | LotInfoPanel |
| `construction_started` | GameState | UI |
| `lot_purchased` | GameState | UI |
| `lot_visual_state_changed` | GameState | UI |
| `auction_bid_placed` | GameState | UI |
| `auction_finalized` | GameState | UI |
| `asset_revenues_recalculated` | GameState | UI |
| `game_started` / `game_loaded` | GameState | UI |
| `day_started` / `day_ended` | GameState | Sistema de eventos |
| `month_processed` | GameState | População, autosave |
| `year_started` | GameState | UI |

---

## 11. Estado do Projeto vs. MVP

### Resumo dos 24 Módulos

| Módulo | Nome | Status MVP | Observação |
|:------:|------|:----------:|------------|
| 1 | Mapa, Câmera e Navegação | ✅ | |
| 2 | Terrenos | ✅ | |
| 3 | Construções | ✅ | |
| 4 | Imóveis | ⚠️ Parcial | Compra/venda básica; falta venda, reforma, manutenção, abandono, interdição |
| 5 | Jogador | ✅ | |
| 6 | Regiões e Dinâmica Populacional | ✅ | Steps A-E completos; falta F (Serviços/Turismo/Logística) e G (Vocação Dinâmica) |
| 7 | Vocação Regional e Localização | ✅ | |
| 8 | Negócios | ⚠️ Parcial | Catálogo existe; falta falência, requisitos profissionais |
| 9 | HUD | ✅ | |
| 10 | Mercado de Imóveis | ✅ | |
| **11** | **Banco/Crédito** | **❌ GAP** | **Empréstimo, financiamento, garantia** |
| 12 | Investimentos e Papéis | ⏳ Pós-MVP | |
| 13 | Leilões | ❌ | Disputa privada / mercado secundário |
| 14 | Relatórios e Extratos | ✅ | |
| **15** | **Impostos e Obrigações** | **❌ GAP** | **Stubbed em advance_day()** |
| **16** | **Governança e Consequências** | **❌ GAP** | |
| **17** | **Profissionais** | **❌ GAP** | **Contador nível 1** |
| 18 | Filantropia e Títulos | ⏳ Pós-MVP | |
| 19 | Eventos | ✅ | |
| 20 | Gazeta (Imprensa) | ⚠️ Parcial | ✅ Back-end / ❌ UI de leitura |
| **21** | **Notificações** | **❌ GAP** | **UI de alertas** |
| 22 | Save/Load | ✅ | |
| 23 | Finais e Game Over | ⏳ Pós-MVP | |
| 24 | Multiplayer | ⏳ Pós-MVP | |

### Os 6 GAPs Prioritários do MVP

| Prioridade | Sistema | Módulo | Esforço | Depende de |
|:----------:|---------|:------:|:-------:|:----------:|
| **1️⃣** | Notificações básicas | 21 | ⭐ | — |
| **2️⃣** | Impostos simples | 15 | ⭐⭐ | Notificações |
| **3️⃣** | Governança básica | 15/16 | ⭐⭐ | Notificações + Impostos |
| **4️⃣** | UI da Gazeta | 20 | ⭐⭐ | Notificações (ideal) |
| **5️⃣** | Profissional básico | 17 | ⭐ | — |
| **6️⃣** | Banco/Crédito básico | 11 | ⭐⭐⭐⭐ | Vários |

---

## 12. Trabalho Pendente

### 🔴 Alta Prioridade

| Tarefa | Arquivo | Descrição |
|--------|---------|-----------|
| **Reduzir RegionalInfoPanel** | `regional_info_panel.gd` | Reduzir 850×500 para ~400×300 ou posicionar abaixo do HUD (y ≥ 215) |
| **Testes de Integração UI** | (novo) | Simular fluxo `_on_lot_selected()` + `_toggle_regional_panel()` end-to-end |
| **Limpeza de warnings** | Todos | 2 warnings de unfreed children, 16 leaked RIDs ao sair |

### 🟡 Média Prioridade

| Tarefa | Módulo | Descrição |
|--------|--------|-----------|
| Módulo 15 — Impostos | game_state.gd | Stubbed em `advance_day()` — adicionar expense sources |
| Módulo 11 — Dívidas e Juros | game_state.gd | Stubbed em `advance_day()` — adicionar expense sources |
| Maturidade de Imóveis Comerciais | game_state.gd | `_calculate_asset_maturity_revenue_factor()` e `_advance_asset_maturity()` implementados mas precisam de avanço mensal |
| Save/Load Round-trip | persistence.gd | Validar após ciclos complexos de 6 meses com NPCs |
| Step F — Serviços/Turismo/Logística | population/ | Demanda por serviços, turismo sazonal, logística |
| Step G — Vocação Dinâmica | population/ | Regiões mudam de vocação baseado em score de crescimento (threshold: 2.5) |

### 🟢 Baixa Prioridade

| Tarefa | Descrição |
|--------|-----------|
| Mais variedade de personalidade NPC | 12 NPCs com 12 personalidades — todas hardcoded em `_create_initial_npcs()` |
| Integração Gazeta | EventBus emite eventos mas Gazeta.gd não está conectada para gerar notícias |
| LotInfoPanel responsivo | anchor_right=1, left=-520 — problemático em viewports < 890px |
| offset_bottom = 30 | Hardcoded em main.gd — deveria ser constante `TAB_BAR_HEIGHT := 30` |

---

## 13. Limitações Conhecidas

1. **Modo headless não renderiza UI** — Análise de overlap é documental, não visual
2. **Eventos de mouse/clique não testáveis** em headless mode
3. **Sem testes de regressão visual** — cores, transparência, layout não são capturados
4. **Sem testes de integração completos** para `Main.tscn` (exigiria renderização)
5. **Viewport headless é < 1024×600** — impossível testar layout responsivo

---

## 14. Comando de Validação

```bash
# Executar todos os testes GUT (69 testes, 399+ asserts):
cd /caminho/para/IP-Imperio-Patrimonial
godot --headless --path 02_godot_project/ip---imperio-patrimonial \
  --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit

# Inicialização headless (valida compilação):
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit
```

---

## 15. Histórico de Decisões da Sessão

| Decisão | Data | Motivo |
|---------|:----:|--------|
| `_panel_id` fixo em "lot_info" | 2026-05-26 | Evitar criação de abas duplicadas por lote |
| MainHUD escondido ao abrir Regiões | 2026-05-26 | Painel da esquerda precisa sumir para não sobrepor regional |
| RegionalInfoPanel como irmão do HUD | 2026-05-26 | `parent.add_child()` em vez de `add_child()` para não ser escondido junto |
| `offset_left = 360` para tab bar | 2026-05-26 | Começar após o HUD que termina em x=350 |
| Referências diretas a botões no PanelTab | 2026-05-26 | Evitar iteração frágil sobre filhos |
| `set_title()` e `update_panel_title()` | 2026-05-26 | API para atualizar texto da aba ao selecionar lote diferente |
| PanelManager não é autoload | (anterior) | Painéis são componentes de cena, não globais |
| Tabs não reparenteiam painéis | (anterior) | Cada painel mantém posição/ancoragem original |
| Cores fixas por tipo de painel | (anterior) | Identificação visual imediata |

---

*Este documento deve ser lido antes de qualquer intervenção no projeto, em conjunto com `01_documentacao/CONTEXTO_PARA_IA.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.*
