# Módulo 13 — Leilões Públicos, Privados e Mercado Secundário

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 16.

## Responsabilidade

Controlar leilões públicos, privados, forçados, concessões, lances, prazos, vencedores, oportunidades e mercado secundário.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Leilão público imperial | `01_leilao_publico_imperial.md` |
| 2 | Leilão privado | `02_leilao_privado.md` |
| 3 | Leilão forçado | `03_leilao_forcado.md` |
| 4 | Leilão de concessões | `04_leilao_concessoes.md` |
| 5 | Lances, prazos e vencedor | `05_lances_prazos_vencedor.md` |
| 6 | Oportunidades e consultores | `06_oportunidades_consultores.md` |
| 7 | Mercado secundário | `07_mercado_secundario.md` |

## Implementação atual

- Parcial funcional para leilão público imperial e concessões MVP.
- `GameState.auctions` guarda leilões persistidos no snapshot.
- `scripts/core/auction_processor.gd` concentra a regra de estado do leilão público imperial, venda privada e concessões MVP: snapshots, consulta, contagem por tipo, criação de leilão, cálculo de lance mínimo, aplicação de lance, prazos e fechamento de estado com ou sem vencedor.
- `scripts/core/auction_flow_processor.gd` concentra a liquidação do fluxo: validação final de caixa, limite de lance, arremate público, arremate de concessão, aceite/recusa de venda privada, transferência de lote/grupo de lotes, transferência de ativo de construção, criação de ativo de concessão e registro de transações.
- `GameState.start_public_land_auction(lot_id, requested_by)` atua como fachada: valida participante/limite operacional, delega criação ao `AuctionProcessor`, aplica lote atualizado e emite evento.
- `GameState.start_concession_auction(concession_id, requested_by)` atua como fachada institucional: exige participante elegível para concessão, reputação/estado legal aceitos pelo módulo de participantes, limite operacional livre e delega a criação ao `AuctionProcessor`.
- `GameState.start_private_sale_auction(lot_id, seller_id, asking_price)` atua como fachada de mercado secundário: valida dono, limite operacional de venda, cria `private_sale` e coloca o ativo em leilão privado.
- `GameState.place_auction_bid(auction_id, participant_id, amount)` atua como fachada: busca participante, calcula contagens ativas, delega validação/aplicação ao `AuctionFlowProcessor` e emite evento.
- `GameState.place_auction_bid()` bloqueia o vendedor de dar lance no próprio ativo para evitar NPC/jogador inflando a própria venda.
- `GameState.process_npc_auction_bids(auction_id, max_rounds)` atua como fachada da disputa de NPC: busca o leilão e seu objeto, chama `NpcAuctionExecutor.execute_auction_bid_rounds()` e emite `npc_auction_bids_processed` quando houve lance.
- `NpcAuctionExecutor` concentra o laço de rodadas, as contagens operacionais ativas e a aplicação dos lances aprovados pelo `NpcDecisionProcessor`.
- `GameState.finalize_auction(auction_id)` só fecha leilão com `days_remaining <= 0`; antes do prazo retorna bloqueio. Quando o prazo vence, delega liquidação pública, privada ou de concessão ao `AuctionFlowProcessor` e aplica o resultado no mapa/participante.
- O fechamento diário de prazo não chama cobertura automática de NPC contra leilão liderado pelo jogador. Se o jogador estiver liderando quando o prazo vence, o jogador vence; NPCs ainda podem disputar leilões sem lance do jogador ou já liderados por NPC.
- Em `private_sale`, o fim do prazo não transfere automaticamente: se não houve aceite dentro do prazo de 1 dia, a venda expira e o ativo permanece com o vendedor.
- `GameState.accept_private_sale_auction()` e `GameState.reject_private_sale_auction()` aplicam a decisão do vendedor via `AuctionFlowProcessor` apenas durante o prazo ativo; aceite transfere caixa, lote/grupo de lotes e assets de terreno/construção.
- `NpcDecisionProcessor.find_private_sale_plan()` e `NpcActionExecutor` permitem que NPC com pressão de caixa coloque ativo próprio à venda no mercado secundário.
- O painel do lote permite abrir leilão e consultar detalhes; lance, disputa e encerramento manual ficam no popup central. Ele não dispara cobertura automática de NPC ao abrir o leilão nem imediatamente após o lance do jogador.
- O painel do lote também permite colocar ativo próprio à venda e abrir a ficha de proposta quando o ativo privado está em disputa.
- `AuctionsPanel` está registrado no `PanelRegistry`/`RightDock` como aba **Leilões** e lista apenas leilões ativos via `GameState.get_auctions_snapshot()`, com filtros de todos, meus lances e sem lances, ação para abrir concessão MVP e botão de detalhes para o popup central.
- `AuctionDetailDialog` abre um popup central em modo paisagem para lote/imóvel em leilão, venda privada e concessão institucional. A ficha mostra dados do leilão, ativo, preço/lance mínimo, lance atual, próximo lance, prazo, líder/vendedor, custos previstos, bruto mensal, líquido mensal e ROI estimado.
- Ao abrir uma concessão MVP pelo `AuctionsPanel`, a ficha de detalhes é exibida imediatamente para comparar lance, prazo contratual, receita, custo operacional e lucro estimado do contrato.
- O `LotInfoPanel` também oferece **Detalhes do Leilão** quando o lote selecionado está em leilão ativo, usando a mesma ficha reutilizável.
- Leilões públicos simples possuem prazo fixo de 1 dia e encerramento automático pelo avanço diário do Núcleo.
- Leilão público imperial usa lance inicial menor que compra direta: no protótipo atual, 70% do valor avaliado do lote. Compra direta pelo valor cheio é regra ativa para garantir o terreno sem disputa.
- Concessões MVP já possuem catálogo inicial no `AuctionProcessor` para energia urbana, água/saneamento, telecom urbana, gás urbano e coleta urbana, com lance mínimo, valor de referência, prazo e receita/custo mensal. Ao vencer, a concessão entra como ativo do participante.
- NPCs já conseguem abrir leilão público, dar lance, vencer, receber o lote e seguir para construção no ciclo MVP.
- NPCs já podem entrar como compradores em venda privada do jogador, e também podem aparecer como vendedores quando o ciclo de ações detecta pressão de caixa.
- Leilão comum não exige reputação limpa; o bloqueio por reputação fica reservado a concessões, serviços essenciais e leilões institucionais.
- Testes GUT cobrem o ciclo via `GameState`, transições diretas do `AuctionProcessor`, liquidação direta do `AuctionFlowProcessor`, a listagem ativa/filtros do `AuctionsPanel` e a montagem da ficha financeira de lote/concessão em `test_ui_panels.gd`.

