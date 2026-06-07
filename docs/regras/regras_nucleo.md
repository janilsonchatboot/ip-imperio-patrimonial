# Regras — Núcleo do Jogo

Módulos relacionados: todos os módulos oficiais.

## Regra central

O Núcleo do Jogo é o motor central do IP. Ele controla tempo, ciclos econômicos, ciclos mensais e anuais, processamento periódico, barramento de eventos, salvamento/carregamento e comunicação entre módulos.

O Núcleo coordena, mas não deve concentrar regra de negócio específica de cada módulo. Regras como ocupação hoteleira, decisão de NPC, crédito, reputação, concessões, papéis e títulos devem ficar em seus módulos próprios.

## Responsabilidades

- calendário e avanço de dias;
- ciclos mensais;
- ciclos anuais e sazonais;
- processamento periódico de renda, custos, impostos, dívidas, multas, manutenção e obrigações;
- emissão de eventos globais;
- comunicação desacoplada entre módulos;
- salvamento e carregamento;
- histórico técnico mínimo para depuração e integração futura.

## Arquitetura

Sempre que possível, módulos devem conversar por eventos ou interfaces bem definidas, evitando dependência direta forte.

Exemplo recomendado:

- leilão emite `auction_finalized`;
- Gazeta escuta e cria notícia;
- Notificações escuta e avisa o jogador;
- Governança pode escutar se houver irregularidade.

## Ciclo diário

O ciclo diário deve:

- avançar data;
- atualizar obras em andamento;
- lançar entrada diária de caixa para negócios comerciais de venda diária;
- reduzir prazos;
- verificar vencimentos;
- checar encerramento de leilões;
- emitir eventos globais;
- permitir que Gazeta, notificações e governança reajam.

Eventos sugeridos:

- `day_started`;
- `day_ended`;
- `construction_progress_updated`;
- `auction_deadline_checked`;
- `notification_deadline_checked`.

## Ciclo mensal

O ciclo mensal deve processar:

- renda de imóveis e negócios sem recebimento diário;
- custos fixos;
- utilidades;
- salários de profissionais;
- impostos simples;
- parcelas de dívidas;
- multas;
- manutenção;
- patrimônio líquido;
- renda líquida mensal;
- progressão de nível;
- risco de inadimplência;
- notificações de obrigações.

Ordem inicial recomendada para o MVP:

1. calcular receitas;
2. calcular custos;
3. aplicar dívidas/impostos/multas simples;
4. atualizar caixa;
5. atualizar patrimônio e renda líquida;
6. atualizar nível;
7. emitir eventos e notícias.

## Ciclo anual

O ciclo anual deve processar:

- fechamento anual;
- concessões vencendo;
- sazonalidade turística;
- títulos e reputação;
- eventos institucionais;
- balanço de empresas;
- valorização/desvalorização anual;
- evolução urbana;
- auditorias/fiscalizações;
- rankings e reportagens especiais.

## Contrato dos arquivos atuais

| Arquivo | Responsabilidade |
|---|---|
| `calendar.gd` | Regras de data: dia, mês, ano e futuras estações |
| `economy_processor.gd` | Cálculo recorrente de renda, custos e obrigações |
| `event_bus.gd` | Barramento de eventos, listeners e histórico técnico |
| `persistence.gd` | Salvar/carregar JSON do estado do jogo |
| `game_state.gd` | Estado central do protótipo e orquestração temporária entre módulos |

## Eventos oficiais iniciais

Eventos já usados ou reservados para o MVP:

- `game_started`;
- `game_loaded`;
- `month_processed`;
- `year_started`;
- `lot_purchased`;
- `construction_started`;
- `construction_progress_updated`;
- `building_constructed`;
- `public_land_auction_started`;
- `auction_bid_placed`;
- `npc_auction_bids_processed`;
- `auction_finalized`;
- `gazeta_news_published`.

## Situação atual no código

- `calendar.gd` usa 30 dias por mês e 12 meses por ano (RefCounted estático).
- `GameState.advance_day()` é a autoridade atual do avanço temporal (orquestrador).
- `EconomyProcessor` tem `process_monthly_cycle()` como método principal: aceita `income_sources` e `expense_sources` separados, retorna detalhamento por origem (RefCounted estático).
- `AssetRevenueProcessor.process_daily_business_revenues()` lança entrada de caixa diária para comércios com `operation_regime` `day_business` ou `essential_business`; o fechamento mensal usa um valor de caixa separado para não duplicar vendas já recebidas diariamente.
- `EconomyProcessor.generate_monthly_bills()` gera contas de custo de vida, utilidades, IPTU e IR como `pending_bills` (não deduzidas do caixa).
- `GovernanceProcessor` lança multas de governança como `pending_bills` de tipo `governance_fine`, sem desconto automático direto no caixa.
- Multas por contas atrasadas respeitam a carência configurada e são lançadas uma vez por conta de origem.
- `EconomyProcessor.calculate_living_cost()` usa base de R$ 1.621,00, aumento de 30% nos níveis 2 e 3, e aumento de 50% nos níveis 4 e 5.
- IPTU usa apenas ativos imobiliários tributáveis; a conta mensal usa `Participant.calculate_monthly_property_tax()` para somar as parcelas anuais fixadas nos ativos, e sem imóvel tributável não há `property_tax`.
- `process_monthly_cash_flow()` mantido como wrapper compatível retroativo.
- `Participant.gd` possui `add_pending_bill()`, `pay_pending_bills()`, `pay_pending_bill()`, `get_pending_bills_total()` para gerenciar contas pendentes.
- `GameState` expõe `get_player_pending_bills()`, `get_player_pending_bills_total()`, `pay_player_pending_bills()` e `pay_player_pending_bill()`.
- NPCs pagam contas automaticamente (IA); jogador paga manualmente.
- Evento `"bills_paid"` emitido quando jogador paga contas.
- Eventos `day_started` e `day_ended` emitidos no início e fim de `advance_day()`.
- `EventBus` possui `subscribe`, `unsubscribe`, `emit`, evita inscrição duplicada e guarda histórico simples.
- `Persistence` salva/carrega JSON.
- Save/load já inclui participantes, mapa/lotes, leilões e notícias da Gazeta.
- Autosave na virada de mês (`autosave_enabled`, `autosave_path` configuráveis).
- O avanço diário já reduz prazos de leilões públicos simples e encerra automaticamente disputas vencidas.

## Pendências de calibração

- velocidade do tempo;
- dia exato de impostos e obrigações;
- ciclo de obras avançado;
- prazos avançados por tipo de leilão privado, forçado e concessão;
- estações/sazonalidade;
- autosave mensal ou manual;
- lista final de eventos do MVP;
- tempo de retenção de histórico financeiro e histórico de eventos.
