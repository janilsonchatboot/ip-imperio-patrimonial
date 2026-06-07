# Submódulo 9.3 — Ocupação turística

Módulo pai: 9 — Turismo e Hotelaria
Referência: Documento mestre seção 12.

## Objetivo

Taxa de quartos ocupados e demanda atendida.

## Estado atual

- Parcial funcional.
- Bairros já possuem fator turístico, vocações costeiras/turísticas e `tourism_demand_index` calculado no retrato regional.
- `TourismSeasonProcessor.get_month_profile(month)` define a ocupação turística mensal.
- `TourismSeasonProcessor.apply_monthly_tourism_seasonality()` aplica essa ocupação em ativos turísticos do jogador e dos NPCs.
- Cada ativo afetado recebe `tourism_season`, `tourism_occupancy_factor`, `tourism_revenue_factor` e `pre_tourism_monthly_income`.
- O lote vinculado recebe os mesmos indicadores principais para leitura por UI/mapa.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar UI dedicada de ocupação hoteleira por bairro/ativo.
- Diferenciar diária, quartos e capacidade real por categoria de hotel/pousada.
- Integrar eventos, transportes, localização especial e renda de hotéis.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
