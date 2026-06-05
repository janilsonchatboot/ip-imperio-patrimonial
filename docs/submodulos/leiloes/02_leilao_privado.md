# Submódulo 13.2 — Leilão privado

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Disputas privadas entre participantes.

## Regras oficiais

- Ativo privado é todo terreno, imóvel, negócio ou concessão negociável que já saiu da posse original do Império.
- Ativo privado pode ser comprado diretamente quando o comprador paga o preço cheio pedido pelo proprietário.
- Oferta abaixo do preço pedido pode abrir disputa privada.
- Outros NPCs ou jogadores podem cobrir a oferta.
- O comprador que tenta desconto aceita o risco de chamar concorrentes.
- Relação com NPCs afeta a chance de disputa: rival pode cobrir, parceiro pode evitar conflito ou cooperar.
- Leilão privado comum não exige reputação limpa, mas continua exigindo caixa, limite operacional e ausência de bloqueio legal severo.
- Quando o prazo de 1 dia termina, o leilão privado não transfere automaticamente o ativo ao maior ofertante.
- Se o vendedor não aceitar dentro do prazo ativo, a venda expira sem transferência.
- A maior oferta vira apenas a melhor proposta disponível enquanto a venda está ativa.
- A venda só é concluída se o vendedor aceitar explicitamente a proposta antes do vencimento.

## Encerramento correto

Durante o prazo de disputa privada, o vendedor avalia:

- maior valor ofertado;
- comprador interessado;
- valor justo estimado;
- preço pedido original;
- diferença entre oferta e preço pedido;
- opção de aceitar;
- opção de recusar;
- opção futura de contraproposta, se o sistema permitir.

Para NPC vendedor, a decisão deve considerar:

- personalidade;
- necessidade de caixa;
- preço pedido;
- valor justo;
- rivalidade com comprador;
- relação comercial;
- risco financeiro;
- urgência para vender;
- potencial de valorização do ativo.

Estados previstos:

| Estado | Significado |
|---|---|
| `aberto` | Disputa criada, ainda recebendo primeiras ofertas. |
| `em_disputa` | Há concorrência ativa entre compradores. |
| `expirado_sem_aceite` | Prazo acabou sem aceite; ativo permanece com o vendedor. |
| `aceito` | Vendedor aceitou a proposta. |
| `recusado` | Vendedor recusou a proposta. |
| `cancelado` | Disputa foi cancelada antes da venda. |
| `finalizado` | Ativo foi transferido após aceite. |

## Estado atual

- MVP funcional implementado em `scripts/core/auction_processor.gd` com tipo `private_sale`.
- A venda privada usa `GameState.auctions` com estado persistido, preço pedido, lance mínimo, prazo fixo de 1 dia, melhor oferta, vendedor e comprador líder.
- `GameState.start_private_sale_auction(lot_id, seller_id, asking_price)` funciona como fachada fina: valida dono, limite operacional de venda e delega a criação ao `AuctionProcessor`.
- `GameState.place_auction_bid()` bloqueia o vendedor de dar lance no próprio ativo.
- Quando o prazo termina, `GameState.finalize_auction()` não transfere o ativo; a venda expira sem aceite e o ativo permanece com o vendedor.
- `GameState.accept_private_sale_auction()` liquida a venda somente dentro do prazo ativo, transferindo caixa, lote/grupo de lotes e ativos de terreno/construção.
- `GameState.reject_private_sale_auction()` cancela a proposta e devolve o ativo ao vendedor.
- NPC com pressão de caixa pode iniciar venda privada pelo ciclo simples de ações: `NpcDecisionProcessor.find_private_sale_plan()` planeja e `NpcActionExecutor` executa via `GameState.start_private_sale_auction()`.
- `LotInfoPanel` permite colocar ativo próprio à venda e aceitar/recusar proposta pendente; ativos vendidos por NPC aparecem para o jogador dar lance.
- `AuctionDetailDialog` mostra ficha de venda privada com vendedor, preço pedido, lance atual, previsão bruta/líquida e ROI.
- Testes cobrem jogador vendendo para NPC, NPC vendendo para jogador, bloqueio de lance do vendedor e transferência econômica/territorial.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar compra direta pelo preço cheio pedido, sem disputa.
- Criar contraproposta futura.
- Evoluir decisão automática de NPC vendedor com personalidade, urgência, rivalidade e preço justo.
- Evoluir NPCs cobrindo ofertas conforme rivalidade e relação, não só oportunidade financeira simples.
- Integrar notificações e Gazeta para disputas relevantes.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
