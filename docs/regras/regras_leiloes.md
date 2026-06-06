# Regras — Leilões

Módulos relacionados: 4, 13, 14, 15, 19, 20 e 21.

## Regras centrais

- Terrenos públicos pertencem ao Império.
- Terrenos públicos podem ser comprados diretamente pelo valor cheio ou entrar em leilão público imperial com lance inicial menor.
- Depois da primeira venda, o terreno deixa de ser público e vira ativo privado.
- Ativos privados podem ser negociados diretamente, por oferta ou por disputa privada.
- Oferta abaixo do preço pedido pode abrir leilão privado; pagar o preço cheio evita disputa.
- Leilões comuns não exigem reputação limpa.
- Leilões comuns são limitados por nível, caixa disponível, estado legal e limite operacional.
- Leilões institucionais, concessões, serviços essenciais e ativos regulados exigem reputação limpa.
- Área bloqueada não libera terrenos para leilão.
- Ao desbloquear área, o Império anuncia poucos terrenos, idealmente 3.
- Os primeiros terrenos anunciados devem ser piores ou menos estratégicos.
- Terrenos melhores podem exigir manifestação de interesse, reputação, título ou oportunidade especial.
- NPCs seguem os mesmos limites do jogador, mas podem cobrir ofertas conforme personalidade, eficiência, rivalidade e relação.

## Mercado primário e secundário

| Situação | Regra |
|---|---|
| Terreno ainda do Império | Compra direta pelo valor cheio ou leilão público imperial |
| Terreno já comprado por jogador ou NPC | Vira propriedade privada |
| Ativo privado com preço cheio pago | Compra direta, sem disputa |
| Ativo privado com oferta abaixo | Pode abrir disputa/leilão privado |
| Outros interessados | NPCs ou jogadores podem cobrir oferta |

## Tipos de leilão

- Leilão público imperial.
- Leilão privado.
- Leilão forçado/execução.
- Leilão institucional.
- Leilão filantrópico/social.

## Encerramento por tipo

| Tipo | Fim do prazo | Resultado |
|---|---|---|
| Leilão público imperial | Tempo acaba | Maior lance vence automaticamente. |
| Leilão privado | Tempo acaba | Venda expira sem transferência se o vendedor não aceitou dentro do prazo. |
| Leilão forçado/execução | Tempo acaba | Maior lance vence, pois é execução. |
| Concessão pública | Tempo acaba | Maior lance apto vence, se cumprir requisitos. |

## Regra de leilão privado

No leilão privado, o maior lance não compra automaticamente o ativo. Ele vira a melhor proposta disponível ao vendedor durante o prazo ativo da venda.

Durante o prazo de 1 dia da disputa privada, o vendedor, seja jogador ou NPC, pode decidir com base em:

- maior valor ofertado;
- comprador interessado;
- valor justo estimado;
- preço pedido original;
- diferença entre oferta e preço pedido;
- opção de aceitar;
- opção de recusar;
- opção futura de contraproposta, se o sistema permitir.

A venda só é concluída se o vendedor aceitar explicitamente a melhor proposta antes do prazo vencer. Se o prazo terminar sem aceite, a venda privada expira e o ativo permanece com o dono original. Para NPC vendedor, a decisão deve considerar personalidade, necessidade de caixa, preço pedido, valor justo, rivalidade com comprador, relação comercial, risco financeiro, urgência para vender e potencial de valorização do ativo.

Estados previstos para leilão privado:

- `aberto`;
- `em_disputa`;
- `expirado_sem_aceite`;
- `aceito`;
- `recusado`;
- `cancelado`;
- `finalizado`.

## Limites operacionais

| Nível | Compra | Venda |
|---|---:|---:|
| Aprendiz / Microempresário | 1 | 1 |
| Bronze / Pequeno Empresário | 2 | 2 |
| Prata ou superior | 3 | 3 |
| Profissional especializado nível extra 1 | 4 | 4 |
| Profissional especializado nível extra 2 | 5 | 5 |

O limite natural máximo do participante é 3 leilões de compra e 3 de venda. Profissionais como gestor patrimonial, especialista em leilões ou consultor avançado podem ampliar esse limite para 4 ou 5. Compra e venda usam contadores separados.

Reputação baixa não bloqueia leilão comum por si só. Ela pode aumentar fiscalização, piorar relação com o Império, remover avisos privilegiados e impedir leilões institucionais ou concessões.

## Regras de preço

