# Sumário Completo — Módulo 6: População, Demanda e Crescimento Urbano

> **Projeto:** IP — Império Patrimonial  
> **Motor:** Godot Engine 4.6.3 (GDScript)  
> **Última atualização:** 2026-05-27
> **Status:** 110 testes GUT / 563 asserts — todos passando
> **Step D (Empregos e Fluxo Regional):** ✅ Concluído em 2026-05-26
> **Step E (Degradação e Recuperação Regional):** ✅ Concluído em 2026-05-26  
> **Step F (Serviços, Turismo e Logística Variáveis):** ✅ Implementado em 2026-06-06
> **Step G (Vocação Dinâmica Regional):** ✅ Implementado em 2026-06-06
> **Autoria:** Conversa IA + Desenvolvedor (Janilson)

---

## 1. Visão Geral da Conversa

A conversa focou na implementação do **Módulo 6 (População, Demanda e Crescimento Urbano)** seguindo o mandato arquitetônico de manter `GameState.gd` como orquestrador enxuto, extraindo toda lógica de domínio para módulos dedicados no padrão `RefCounted` com métodos estáticos (mesmo padrão usado por `Participant`, `Calendar`, `EconomyProcessor`).

### Progressão do trabalho

| Etapa | Descrição | Status |
|---|---|---|
| **Step A** | Extração da lógica de população/demanda/crescimento para `PopulationSystem` (módulo separado) | ✅ Concluído |
| **Step B** | UI de exibição regional via `RegionalInfoPanel` | ✅ Concluído |
| **Step C** | Integração com Gazeta via `PopulationNewsConnector` | ✅ Concluído |
| **Step D** | Empregos e fluxo regional (`regional_jobs.gd`) | ✅ Concluído |
| **Step E** | Degradação/recuperação regional (`regional_decay.gd`) | ✅ Concluído |
| **Step F** | Serviços/turismo/logística variáveis | ✅ Implementado |
| **Step G** | Vocação dinâmica afetando eventos e Gazeta | ✅ Implementado |

---

## 2. Regra Consolidada: GameState como Orquestrador (Módulo 6 em diante)

A implementação do Módulo 6 estabeleceu um padrão arquitetural obrigatório para **todos os módulos futuros** (7 em diante):

### Princípio

- `GameState.gd` **não contém lógica de domínio inline**.
- `GameState.gd` é o **orquestrador**: chama módulos, armazena estado, emite eventos.
- Toda lógica de domínio fica em classes `RefCounted` com métodos estáticos.

### Padrão de módulo estático

```gdscript
extends RefCounted
# Sem variáveis de instância persistentes
# Todos os métodos são estáticos (static func)
# Recebe dados, processa, retorna resultado
# GameState orquestra chamadas e armazena estado
```

### Fluxo típico

```
GameState.advance_day()
  └→ chama módulo_estatico.calcular(dados_recebidos)
       └→ módulo processa e retorna resultado
  └→ GameState armazena resultado
  └→ EventBus.emit("evento", resultado)
       ├→ UI se atualiza
       └→ NewsConnector publica notícias
```

### Módulos que seguem este padrão

| Módulo | Arquivo | Status |
|---|---|---|
| PopulationSystem | `scripts/population/population_system.gd` | ✅ Implementado |
| RegionalJobs | `scripts/population/regional_jobs.gd` | ✅ Implementado |
| RegionalDecay | `scripts/population/regional_decay.gd` | ✅ Implementado |
| PopulationNewsConnector | `scripts/population/population_news_connector.gd` | ✅ Implementado |

### Por que isso é importante

1. **GameState enxuto**: não cresce sem controle; cada módulo novo é um arquivo separado
2. **Testabilidade**: módulos estáticos podem ser testados isoladamente
3. **Manutenibilidade**: regras de negócio ficam isoladas por domínio
4. **Histórico**: essa regra foi criada durante o Step A-C do Módulo 6, quando a lógica inline em GameState causou problemas de compilação. A solução foi extrair para PopulationSystem.

