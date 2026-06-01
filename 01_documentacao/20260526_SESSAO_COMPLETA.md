# Sumário Completo da Sessão — 2026-05-26

> **Projeto:** IP — Império Patrimonial  
> **Motor:** Godot Engine 4.6.3 (GDScript)  
> **Validação atual:** 48 testes GUT / 290 asserts — todos passando  
> **Inicialização headless:** ✅ Sem erros  
> **Testes Python (pytest):** 20 testes — todos passando

---

## 1. Visão Geral da Sessão

Esta sessão executou **duas tarefas principais** em sequência:

| # | Tarefa | Descrição | Status |
|---|--------|-----------|--------|
| **A** | Reestruturação de Documentação | PLANEJAMENTO_IP.md movido para `historico/`, todas as referências atualizadas | ✅ |
| **B** | **Step E — Degradação/Recuperação Regional** | Módulo `regional_decay.gd` implementado e integrado | ✅ |

---

## 2. Tarefa A — Reestruturação da Documentação

### Problema

O arquivo `01_documentacao/PLANEJAMENTO_IP.md` continha **logs de conversa antigos e rascunhos**, mas ainda era referenciado como "Documento de apoio" obrigatório em 5+ documentos do projeto.

### Solução

1. **Movido** para `01_documentacao/historico/PLANEJAMENTO_IP_HISTORICO.md`
2. **Anotado como histórico não-mandatório** — consultar apenas para rastrear origem de decisões antigas
3. **Criada nova ordem de prioridade** com 9 níveis em `CONTEXTO_PARA_IA.md`
4. **Atualizadas todas as referências** nos seguintes arquivos:
   - `01_documentacao/CONTEXTO_PARA_IA.md` — novo priority order, regra GameState orquestrador
   - `01_documentacao/REGRAS_GERAIS_IP.md` — referências atualizadas
   - `11_modulos/REGRAS_GERAIS.md` — referências atualizadas
   - `PAINEL_IP.md` — movido para seção "Documentação histórica"
   - `01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO.md` — reestruturado com seção 2 (GameState orquestrador)

### Nova Ordem de Prioridade (CONTEXTO_PARA_IA.md)

1. `01_documentacao/CONTEXTO_PARA_IA.md`
2. `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`
3. `11_modulos/MODULOS_OFICIAIS_IP.md`
4. `11_modulos/ARVORE_DE_MODULOS.md`
5. `01_documentacao/REGRAS_GERAIS_IP.md`
6. `01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO.md`
7. `docs/modulos/*` e `docs/regras/*`
8. `data/*`
9. Código atual validado

> O histórico `01_documentacao/historico/PLANEJAMENTO_IP_HISTORICO.md` **não entra** na ordem obrigatória.

---

## 3. Tarefa B — Step E: Degradação/Recuperação Regional

### Arquitetura Seguida

O padrão consolidado do Módulo 6 foi respeitado:

```
GameState.gd (orquestrador enxuto)
  └→ chama módulo_estatico.calcular(dados_recebidos)
       └→ módulo processa e retorna resultado
  └→ GameState armazena resultado
  └→ EventBus.emit("evento", resultado)
       ├→ UI se atualiza
       └→ NewsConnector publica notícias
```

### Arquivo Criado

**`scripts/population/regional_decay.gd`** — `extends RefCounted`, todos os métodos estáticos.

#### Métodos

| Método | Descrição |
|--------|-----------|
| `calculate_decay(summaries, map_lots, decay_rules)` | Ponto de entrada principal. Modifica summaries in-place. |
| `_count_property_states(summaries, map_lots, neighborhood_id)` | Conta total, degradadas e em recuperação por bairro |
| `_calculate_decay_score(counts, summary, decay_rules)` | Calcula score de degradação (0.0 a 1.0) |
| `_apply_decay_effects(summary, decay_score, decay_rules)` | Aplica efeitos nos índices do bairro |
| `_round_to(value, decimals)` | Utilitário de arredondamento |
| `_get_rule_value(rules, rule_id, fallback)` | Utilitário de leitura de regras CSV |

#### Fórmula Central

```
decay_ratio = degraded / max(1, total)
occupancy_penalty = max(0, 0.25 - occupancy)  # se occupancy < 0.25
decay_score = (decay_ratio × 0.55) + (occupancy_penalty × 0.45)
decay_score -= (recovery_ratio × 0.25)         # bônus de recuperação
clamp(0.0, 1.0)
```

