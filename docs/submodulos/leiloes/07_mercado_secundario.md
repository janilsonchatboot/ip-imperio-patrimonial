# Submódulo 13.7 — Mercado secundário

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Revenda e disputa de ativos já privados.

## Regras oficiais

- Mercado secundário começa depois que um terreno ou ativo deixa de pertencer ao Império.
- Ativos privados podem ser vendidos diretamente, negociados por oferta ou levados a disputa privada.
- Compra pelo preço cheio pedido liquida sem disputa.
- Oferta abaixo do preço pedido pode abrir leilão privado.
- NPCs podem cobrir ofertas conforme personalidade, rivalidade, interesse estratégico e relação com o jogador.
- Disputa privada encerrada por prazo não transfere automaticamente o ativo; a melhor oferta fica aguardando decisão do vendedor.
- Vendedor pode aceitar, recusar ou, futuramente, fazer contraproposta.
- Relação positiva pode reduzir conflito; rivalidade alta pode aumentar bloqueio, cobertura de lance e provocações públicas.
- Mercado secundário afeta Gazeta, reputação, papéis, valorização regional e rivalidades.

## Estado atual

- MVP funcional para venda privada de ativo já comprado.
- A base persistida `GameState.auctions` já reutiliza tipo privado `private_sale`.
- Jogador pode colocar ativo próprio à venda pelo `LotInfoPanel`.
- NPC pode colocar ativo à venda via fachada `GameState.start_private_sale_auction(lot_id, npc_id, asking_price)`.
- NPC com pouco caixa pode listar ativo automaticamente no ciclo simples de ações mensais.
- Jogador e NPC podem dar lance em venda privada do outro lado.
- O prazo encerra a disputa, mas não transfere automaticamente; a melhor proposta fica aguardando aceite/recusa do vendedor.
- Aceite transfere caixa, lote/grupo de lotes e ativos de terreno/construção entre participantes.
- Recusa restaura o ativo para o vendedor.
- O popup de detalhes de leilão já mostra ficha de mercado secundário com vendedor, preço pedido, lance atual, previsão mensal bruta/líquida e ROI.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar compra direta pelo preço cheio pedido, sem abrir disputa.
- Criar contraproposta e negociação em múltiplas rodadas.
- Evoluir decisão automática do NPC vendedor para aceitar, recusar ou segurar ativo com mais critérios estratégicos.
- Integrar relação com NPCs, rivalidade, parceria, notificações e Gazeta.
- Integrar impactos em papéis e valorização/degradação regional.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