## Regras consolidadas

- Terreno público pertence ao Império e pode ser adquirido por compra direta pelo valor cheio ou por leilão público imperial.
- Depois da primeira venda, o terreno vira ativo privado e entra no mercado secundário.
- Ativo privado pode ter compra direta pelo preço cheio, oferta negociada ou disputa privada.
- Oferta abaixo do preço pedido pode abrir leilão privado com cobertura de NPCs ou jogadores.
- Leilão privado não liquida automaticamente quando o prazo acaba; ele congela e aguarda aceite ou recusa do vendedor.
- Áreas bloqueadas não liberam leilões; ao desbloquear, o Império anuncia poucos terrenos, idealmente 3, começando pelos piores ou menos estratégicos.
- Leilões comuns usam limite por nível: Aprendiz 1, Bronze 2, Prata ou superior 3. Profissional especializado pode ampliar para 4 ou 5.
- Compra e venda têm limites separados.
- Leilões institucionais, concessões e serviços essenciais exigem reputação limpa.
- Concessões são raras, caras, temporárias, podem voltar a leilão após 2 ou 5 anos e podem ser perdidas por reputação suja.
- NPCs obedecem aos mesmos limites, mas podem cobrir ofertas e disputar com intensidade conforme personalidade, eficiência, rivalidade e relação.

## Pendências principais

- Melhorar a visualização de prazos, lance atual, participantes e histórico encerrado sem misturar com a aba de ativos.
- Tornar incrementos mínimos configuráveis por tipo de leilão.
- Evoluir lances de NPCs com rivalidade, parceria, estratégia por região e risco.
- Criar compra direta pelo preço cheio pedido e contraproposta no leilão privado.
- Evoluir decisão automática do NPC vendedor para aceitar/recusar com base em caixa, estratégia, rivalidade e preço justo.
- Criar leilão forçado/execução com lance inicial próximo de 50% do valor real.
- Evoluir concessões temporárias: renovação, perda/cassação, retorno ao leilão, obrigações regulatórias e catálogo por dados.
- Integrar reputação/títulos como avisos, preferência e acesso institucional, sem vitória automática.
- Integrar governança, notificações, Gazeta e impactos em papéis/mercado.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