#### Efeitos Aplicados

| Índice | Fórmula de Redução |
|--------|-------------------|
| `market_demand` | multiplicado por `clamp(1.0 - decay_score × 0.4, 0.1, current)` |
| `tourism_factor` | multiplicado por `clamp(1.0 - decay_score × 0.3, 0.1, current)` |
| `commercial_demand_index` | multiplicado por `clamp(1.0 - decay_score × 0.2, 0.5, 1.0)` |
| `service_demand_index` | multiplicado pelo mesmo fator |
| `urban_growth_score` | **subtraído** de `decay_score × 0.3` (não multiplicado) |

### Arquivo de Regras Criado

**`data/balance/decay_rules.csv`** — 8 regras:

| ID | Descrição | Valor |
|----|-----------|:----:|
| `decay_degraded_weight` | Peso de propriedades degradadas | 0.55 |
| `decay_low_occupancy_weight` | Peso de baixa ocupação | 0.45 |
| `decay_demand_reduction_factor` | Redução máxima na demanda | 0.4 |
| `decay_tourism_reduction_factor` | Redução máxima no turismo | 0.3 |
| `decay_growth_reduction_weight` | Peso na redução do crescimento | 0.3 |
| `decay_recovery_bonus` | Bônus por imóvel em recuperação | 0.25 |
| `decay_critical_threshold` | Threshold para notícias críticas | 0.3 |
| `decay_significant_change` | Variação mínima para notificar | 0.1 |

### Campos Adicionados nos Summaries

```
"decay_score": float          # 0.0 a 1.0
"decayed_properties": int     # lotes degradados/interditados
"recovery_properties": int    # lotes em recuperação
"total_properties": int       # total de lotes com construção
```

### Integração no PopulationSystem

**Assinatura atualizada** de `calculate_regional_summaries()`:

```gdscript
static func calculate_regional_summaries(
    map_lots: Dictionary,
    neighborhoods: Dictionary,
    building_types: Dictionary,
    population_rules: Dictionary,
    demand_rules: Dictionary,
    urban_growth_rules: Dictionary,
    occupancy_rules: Dictionary,
    previous_regional_population: Dictionary,
    jobs_rules: Dictionary = {},
    decay_rules: Dictionary = {}        # NOVO parâmetro opcional
) -> Dictionary
```

**Inclusão no fluxo** (após os jobs):

```gdscript
# Step E: Calcular degradação/recuperação regional (se decay_rules foi fornecido)
if not decay_rules.is_empty():
    RegionalDecay.calculate_decay(summaries, map_lots, decay_rules)
```

### Integração no GameState

```gdscript
const DECAY_RULES_CSV := "res://data/balance/decay_rules.csv"
var decay_rules: Dictionary = {}

# Em load_balance_data():
decay_rules = _load_csv_dictionary(DECAY_RULES_CSV, "id")

# Em recalculate_regional_population_demand():
var summaries: Dictionary = PopulationSystem.calculate_regional_summaries(
    map_lots, neighborhoods, building_types,
    population_rules, demand_rules, urban_growth_rules, occupancy_rules,
    regional_population, jobs_rules, decay_rules   # decay_rules passado
)

# Getter:
func get_decay_rules() -> Dictionary:
    return decay_rules.duplicate(true)
```

### Integração na UI (RegionalInfoPanel)

| Mudança | Detalhe |
|---------|---------|
| `PANEL_WIDTH` | 780 → **850** px |
| Nova coluna | **"Degradação"** — 70px, após "Crescimento" |
| Função de cor | `_decay_color(score)` — escala de 5 cores |
| Exibição | Percentual formatado (`"%.0f%%"`) |

Cores da degradação:

| Score | Cor | Significado |
|:----:|:---:|-------------|
| ≤ 0.05 | `verde` (0.3, 1.0, 0.3) | Saudável |
| ≤ 0.15 | `verde claro` (0.8, 1.0, 0.3) | Atenção baixa |
| ≤ 0.30 | `amarelo` (1.0, 1.0, 0.5) | Atenção média |
| ≤ 0.60 | `laranja` (1.0, 0.7, 0.3) | Degradação alta |
| > 0.60 | `vermelho` (1.0, 0.3, 0.3) | Crítica |

### Integração na Gazeta (PopulationNewsConnector)

3 novos eventos de notícia via `_check_decay_change()`:

