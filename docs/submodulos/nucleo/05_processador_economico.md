---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 1
submodulo: 1.5
submodulo_nome: Processador de Renda, Custos, Impostos e Obrigações
documento_normativo: true
implementacao: parcial_funcional
---

# Submódulo 1.5 — Processador de Renda, Custos, Impostos e Obrigações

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
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]
- [[docs/submodulos/nucleo/03_ciclos_anuais|1.3 — Ciclos anuais]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]
- [[docs/submodulos/nucleo/07_salvamento_carregamento|1.7 — Salvamento e carregamento]]

---

# Responsabilidade

Processar os efeitos econômicos periódicos do jogo.

O processador econômico deve calcular e consolidar:

- receitas mensais;
- despesas mensais;
- resultado líquido;
- contas pendentes;
- impostos simples;
- utilidades;
- detalhamento por origem;
- dados para extrato financeiro;
- dados para eventos mensais;
- dados para UI e testes.

Ele faz parte do fechamento mensal do Núcleo, mas não deve concentrar todas as regras financeiras do jogo.

---

# Implementação atual

Status: **parcial funcional**.

Arquivo principal:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]

Chamado por:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|GameState.advance_day()]]

---

# Regra ativa

## Métodos principais

| Método | Função |
|---|---|
| `process_monthly_cycle()` | Método principal. Aceita `income_sources` e `expense_sources` como dicionários separados. |
| `process_monthly_cash_flow()` | Wrapper compatível retroativo que consolida fluxo único. |
| `calculate_living_cost()` | Calcula custo de vida mensal por nível do participante. |
| `generate_monthly_bills()` | Gera contas pendentes de custo de vida, utilidades, IPTU e IR a partir da receita bruta, custos mensais, parcela mensal de IPTU dos ativos e nível. |

## Retorno esperado

O processador econômico retorna:

- `cash`;
- `gross_income`;
- `total_expenses`;
- `net_result`;
- `income_detail`;
- `expense_detail`.

## Regras atuais

- Processa múltiplas fontes de receita.
- Processa múltiplas fontes de despesa.
- Retorna detalhamento por origem.
- Fluxo positivo aumenta o caixa.
- Fluxo negativo reduz o caixa.
- Contas de custo de vida, utilidades, IPTU e IR são geradas como `pending_bills`.
- Custo de vida é separado de IPTU e não depende de possuir imóveis.
- IPTU só é gerado se houver ativo imobiliário tributável com parcela mensal maior que zero.
- A parcela mensal de IPTU vem de `Participant.calculate_monthly_property_tax()`, recalculada na virada anual e fixada por 12 meses.
- IPTU não usa caixa, patrimônio líquido total, renda mensal, investimentos financeiros, reputação ou nível.
- Ativos com `property_tax_exempt = true` não entram na base de IPTU.
- `pending_bills` do jogador não são deduzidas automaticamente do caixa.
- NPCs podem pagar contas automaticamente no ciclo mensal.
- Jogador paga contas manualmente via API pública do `GameState`.

---

# Regra oficial

O processador econômico deve calcular efeitos periódicos, mas não deve concentrar regras detalhadas de todos os módulos.

Ele deve coordenar receitas, custos e obrigações usando dados e interfaces dos módulos responsáveis.

Padrão correto:

```text
GameState monta fontes
→ EconomyProcessor calcula fluxo econômico
→ Participant aplica caixa, contas e transações
→ EventBus publica resultado
→ UI, Notificações e Gazeta reagem quando necessário
```

O `EconomyProcessor` não deve virar depósito de lógica de:

- crédito;
- leilões;
- NPCs;
- penalidades complexas;
- reputação;
- manutenção avançada;
- profissionais;
- concessões;
- turismo;
- governança institucional.

Essas regras pertencem aos módulos especializados.

---

# Estado atual do fechamento econômico

| Área | Como está hoje | Status |
|---|---|---|
| Renda de ativos | Via `income_sources` e receitas recalculadas | Implementado/parcial funcional |
| Utilidades | Via `generate_monthly_bills()` como `pending_bill` | Implementado |
| Custo de vida | Via `generate_monthly_bills()` como `pending_bill` do tipo `living_cost` | Implementado |
| IPTU | Via `generate_monthly_bills()` como `pending_bill` apenas sobre imóveis tributáveis | Implementado |
| IR | Via `generate_monthly_bills()` como `pending_bill` | Implementado |
| Custos básicos | Via `expense_sources` | Parcial funcional |
| Dívidas | Processadas pelo [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|BankProcessor]], não pelo `EconomyProcessor` | Implementado no Módulo 11 |
| Multas avançadas | Dependem de governança/penalidades | Parcial/pendente |
| Manutenção | Depende de terrenos e ativos | Pendente |
| Custos profissionais | Depende do Módulo 17 | Parcial/pendente |
| Atualização de patrimônio | Aplicada por `GameState`/`Participant` e processadores específicos | Parcial funcional |
| Renda líquida detalhada | Parcial | Parcial |

