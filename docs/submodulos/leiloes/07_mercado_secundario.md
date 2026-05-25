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

- Não implementado como sistema ativo.
- Base de leilão público persistida já existe em `GameState.auctions`; mercado secundário deve reutilizar essa base com tipos privados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar preço pedido, oferta, aceite direto e abertura de disputa.
- Criar estado de melhor proposta aguardando decisão do vendedor.
- Criar cobertura de oferta por NPCs/jogadores.
- Integrar relação com NPCs, rivalidade, parceria, notificações e Gazeta.
- Integrar impactos em papéis e valorização/degradação regional.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
