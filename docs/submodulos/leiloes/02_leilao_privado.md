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
- Quando o prazo termina, o leilão privado não transfere automaticamente o ativo ao maior ofertante.
- O leilão privado entra em estado `aguardando_decisao_vendedor`.
- A maior oferta vira apenas a melhor proposta disponível.
- A venda só é concluída se o vendedor aceitar explicitamente a proposta.

## Encerramento correto

Quando o prazo de disputa privada termina, o vendedor recebe uma notificação com:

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
| `tempo_encerrado` | Prazo acabou, sem liquidação automática. |
| `aguardando_decisao_vendedor` | Vendedor precisa aceitar ou recusar a melhor proposta. |
| `aceito` | Vendedor aceitou a proposta. |
| `recusado` | Vendedor recusou a proposta. |
| `cancelado` | Disputa foi cancelada antes da venda. |
| `finalizado` | Ativo foi transferido após aceite. |

## Estado atual

- Não implementado como sistema ativo.
- Limites operacionais de leilão já existem no módulo de participantes.
- Leilão público já usa entidade persistida em `GameState.auctions`; o leilão privado deve reutilizar a mesma base com tipo próprio.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar abertura de disputa a partir de oferta abaixo do preço pedido.
- Criar lances, prazos, melhor proposta e decisão do vendedor.
- Criar aceite/recusa do vendedor antes da liquidação privada.
- Integrar NPCs cobrindo ofertas conforme personalidade, rivalidade e relação.
- Integrar notificações e Gazeta para disputas relevantes.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
