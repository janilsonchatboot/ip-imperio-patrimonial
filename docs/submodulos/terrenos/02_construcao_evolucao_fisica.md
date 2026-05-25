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
- A construção está centralizada em `GameState.construct_on_lot(lot_id, building_id, participant_id)`.
- A regra valida dono do lote, construção existente, tipo de construção, capacidade UPT e caixa.
- Quando aprovada, a regra desconta caixa, atualiza `building_type`, `building_market_value`, receita/custo/renda mensal e `upt_occupied`, registra o ativo de construção e cria lançamento no extrato financeiro.
- A UI usa `GameState.start_construction_on_lot(lot_id, building_id, participant_id)` para iniciar obra com prazo em dias.
- O lote entra em `under_construction`, reserva UPT e guarda `planned_building_type`, `construction_days_total` e `construction_days_remaining`.
- `GameState.advance_day()` reduz o prazo da obra e conclui a construção ao zerar o contador, emitindo `building_constructed`.
- O painel do lote apenas chama a regra central e atualiza o visual com o estado retornado.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Evoluir obra em andamento com etapas físicas, atraso e custo adicional.
- Criar evolução/reforma/expansão como operações separadas.
- Adicionar capacidade por tipo de ativo.
- Integrar construção com demanda, população, utilidades, notificações e Gazeta.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
