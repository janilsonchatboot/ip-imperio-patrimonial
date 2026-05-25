# Regras — Leilões

Módulos relacionados: 4, 13, 14, 15, 19, 20 e 21.

## Regras centrais

- Terrenos públicos pertencem ao Império.
- Terrenos públicos devem entrar por leilão público.
- Ativos privados podem ser negociados diretamente ou por disputa privada.
- Leilões comuns não exigem reputação limpa.
- Leilões institucionais, concessões e serviços essenciais exigem reputação limpa.
- Área bloqueada não libera terrenos para leilão.
- Ao desbloquear área, o Império anuncia poucos terrenos, idealmente 3.
- Os primeiros terrenos anunciados devem ser piores ou menos estratégicos.
- Terrenos melhores podem exigir manifestação de interesse, reputação, título ou oportunidade especial.

## Tipos de leilão

- Leilão público imperial.
- Leilão privado.
- Leilão forçado/execução.
- Leilão institucional.
- Leilão filantrópico/social.

## Limites operacionais

| Nível | Compra | Venda |
|---|---:|---:|
| Aprendiz / Microempresário | 1 | 1 |
| Bronze / Pequeno Empresário | 2 | 2 |
| Prata ou superior | 3 | 3 |
| Profissional especializado nível extra 1 | 4 | 4 |
| Profissional especializado nível extra 2 | 5 | 5 |

## Regras de preço

- Leilão forçado começa em cerca de 50% do valor real.
- Disputa pode elevar o preço ao valor justo ou acima dele.
- Consultores podem indicar boas oportunidades de leilão.
- NPCs podem cobrir propostas do jogador conforme personalidade, eficiência e rivalidade.

## Situação atual no código

O protótipo ainda permite compra direta de lote pelo painel. Isso é simplificação temporária do MVP.

Já existe base de leilão público simples em `GameState`:

- `start_public_land_auction(lot_id, requested_by)`;
- `place_auction_bid(auction_id, participant_id, amount)`;
- `finalize_auction(auction_id)`.

O painel do lote já possui controles básicos para abrir leilão, dar lance mínimo e finalizar manualmente. Ainda falta painel dedicado, NPCs, prazos, notificações e Gazeta.
