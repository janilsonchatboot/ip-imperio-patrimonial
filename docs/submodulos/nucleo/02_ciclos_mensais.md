# Submódulo 1.2 — Ciclos Mensais

## Responsabilidade

Executar rotinas que devem ocorrer no fechamento de cada mês.

## Implementação atual

O ciclo mensal está embutido em:

- `GameState.advance_day()`
- `EconomyProcessor.process_monthly_income()`

Quando o dia avança de 30 para 1, o jogo:

- processa o fluxo mensal líquido do jogador e dos NPCs;
- soma renda líquida positiva ao caixa ou desconta renda líquida negativa;
- emite o evento `month_processed` com `monthly_result`, `income_received` e `expense_paid`.

## Regra oficial

O ciclo mensal é o principal fechamento econômico do IP. Ele deve processar receitas, custos, utilidades, profissionais, impostos, dívidas, multas, manutenção, patrimônio, renda líquida, nível e obrigações.

Ordem inicial recomendada:

1. calcular receitas;
2. calcular custos;
3. aplicar dívidas/impostos/multas simples;
4. atualizar caixa;
5. atualizar patrimônio e renda líquida;
6. atualizar nível;
7. emitir eventos e notícias.

## Integrações

- Depende de `Calendar.advance_day()`.
- Usa `EconomyProcessor`.
- Emite evento via `EventBus`.
- Atualiza caixa do jogador no `GameState`.

## Pendências

- Separar custos mensais completos por categoria.
- Processar impostos, dívidas, multas, manutenção e obrigações.
- Expandir o extrato mensal com origem detalhada de receitas, despesas e obrigações.
- Permitir que módulos futuros reajam ao fechamento mensal.
- Integrar profissionais, utilidades, governança, notificações e Gazeta.

## Critério de conclusão

O submódulo estará completo quando o fechamento mensal processar receitas, despesas, obrigações e eventos de forma rastreável.