---

## 4. Arquitetura e Padrões Técnicos

### Stack

| Componente | Tecnologia |
|---|---|
| Engine | Godot 4.6.3 (stable) |
| Linguagem | GDScript com tipagem estrita (`warnings_as_errors = true`) |
| Testes | GUT (Godot Unit Testing) — 110 testes, 563 asserts |
| Eventos | Singleton `EventBus` (subscribe/emit pattern) |
| Persistência | CSV-based balance data carregado em runtime |
| Módulos | Autoloads (`GameState`, `Gazeta`, `EventBus`) + classes `RefCounted` estáticas |

### Padrão de módulo estático (RefCounted)

```
extends RefCounted

# Sem variáveis de instância persistentes
# Todos os métodos são estáticos (static func)
# Recebe dados, processa, retorna resultado
# GameState orquestra chamadas e armazena estado
```

### Restrições de tipagem (GDScript)

- Toda atribuição `:=` que recebe valor de retorno `Variant` deve ter tipo explícito:
  - ❌ `var x := dict.get("key", 0)` → erro de compilação
  - ✅ `var x: int = int(dict.get("key", 0))`
- Todas as assinaturas de função e variáveis de membro exigem tipo explícito
- `Node.get_child_index()` **não existe** no Godot 4.6.3 — usar `get_children().find(node)`

### Fluxo de dados (PopulationSystem + RegionalJobs)

```
GameState.advance_day()
  └→ recalculate_regional_population_demand()
       └→ PopulationSystem.calculate_regional_summaries(...)
            ├── _initialize_summaries(neighborhoods) — inclui campos de emprego
            ├── _accumulate_building_totals(...)
            ├── _finalize_summaries(...)
            │    ├── _calculate_gradual_population(...)
            │    ├── occupancy_rate
            │    ├── commercial_demand_index
            │    ├── service_demand_index
            │    └── urban_growth_score
            ├── RegionalJobs.calculate_jobs(summaries, map_lots, building_types, jobs_rules)
            │    ├── _accumulate_generated_jobs() — empregos por comércio/turismo
            │    ├── _finalize_jobs_balances() — consumo, saldo, ocupação
            │    └── _estimate_regional_flow() — fluxo entre bairros
            └── _apply_jobs_demand_adjustments() — emprego afeta demanda e crescimento
       └→ regional_population = summaries
       └→ EventBus.emit("regional_population_updated", result)
            ├── RegionalInfoPanel._on_population_updated() → _refresh() — inclui coluna Empregos
            └── PopulationNewsConnector._on_regional_population_updated()
                 ├── _check_occupancy_change()
                 ├── _check_population_milestone()
                 ├── _check_growth_threshold()
                 └── _check_jobs_threshold() — NOVO: superávit/déficit crítico
```

---

## 5. Arquivos Criados

### 5.1 `scripts/population/population_system.gd` (~180 linhas)

**Função:** Núcleo de lógica populacional, demanda e crescimento urbano.

**Assinatura principal:**
```gdscript
static func calculate_regional_summaries(
    map_lots: Dictionary,
    neighborhoods: Dictionary,
    building_types: Dictionary,
    population_rules: Dictionary,
    demand_rules: Dictionary,
    urban_growth_rules: Dictionary,
    occupancy_rules: Dictionary,
    previous_regional_population: Dictionary
) -> Dictionary
```

