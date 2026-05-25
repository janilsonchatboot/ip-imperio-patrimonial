# Submódulo 1.4 — Eventos Globais

## Responsabilidade

Disparar eventos de alto nível que representam acontecimentos do jogo e permitem integração entre módulos.

## Implementação atual

Eventos já emitidos:

- `game_started`
- `month_processed`
- `year_started`
- `game_loaded`

Os eventos são emitidos principalmente por:

- `GameState`
- `EventBus`

## Integrações

- Outros módulos devem reagir por assinatura no `EventBus`.
- Notificações, Gazeta, NPCs, governança e economia devem usar esses eventos futuramente.

## Pendências

- Criar catálogo oficial de eventos.
- Definir payload padrão para cada evento.
- Registrar histórico de eventos para depuração e notificações.
- Separar eventos técnicos de eventos narrativos.

## Critério de conclusão

O submódulo estará completo quando houver catálogo, histórico e payload padronizado para eventos globais.
