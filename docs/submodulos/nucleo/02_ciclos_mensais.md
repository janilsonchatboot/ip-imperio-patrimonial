---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.2
submodulo_nome: Ciclos Mensais
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.2 — Ciclos Mensais

## Módulo pai

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/submodulos/nucleo/_index|Submódulos — Módulo 1]]

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]

## Submódulos relacionados

- [[docs/submodulos/nucleo/01_calendario_tempo|1.1 — Calendário e Tempo do Jogo]]
- [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos anuais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Responsabilidade

Executar rotinas que devem ocorrer no fechamento de cada mês.

O ciclo mensal é o principal fechamento econômico recorrente do IP. Ele deve consolidar:

- receitas;
- custos;
- contas pendentes;
- impostos;
- dívidas;
- cobrança bancária;
- multas;
- manutenção;
- profissionais;
- patrimônio;
- renda líquida;
- evolução de nível;
- ações periódicas de NPCs;
- notificações;
- eventos;
- autosave.

---

# Implementação atual

Status: **parcial funcional**.

O ciclo mensal é orquestrado por:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState.advance_day()]]

E delegado principalmente para:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|MonthlyCycleProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|EconomyProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|GovernanceProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|Participant]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|EventBus]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|Persistence]]

---

# Fluxo atual

Quando o calendário avança do dia 30 para o dia 1, o Núcleo processa a virada mensal.

Fluxo atual esperado:

1. `Calendar.advance_day()` retorna flag de virada de mês.
2. `GameState.advance_day()` detecta a virada.
3. `recalculate_regional_population_demand("monthly_cycle")` atualiza demanda regional.
4. `recalculate_asset_revenues_from_regional_demand("monthly_cycle")` recalcula receitas de ativos.
5. O jogador tem `gross_monthly_revenue` e `monthly_costs` calculados.
6. `MonthlyCycleProcessor.process_player_monthly_cycle()` coordena o fechamento financeiro do jogador.
7. `EconomyProcessor.generate_monthly_bills()` gera contas mensais.
8. As contas geradas viram `pending_bills` do jogador.
9. `EconomyProcessor.process_monthly_cycle()` processa receitas e despesas que afetam caixa.
10. `Participant` aplica caixa, pending bills e transação mensal.
11. `BankProcessor.process_monthly_collection()` processa cobrança de dívidas quando houver contratos ativos.
12. `MonthlyCycleProcessor.process_npc_monthly_cycle()` processa renda mensal, contas e pagamento automático dos NPCs.
13. `NpcDecisionProcessor.plan_simple_monthly_actions()` gera planos simples de NPC, `NpcActionExecutor.execute_simple_monthly_action_plans()` aplica os planos no estado real e `process_npc_simple_actions(2)` emite o evento do ciclo.
14. Autosave é executado, se habilitado.
15. `EventBus.emit("month_processed", ...)` publica o fechamento mensal.

---

# Regras ativas

## Receitas

O ciclo mensal já considera receitas oriundas de ativos.

Fonte principal:

- ativos do jogador;
- ativos de NPCs;
- renda mensal calculada;
- demanda regional;
- maturidade do ativo;
- tipo de negócio ou construção.

Relacionado:

- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]

## Despesas

O ciclo mensal aceita `expense_sources` separados.

Despesas podem incluir:

- custos operacionais;
- custos mensais dos ativos;
- futuras manutenções;
- futuras multas;
- futuros salários de profissionais;
- futuras taxas específicas de módulos.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]

## Pending bills

O ciclo mensal já gera contas pendentes para o jogador.

Contas atuais:

- custo de vida;
- IPTU;
- utilidades;
- IR.

Essas contas não são deduzidas automaticamente do caixa do jogador.

Elas viram `pending_bills`.

O jogador paga manualmente.

NPCs pagam contas automaticamente.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]

## Cobrança bancária

O ciclo mensal já possui integração com o sistema bancário.

O [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]] processa:

- parcelas;
- amortização SAC;
- juros;
- cobrança mensal;
- atraso;
- multa por atraso;
- inadimplência;
- restrição de crédito;
- quitação de contratos.

Relacionado:

- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

## NPCs

NPCs participam do ciclo mensal.

No estado atual:

- recebem renda mensal;
- têm contas processadas;
- pagam contas automaticamente;
- podem passar por cobrança bancária;
- podem executar ações simples após o fechamento;
- seguem regras-base semelhantes às do jogador.

Relacionado:

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/regras/regras_npcs|Regras de NPCs]]

---

# Métodos do jogador para pending_bills

Disponíveis em [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState]]:

| Método | Função |
|---|---|
| `get_player_pending_bills() -> Array` | Retorna contas pendentes do jogador |
| `get_player_pending_bills_total() -> Dictionary` | Totaliza contas pendentes e retorna `total_unpaid` e `by_type` |
| `pay_player_pending_bills() -> Dictionary` | Paga contas pendentes, deduz caixa e retorna resultado da operação |

