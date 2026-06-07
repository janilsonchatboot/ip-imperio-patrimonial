---
tipo: regras_gerais
status: vigente
projeto: IP — Império Patrimonial
documento_normativo: true
prioridade_documental: 5
---
# Regras Gerais — IP: Império Patrimonial

> **Propósito:** Consolidar regras operacionais transversais que afetam múltiplos módulos.
> **Não duplicar** regras específicas de módulo, que estão em [[docs/regras/_index|Índice de Regras]].
> **Não duplicar** o [[PAINEL_IP]], que está na raiz como índice de navegação.

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[11_modulos/REGRAS_GERAIS|REGRAS_GERAIS]]
- [[PAINEL_IP|PAINEL_IP]]
- [[11_modulos/ORDEM_DE_IMPLEMENTACAO|ORDEM_DE_IMPLEMENTACAO]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]

## Regra documental

- Este arquivo consolida regras transversais de jogo.
- `PAINEL_IP.md` é o painel oficial de localização/navegação.
- `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` é o guia oficial de sequência prática de implementação.
- `docs/status_modulos_implementacao.md` é o registro detalhado do estado real por módulo.
- `11_modulos/MVP.md` e `issues_todo.md` são históricos e não devem ser recriados como guias ativos.

## Regras temáticas relacionadas

- [[docs/regras/_index|Índice de Regras]]
- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_turismo|Regras de Turismo]]
- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_utilidades|Regras de Utilidades]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_populacao_demanda|Regras de População]]

## Módulos diretamente relacionados

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/mapa|Módulo 3 — Mapa]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos e Construções]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]]
- [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]
- [[docs/modulos/interface|Módulo 22 — Interface]]
## Regras arquiteturais vigentes

### GameState como orquestrador fino

- `GameState.gd` **não contém lógica de domínio inline**.
- `GameState.gd` é o **orquestrador**: chama módulos, armazena/encaminha estado, coordena resultados e emite eventos.
- Toda lógica de domínio deve estar em scripts especializados, preferencialmente classes `RefCounted` com métodos estáticos.
- Cada módulo de domínio recebe dados, processa regras e retorna resultado.

```text
UI / NPC / sistema
→ chama método público do GameState
→ GameState chama módulo especializado
→ módulo calcula/valida a regra
→ GameState aplica resultado no estado global
→ GameState emite evento pelo EventBus
→ UI, Gazeta, notificações e outros módulos reagem
```

### Módulos que seguem este padrão

| Módulo | Arquivo | Tipo |
|---|---|---|
| Calendar | `scripts/core/calendar.gd` | RefCounted estático |
| EconomyProcessor | `scripts/core/economy_processor.gd` | RefCounted estático |
| EventBus | `scripts/core/event_bus.gd` | Autoload global |
| Persistence | `scripts/core/persistence.gd` | RefCounted |
| GovernanceProcessor | `scripts/core/governance_processor.gd` | RefCounted estático |
| Participant | `scripts/participants/participant.gd` | RefCounted estático |
| PopulationSystem | `scripts/population/population_system.gd` | RefCounted estático |
| RegionalJobs | `scripts/population/regional_jobs.gd` | RefCounted estático |
| RegionalDecay | `scripts/population/regional_decay.gd` | RefCounted estático |
| PopulationNewsConnector | `scripts/population/population_news_connector.gd` | RefCounted (instância) |

### Comunicação entre módulos

- Módulos se comunicam via `EventBus` ou interfaces bem definidas.
- `EventBus.subscribe(evento, callback)` e `EventBus.emit(evento, dados)`.
- UI escuta eventos e atualiza automaticamente.
- Gazeta e NotificationManager escutam eventos e publicam/popam.

---

## Regras econômicas transversais

### Fluxo financeiro mensal

1. Receita bruta de aluguéis entra no caixa integralmente.
2. Contas (custo de vida, utilidades, IPTU, IR) viram `pending_bills` — não são deduzidas automaticamente.
3. Jogador paga `pending_bills` manualmente via BillsPanel.
4. NPCs pagam `pending_bills` automaticamente (IA simplificada).
5. Governança processa multas por atraso no pagamento de contas.

### Custo de vida, IPTU e isenções

- Todo participante ativo possui `living_cost` mensal.
- Custo de vida base: `R$ 1.621,00` no nível 1.
- Níveis 2 e 3 aumentam `30%` por nível.
- Níveis 4 e 5 aumentam `50%` por nível.
- IPTU usa apenas ativos imobiliários tributáveis, nunca caixa, patrimônio líquido total, renda, investimentos ou reputação.
- A cobrança mensal de IPTU usa a soma de `monthly_property_tax` dos ativos, calculada anualmente sobre o valor de venda atual e fixada em 12 parcelas.
- Se a base imobiliária tributável for `<= 0`, nenhuma conta `property_tax` deve ser criada.
- Ativos com `property_tax_exempt = true`, como instituições humanitárias reconhecidas, não entram na base de IPTU.

### pending_bills

- Gênero feminino: "as contas pendentes", "as pending_bills".
- Campos: `type` (living_cost, utility, property_tax, income_tax), `amount`, `due_date`, `paid`, `recipient_name`.
- Geradas por `EconomyProcessor.generate_monthly_bills()`.
- Gerenciadas por `Participant.add_pending_bill()`, `pay_pending_bills()`, `get_pending_bills_total()`.
- Expostas em `GameState` via `get_player_pending_bills()`, `pay_player_pending_bills()`.

