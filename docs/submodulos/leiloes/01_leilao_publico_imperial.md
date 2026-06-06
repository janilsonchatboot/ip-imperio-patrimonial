# Submódulo 13.1 — Leilão público imperial

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Venda pública de ativos e terrenos do Império.

## Regras oficiais

- Todo terreno inicial pertence originalmente ao Império.
- Terreno público não pode ser comprado diretamente.
- Terreno público pode ser adquirido por compra direta pelo valor cheio ou por leilão público imperial.
- O leilão público imperial é a alternativa de preço inicial menor, com disputa entre participantes.
- Depois da primeira venda, o terreno vira ativo privado.
- Leilão público comum não exige reputação limpa; exige caixa, limite operacional disponível e ausência de bloqueio legal severo.
- Áreas bloqueadas não liberam terrenos para leilão.
- Quando uma área é desbloqueada, o Império anuncia poucos terrenos, idealmente 3, começando pelos piores ou menos estratégicos.
- Terrenos melhores podem surgir por manifestação de interesse do jogador/NPC, reputação, títulos ou aviso institucional.

## Estado atual

- Parcial funcional.
- `AuctionProcessor.start_public_land_auction()` cria o estado do leilão público imperial e o lote em `in_auction`.
- `GameState.start_public_land_auction(lot_id, requested_by)` valida participante e limite operacional, delega a criação ao `AuctionProcessor`, aplica o estado no mapa e emite evento.
- O lote entra em estado `in_auction`.
- O lance mínimo inicial do leilão público imperial fica abaixo da compra direta: no protótipo atual usa 70% do valor avaliado do lote. Isso evita que o primeiro lance seja igual ao preço cheio e preserva a função competitiva do leilão.
- `AuctionProcessor.place_bid()` calcula/aplica o lance mínimo e estende o prazo quando necessário.
- `GameState.place_auction_bid(auction_id, participant_id, amount)` busca participante e contagens ativas, mas delega validação de caixa/limite/lance e aplicação ao `AuctionFlowProcessor`.
- `GameState.process_npc_auction_bids(auction_id, max_rounds)` permite cobertura simples por NPCs usando caixa, limite, personalidade e localização, mas delega as rodadas de disputa ao `NpcAuctionExecutor`.
- `NpcAuctionExecutor.execute_auction_bid_rounds()` recebe o `GameState` como fachada para aplicar `place_auction_bid()` sem manipular diretamente `auctions`, `npcs` ou participantes.
- `AuctionProcessor.finalize_without_bids()` e `AuctionProcessor.finalize_with_winner()` fecham o estado do leilão/lote.
- `GameState.finalize_auction(auction_id)` só fecha o leilão quando `days_remaining <= 0`; antes disso retorna bloqueio. Ao fechar, delega liquidação de caixa, ativo de terreno e extrato ao `AuctionFlowProcessor`, aplica o resultado e emite evento.
- `LotInfoPanel` permite abrir leilão e consultar detalhes; lance, reação de NPCs, acompanhamento e finalização ficam no popup central.
- `AuctionsPanel` lista leilões públicos ativos no `RightDock`, usa `GameState.get_auctions_snapshot()` em vez de ler estado bruto, separa filtros de todos/meus lances/sem lances, não mostra leilões fechados como ativos e abre o popup central para disputar ou encerrar quando o prazo permitir.
- Leilões públicos simples já possuem prazo fixo de 1 dia e encerramento automático no avanço diário do Núcleo.
- NPCs simples já podem iniciar leilão público imperial, dar lance, vencer e seguir para construção no ciclo MVP.
- `test_balance_data.gd` cobre o fluxo público via `GameState` e a transição direta do `AuctionProcessor`; `test_auction_flow_processor.gd` cobre a liquidação direta; `test_ui_panels.gd` cobre a listagem ativa do `AuctionsPanel`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar histórico separado de leilões encerrados e melhorar leitura de participantes/lances.
- Tornar prazos, fator do lance inicial e incrementos configuráveis por tipo de leilão.
- Evoluir lances de NPCs com rivalidade, parceria, interesse regional e estratégia por perfil.
- Criar anúncio inicial do Império por área desbloqueada, com poucos terrenos e prioridade para lotes menos estratégicos.
- Integrar reputação e títulos como aviso/preferência institucional, sem bloquear leilão comum.
- Integrar NPCs, rivalidade, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
