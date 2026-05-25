# Submódulo 2.5 — Renda Líquida Mensal

## Responsabilidade

Controlar a renda mensal líquida dos participantes.

## Implementação atual

Parcial.

O jogador possui renda mensal em `GameState.player_monthly_income`.

Funções relacionadas:

- `add_monthly_income(amount)`
- `get_monthly_income_text()`

O cálculo em `Participant.calculate_monthly_income()` considera receitas mensais, custos de ativos, dívidas e profissionais.

O fechamento mensal também percorre a coleção `GameState.npcs` e aplica a renda mensal de cada NPC vivo.

## Integrações

- Construções adicionam renda líquida mensal.
- Núcleo processa renda no fechamento mensal.
- Progressão por nível usa renda líquida mensal.

## Pendências

- Remover gradualmente receita manual conforme todo portfólio for persistido.
- Fazer NPCs gerarem renda mensal a partir de decisões reais de compra/construção/investimento.
- Integrar dividendos, custos, impostos e dívidas.

## Critério de conclusão

O submódulo estará completo quando a renda mensal líquida for derivada do portfólio completo de cada participante.