`pay_player_pending_bills()` deve retornar:

- `total_paid`;
- `paid_bills`;
- `unpaid_bills`;
- `remaining_cash`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]

---

# Regra oficial

O ciclo mensal é o principal fechamento econômico do IP.

Ele deve processar, de forma rastreável:

- receitas;
- custos;
- custo de vida;
- utilidades;
- impostos;
- dívidas;
- multas;
- manutenção;
- profissionais;
- patrimônio;
- renda líquida;
- nível;
- obrigações;
- notificações;
- eventos;
- notícias relevantes.

O ciclo mensal deve continuar no padrão:

```text
GameState orquestra
→ processadores de domínio calculam regras
→ Participant aplica efeitos econômicos
→ EventBus publica eventos
→ UI/NotificationManager/Gazeta reagem
```

---

# Ordem inicial recomendada

| Ordem | Etapa | Status |
|---:|---|---|
| 1 | Calcular receitas de ativos | Implementado |
| 2 | Recalcular demanda regional | Implementado |
| 3 | Recalcular receitas por demanda/maturidade | Implementado |
| 4 | Calcular custos mensais | Parcial funcional |
| 5 | Gerar pending_bills de custo de vida, IPTU, utilidades e IR | Implementado |
| 6 | Processar receitas/despesas que afetam caixa | Implementado |
| 7 | Processar cobrança bancária | Implementado |
| 8 | Processar multas avançadas | Parcial / pendente |
| 9 | Processar manutenção de ativos | Pendente |
| 10 | Processar salários/custos de profissionais | Pendente/parcial |
| 11 | Atualizar caixa | Implementado |
| 12 | Atualizar patrimônio e renda líquida | Implementado |
| 13 | Atualizar nível | Implementado/parcial |
| 14 | Processar NPCs | Parcial funcional |
| 15 | Emitir eventos | Implementado |
| 16 | Publicar notícias relevantes | Parcial |
| 17 | Executar autosave | Implementado |

---

# Integrações ativas

## Calendar

`GameState.advance_day()` detecta virada de mês a partir de `Calendar.advance_day()`.

Relacionado:

- [[docs/submodulos/nucleo/01_calendario_tempo|1.1 — Calendário e Tempo do Jogo]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]

## EconomyProcessor

`MonthlyCycleProcessor` monta fontes e chama:

- `EconomyProcessor.generate_monthly_bills()`;
- `EconomyProcessor.process_monthly_cycle()`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[docs/submodulos/nucleo/05_processador_economico|1.5 — Processador econômico]]

## MonthlyCycleProcessor

`MonthlyCycleProcessor` concentra a regra de fechamento mensal que antes ficava espalhada no `GameState`.

Responsabilidades atuais:

- gerar e anexar `pending_bills` do jogador;
- processar receita bruta mensal que entra no caixa;
- registrar transação mensal do jogador;
- processar renda, contas e pagamento automático dos NPCs;
- devolver payloads para o `GameState` emitir eventos e continuar coordenando bancos, governança, NPCs, autosave e UI.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|monthly_cycle_processor.gd]]
- [[docs/referencias/api_dominio_refcounted|API de Domínio RefCounted e Fluxos Técnicos]]

## BankProcessor

Processa contratos financeiros no fechamento mensal.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]

## Participant

Aplica alterações econômicas nos participantes.

Responsável por:

- caixa;
- patrimônio;
- contas pendentes;
- dívidas;
- reputação;
- restrições;
- transações.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]

## EventBus

O evento principal do fechamento mensal é:

- `month_processed`.

Outros eventos mensais possíveis:

- `pending_bills_generated`;
- `bills_paid`;
- `monthly_collection_processed`;
- `loan_installment_paid`;
- `loan_installment_missed`;
- `loan_defaulted`;
- `gazeta_news_published`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

## Persistence

Autosave ocorre automaticamente na virada de mês.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Extension points

Novos módulos devem adicionar fontes ao fechamento mensal pelo `MonthlyCycleProcessor` ou por processadores próprios chamados pelo `GameState` na virada de mês.

Custo de vida, impostos e utilidades já são processados como `pending_bills` via `generate_monthly_bills()`.

Regras vigentes:

- `living_cost` é gerado todo mês para jogador e NPCs ativos.
- Nível 1 usa R$ 1.621,00.
- Níveis 2 e 3 aumentam 30% por nível.
- Níveis 4 e 5 aumentam 50% por nível.
- IPTU (`property_tax`) usa somente ativos imobiliários tributáveis.
- A conta mensal usa a soma de `monthly_property_tax` dos ativos, recalculada na virada anual e fixa durante os 12 meses do ano fiscal.
- Sem ativo imobiliário tributável, não há IPTU.

