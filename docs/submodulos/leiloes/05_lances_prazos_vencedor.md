# Submódulo 13.5 — Lances, prazos e vencedor

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Mecânica central de oferta e encerramento.

## Estado atual

- Parcial.
- Lances já existem para leilão público de terreno; `GameState.place_auction_bid()` valida participante/caixa/limite e delega a aplicação de estado para `AuctionProcessor.place_bid()`.
- `AuctionProcessor.get_required_bid()` calcula o mínimo entre lance inicial e lance atual + incremento.
- `AuctionProcessor.process_auction_deadlines()` reduz prazos e informa quais leilões expiraram.
- `AuctionProcessor.finalize_without_bids()` fecha leilão sem lance e devolve o lote para `available`.
- `AuctionProcessor.finalize_with_winner()` marca vencedor/preço final e transfere o estado do lote para `owned`.
- O vencedor é registrado por maior lance em `highest_bidder_id`.
- A liquidação ocorre em `GameState.finalize_auction()`, manualmente pelo painel ou automaticamente quando o prazo vence.
- O painel do lote permite lance mínimo e finalização manual como ferramenta de MVP.
- Lances validam caixa, lance mínimo e limite operacional do participante.
- NPCs já podem cobrir lances de forma simples em `GameState.process_npc_auction_bids()`.
- NPCs também já podem iniciar leilão público imperial no ciclo MVP quando escolhem um lote viável.
- Leilões públicos simples têm prazo por classe do lote e são reduzidos no avanço diário do Núcleo.
- Leilão comum não exige reputação limpa; concessões e leilões institucionais devem exigir.
- Teste direto do `AuctionProcessor` valida criação, lance mínimo, contagem de leilão liderado e fechamento com vencedor.
- Ainda não há painel dedicado de leilões, incremento mínimo configurável por tipo nem lógica avançada de rivalidade/parceria nos lances.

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

- Criar incrementos mínimos por tipo de leilão.
- Criar painel de acompanhamento de lance atual e vencedor provável.
- Evoluir NPCs com rivalidade, parceria, reputação institucional para concessões, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
