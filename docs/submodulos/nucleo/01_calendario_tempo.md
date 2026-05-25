# Submódulo 1.1 — Calendário e Tempo do Jogo

## Responsabilidade

Controlar a data interna do jogo e fornecer regras básicas de avanço temporal.

## Implementação atual

Arquivo principal:

- `02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd`

Regras ativas:

- 1 mês tem 30 dias.
- 1 ano tem 12 meses.
- O calendário retorna flags de virada de mês e ano.
- A formatação atual usa o padrão `Ano X, Mês Y, Dia Z`.

## Integrações

- `GameState.advance_day()` chama `Calendar.advance_day()`.
- Ciclos mensais e anuais dependem das flags retornadas pelo calendário.

## Pendências

- Criar calendário sazonal.
- Definir estações, alta/baixa temporada e datas especiais.
- Integrar sazonalidade com turismo, demanda e eventos globais.

## Critério de conclusão

O submódulo estará completo quando suportar avanço diário, mensal, anual e sazonal com regras documentadas e testadas.
