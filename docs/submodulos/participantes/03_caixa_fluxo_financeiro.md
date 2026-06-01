# Submódulo 2.3 — Caixa e Fluxo Financeiro

## Responsabilidade

Controlar dinheiro disponível e movimentações financeiras dos participantes.

## Implementação atual

Parcial.

O jogador possui caixa em `GameState.player.cash`, com `GameState.player_cash` mantido como ponte de compatibilidade.

Funções relacionadas:

- `can_afford(amount)`
- `spend_cash(amount)`
- `get_cash_text()`
- `get_player_financial_ledger()`
- `get_player_financial_summary()`
- `get_player_pending_bills()` — retorna contas pendentes
- `get_player_pending_bills_total()` — totaliza contas pendentes
- `pay_player_pending_bills()` — paga todas as contas pendentes

Em `Participant.gd`:

- `add_pending_bill(participant, bill)` — adiciona conta ao array `pending_bills`
- `pay_pending_bills(participant)` — deduz do caixa as contas pagáveis, marca como `paid`, retorna resumo
- `get_pending_bills_total(participant)` — totaliza `total_unpaid` e `by_type`

O caixa real fica em `GameState.player.cash`. As movimentações passam a registrar transações básicas no extrato financeiro do participante, incluindo `source_module` e `asset_id` quando informados.

## Estrutura de uma pending_bill

Cada conta é um dicionário com:

- `type` — `"living_cost"`, `"utility"`, `"property_tax"`, `"income_tax"`
- `amount` — valor em R$
- `month` — mês de referência
- `year` — ano de referência
- `paid` — `false` inicialmente, `true` após pagamento
- `recipient_id` — ID do recebedor (ex: `"city_hall"`, `"utility_co"`)
- `paid_date` — preenchido no pagamento

## Fluxo mensal

1. `EconomyProcessor.generate_monthly_bills()` gera as contas do mês
2. `GameState` adiciona ao `pending_bills` do jogador via `Participant.add_pending_bill()`
3. O caixa recebe a receita bruta **sem dedução** das contas
4. O jogador paga manualmente quando desejar via `pay_player_pending_bills()`
5. NPCs pagam automaticamente no mesmo ciclo (IA)

Regras ativas:

- `living_cost` é gerado mensalmente para participantes ativos.
- Custo de vida usa base de R$ 1.621,00, com aumento de 30% nos níveis 2 e 3, e 50% nos níveis 4 e 5.
- IPTU (`property_tax`) usa apenas ativos imobiliários tributáveis.
- Caixa, patrimônio líquido total, renda, investimentos e reputação não entram na base de IPTU.
- Ativos com `property_tax_exempt = true` não geram IPTU.

## Integrações

- Compra de terreno e construção consomem caixa.
- Fechamento mensal adiciona renda líquida positiva ao caixa ou desconta resultado mensal negativo.
- Fechamento mensal processa fluxo líquido dos NPCs vivos.
- HUD exibe caixa atual.

## Pendências

- Criar filtros e tela de UI para o extrato.
- Fazer NPCs registrarem fluxo financeiro de compras, vendas, dívidas e investimentos quando começarem a agir no mundo.
- Consolidar relatórios por período.

## Critério de conclusão

O submódulo estará completo quando todos os participantes tiverem caixa e histórico financeiro rastreável.