**Métodos internos:**
- `_initialize_summaries()` — Cria estrutura inicial para cada bairro com valores default
- `_accumulate_building_totals()` — Percorre lotes, acumula capacidade e população alvo por tipo (residencial/comercial/turismo)
- `_accumulate_lot()` — Processa lote individual, calcula capacidade e fator de ocupação
- `_finalize_summaries()` — Aplica crescimento gradual, calcula índices derivados
- `_calculate_gradual_population()` — `nova_pop = atual + (alvo - atual) * 0.12`, mínimo de 1 pessoa
- `_calculate_residential_capacity()` — Baseado em `base_area_m2`, `area_per_unit`, `people_per_unit`, UPT
- `_calculate_lot_occupancy_factor()` — Combina demanda de mercado, classe de localização e estado visual
- `_get_location_class_factor()` — S=1.55, A=1.25, B=1.0, C=0.85, D=0.65
- `_round_to()` / `_get_rule_value()` — Utilitários

**Campos retornados por bairro:**
| Campo | Tipo | Descrição |
|---|---|---|
| `population` | int | População atual (pós-crescimento gradual) |
| `population_capacity` | int | Capacidade máxima residencial |
| `occupancy_rate` | float | `population / capacity` (0.0 a 1.0) |
| `commercial_demand_index` | float | Demanda por comércio |
| `service_demand_index` | float | Demanda por serviços |
| `urban_growth_score` | float | Score de crescimento urbano |
| `residential_upt` | int | UPT residencial ocupada |
| `commercial_upt` | int | UPT comercial ocupada |
| `tourism_upt` | int | UPT turística ocupada |
| `active_buildings` | int | Total de construções ativas |

---

### 5.2 `scripts/population/population_news_connector.gd` (~170 linhas)

**Função:** Conecta eventos de população (`regional_population_updated`) à Gazeta, publicando notícias automaticamente.

**Métodos:**
- `start()` / `stop()` — Inscreve/desinscreve do EventBus
- `_on_regional_population_updated(data)` — Callback principal, itera sobre regiões
- `_check_occupancy_change()` — Notícia quando ocupação ≥ 90% (HIGH) ou ≤ 30% (HIGH)
- `_check_population_milestone()` — Notícia quando população cruza 100, 500, 1000, 5000, 10000
- `_check_growth_threshold()` — Notícia quando growth_score ≥ 0.5 (MEDIUM) ou cai de ≥ 0.5 para < 0.3

**Importância das notícias:**
| Evento | Importância |
|---|---|
| Ocupação ≥ 90% | HIGH (3) |
| Ocupação ≤ 30% | HIGH (3) |
| População ≥ 5000 | HIGH (3) |
| População ≥ 1000 | MEDIUM (2) |
| População 100/500 | LOW (1) |
| Growth ≥ 0.5 | MEDIUM (2) |
| Queda de growth | MEDIUM (2) |

---

### 5.3 `scripts/ui/regional_info_panel.gd` (~240 linhas)

**Função:** Painel toggleable de 780×500px mostrando dados populacionais, empregos e crescimento por bairro. Construído inteiramente em código (sem modificar .tscn).

**Layout (atualizado com Step D):**
- Título: "📊 Informações Regionais"
- Tabela com colunas:
  | Coluna | Largura | Cor especial |
  |---|---|---|
  | Bairro | 160px | — |
  | Classe | 50px | S=ouro, A=verde, B=azul, C=laranja, D=cinza |
  | População | 110px | — |
  | Ocupação | 70px | ≥90%=verde, ≥70%=verde claro, ≥40%=amarelo, <40%=vermelho |
  | **Empregos** | **80px** | **superávit=verde, déficit=vermelho, equilíbrio=cinza** |
  | Demanda Com. | 90px | — |
  | Demanda Serv. | 90px | — |
  | Crescimento | 80px | ≥0.5=verde, ≥0.2=verde claro, ≥0.05=amarelo, <0.05=vermelho |

A coluna Empregos exibe `gerados/consumidos saldo` (ex: `5/8 +3` para superávit, `8/3 -5` para déficit).

**Ordenação:** Classe S → A → B → C → D, depois por growth_score decrescente.

**Eventos:** Subscreve `regional_population_updated` no `_ready()`, desinscreve no `_exit_tree()`.

---

## 6. Arquivos Modificados

### 6.1 `autoload/game_state.gd`

