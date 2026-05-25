# Submódulo 2.3 — Caixa e Fluxo Financeiro

## Responsabilidade

Controlar dinheiro disponível e movimentações financeiras dos participantes.

## Implementação atual

Parcial.

O jogador possui caixa em `GameState.player_cash`.

Funções relacionadas:

- `can_afford(amount)`
- `spend_cash(amount)`
- `get_cash_text()`

## Integrações

- Compra de terreno e construção consomem caixa.
- Fechamento mensal adiciona renda ao caixa.
- HUD exibe caixa atual.

## Pendências

- Criar extrato financeiro.
- Registrar receitas e despesas por origem.
- Suportar caixa de NPCs.
- Separar fluxo bruto, fluxo líquido e saldo disponível.

## Critério de conclusão

O submódulo estará completo quando todos os participantes tiverem caixa e histórico financeiro rastreável.
