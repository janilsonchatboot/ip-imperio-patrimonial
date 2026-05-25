# Submódulo 13.5 — Lances, prazos e vencedor

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Mecânica central de oferta e encerramento.

## Estado atual

- Parcial.
- Lances já existem para leilão público de terreno em `GameState.place_auction_bid()`.
- O vencedor é registrado por maior lance em `highest_bidder_id`.
- A liquidação manual ocorre em `GameState.finalize_auction()`.
- O painel do lote permite lance mínimo e finalização manual.
- Lances validam caixa, lance mínimo e limite operacional do participante.
- NPCs já podem cobrir lances de forma simples em `GameState.process_npc_auction_bids()`.
- Leilão comum não exige reputação limpa; concessões e leilões institucionais devem exigir.
- Ainda não há prazo, encerramento automático ou painel dedicado de leilões.

## Regras oficiais

- Participante precisa ter caixa para ofertar e honrar a liquidação.
- NPCs e jogador seguem as mesmas regras de limite.
- Compra e venda possuem limites separados.
- Limite natural: Aprendiz 1, Bronze 2, Prata ou superior 3.
- Profissional especializado pode ampliar o limite para 4 ou 5.
- NPC rival pode cobrir lances, inflar preço ou disputar ativo estratégico, mas sempre com caixa, limite e risco real.
- Títulos/reputação podem dar preferência ou aviso institucional em disputas reguladas, sem vitória automática.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar prazos e encerramento automático.
- Criar incrementos mínimos por tipo de leilão.
- Criar painel de acompanhamento de lance atual e vencedor provável.
- Evoluir NPCs com rivalidade, parceria, reputação institucional para concessões, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