**Adições:**
- `const PopulationSystem := preload("res://scripts/population/population_system.gd")`
- `const PopulationNewsConnector := preload("res://scripts/population/population_news_connector.gd")`
- Variável `_population_news_connector: PopulationNewsConnector`
- Chamada `_init_population_news()` em `_ready()`
- Método `_init_population_news()`: instancia e chama `start()`

**Delegação:**
```gdscript
# ANTES (inline em GameState):
func recalculate_regional_population_demand(...):
    # ~50 linhas de lógica inline

# DEPOIS (delegação para PopulationSystem):
func recalculate_regional_population_demand(reason: String = "manual") -> Dictionary:
    var summaries: Dictionary = PopulationSystem.calculate_regional_summaries(
        map_lots, neighborhoods, building_types,
        population_rules, demand_rules, urban_growth_rules,
        occupancy_rules, regional_population
    )
    regional_population = summaries.duplicate(true)
    EventBus.emit("regional_population_updated", {"reason": reason, "regions": summaries})
    return result
```

**Remoções:** `_calculate_residential_capacity()` e `_calculate_lot_occupancy_factor()` (movidos para PopulationSystem). Métodos utilitários mantidos: `_get_location_class_factor()`, `_round_to()`, `_get_rule_value()` (ainda usados por outras partes do GameState).

---

### 6.2 `scripts/ui/main_hud.gd`

**Adições:**
- `const RegionalInfoPanel := preload("res://scripts/ui/regional_info_panel.gd")`
- Variáveis `_regional_info_panel`, `_toggle_button`
- Botão "📊 Regiões" posicionado após o botão de avançar dia
- Panel aparece como overlay em position (10, 60)
- Fix: `get_children().find(node)` em vez de `get_child_index(node)` para compatibilidade Godot 4.6.3

---

### 6.3 `scripts/population/population_system.gd` — Alterações Step D

**Adições:**
- `const RegionalJobs := preload("res://scripts/population/regional_jobs.gd")`
- Parâmetro opcional `jobs_rules: Dictionary = {}` na assinatura de `calculate_regional_summaries()`
- Campos de emprego no `_initialize_summaries()`: `jobs_generated`, `jobs_consumed`, `jobs_balance`, `jobs_flow`, `jobs_occupation_rate`, `employment_rate`
- Método `_apply_jobs_demand_adjustments()` — aplica boost/redução de demanda baseado em emprego e fluxo

**Fluxo:** Ao final de `calculate_regional_summaries()`, se `jobs_rules` não está vazio:
1. `RegionalJobs.calculate_jobs(summaries, map_lots, building_types, jobs_rules)` — preenche campos de emprego
2. `_apply_jobs_demand_adjustments(summaries, jobs_rules)` — ajusta `commercial_demand_index`, `service_demand_index` e `urban_growth_score`

### 6.4 `scripts/ui/regional_info_panel.gd` — Alterações Step D

**Adições:**
- `PANEL_WIDTH` aumentado de 700 para 780px
- Nova coluna **Empregos** (80px) na tabela, exibindo `gerados/consumidos saldo`
- Método `_format_jobs_balance()` — formata string de empregos
- Método `_jobs_balance_color()` — cor baseada no saldo: verde (superávit), vermelho (déficit), cinza (equilíbrio)

### 6.5 `scripts/population/population_news_connector.gd` — Alterações Step D

**Adições:**
- Documentação atualizada para incluir notícias de empregos
- Chamada a `_check_jobs_threshold()` no callback `_on_regional_population_updated()`
- Método `_check_jobs_threshold()` — publica notícias quando:
  - Superávit crítico (≥20 trabalhadores excedentes): "Bairro X tem excedente de mão-de-obra" (MEDIUM)
  - Déficit crítico (≤ -20 vagas não preenchidas): "Bairro X atrai trabalhadores de outras regiões" (MEDIUM)

---

## 7. Dados de Balanceamento

