# Submódulo 9.6 — Demanda reprimida

Módulo pai: 9 — Turismo e Hotelaria
Referência: Documento mestre seção 12.

## Objetivo

Turistas não atendidos por falta de capacidade.

## Estado atual

- Parcial funcional.
- Bairros já possuem fator turístico, vocações costeiras/turísticas e `tourism_demand_index`.
- A demanda reprimida inicial é calculada por ativo turístico quando a ocupação mensal está em 90% ou mais.
- O índice compara demanda turística regional com a capacidade do ativo, registra `tourism_suppressed_demand_index` no ativo e propaga o valor para o lote.
- O resumo mensal do `GameState` retorna `tourism.suppressed_demand_index` consolidado para jogador e NPCs.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Consolidar capacidade total por bairro, considerando todos os hotéis/pousadas ativos.
- Fazer demanda reprimida gerar oportunidades, notícias da Gazeta e pressão por novos empreendimentos.
- Integrar transportes, eventos e atrativos especiais na demanda reprimida.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
