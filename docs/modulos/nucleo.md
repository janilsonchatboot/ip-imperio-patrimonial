# Módulo: Núcleo do Jogo

Responsabilidades principais:

- Controlar tempo do jogo, ciclos e eventos globais.
- Processar renda, custos, impostos e obrigações periódicas.
- Barramento de eventos entre módulos e salvamento/carregamento.

Submódulos:

- Calendário e tempo de jogo
- Processador de ciclos mensais/anuais
- Gerenciador de eventos
- Salvamento e carregamento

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
