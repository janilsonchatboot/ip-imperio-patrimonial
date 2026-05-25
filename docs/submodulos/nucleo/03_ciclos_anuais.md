# Submódulo 1.3 — Ciclos Anuais

## Responsabilidade

Executar rotinas que devem ocorrer na virada de ano.

## Implementação atual

A virada anual é detectada por:

- `Calendar.advance_day()`
- `GameState.advance_day()`

Quando o mês avança de 12 para 1, o jogo:

- incrementa o ano;
- emite o evento `year_started`.

## Integrações

- Depende do calendário.
- Emite evento via `EventBus`.
- Deve futuramente alimentar turismo, impostos anuais, relatórios e governança.

## Pendências

- Criar fechamento anual.
- Criar relatórios anuais de patrimônio, renda, custos e reputação.
- Integrar obrigações anuais.
- Integrar ciclos turísticos e econômicos de longo prazo.

## Critério de conclusão

O submódulo estará completo quando a virada de ano executar rotinas próprias além de apenas emitir evento.
