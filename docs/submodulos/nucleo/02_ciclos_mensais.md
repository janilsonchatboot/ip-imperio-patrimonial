# Submódulo 1.2 — Ciclos Mensais

## Responsabilidade

Executar rotinas que devem ocorrer no fechamento de cada mês.

## Implementação atual

O ciclo mensal está embutido em:

- `GameState.advance_day()`
- `EconomyProcessor.process_monthly_income()`

Quando o dia avança de 30 para 1, o jogo:

- processa renda mensal positiva;
- soma a renda ao caixa;
- emite o evento `month_processed`.

## Integrações

- Depende de `Calendar.advance_day()`.
- Usa `EconomyProcessor`.
- Emite evento via `EventBus`.
- Atualiza caixa do jogador no `GameState`.

## Pendências

- Processar custos mensais completos.
- Processar impostos, dívidas, multas, manutenção e obrigações.
- Registrar extrato mensal.
- Permitir que módulos futuros reajam ao fechamento mensal.

## Critério de conclusão

O submódulo estará completo quando o fechamento mensal processar receitas, despesas, obrigações e eventos de forma rastreável.