| Evento | Condição | Importância |
|--------|----------|:-----------:|
| Degradação crítica | `decay_score ≥ 0.3` (e antes era < 0.3) | **HIGH** (3) |
| Degradação piorando | `decay_score > previous + 0.1` (e abaixo do crítico) | MEDIUM (2) |
| Recuperação significativa | `previous > decay_score + 0.1` | MEDIUM (2) |

---

## 4. Arquivos Modificados (Resumo Consolidado)

### Arquivos Modificados na Tarefa A

| Arquivo | Mudanças |
|---------|----------|
| `01_documentacao/CONTEXTO_PARA_IA.md` | Novo priority order (9 níveis); regra GameState orquestrador; SUMARIO_MODULO6 adicionado |
| `01_documentacao/REGRAS_GERAIS_IP.md` | Referências para `historico/`; priority order removido (delega para CONTEXTO_PARA_IA) |
| `11_modulos/REGRAS_GERAIS.md` | Priority order atualizado; PLANEJAMENTO_IP_HISTORICO marcado como histórico |
| `PAINEL_IP.md` | PLANEJAMENTO_IP movido para "Documentação histórica" |
| `01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO.md` | Seção 2 "GameState como Orquestrador" adicionada; seções reenumeradas 3→15 |

### Arquivos Modificados na Tarefa B (Step E)

| Arquivo | Mudanças |
|---------|----------|
| `scripts/population/population_system.gd` | `const RegionalDecay` adicionada; parâmetro `decay_rules`; chamada pós-jobs; campos adicionados |
| `autoload/game_state.gd` | `DECAY_RULES_CSV`; `decay_rules` var; carregamento em `load_balance_data()`; passagem para PopulationSystem |
| `scripts/ui/regional_info_panel.gd` | Coluna "Degradação" (70px); PANEL_WIDTH 850; `_decay_color()` |
| `scripts/population/population_news_connector.gd` | `_check_decay_change()` com 3 eventos de notícia |

### Arquivos Criados

| Arquivo | Propósito |
|---------|-----------|
| `01_documentacao/historico/PLANEJAMENTO_IP_HISTORICO.md` | Histórico movido, não-mandatório |
| `data/balance/decay_rules.csv` | 8 regras de balanceamento de degradação |
| `scripts/population/regional_decay.gd` | Módulo estático RefCounted (~180 linhas) |

---

## 5. Estado Atual do Módulo 6

| Step | Descrição | Status | Arquivo |
|:----:|-----------|:------:|---------|
| **A** | PopulationSystem (população, demanda, crescimento) | ✅ | `population_system.gd` |
| **B** | RegionalInfoPanel (UI de dados regionais) | ✅ | `regional_info_panel.gd` |
| **C** | PopulationNewsConnector (Gazeta populacional) | ✅ | `population_news_connector.gd` |
| **D** | Empregos e Fluxo Regional | ✅ | `regional_jobs.gd` |
| **E** | **Degradação/Recuperação Regional** | **✅** | **`regional_decay.gd`** |
| **F** | Serviços/Turismo/Logística Variáveis | ❌ | Pendente |
| **G** | Vocação Dinâmica (threshold: 2.5) | ❌ | Pendente |

### Dependências entre Módulos do Step E

```
GameState.gd
  └→ PopulationSystem.calculate_regional_summaries(..., decay_rules)
       ├→ RegionalJobs.calculate_jobs(...)          # Step D
       └→ RegionalDecay.calculate_decay(...)         # Step E (nova)
            ├→ _count_property_states()
            ├→ _calculate_decay_score()
            └→ _apply_decay_effects()
       └→ retorna summaries com campos de degradação
  └→ EventBus.emit("regional_population_updated", result)
       ├→ RegionalInfoPanel._refresh() — inclui coluna Degradação
       └→ PopulationNewsConnector._check_decay_change()
```

---

## 6. Problemas e Soluções

### Problemas Conhecidos (Arquivo)

| # | Problema | Solução | Aplicável a |
|---|----------|---------|-------------|
| 1 | Type inference from Variant | `var x: int = int(dict.get(...))` | Todo o código GDScript |
| 2 | `get_child_index()` removido no Godot 4.6.3 | `get_children().find(node)` | Manipulação de containers |
| 3 | Callback ausente no EventBus | Declarar método antes de subscrever | UI panels |
| 4 | Lógica inline em GameState | Extrair para módulo RefCounted estático | Todos os módulos futuros |