- Leilão público imperial começa abaixo da compra direta; no protótipo atual o lance inicial é 70% do valor avaliado do lote.
- Leilão forçado começa em cerca de 50% do valor real.
- Disputa pode elevar o preço ao valor justo ou acima dele.
- Leilões usam incremento mínimo configurável; no protótipo atual o incremento mínimo é R$ 1,00.
- Lance novo perto do vencimento preserva apenas a janela curta do leilão; no protótipo atual o prazo fica em 1 dia quando estiver no limite final.
- Consultores podem indicar boas oportunidades de leilão.
- NPCs podem cobrir propostas do jogador conforme personalidade, eficiência e rivalidade.
- Títulos sociais e reputação podem gerar aviso antecipado, preferência ou tratamento melhor em disputas reguladas, mas não garantem vitória automática.

## Prazos iniciais por tipo

| Tipo de leilão | Prazo sugerido |
|---|---:|
| Terreno comum inicial | 1 dia |
| Terreno bom / classe A | 1 dia |
| Terreno excepcional / classe S | 1 dia |
| Ativo privado | 1 dia |
| Leilão forçado | 2 dias |
| Concessão / ativo estratégico | 1 dia |

## Concessões

- Concessões principais duram cerca de 5 anos no tempo do jogo.
- Concessões menores ou temporárias duram cerca de 2 anos.
- Ao final do prazo, a concessão pode voltar a leilão.
- Reputação suja pode causar perda de concessão, bloqueio de renovação e impedimento em novos leilões institucionais.

## Situação atual no código

A compra direta de lote pelo painel é regra ativa: paga o valor cheio e evita disputa. O leilão público imperial continua como alternativa estratégica, iniciando abaixo do valor cheio e permitindo concorrência.

Já existe base de leilão público simples em `GameState`:

- `start_public_land_auction(lot_id, requested_by)`;
- `start_concession_auction(concession_id, requested_by)`;
- `place_auction_bid(auction_id, participant_id, amount)`;
- `process_npc_auction_bids(auction_id, max_rounds)`;
- `finalize_auction(auction_id)`.

`GameState.process_npc_auction_bids()` é apenas a fachada pública: as rodadas de decisão/aplicação dos lances de NPCs ficam em `NpcAuctionExecutor.execute_auction_bid_rounds()`, usando `NpcDecisionProcessor` para escolher candidato e teto.

O painel do lote já possui controles básicos para abrir leilão e consultar detalhes. A disputa de lance, acompanhamento de proposta e finalização manual devem acontecer no popup central de leilão e pelo ciclo de decisão de NPCs, não como posse automática no painel do lote. O código aplica caixa disponível, lance mínimo e limite operacional. Leilões públicos, concessões e vendas privadas usam prazo fixo de 1 dia para manter o ciclo rápido do MVP.

O Núcleo reduz o prazo no avanço diário e finaliza automaticamente quando o prazo vence, mas não executa cobertura automática de NPC contra leilão liderado pelo jogador. Lance novo no fim estende parcialmente o prazo. Leilão comum não exige reputação limpa; concessão depende de reputação institucional e limite operacional específico.

`AuctionsPanel` no `RightDock` lista leilões ativos, separa filtros, abre a ficha central de detalhes/disputa e permite abrir concessão MVP. Cards do painel não devem ter lance direto nem finalização direta; essas ações pertencem ao `AuctionDetailDialog`, respeitando `days_remaining <= 0` para encerramento.

`AuctionDetailDialog` é a ficha de decisão do leilão. Para lote/imóvel em leilão, mostra dados do lote, preço/avaliação, lance mínimo, lance atual, próximo lance, prazo e uma projeção financeira baseada na primeira construção compatível com o lote. Para concessões, mostra lance, valor de mercado, prazo contratual, receita, custo operacional, lucro líquido mensal/anual, lucro estimado no contrato e ROI. Essa ficha é leitura de apoio e não substitui as regras de lance, caixa, prazo ou elegibilidade.

NPCs também já conseguem iniciar leilão público, disputar leilões de jogador/Império/outros NPCs, avaliar venda privada, vencer a disputa, receber o lote e seguir para construção no ciclo MVP. Quando um NPC inicia leilão público, ele não vira líder automaticamente; o lance só entra se o processador de decisão aprovar caixa, limite, score de oportunidade, personalidade e capacidade de análise. NPCs não recebem lance automático para cobrir o jogador no último instante: se o jogador lidera no vencimento, o arremate é do jogador.

Concessões MVP já funcionam com catálogo inicial em `AuctionProcessor`: energia urbana, água/saneamento, telecom urbana, gás urbano e coleta urbana. Ao vencer uma concessão, o participante recebe um ativo institucional com valor, prazo, receita, custo mensal, carga do serviço, estimativa tarifária, risco e pressão de fiscalização.

Ainda falta rivalidade/parceria real nos lances de NPCs, leilão forçado, renovação/cassação de concessões, catálogo de concessões por dados, notificações/Gazeta específicas e integração mais profunda com governança.
