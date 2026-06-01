# Submódulo 4.2 — Construção e evolução física

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Construção inicial, etapas de obra e evolução física do ativo.

## Regras oficiais

Cada construção deve possuir:

- tipo;
- nível;
- custo de construção;
- tempo de construção;
- UPT ocupada;
- capacidade;
- consumo de utilidades;
- custo de manutenção;
- receita potencial;
- dependência de população, turismo, logística ou infraestrutura;
- impacto regional;
- estado visual.

Construções residenciais atraem população; população cria demanda; demanda sustenta comércio e serviços; infraestrutura melhora a região; regiões amadurecidas liberam negócios maiores.

## Estado atual

- Parcial.
- A regra de construção instantânea foi extraída para `TerrainProcessor.construct_on_lot()`.
- `GameState.construct_on_lot(lot_id, building_id, participant_id)` permanece como fachada para aplicar mapa/participante, emitir evento e recalcular população/demanda/receitas.
- A regra valida dono do lote, construção existente, tipo de construção, capacidade UPT e caixa.
- A capacidade UPT considera grupo de lotes quando o catálogo permite anexação: se a construção não couber no lote selecionado, `TerrainProcessor.start_construction_on_lot_group()` pode anexar lotes próprios, vazios, próximos e no mesmo bairro até alcançar a UPT exigida.
- Construções sem `allow_lot_annexation` exigem que o lote selecionado atenda `min_lot_type`; nesse caso, somar lotes micro não substitui um lote pequeno/médio.
- Quando aprovada, a regra desconta caixa, atualiza `building_type`, `building_market_value`, receita/custo/renda mensal e `upt_occupied`, registra o ativo de construção e cria lançamento no extrato financeiro.
- A UI usa `GameState.start_construction_on_lot(lot_id, building_id, participant_id)` para iniciar obra com prazo em dias; a regra interna fica em `TerrainProcessor.start_construction_on_lot()`.
- O lote entra em `under_construction`, reserva UPT e guarda `planned_building_type`, `construction_days_total` e `construction_days_remaining`.
- Em obra com anexação, o lote principal guarda `linked_lot_ids`, `combined_upt_capacity` e `building_upt_occupied`; os lotes secundários ficam com `reserved_by_lot_id` e `visual_state = area_anexada`.
- O prazo normal da obra vem de `property_types.csv` pelo campo `construction_days`. Quando ausente, o fallback técnico permanece `upt_cost * 7`.
- Aceleração de obra está ativa: `GameState.fast_track_construction_on_lot(lot_id, participant_id)` usa `TerrainProcessor.fast_track_construction()` e `ConstructionProcessor.get_fast_track_quote()` para cobrar custo extra, reduzir o prazo restante e registrar transação no extrato.
- O custo de aceleração usa `building_cost * (fast_track_cost_multiplier - 1)`, a redução usa `ceil(construction_days_remaining * fast_track_day_factor)` e o limite de usos vem de `max_construction_crews`.
- A régua ativa usa prazo de jogo mais realista: construção simples parte de cerca de 60 dias, casas comuns ficam entre 75 e 120 dias, ativos médios ficam em torno de 150 a 240 dias e hotel pequeno chega a 360 dias. Avançar o calendário continua reduzindo um dia por clique; acelerar antes do prazo normal exige pagamento.
- `ConstructionProcessor` reduz o prazo da obra no avanço diário e conclui a construção ao zerar o contador; `GameState.advance_day()` aplica o resultado e emite `building_constructed`.
- `ConstructionProcessor.create_building_asset()` é a API pública para criar `BuildingAsset`; chamadas externas não dependem mais do método interno `_create_building_asset()`.
- O painel do lote apenas chama a regra central e atualiza o visual com o estado retornado; quando há obra em andamento, exibe a ação `Acelerar obra` com custo e dias reduzidos.
- NPCs também usam a mesma regra: não avançam calendário, mas podem decidir pagar aceleração conforme caixa, perfil e pressão de prazo.
- Os dados de custo, valor, renda, custo mensal, UPT, lote mínimo, vocação, classe recomendada, capacidades, consumo, profissional e regime operacional vêm de data/balance/property_types.csv e do espelho Godot.
- `test_balance_data.gd` cobre construção pelo `GameState`, transição direta de início de obra no `TerrainProcessor`, anexação de lotes próprios para construção maior, aceleração paga e planejamento de aceleração por NPC.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Evoluir obra em andamento com etapas físicas, atraso e custo adicional.
- Criar evolução/reforma/expansão como operações separadas.
- Criar escolha manual de quais lotes anexar; hoje a escolha é automática por proximidade e preço.
- Adicionar capacidade por tipo de ativo.
- Integrar construção com demanda, população, utilidades, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
