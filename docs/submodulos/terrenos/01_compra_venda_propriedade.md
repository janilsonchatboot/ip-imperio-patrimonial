# Submódulo 4.1 — Compra, venda e propriedade

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Aquisição, titularidade, transferência e restrições de posse.

## Regras oficiais

- Todo terreno inicial pertence ao Império.
- Terreno público pode ser adquirido por compra direta pelo valor cheio ou por leilão público imperial.
- Compra direta garante o lote sem disputa, pagando o valor cheio calculado para o terreno.
- Leilão público imperial começa com lance inicial menor que o valor cheio, mas expõe o jogador à disputa com NPCs.
- Depois da primeira venda, o terreno vira propriedade privada.
- Ativo privado pode ser comprado diretamente pelo preço cheio pedido.
- Oferta abaixo do preço pedido pode abrir disputa privada.
- Compra e venda devem respeitar caixa, propriedade, restrições legais e regras de leilão/negociação.

## Estado atual

- Parcial.
- A regra de compra de lote foi extraída para `TerrainProcessor.purchase_lot()`.
- `GameState.purchase_lot(lot_id, participant_id)` permanece como fachada para compra direta pelo valor cheio e para liquidações que precisam transferir o lote sem reimplementar a regra de propriedade.
- A regra valida existência do lote, disponibilidade, participante, preço e caixa.
- Quando aprovada, a regra desconta caixa, muda `status` para `owned`, define `owner_id`, registra o ativo de terreno em `Participant.assets` e cria lançamento no extrato financeiro.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.
- `TerrainProcessor.create_land_asset()` cria o ativo de terreno usado por compra direta e liquidação de leilão.
- `test_balance_data.gd` cobre a compra pelo `GameState` e uma transição direta no `TerrainProcessor`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar venda de terreno e transferência entre participantes.
- Integrar compra de NPCs usando a mesma função.
- Integrar negociação privada e oferta abaixo do preço pedido.
- Integrar notificações e Gazeta para compras relevantes.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
