# Submódulo 6.3 — Ocupação

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Taxa de ocupação residencial/comercial/turística.

## Estado atual

- Parcialmente implementado.
- A ocupação residencial é calculada em `GameState.recalculate_regional_population_demand()`.
- A fórmula usa demanda regional, classe de localização e fator por estado visual.
- Os fatores por estado visual ficam em `data/balance/occupancy_rules.csv`.
- O limite inicial de ocupação máxima vem de `data/balance/population_rules.csv`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Separar ocupação residencial, comercial e turística.
- Processar crescimento mensal gradual em vez de ocupação instantânea.
- Fazer manutenção, utilidades e reputação regional afetarem ocupação.
- Emitir eventos específicos `residential_occupancy_changed` quando houver variação relevante.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