---

# Integrações ativas

## GameState

`GameState.advance_day()` detecta a virada mensal e monta os dicionários econômicos antes de chamar o processador.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[docs/submodulos/nucleo/02_ciclos_mensais|1.2 — Ciclos mensais]]

## Participant

`Participant` aplica efeitos econômicos no participante.

Responsável por:

- caixa;
- patrimônio;
- contas pendentes;
- transações;
- dívidas;
- reputação;
- restrições.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]

## BankProcessor

Dívidas, parcelas e cobrança mensal são processadas pelo módulo bancário.

O `EconomyProcessor` pode fornecer dados econômicos, mas a regra de crédito pertence ao Módulo 11.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/submodulos/bancos_credito/07_cobranca|11.7 — Cobrança]]

## GovernanceProcessor

Multas, obrigações e regras institucionais devem ser integradas gradualmente por processadores próprios.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades]]

## EventBus

O resultado mensal deve gerar eventos para UI, notificações, testes e Gazeta.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[docs/submodulos/nucleo/04_eventos_globais|1.4 — Eventos globais]]
- [[docs/submodulos/nucleo/06_barramento_eventos|1.6 — Barramento de eventos]]

---

# Extension points para novos módulos

Quando um novo módulo precisar adicionar receita ou despesa ao ciclo mensal, deve contribuir para os dicionários antes de chamar `process_monthly_cycle()`.

```gdscript
# Em GameState.advance_day(), dentro do bloco month_changed:

var income_sources := {}
var expense_sources := {}

# Geração de contas pendentes
var new_bills := EconomyProcessor.generate_monthly_bills(
	gross_revenue,
	monthly_costs,
	net_worth,
	tax_rules,
	month,
	year,
	taxable_property_value,
	participant_level
)

# new_bills contém:
# - living_cost
# - utility
# - property_tax
# - income_tax

for bill in new_bills:
	player = Participant.add_pending_bill(player, bill)

# Receita existente
income_sources["gross_rental_revenue"] = gross_revenue

# Despesas econômicas simples
# expense_sources["operational_costs"] = monthly_costs

# Integrações futuras ou específicas:
# expense_sources["fines"] = calculate_fines()                         # Módulo 15/16
# expense_sources["professional_salaries"] = calculate_professional_costs() # Módulo 17
# expense_sources["maintenance"] = calculate_maintenance()             # Módulo 4

var economy_result := EconomyProcessor.process_monthly_cycle(
	cash,
	income_sources,
	expense_sources
)
```

Observação importante:

```text
Dívidas e parcelas podem ser processadas pelo BankProcessor
em fluxo próprio de cobrança mensal, e não necessariamente
como simples item em expense_sources.
```

---

# Pending bills

`generate_monthly_bills()` gera contas pendentes.

Contas atuais:

| Tipo | Base de cálculo | Status |
|---|---|---|
| Utilidades | Custos mensais | Implementado |
| Custo de vida | Base R$ 1.621,00; +30% nos níveis 2-3; +50% nos níveis 4-5 | Implementado |
| IPTU | Base imobiliária tributável | Implementado |
| IR | Receita bruta acima de limite definido | Implementado |

Essas contas devem ser adicionadas ao participante como `pending_bills`.

Relacionado:

- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades]]

---

# Resultado econômico mensal

O resultado mensal deve permitir auditoria.

Campos esperados:

```gdscript
{
	"cash": cash,
	"gross_income": gross_income,
	"total_expenses": total_expenses,
	"net_result": net_result,
	"income_detail": income_detail,
	"expense_detail": expense_detail
}
```

## `income_detail`

Deve registrar origem das receitas.

Exemplos:

- `asset_revenue`;
- `gross_rental_revenue`;
- `business_revenue`;
- `tourism_revenue`;
- `investment_income`.

## `expense_detail`

Deve registrar origem das despesas.

Exemplos:

