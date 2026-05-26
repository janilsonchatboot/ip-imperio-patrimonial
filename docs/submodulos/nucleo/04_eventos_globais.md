# Submódulo 1.4 — Eventos Globais

## Responsabilidade

Disparar eventos de alto nível que representam acontecimentos do jogo e permitem integração entre módulos.

## Implementação atual

Eventos já emitidos:

- `game_started`
- `month_processed`
- `year_started`
- `game_loaded`
- `lot_purchased`
- `construction_started`
- `construction_progress_updated`
- `building_constructed`
- `public_land_auction_started`
- `auction_bid_placed`
- `npc_auction_bids_processed`
- `auction_deadlines_processed`
- `auction_finalized`
- `npc_simple_actions_processed`
- `lot_visual_state_changed`
- `regional_population_updated`
- `gazeta_news_published`

Os eventos são emitidos principalmente por:

- `GameState`
- `EventBus`

## Integrações

- Outros módulos devem reagir por assinatura no `EventBus`.
- Gazeta já usa eventos para notícias automáticas.
- Notificações, NPCs, governança e economia devem ampliar uso desses eventos.

## Pendências

- Criar catálogo oficial de eventos.
- Definir payload padrão para cada evento.
- Expandir histórico de eventos para depuração e notificações.
- Separar eventos técnicos de eventos narrativos.

## Critério de conclusão

O submódulo estará completo quando houver catálogo, histórico e payload padronizado para eventos globais.
