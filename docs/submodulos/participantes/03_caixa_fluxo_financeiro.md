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

O caixa real fica em `GameState.player.cash`. As movimentações passam a registrar transações básicas no extrato financeiro do participante, incluindo `source_module` e `asset_id` quando informados.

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