### `population_rules.csv`

| Regra | Valor | Descrição |
|---|---|---|
| `people_per_unit` | 4 | Pessoas por unidade residencial |
| `area_per_residential_unit_m2` | 45 | m² por unidade para estimativa |
| `default_population_attraction_rate` | 0.12 | Taxa mensal de crescimento gradual |
| `max_occupancy_rate` | 0.98 | Ocupação máxima (98%) |
| `degraded_occupancy_factor` | 0 | Fator para ativo degradado |
| `recovery_occupancy_factor` | 0.65 | Fator para ativo em recuperação |
| `premium_occupancy_factor` | 1.08 | Fator para ativo premium/reformado |

### `demand_rules.csv`

| Regra | Valor | Descrição |
|---|---|---|
| `commercial_population_divisor` | 1000 | Divisor populacional na demanda comercial |
| `service_population_divisor` | 1200 | Divisor populacional na demanda por serviços |
| `tourism_upt_weight` | 0.03 | Peso da UPT turística na demanda comercial |
| `commercial_upt_service_weight` | 0.04 | Peso da UPT comercial na demanda por serviços |
| `empty_region_min_revenue_factor` | 0.15 | Fator mínimo para comércio em região vazia |
| `full_demand_max_revenue_factor` | 1.25 | Fator máximo para demanda forte |

### `urban_growth_rules.csv`

| Regra | Valor | Descrição |
|---|---|---|
| `population_growth_weight` | 0.001 | Peso da população no score de crescimento |
| `active_building_growth_weight` | 0.08 | Peso de prédios ativos |
| `commercial_upt_growth_weight` | 0.03 | Peso de UPT comercial |
| `tourism_upt_growth_weight` | 0.03 | Peso de UPT turística |
| `decay_low_occupancy_threshold` | 0.25 | Limiar para degradação regional (Step E) |
| `vocation_change_growth_threshold` | 2.5 | Limiar para mudança de vocação (Step G) |

### `jobs_rules.csv`

| Regra | Valor | Descrição |
|---|---|---|
| `jobs_per_commercial_upt` | 2.5 | Empregos gerados por UPT comercial |
| `jobs_per_tourism_upt` | 1.8 | Empregos gerados por UPT turística |
| `jobs_consumed_per_resident` | 0.35 | Empregos consumidos por residente |
| `flow_capacity_ratio` | 1.5 | Capacidade máxima de fluxo externo por vaga |
| `jobs_flow_demand_boost_weight` | 0.04 | Peso do fluxo de trabalhadores na demanda |
| `jobs_high_occupation_threshold` | 0.92 | Ocupação considerada alta |
| `jobs_low_occupation_threshold` | 0.45 | Ocupação considerada baixa |
| `jobs_empty_region_penalty` | 0.15 | Penalidade se região tem vagas mas pouca população |

### `occupancy_rules.csv`

| Regra | Estado Visual | Fator |
|---|---|---|
| `normal` | ativo_concluido | 1.0 |
| `premium` | premium_reformado | 1.08 |
| `recovery` | em_recuperacao | 0.65 |
| `degraded` | degradado_abandonado | 0.0 |
| `interdicted` | interditado | 0.0 |
| `blocked` | bloqueado | 0.0 |

---

## 8. Fórmulas Implementadas

### Empregos Gerados por Construção

```
gerados += round(upt_used × jobs_per_commercial_upt)   # se commercial
gerados += round(upt_used × jobs_per_tourism_upt)      # se tourism
```

### Empregos Consumidos

```
consumidos = round(população × jobs_consumed_per_resident)
```

### Saldo de Empregos

```
balance = consumidos - gerados
# Positivo = superávit de trabalhadores (mais pessoas que vagas)
# Negativo = déficit de trabalhadores (mais vagas que pessoas)
```

### Taxa de Ocupação de Vagas

```
occupation_rate = clamp(consumidos / gerados, 0.0, 2.0)
```

