# Submódulo 9.2 — Sazonalidade anual

Módulo pai: 9 — Turismo e Hotelaria
Referência: Documento mestre seção 12.

## Objetivo

Alta e baixa temporada por mês e evento.

## Estado atual

- Parcial funcional.
- Bairros já possuem fator turístico e vocações costeiras/turísticas.
- O módulo de mapa já separa capacidade turística como submódulo territorial.
- `TourismSeasonProcessor` define a curva anual inicial de ocupação turística por mês:
  - alta temporada em janeiro e dezembro;
  - transição forte em fevereiro e novembro;
  - férias de meio de ano em junho e julho;
  - retomada em outubro;
  - baixa temporada nos demais meses.
- `AnnualCycleProcessor` inclui `seasonality` no payload de `year_started`, com meses, ocupação média, meses de alta e meses de baixa.
- A sazonalidade ainda não altera receita mensal de hotéis/pousadas; por enquanto é base de relatório anual e integração futura.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Fazer sazonalidade anual afetar receita turística e ocupação mensal.
- Calcular ocupação hoteleira e demanda reprimida.
- Integrar eventos, transportes, localização e renda de hotéis.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
