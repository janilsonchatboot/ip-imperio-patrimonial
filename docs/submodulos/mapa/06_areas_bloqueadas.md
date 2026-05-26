# Submódulo 3.6 — Áreas Bloqueadas e Desbloqueáveis

## Responsabilidade

Controlar regiões ou lotes ainda indisponíveis para aquisição.

## Implementação atual

Parcial.

O mapa começa com poucos lotes disponíveis e os demais bloqueados. A regra inicial libera `3` lotes públicos no começo do jogo.

## Referência de planejamento

O Império deve liberar poucos terrenos por vez. Áreas melhores podem exigir reputação, progresso ou interesse explícito.

Regra do Documento Mestre:

- áreas bloqueadas não disponibilizam seus terrenos para leilão até serem desbloqueadas;
- quando uma área é desbloqueada, o Império não anuncia todos os terrenos de uma vez;
- inicialmente, o Império anuncia poucos terrenos, idealmente `3`;
- os primeiros terrenos liberados devem ser os piores ou menos estratégicos da área;
- terrenos melhores ficam disponíveis para convocação de leilão quando jogador ou NPC manifesta interesse;
- com reputação e títulos maiores, o jogador pode receber avisos diferenciados sobre terrenos melhores.

## Estados planejados

Estados mínimos para região:

- `locked`: região bloqueada;
- `preview`: região visível, mas sem aquisição;
- `released_partial`: poucos terrenos liberados;
- `released`: região liberada gradualmente;
- `mature`: região com mercado ativo e disputa privada.

Estados mínimos para lote:

- `blocked`;
- `public`;
- `in_auction`;
- `private`;
- `owned`.

## Funções atuais

- `GameState.unlock_next_lots_for_region(neighborhood_id, count)`
- `GameState.manifest_interest_in_lot(lot_id, participant_id)`

`unlock_next_lots_for_region()` libera os próximos lotes bloqueados mais baratos da região.

`manifest_interest_in_lot()` verifica reputação institucional mínima por classe do lote e libera o lote solicitado quando a exigência é cumprida:

| Classe | Reputação institucional mínima |
|---|---:|
| S | 70 |
| A | 40 |
| B | 10 |
| C | 0 |
| D | -25 |

## Integrações

- Leilões públicos.
- Governança.
- Reputação.
- Progressão.
- Notificações.

## Pendências

- Integrar com leilões e UI.
- Integrar avisos diferenciados por reputação/títulos.
- Persistir estado de bloqueio por região e lote.
- Persistir histórico de interesses e desbloqueios.
- Fazer a manifestação de interesse acionar o fluxo de leilão público imperial já existente no Módulo 13.

## Critério de conclusão

O submódulo estará completo quando áreas bloqueadas impedirem aquisição até uma regra clara de desbloqueio.