### Step E — Nenhum Problema Encontrado

- Padrão já provado em Steps A-D
- 48 testes GUT passam sem modificação
- Inicialização headless do Godot bem-sucedida

---

## 7. Comandos de Validação

```bash
# Testes GUT (Godot)
godot --headless --path 02_godot_project/ip---imperio-patrimonial \
  --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit

# Inicialização headless (validação de erros de compilação)
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit

# Testes Python
.venv/bin/python -m pytest -q
```

---

## 8. Trabalho Pendente (Priorizado)

### Imediato — Módulo 6 Steps F e G

| Step | Descrição | Detalhes |
|:----:|-----------|----------|
| **F** | Serviços/Turismo/Logística Variáveis | Demanda por serviços variando com oferta comercial; turismo sazonal afetando ocupação hoteleira; logística afetando viabilidade de galpões/CDs; integração com Módulo 8 |
| **G** | Vocação Dinâmica | Regiões mudam de vocação baseado em score de crescimento (threshold: 2.5); mudança de vocação afeta preço dos terrenos, renda dos ativos, comportamento de NPCs e notícias na Gazeta |

### Médio Prazo

- **Módulo 7** (Vocação Regional e Localização) — evolução do sistema de classes S/A/B/C/D
- **Módulo 8** (Negócios e Catálogo de Ativos) — requisitos profissionais, mecânicas de falência
- **Módulo 4** (Terrenos, Imóveis e Construções) — venda, reforma, expansão, manutenção, abandono, interdição, disputa privada
- **Módulo 13** (Leilões) — disputa privada / mercado secundário
- **Governança básica, obrigações e profissionais** do MVP
- **Notificações/Gazeta** — mínima para ações automáticas de NPC e leilões (parcialmente feito)

### Dados que Podem Precisar de Ajuste

| Arquivo | Observação |
|---------|------------|
| `data/balance/decay_rules.csv` | Valores default — podem precisar de tuning com playtest |
| `data/balance/urban_growth_rules.csv` | `decay_low_occupancy_threshold = 0.25` e `vocation_change_growth_threshold = 2.5` já definidos |
| `data/balance/demand_rules.csv` | Em uso |
| `data/balance/jobs_rules.csv` | Em uso desde Step D |
| `data/balance/occupancy_rules.csv` | Em uso |
| `data/balance/population_rules.csv` | Em uso |

---

## 9. Regras Arquiteturais Consolidadas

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

- `GameState.gd` **não contém lógica de domínio inline**
- Chama módulos, armazena estado, emite eventos via `EventBus`
- UI e NewsConnector reagem a eventos — nunca chamam GameState diretamente para lógica

### Eventos do Sistema

| Evento | Emissor | Receptor |
|--------|---------|----------|
| `regional_population_updated` | GameState | RegionalInfoPanel, PopulationNewsConnector |
| `month_processed` | GameState | PopulationNewsConnector (indireto) |
| `building_constructed` | GameState | GameState (trigga recálculo) |

---

## 10. Histórico de Decisões da Sessão

| Decisão | Data | Motivo |
|---------|:----:|--------|
| Mover PLANEJAMENTO_IP.md para `historico/` | 2026-05-26 | Conteúdo desatualizado (logs de conversa); removido da ordem de consulta obrigatória |
| CONTEXTO_PARA_IA.md como arquivo de entrada | 2026-05-26 | Nova ordem de prioridade de 9 níveis; IA deve consultar CONTEXTO_PARA_IA primeiro |
| Step E segue mesmo padrão de Steps A-D | 2026-05-26 | Padrão comprovado: RefCounted estático, chamado por PopulationSystem |
| `decay_rules` como parâmetro opcional | 2026-05-26 | Compatibilidade retroativa; se não fornecido, degradação não é calculada |
| Decay score afeta growth via **subtração** (não multiplicação) | 2026-05-26 | Degradação deve reduzir growth absoluto, não escalonar percentualmente |
| Bônus de recuperação reduz decay_score (não aplica efeito reverso) | 2026-05-26 | Recuperação reduz o score antes dos efeitos, evitando lógica duplicada |
| 5 cores na escala de degradação | 2026-05-26 | Mais granularidade que 3 cores; alinhado com escala de ocupação/growth |
| 3 eventos de notícia (crítico, piora, recuperação) | 2026-05-26 | Cobre todos os cenários relevantes sem excesso de notificações |
