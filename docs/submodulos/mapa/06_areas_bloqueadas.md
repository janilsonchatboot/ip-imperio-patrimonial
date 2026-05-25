# Submódulo 3.6 — Áreas Bloqueadas e Desbloqueáveis

## Responsabilidade

Controlar regiões ou lotes ainda indisponíveis para aquisição.

## Implementação atual

Não implementado.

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

## Integrações

- Leilões públicos.
- Governança.
- Reputação.
- Progressão.
- Notificações.

## Pendências

- Definir estado bloqueado/desbloqueado.
- Criar regra de liberação inicial.
- Integrar com leilões e UI.
- Criar seleção dos 3 primeiros terrenos liberados por área.
- Criar regra de manifestação de interesse em terreno melhor.
- Integrar avisos diferenciados por reputação/títulos.
- Persistir estado de bloqueio por região e lote.

## Critério de conclusão

O submódulo estará completo quando áreas bloqueadas impedirem aquisição até uma regra clara de desbloqueio.