### Patrimônio líquido e renda

- Patrimônio = caixa + valor dos ativos - dívidas.
- Renda mensal = receita bruta - custos operacionais.
- Ambos são recalculados automaticamente por `Participant.refresh_financials()`.
- Nível do jogador é derivado da renda mensal.

---

## Regras de participantes (jogador e NPCs)

### Regra-base única

- Jogador e NPCs usam a **mesma entidade** `Participant`.
- Ambos seguem os mesmos limites operacionais, regras de caixa e validações.
- Personalidade e eficiência (Módulo 14) alteram **decisão, prioridade, timing e risco**, mas não criam dinheiro mágico nem ignoram limites.

### Limites operacionais

| Nível | Compra | Venda |
|---|---:|---:|
| Aprendiz / Microempresário | 1 | 1 |
| Bronze / Pequeno Empresário | 2 | 2 |
| Prata ou superior | 3 | 3 |
| Profissional especializado nível extra 1 | 4 | 4 |
| Profissional especializado nível extra 2 | 5 | 5 |

- Limite natural máximo: 3 leilões de compra e 3 de venda.
- Profissionais (gestor patrimonial, especialista em leilões) ampliam para 4 ou 5.
- Compra e venda usam contadores separados.

### Reputação e estado legal

- Reputação institucional baixa **não bloqueia** leilão comum.
- Reputação baixa bloqueia: concessões, leilões institucionais, serviços essenciais.
- Estados legais: `regular` → `notificado` → `restrito` → `bloqueado` → `falido`.
- Escalada de estado legal por acúmulo de infrações de governança.

---

## Regras de leilões

Ver `docs/regras/regras_leiloes.md` para regras completas.

### Resumo

- Terreno público → só por leilão público imperial.
- Após primeira venda → ativo privado (mercado secundário).
- Oferta abaixo do preço pedido → pode abrir leilão privado.
- Leilão privado: ao fim do prazo, melhor oferta **aguarda decisão do vendedor**.
- Leilão forçado: começa em ~50% do valor real.
- Concessões: duram 5 anos (principais) ou 2 anos (menores), exigem reputação limpa.

---

## Regras de terrenos e construção

Ver `docs/regras/regras_terrenos.md` para regras completas.

### Resumo

- Terreno público comprado → vira `terreno_vazio`.
- Construção pode ser instantânea (`construct_on_lot()`) ou com prazo (`start_construction_on_lot()`).
- Obra em andamento avança diariamente em `advance_day()`.
- Ao concluir, lote vira `ativo_concluido` e gera renda mensal.

---

## Regras de população e demanda

Ver `docs/regras/regras_populacao_demanda.md` para regras completas.

### Resumo

- População cresce gradualmente (atração mensal de 12%).
- Demanda comercial e de serviços derivadas de população, UPT e turismo.
- Negócios comerciais têm receita ajustada por demanda regional e maturidade.
- Empregos: comerciais geram 2.5 empregos/UPT, turísticos geram 1.8 empregos/UPT.
- Degradação: imóveis abandonados reduzem atratividade, demanda e crescimento.

---

## Regras de governança

Ver `docs/regras/regras_governanca.md` para regras completas.

### Resumo

- Multa por atraso em contas: 15% do valor.
- Escalada de estado legal: 3 infrações → notificado, 5 → restrito.
- Profissionais obrigatórios ausentes geram multa (R$ 5.000 + R$ 2.000 por faltante).
- Bônus de reputação por mês sem infrações: +2.0 institucional.

---

## Regras de NPCs

Ver `docs/regras/regras_npcs.md` para regras completas.

### Resumo

- 12 NPCs iniciais com personalidades únicas.
- NPCs pagam contas automaticamente.
- NPCs podem iniciar leilão, dar lance, construir.
- Decisões baseadas em score de adequação lote + personalidade.
- Limite de gasto: 65% do caixa para leilão, 75% para construção.

---

## Regras de dados e balanceamento

### CSVs

- Todos os CSVs em `data/balance/` e `02_godot_project/ip---imperio-patrimonial/data/balance/`.
- Manter ambos sincronizados.
- Novas regras de balanceamento devem ser adicionadas como novas linhas em CSVs existentes, não hardcoded.

### JSON

- NPCs: `data/npcs/personalities.json`, `personality_efficiencies.json`, `relationship_rules.json`.
- Participantes: `data/participants/progression_rules.json`.

---

## Ciclos do jogo

### Ciclo diário

1. Avançar data (`Calendar.advance_day()`)
2. Processar progresso de obras (`_process_construction_progress()`)
3. Processar prazos de leilão (`_process_auction_deadlines()`)
4. Emitir `day_started` e `day_ended`

### Ciclo mensal (na virada do mês)

1. Recalcular população/demanda regional
2. Recalcular receitas de ativos por demanda
3. Montar fontes de receita e despesa
4. Gerar `pending_bills` (custo de vida, utilidades, IPTU, IR)
5. Processar fluxo econômico mensal
6. Processar governança (multas, escaladas, bônus)
7. Atualizar caixa e extrato financeiro
8. Processar NPCs (renda + pagamento de contas)
9. Processar ações de NPCs (leilão/construção)
10. Autosave

### Ciclo anual (pendente)

- Processar concessões vencendo
- Sazonalidade turística
- Títulos/reputação
- Balanço de empresas
- Valorização/desvalorização
- Auditorias e rankings
- Reportagens especiais
