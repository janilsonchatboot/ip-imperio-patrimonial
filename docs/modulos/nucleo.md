# Módulo: Núcleo do Jogo

Responsabilidades principais:

- Controlar tempo do jogo, ciclos e eventos globais.
- Processar renda, custos, impostos e obrigações periódicas.
- Barramento de eventos entre módulos e salvamento/carregamento.

## Submódulos oficiais

| # | Submódulo | Status | Implementação atual |
|---:|---|---|---|
| 1 | [Calendário e tempo do jogo](../submodulos/nucleo/01_calendario_tempo.md) | Parcial | `scripts/core/calendar.gd` controla dia, mês e ano. |
| 2 | [Ciclos mensais](../submodulos/nucleo/02_ciclos_mensais.md) | Parcial | `GameState.advance_day()` detecta virada de mês e chama `EconomyProcessor`. |
| 3 | [Ciclos anuais](../submodulos/nucleo/03_ciclos_anuais.md) | Parcial | `Calendar.advance_day()` detecta virada de ano e `GameState` emite `year_started`. |
| 4 | [Eventos globais](../submodulos/nucleo/04_eventos_globais.md) | Parcial | `GameState` emite eventos globais iniciais: `game_started`, `month_processed`, `year_started`, `game_loaded`. |
| 5 | [Processador de renda, custos, impostos e obrigações](../submodulos/nucleo/05_processador_economico.md) | Parcial | `scripts/core/economy_processor.gd` processa renda mensal. Custos, impostos, dívidas, multas e obrigações ainda faltam. |
| 6 | [Barramento de eventos entre módulos](../submodulos/nucleo/06_barramento_eventos.md) | Parcial | `scripts/core/event_bus.gd` tem `subscribe`, `unsubscribe` e `emit`. |
| 7 | [Sistema de salvamento/carregamento](../submodulos/nucleo/07_salvamento_carregamento.md) | Parcial | `scripts/core/persistence.gd`, `GameState.save_game()` e `GameState.load_game()` salvam estado mínimo. |

## Implementação atual

Arquivos:

- `scripts/core/calendar.gd` — avanço de dia, mês e ano.
- `scripts/core/economy_processor.gd` — processamento econômico mensal básico.
- `scripts/core/event_bus.gd` — barramento simples de eventos.
- `scripts/core/persistence.gd` — leitura/escrita JSON.
- `autoload/game_state.gd` — estado central do protótipo e ponte entre núcleo, dados de balanceamento e UI.

Eventos já emitidos:

- `game_started`
- `month_processed`
- `year_started`
- `game_loaded`

Regras ativas:

- mês tem 30 dias;
- ano tem 12 meses;
- renda mensal líquida entra no caixa no fechamento do mês;
- salvamento atual registra data, caixa, patrimônio e renda mensal do jogador.

## Pendências

- Processar despesas, impostos, dívidas, multas e obrigações.
- Separar estado do jogador para o módulo de Participantes.
- Criar calendário sazonal real para turismo.
- Persistir lista de ativos, lotes, construções e investimentos.
- Criar fila/event log para depuração e notificações.

## Critério para considerar completo

- Calendário deve suportar ciclos mensal, anual e sazonal.
- Processador periódico deve processar renda, custos, impostos, dívidas, multas, manutenção e obrigações.
- Eventos globais devem ser registrados de forma rastreável.
- Salvamento deve persistir data, jogador, lotes, construções, investimentos e eventos relevantes.
- Outros módulos devem conseguir reagir via `EventBus` sem acoplamento direto.