```gdscript
# Em MonthlyCycleProcessor.process_player_monthly_cycle():
var new_bills := EconomyProcessor.generate_monthly_bills(
	gross_revenue,
	monthly_costs,
	net_worth,
	tax_rules,
	month,
	year
)

for bill in new_bills:
	updated_participant = Participant.add_pending_bill(updated_participant, bill)

income_sources["gross_rental_revenue"] = gross_revenue

var economy_result := EconomyProcessor.process_monthly_cycle(
	float(updated_participant.get("cash", 0.0)),
	income_sources,
	expense_sources
)

# Integrações futuras ou parciais
# expense_sources["debt_installment"] = ...          # Módulo 11
# expense_sources["fines"] = ...                     # Módulo 15/16
# expense_sources["professional_salaries"] = ...     # Módulo 17
# expense_sources["maintenance"] = ...               # Módulo 4
```

Observação: como o [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]] já existe, dívidas/parcelas podem ser processadas por fluxo próprio de cobrança mensal, e não necessariamente como simples item em `expense_sources`.

---

# Payload esperado de `month_processed`

O evento `month_processed` deve carregar informações suficientes para UI, notificações, testes e Gazeta.

Payload recomendado:

```gdscript
{
	"month": month,
	"year": year,
	"cash_before": cash_before,
	"cash_after": cash_after,
	"income_detail": income_detail,
	"expense_detail": expense_detail,
	"pending_bills_generated": pending_bills_generated,
	"pending_bills_total": pending_bills_total,
	"bank_collection": bank_collection_result,
	"npc_results": npc_results,
	"net_result": net_result
}
```

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]

---

# Módulos dependentes do ciclo mensal

| Módulo | Dependência mensal |
|---|---|
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Caixa, patrimônio, renda, contas, dívidas e nível |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Manutenção futura, custos e valorização |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Recalcular demanda regional |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Receita mensal e maturidade |
| [[docs/modulos/utilidades|Módulo 10 — Utilidades]] | Contas mensais e custos de serviços |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Parcelas, atraso, multa e inadimplência |
| [[docs/modulos/npcs|Módulo 14 — NPCs]] | Renda, contas, ações e decisões periódicas |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Obrigações, impostos e penalidades |
| [[docs/modulos/penalidades|Módulo 16 — Penalidades]] | Multas e restrições |
| [[docs/modulos/profissionais|Módulo 17 — Profissionais]] | Salários e bônus mensais |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Efeitos de atraso, inadimplência e obrigações |
| [[docs/modulos/gazeta|Módulo 20 — Gazeta]] | Notícias mensais relevantes |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas do fechamento mensal |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Extrato mensal, contas e painéis |

---

# Pendências

- Processar multas avançadas ligadas aos Módulos 15 e 16.
- Processar manutenção de ativos ligada ao Módulo 4.
- Processar custos de profissionais de forma mais completa ligada ao Módulo 17.
- UI para visualizar e pagar `pending_bills` individualmente.
- Expandir o extrato mensal com origem detalhada de:
  - receitas;
  - despesas;
  - obrigações;
  - dívidas;
  - multas;
  - contas;
  - cobrança bancária.
- Melhorar payload de `month_processed` para UI e testes.
- Criar painel de fechamento mensal.
- Criar notificações específicas para contas vencidas, inadimplência e fechamento.
- Integrar Gazeta a eventos mensais relevantes.
- Criar testes de ciclo mensal longo com múltiplos sistemas ativos.

---

# Critério de conclusão

O submódulo estará completo quando o fechamento mensal processar, de forma rastreável:

- receitas;
- despesas;
- obrigações;
- pending bills;
- dívidas;
- cobrança;
- multas;
- manutenção;
- custos profissionais;
- NPCs;
- reputação;
- eventos;
- notificações;
- autosave;
- dados para UI;
- dados para Gazeta.

Também deve haver testes cobrindo:

- virada de mês;
- geração de contas;
- pagamento de contas;
- cobrança bancária;
- NPCs;
- atualização de caixa;
- atualização de patrimônio;
- emissão de eventos;
- autosave.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_professionals.gd|test_professionals.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| Detecção de virada de mês | Implementado |
| Receitas mensais | Implementado |
| Custos mensais básicos | Parcial funcional |
| Pending bills | Implementado |
| Custo de vida | Implementado |
| IPTU | Implementado |
| Utilidades | Implementado |
| IR | Implementado |
| Pagamento manual do jogador | Parcial funcional |
| Pagamento automático de NPCs | Implementado |
| Processamento econômico mensal | Parcial funcional |
| Cobrança bancária mensal | Implementado |
| Autosave mensal | Implementado |
| Evento `month_processed` | Implementado |
| Extrato mensal detalhado | Parcial |
| Multas avançadas | Pendente |
| Manutenção de ativos | Pendente |
| Custos profissionais completos | Pendente/parcial |
| UI de contas individuais | Pendente |
| Painel de fechamento mensal | Pendente |
| Integração completa com Gazeta | Pendente |
