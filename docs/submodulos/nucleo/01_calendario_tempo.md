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
- `GameState.advance_day()` é a autoridade atual para avançar o relógio do jogo.
- Obras em andamento já avançam um dia por chamada de `GameState.advance_day()`.
- Leilões ativos já reduzem prazo diário e podem ser finalizados automaticamente quando vencem.

## Regra oficial

Nada importante deve avançar sozinho fora do Núcleo. Obras, leilões, renda, dívidas, impostos, concessões, sazonalidade e notícias devem ser acionados pelo calendário/ciclos do Núcleo ou por eventos emitidos a partir dele.

## Integrações

- `GameState.advance_day()` chama `Calendar.advance_day()`.
- Ciclos mensais e anuais dependem das flags retornadas pelo calendário.

## Pendências

- Criar calendário sazonal.
- Definir estações, alta/baixa temporada e datas especiais.
- Integrar sazonalidade com turismo, demanda e eventos globais.
- Definir velocidade do tempo: avanço manual, automático ou ambos.

## Critério de conclusão

O submódulo estará completo quando suportar avanço diário, mensal, anual e sazonal com regras documentadas e testadas.