### Fluxo Regional

```
fluxo máximo que uma região pode receber = max(0, round(gerados × flow_capacity_ratio) - gerados)
# Distribuição: surplus → deficit, ordenado por maior necessidade
# jobs_flow positivo = recebeu trabalhadores
# jobs_flow negativo = enviou trabalhadores
```

### Boost de Demanda por Empregos

```
boost = 1.0 + (jobs_flow × flow_demand_boost_weight)
if occupation_rate < low_threshold: boost *= 0.85
if occupation_rate > high_threshold: boost *= 1.08
clamp(boost, 0.5, 2.0)
```

### Taxa de Emprego Regional

```
effective_jobs = max(0, generated + flow)
needed_jobs = max(1, round(population × jobs_consumed_per_resident))
employment_rate = clamp(effective_jobs / needed_jobs, 0.0, 1.0)
```

### Ajuste de Demanda por Serviços (via employment_rate)

```
service_boost = 1.0 + (employment_rate × 0.15)
```

### Ajuste de Crescimento Urbano (via jobs_balance)

```
growth_boost = 1.0 + (jobs_balance × 0.0005)
clamp(growth_boost, 0.8, 1.5)
```

---

### Crescimento Populacional Gradual

```
novo_pop = atual + (alvo - atual) × 0.12
```

- Se delta existe mas |step| < 1, step = ±1 (movimento mínimo)
- Se é o primeiro cálculo (sem dado anterior), usa o alvo diretamente
- Resultado mínimo: 0

### Capacidade Residencial

```
unidades = max(1, round(base_area_m2 / area_per_unit))
capacidade = max(1, unidades × people_per_unit × upt_used)
```

### Fator de Ocupação por Lote

```
fator = demand_market × class_factor × visual_factor
clamp(0.0, max_occupancy_rate)
```

### Índice de Demanda Comercial

```
commercial_demand = market_demand
    + (população / commercial_population_divisor)
    + (tourism_upt × tourism_factor × tourism_upt_weight)
```

### Índice de Demanda por Serviços

```
service_demand = market_demand
    + (população / service_population_divisor)
    + (commercial_upt × commercial_upt_service_weight)
```

### Score de Crescimento Urbano

```
growth_score = (população × pop_weight)
    + (active_buildings × building_weight)
    + (commercial_upt × commercial_weight)
    + (tourism_upt × tourism_weight)
```

---

## 9. Problemas e Soluções

### Problema 1: Type inference from Variant

**Sintoma:** `SCRIPT ERROR: Parse Error: The variable type is being inferred from a Variant value`  
**Causa:** `var x := dict.get("key", default)` onde `get()` retorna `Variant`  
**Solução:** Tipagem explícita em todas as atribuições: `var x: int = int(dict.get("key", 0))`

### Problema 2: Callback ausente

**Sintoma:** `Identifier "_on_population_updated" not declared in the current scope`  
**Causa:** RegionalInfoPanel subscreveu EventBus com callback inexistente  
**Solução:** Adicionar `func _on_population_updated(_data: Dictionary) -> void: _refresh()`

### Problema 3: `get_child_index()` indisponível

**Sintoma:** `Nonexistent function 'get_child_index' in base 'VBoxContainer'`  
**Causa:** Godot 4.6.3 removeu `Node.get_child_index()`  
**Solução:** Substituir por `get_children().find(node)`

### Problema 4: Lógica inline em GameState

**Sintoma:** ~100 linhas de edição, testes quebrados  
**Causa:** Tentativa inicial de implementar crescimento gradual inline no GameState  
**Solução:** Reverter edição inline, criar PopulationSystem como módulo separado, delegar de GameState

---

## 10. Testes

**Suíte GUT:** 110 testes, 563 asserts — todos passando.

