# Submódulo 6.1 — População regional

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Moradores por bairro/região e evolução temporal.

## Estado atual

- Parcialmente implementado.
- `GameState.regional_population` guarda um resumo por bairro.
- `GameState.recalculate_regional_population_demand()` percorre os lotes e soma população derivada de construções residenciais ativas.
- O resumo regional é salvo no snapshot em `map.regional_population`.
- O recalculo mensal emite `regional_population_updated`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Calibrar população por tipo/nível de imóvel.
- Integrar crescimento e perda populacional por ciclo.
- Exibir população regional em painel de mapa.
- Fazer degradação, utilidades, reputação e infraestrutura afetarem população.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
