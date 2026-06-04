# Submódulo 4.3 — Reforma, expansão e manutenção

Módulo pai: 4 — Terrenos, Imóveis e Construções
Referência: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Objetivo

Melhorias, aumento de capacidade, custos recorrentes e conservação.

## Regras oficiais

- Reforma melhora valor, atratividade, estado visual e risco de degradação.
- Expansão aumenta capacidade, UPT ocupada, custo, receita potencial e complexidade.
- Manutenção evita degradação, abandono, queda de renda e perda de valor.
- Construções maiores exigem mais profissionais, utilidades e gestão.
- Falta de manutenção pode levar a ativo degradado, interditado, abandonado ou levado a leilão.

## Estado atual

- Parcial funcional.
- O protótipo já permite compra de lote, construção e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.
- Reforma inicial implementada em `TerrainProcessor.reform_building_group()` e exposta por `GameState.reform_building_on_lot()`.
- Reforma exige empreendimento concluído, dono correto, caixa suficiente, alvo de maior valor e UPT/lotes compatíveis com o catálogo.
- Quando a reforma exige mais UPT que o lote atual, o processador pode anexar lotes próprios, vazios, próximos e no mesmo bairro, respeitando `allow_lot_annexation`.
- Exemplo ativo: casa simples em lote micro pode evoluir para casa média apenas se o jogador/NPC tiver UPT suficiente, normalmente anexando segundo lote micro ou usando lote pequeno.
- Demolição inicial implementada em `TerrainProcessor.demolish_building_group()` e exposta por `GameState.demolish_building_on_lot()`: remove ativo físico, libera UPT, limpa lote principal e lotes anexados e registra custo de demolição.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Evoluir reforma para escolha manual de lotes anexados e variações por qualidade/empreiteira.
- Criar expansão como operação distinta de reforma quando o ativo mantiver tipo e apenas aumentar capacidade.
- Criar manutenção recorrente no ciclo mensal.
- Criar regras de degradação por falta de manutenção.
- Integrar estados visuais premium/degradado/abandonado.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
