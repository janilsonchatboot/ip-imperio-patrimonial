# Submódulo 13.1 — Leilão público imperial

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Venda pública de ativos e terrenos do Império.

## Estado atual

- Parcial.
- `GameState.start_public_land_auction(lot_id, requested_by)` cria leilão público imperial para lote disponível do mapa.
- O lote entra em estado `in_auction`.
- `GameState.place_auction_bid(auction_id, participant_id, amount)` registra lances e valida caixa, lance mínimo e limite operacional.
- `GameState.finalize_auction(auction_id)` liquida o leilão, transfere o terreno ao vencedor, registra ativo e lançamento no extrato.
- `LotInfoPanel` permite abrir leilão, dar lance e finalizar manualmente.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar painel dedicado/listagem de leilões ativos.
- Criar duração, prazos e encerramento automático.
- Integrar lances de NPCs.
- Integrar NPCs, reputação, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