- `operational_costs`;
- `maintenance`;
- `professional_salaries`;
- `fines`;
- `fees`;
- `other_expenses`.

---

# Separação de responsabilidades

## EconomyProcessor

Deve processar:

- entradas de receita;
- saídas de despesa;
- geração de contas simples;
- resultado líquido;
- detalhamento econômico.

## BankProcessor

Deve processar:

- contratos;
- empréstimos;
- financiamentos;
- parcelas;
- juros;
- inadimplência;
- cobrança;
- restrição de crédito.

## GovernanceProcessor

Deve processar:

- obrigações;
- multas;
- penalidades administrativas;
- risco institucional;
- governança.

## Participant

Deve aplicar:

- caixa;
- transações;
- pending bills;
- reputação;
- dívidas;
- restrições;
- patrimônio líquido.

---

# Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/bank_processor.gd|bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/asset_revenue_processor.gd|asset_revenue_processor.gd]]

---

# Módulos dependentes

| Módulo | Relação com o processador econômico |
|---|---|
| [[docs/modulos/participantes|Módulo 2 — Participantes]] | Caixa, patrimônio, contas e transações |
| [[docs/modulos/terrenos|Módulo 4 — Terrenos]] | Custos, manutenção e valorização futura |
| [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]] | Demanda regional influencia receita |
| [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]] | Receita de ativos, vendas diárias e maturidade |
| [[docs/modulos/turismo|Módulo 9 — Turismo]] | Receita sazonal futura |
| [[docs/modulos/utilidades|Módulo 10 — Utilidades]] | Contas mensais |
| [[docs/modulos/bancos_credito|Módulo 11 — Bancos e Crédito]] | Cobrança processada por BankProcessor |
| [[docs/modulos/governanca|Módulo 15 — Governança]] | Obrigações, impostos e multas |
| [[docs/modulos/penalidades|Módulo 16 — Penalidades]] | Multas e restrições futuras |
| [[docs/modulos/profissionais|Módulo 17 — Profissionais]] | Salários e bônus mensais |
| [[docs/modulos/reputacao|Módulo 19 — Reputação]] | Efeitos econômicos de reputação |
| [[docs/modulos/notificacoes|Módulo 21 — Notificações]] | Alertas financeiros |
| [[docs/modulos/interface|Módulo 22 — Interface]] | Extrato, contas e painéis financeiros |

---

# Pendências

- Processar multas avançadas ligadas aos Módulos 15 e 16.
- Processar manutenção de ativos ligada ao Módulo 4.
- Processar custos de profissionais de forma completa ligada ao Módulo 17.
- Gerar extrato econômico mensal detalhado.
- Criar UI para `pending_bills`:
  - visualizar conta individual;
  - pagar conta individual;
  - pagar todas;
  - mostrar vencimento;
  - mostrar multa futura.
- Exibir detalhamento de `income_detail` e `expense_detail`.
- Integrar Gazeta a grandes resultados econômicos.
- Padronizar payload econômico do evento `month_processed`.
- Criar testes específicos para `EconomyProcessor`.
- Garantir que regras complexas não sejam concentradas no `EconomyProcessor`.

---

# Critério de conclusão

O submódulo estará completo quando processar, com resultado auditável:

- receitas;
- custos;
- impostos;
- utilidades;
- dívidas integradas pelo módulo próprio;
- multas;
- manutenção;
- obrigações;
- profissionais;
- resultado líquido;
- pending bills;
- extrato mensal;
- eventos;
- dados para UI;
- dados para testes.

Também deve garantir que cada módulo continue responsável por suas próprias regras.

---

# Testes relacionados

- [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]]
- [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]

---

# Status

| Área | Status |
|---|---|
| `process_monthly_cycle()` | Implementado |
| `process_monthly_cash_flow()` | Implementado |
| `generate_monthly_bills()` | Implementado |
| Fontes separadas de receita | Implementado |
| Fontes separadas de despesa | Implementado |
| Detalhamento por receita | Implementado |
| Detalhamento por despesa | Implementado |
| Pending bills de utilidades | Implementado |
| Pending bills de IPTU | Implementado |
| Pending bills de IR | Implementado |
| Integração com GameState | Implementado |
| Integração com Participant | Implementado |
| Integração com BankProcessor | Parcial funcional |
| Multas avançadas | Pendente |
| Manutenção de ativos | Pendente |
| Custos profissionais completos | Pendente/parcial |
| Extrato econômico mensal detalhado | Parcial |
| UI de pending_bills | Pendente |
