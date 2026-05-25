# Submódulo 2.5 — Renda Líquida Mensal

## Responsabilidade

Controlar a renda mensal líquida dos participantes.

## Implementação atual

Parcial.

O jogador possui renda mensal em `GameState.player_monthly_income`.

Funções relacionadas:

- `add_monthly_income(amount)`
- `get_monthly_income_text()`

## Integrações

- Construções adicionam renda líquida mensal.
- Núcleo processa renda no fechamento mensal.
- Progressão por nível usa renda líquida mensal.

## Pendências

- Separar receita bruta, custos e renda líquida.
- Recalcular renda a partir dos ativos existentes.
- Suportar renda dos NPCs.
- Integrar dividendos, custos, impostos e dívidas.

## Critério de conclusão

O submódulo estará completo quando a renda mensal líquida for derivada do portfólio completo de cada participante.