```
godot --headless --path 02_godot_project/ip---imperio-patrimonial \
  --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

**Testes de inicialização headless:**
```
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit
```

Arquivos de teste:
- `tests/test_balance.gd`
- `tests/test_balance_advanced.gd`
- `tests/test_balance_data.gd`
- `tests/test_core_systems.gd`
- `tests/test_participants.gd`
- `tests/test_revenue.gd`

---

## 11. Dependências entre Módulos

```
GameState.gd (orquestrador)
  ├── PopulationSystem (cálculos estáticos)
  │    └── RegionalJobs (empregos e fluxo — Step D)
  ├── PopulationNewsConnector (eventos → Gazeta) — inclui _check_jobs_threshold()
  ├── EventBus (comunicação)
  │     ├── RegionalInfoPanel (UI — inclui coluna Empregos)
  │     └── Gazeta (notícias — inclui notícias de emprego)
  ├── Calendar (tempo)
  ├── EconomyProcessor (fluxo de caixa)
  └── Participant (entidade)
```

| Evento | Emissor | Receptor |
|---|---|---|
| `regional_population_updated` | GameState | RegionalInfoPanel, PopulationNewsConnector |
| `month_processed` | GameState | PopulationNewsConnector (indireto) |
| `building_constructed` | GameState | GameState (trigga recálculo) |

---

## 12. Trabalho Pendente (Módulo 6)

### Step D: Empregos e Fluxo Regional ✅

**Arquivo criado:** `scripts/population/regional_jobs.gd`

Funcionalidades implementadas:
- ✅ Cada construção comercial gera 2.5 empregos/UPT, turística gera 1.8 empregos/UPT
- ✅ População consome 0.35 empregos por residente
- ✅ Saldo de empregos por bairro (superávit/déficit)
- ✅ Fluxo regional: trabalhadores de bairros com superávit ocupam vagas em bairros com déficit
- ✅ Efeito na demanda comercial (boost por fluxo, penalidade por desemprego)
- ✅ Efeito na demanda por serviços (via employment_rate)
- ✅ Efeito no crescimento urbano (via jobs_balance)
- ✅ Notícias na Gazeta para superávit e déficit críticos
- ✅ Coluna Empregos na UI regional
- ✅ Regras parametrizadas em `jobs_rules.csv`

### Step E: Degradação/Recuperação Regional ✅

**Arquivo criado:** `scripts/population/regional_decay.gd` (~180 linhas)

**Dependência:** `decay_rules.csv` com 8 regras de balanceamento

**Funcionalidades implementadas:**
- ✅ Imóveis degradados/abandonados (`degradado_abandonado`, `interditado`) reduzem atratividade da região
- ✅ Imóveis em recuperação (`em_recuperacao`) reduzem o score de degradação
- ✅ Cálculo do `decay_score` (0.0 a 1.0) combinando:
  - Proporção de imóveis degradados (peso 0.55)
  - Penalidade por baixa ocupação abaixo de 25% (peso 0.45)
  - Bônus de recuperação (0.25)
- ✅ Efeitos aplicados no summary regional:
  - `market_demand` reduzido proporcionalmente ao decay
  - `tourism_factor` reduzido proporcionalmente ao decay
  - `commercial_demand_index` e `service_demand_index` reduzidos
  - `urban_growth_score` reduzido
- ✅ Integração com `PopulationSystem.calculate_regional_summaries()` — chamado após jobs
- ✅ `decay_score`, `decayed_properties`, `recovery_properties`, `total_properties` nos summaries
- ✅ Notícias na Gazeta via `PopulationNewsConnector._check_decay_change()`:
  - Score crítico (≥0.3): notícia HIGH
  - Piora significativa (≥0.1): notícia MEDIUM
  - Melhora significativa (≥0.1): notícia LOW
- ✅ Coluna "Degradação" (70px) no `RegionalInfoPanel` com escala de 5 cores (verde→vermelho)
- ✅ Regras parametrizadas em `decay_rules.csv`

### Step F: Serviços/Turismo/Logística Variáveis

❌ Pendente — ainda não implementado.

### Step G: Vocação Dinâmica

Funcionalidades esperadas:
- Regiões mudam de vocação baseado em score de crescimento
- Threshold definido: `vocation_change_growth_threshold = 2.5`
- Mudança de vocação afeta preço dos terrenos, renda dos ativos, comportamento de NPCs e notícias na Gazeta

---

## 13. Comandos de Build e Validação

```bash
# Testes GUT (Godot)
godot --headless --path 02_godot_project/ip---imperio-patrimonial \
  --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit

