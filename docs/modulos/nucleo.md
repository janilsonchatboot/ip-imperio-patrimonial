# Módulo: Núcleo do Jogo

Responsabilidades principais:

- Controlar tempo do jogo, ciclos e eventos globais.
- Processar renda, custos, impostos e obrigações periódicas.
- Barramento de eventos entre módulos e salvamento/carregamento.
- Coordenar módulos sem concentrar regra de negócio específica demais.

## Regra consolidada

O Núcleo do Jogo é o motor central do IP. Ele controla tempo, ciclos econômicos, ciclos mensais e anuais, processamento periódico, barramento de eventos, salvamento/carregamento e comunicação entre módulos.

Ele coordena, mas não deve decidir todas as regras de negócio. Ocupação hoteleira, decisão de NPC, crédito, reputação, títulos, concessões, papéis e governança devem permanecer em seus módulos próprios. O Núcleo deve chamar interfaces ou emitir eventos para que cada módulo reaja no momento correto.

## Submódulos oficiais

| # | Submódulo | Status | Implementação atual |
|---:|---|---|---|
| 1 | [Calendário e tempo do jogo](../submodulos/nucleo/01_calendario_tempo.md) | Parcial | `scripts/core/calendar.gd` controla dia, mês e ano. |
| 2 | [Ciclos mensais](../submodulos/nucleo/02_ciclos_mensais.md) | Parcial | `GameState.advance_day()` detecta virada de mês e chama `EconomyProcessor`. |
| 3 | [Ciclos anuais](../submodulos/nucleo/03_ciclos_anuais.md) | Parcial | `Calendar.advance_day()` detecta virada de ano e `GameState` emite `year_started`. |
| 4 | [Eventos globais](../submodulos/nucleo/04_eventos_globais.md) | Parcial | `GameState` emite eventos globais iniciais: `game_started`, `month_processed`, `year_started`, `game_loaded`. |
| 5 | [Processador de renda, custos, impostos e obrigações](../submodulos/nucleo/05_processador_economico.md) | Parcial | `scripts/core/economy_processor.gd` processa fluxo mensal líquido positivo ou negativo. Impostos, dívidas, multas e obrigações ainda faltam. |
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
- `lot_purchased`
- `building_constructed`
- `public_land_auction_started`
- `auction_bid_placed`
- `npc_auction_bids_processed`
- `auction_deadlines_processed`
- `auction_finalized`
- `gazeta_news_published`

Regras ativas:

- mês tem 30 dias;
- ano tem 12 meses;
- renda mensal líquida positiva entra no caixa e renda líquida negativa reduz o caixa no fechamento do mês;
- leilões públicos ativos têm prazo diário e podem ser finalizados automaticamente no vencimento;
- `EventBus` evita inscrição duplicada e guarda histórico técnico simples;
- salvamento atual registra data, participantes, mapa/lotes, leilões e notícias da Gazeta.

## Ciclos esperados

### Ciclo diário

Deve avançar data, atualizar obras, reduzir prazos, verificar vencimentos, checar leilões, emitir notificações e permitir que Gazeta/governança reajam.

### Ciclo mensal

Deve processar renda, custos, utilidades, profissionais, impostos, dívidas, multas, manutenção, patrimônio, renda líquida, nível e obrigações.

Ordem inicial recomendada:

1. calcular receitas;
2. calcular custos;
3. aplicar dívidas/impostos/multas simples;
4. atualizar caixa;
5. atualizar patrimônio e renda líquida;
6. atualizar nível;
7. emitir eventos e notícias.

### Ciclo anual

Deve processar concessões vencendo, sazonalidade turística, títulos/reputação, balanço de empresas, valorização/desvalorização, auditorias, rankings e reportagens especiais.

## Pendências

- Separar despesas por categoria, impostos, dívidas, multas e obrigações.
- Criar calendário sazonal real para turismo.
- Expandir ciclo diário para vencimentos, notificações e regras avançadas de leilões.
- Criar lista final de eventos oficiais do MVP.
- Reduzir gradualmente a concentração de regras em `GameState`.

## Critério para considerar completo

- Calendário deve suportar ciclos mensal, anual e sazonal.
- Processador periódico deve processar renda, custos, impostos, dívidas, multas, manutenção e obrigações.
- Eventos globais devem ser registrados de forma rastreável.
- Salvamento deve persistir data, jogador, lotes, construções, investimentos e eventos relevantes.
- Outros módulos devem conseguir reagir via `EventBus` sem acoplamento direto.
