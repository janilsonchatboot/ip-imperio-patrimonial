# Submódulo 1.5 — Processador de Renda, Custos, Impostos e Obrigações

## Responsabilidade

Processar os efeitos econômicos periódicos do jogo.

## Implementação atual

Arquivo principal:

- `02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd`

Regra ativa:

- renda mensal positiva é somada ao caixa.

## Integrações

- Chamado por `GameState.advance_day()` no fechamento mensal.
- Usa `player_monthly_income`.
- Retorna novo caixa e renda recebida no mês.

## Pendências

- Processar custos mensais.
- Processar impostos.
- Processar dívidas e juros.
- Processar multas.
- Processar manutenção de ativos.
- Gerar extrato econômico mensal.

## Critério de conclusão

O submódulo estará completo quando processar receitas, custos, impostos, dívidas, multas, manutenção e obrigações com resultado auditável.
