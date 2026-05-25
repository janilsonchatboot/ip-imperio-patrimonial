# Submódulo 2.4 — Patrimônio Líquido

## Responsabilidade

Calcular o valor patrimonial dos participantes.

## Implementação atual

Parcial.

O jogador possui patrimônio em `GameState.player_net_worth`.

Funções relacionadas:

- `add_net_worth(amount)`
- `get_net_worth_text()`

## Integrações

- Construções aumentam patrimônio pelo valor de mercado.
- Terrenos devem entrar no cálculo patrimonial.
- Crédito, dívidas e garantias devem depender deste valor.

## Pendências

- Calcular patrimônio a partir dos ativos reais.
- Descontar dívidas.
- Suportar valorização, depreciação e avaliação.
- Calcular patrimônio dos NPCs.

## Critério de conclusão

O submódulo estará completo quando patrimônio líquido for calculado por ativos menos obrigações, não apenas acumulado manualmente.
