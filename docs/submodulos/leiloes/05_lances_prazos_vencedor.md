# Submódulo 13.5 — Lances, prazos e vencedor

Módulo pai: 13 — Leilões Públicos, Privados e Mercado Secundário
Referência: Documento mestre seção 16.

## Objetivo

Mecânica central de oferta e encerramento.

## Estado atual

- Parcial funcional para leilão público imperial e concessões MVP.
- Lances já existem para leilão público de terreno e concessão institucional; `GameState.place_auction_bid()` busca participante/contagens e delega validação de caixa/limite/lance para `AuctionFlowProcessor`, que aplica o estado via `AuctionProcessor.place_bid()`.
- `AuctionProcessor.get_required_bid()` calcula o mínimo entre lance inicial e lance atual + incremento.
- `AuctionProcessor.process_auction_deadlines()` reduz prazos e informa quais leilões expiraram.
- `AuctionProcessor.finalize_without_bids()` fecha leilão sem lance e devolve o lote para `available`.
- `AuctionProcessor.finalize_with_winner()` marca vencedor/preço final e transfere o estado do lote para `owned`.
- `AuctionProcessor.finalize_concession_without_bids()` e `AuctionProcessor.finalize_concession_with_winner()` fecham concessões sem alterar lote físico.
- O vencedor é registrado por maior lance em `highest_bidder_id`.
- A liquidação ocorre em `AuctionFlowProcessor`, chamado por `GameState.finalize_auction()` manualmente pelo popup central apenas quando `days_remaining <= 0` ou automaticamente quando o prazo vence no avanço diário.
- O painel do lote permite abrir ou consultar leilão; lance, acompanhamento da disputa e finalização ficam no popup central.
- Lances validam caixa, lance mínimo e limite operacional do participante.
- NPCs já podem cobrir lances de forma simples em `GameState.process_npc_auction_bids()` para leilão público, venda privada e concessão quando forem elegíveis.
- A seleção do candidato fica no `NpcDecisionProcessor`; o laço de rodadas e a aplicação via fachada ficam no `NpcAuctionExecutor`, mantendo o `GameState` como orquestrador fino.
- NPCs também já podem iniciar leilão público imperial no ciclo MVP quando escolhem um lote viável, mas abrir o leilão não gera liderança automática.
- O fechamento diário de prazo não chama disputa NPC contra leilão liderado pelo jogador; NPC ainda pode disputar leilões sem lance do jogador ou já liderados por NPC.
- Se o jogador estiver como maior lance no vencimento, o jogador vence. NPC não tem cobertura automática de último instante.
- NPC vendedor não pode dar lance no próprio ativo. NPC comprador avalia caixa, limite, preço, personalidade, nível e qualidade de análise.
- Leilões públicos simples têm prazo fixo de 1 dia e são reduzidos no avanço diário do Núcleo.
- Leilão comum não exige reputação limpa; concessões e leilões institucionais exigem elegibilidade institucional via participante.
- Teste direto do `AuctionProcessor` valida criação, lance mínimo, contagem de leilão liderado e fechamento de estado; teste direto do `AuctionFlowProcessor` valida baixa de caixa, criação de ativo, concessão e transferência privada.
- O `AuctionsPanel` lista leilões ativos, permite abrir concessão MVP e abre o popup central de disputa; lance digitado e finalização não ficam no card lateral.
- O `AuctionDetailDialog` apresenta a ficha de decisão do leilão antes do lance: prazo, lance mínimo, lance atual, próximo lance, líder, preço/avaliação, dados do lote ou concessão e projeção financeira de bruto, custo e líquido.
- O `LotInfoPanel` expõe a mesma ficha quando o lote selecionado está em leilão ativo, evitando que o jogador precise trocar de contexto para avaliar preço, custo e retorno.
- Ainda não há incremento mínimo configurável por tipo nem lógica avançada de rivalidade/parceria nos lances.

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
- Evoluir painel de acompanhamento com histórico de lances, vencedor provável e leilões encerrados.
- Refinar a projeção do popup para considerar consultores, demanda regional, risco e profissional contratado quando esses sistemas estiverem completos.
- Evoluir NPCs com rivalidade, parceria, reputação institucional para concessões, governança, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