# Headless initialization
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit

# Testes Python (se aplicável)
python -m pytest -q
```

---

## 14. Histórico de Decisões

| Decisão | Data | Motivo |
|---|---|---|
| Extrair PopulationSystem de GameState | 2026-05 | Manter GameState como orquestrador enxuto; seguir padrão de módulos RefCounted estáticos |
| CRESCIMENTO GRADUAL (não instantâneo) | 2026-05 | População deve crescer gradualmente, simulando atração mensal realista |
| Rate = 0.12 (configurável em CSV) | 2026-05 | Taxa base para crescimento gradual; ajustável sem modificar código |
| RegionalInfoPanel em código puro | 2026-05 | Evitar modificações em .tscn; manter UI gerada programaticamente |
| get_children().find() em vez de get_child_index() | 2026-05 | Compatibilidade com Godot 4.6.3 (método removido) |
| Tipagem explícita em todas Variants | 2026-05 | Projeto usa `warnings_as_errors = true`; inferência de Variant é erro |
| RegionalJobs como módulo separado (não inline) | 2026-05 | Seguir mesmo padrão de PopulationSystem: RefCounted estático chamado por PopulationSystem |
| jobs_balance = consumido - gerado | 2026-05 | Positivo = superávit de trabalhadores (mais moradores que vagas); intuitivo para economia real |
| Fluxo proporcional ao déficit | 2026-05 | Distribuição ordenada: regiões com maior déficit recebem primeiro; limitado por flow_capacity_ratio |
| jobs_rules como parâmetro opcional | 2026-05 | Compatibilidade retroativa: se jobs_rules não for passado, empregos não são calculados |

---

## 15. Glossário do Módulo 6

| Termo | Definição |
|---|---|
| **PopulationSystem** | Classe RefCounted estática com lógica de capacidade, crescimento gradual, demanda e crescimento urbano |
| **PopulationNewsConnector** | Classe RefCounted que escuta eventos de população e publica na Gazeta |
| **RegionalInfoPanel** | UI construída em código mostrando tabela de dados regionais |
| **Attraction Rate** | Taxa mensal de crescimento gradual (default 0.12) |
| **Ocupação (Occupancy)** | `população / capacidade`, de 0.0 a 1.0 |
| **Demanda Comercial** | Índice derivado de população, turismo e demanda base do bairro |
| **Demanda por Serviços** | Índice derivado de população, UPT comercial e demanda base |
| **Urban Growth Score** | Score composto por população, prédios ativos e UPT comercial/turística |
| **Classe de Localização** | S, A, B, C, D — afeta ocupação, preço e potencial de crescimento |
| **Capacidade Residencial** | Máximo de moradores baseado em unidades, pessoas por unidade e UPT |
| **RegionalJobs** | Módulo RefCounted estático para empregos e fluxo regional (Step D) |
| **jobs_generated** | Empregos gerados por construções comerciais e turísticas no bairro |
| **jobs_consumed** | Empregos necessários para atender a população residente |
| **jobs_balance** | Saldo: consumido - gerado; positivo = superávit de mão-de-obra |
| **jobs_flow** | Fluxo de trabalhadores entre bairros; positivo = recebeu, negativo = enviou |
| **employment_rate** | Taxa de emprego regional (0.0 a 1.0) considerando empregos locais + fluxo |
| **Flow Capacity Ratio** | Razão máxima de trabalhadores externos vs vagas locais (default 1.5) |
