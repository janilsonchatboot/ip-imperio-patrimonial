# Submódulo 13.1 — Leilão público imperial

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Venda pública de ativos e terrenos do Império.

## Regras oficiais

- Todo terreno inicial pertence originalmente ao Império.
- Terreno público não pode ser comprado diretamente.
- Terreno público só pode ser adquirido por leilão público imperial.
- Depois da primeira venda, o terreno vira ativo privado.
- Leilão público comum não exige reputação limpa; exige caixa, limite operacional disponível e ausência de bloqueio legal severo.
- Áreas bloqueadas não liberam terrenos para leilão.
- Quando uma área é desbloqueada, o Império anuncia poucos terrenos, idealmente 3, começando pelos piores ou menos estratégicos.
- Terrenos melhores podem surgir por manifestação de interesse do jogador/NPC, reputação, títulos ou aviso institucional.

## Estado atual

- Parcial.
- `GameState.start_public_land_auction(lot_id, requested_by)` cria leilão público imperial para lote disponível do mapa.
- O lote entra em estado `in_auction`.
- `GameState.place_auction_bid(auction_id, participant_id, amount)` registra lances e valida caixa, lance mínimo e limite operacional.
- `GameState.process_npc_auction_bids(auction_id, max_rounds)` permite cobertura simples por NPCs usando caixa, limite, personalidade e localização.
- `GameState.finalize_auction(auction_id)` liquida o leilão, transfere o terreno ao vencedor, registra ativo e lançamento no extrato.
- `LotInfoPanel` permite abrir leilão, dar lance, acionar reação simples de NPCs e finalizar manualmente.
- Leilões públicos simples já possuem prazo por classe do lote e encerramento automático no avanço diário do Núcleo.
- NPCs simples já podem iniciar leilão público imperial, dar lance, vencer e seguir para construção no ciclo MVP.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar painel dedicado/listagem de leilões ativos.
- Tornar prazos e incrementos configuráveis por tipo de leilão.
- Evoluir lances de NPCs com rivalidade, parceria, interesse regional e estratégia por perfil.
- Criar anúncio inicial do Império por área desbloqueada, com poucos terrenos e prioridade para lotes menos estratégicos.
- Integrar reputação e títulos como aviso/preferência institucional, sem bloquear leilão comum.
- Integrar NPCs, rivalidade, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
