# Submódulo 9.1 — Hotéis e pousadas

Módulo pai: 9 — Turismo e Hotelaria
Referência: Documento mestre seção 12.

## Objetivo

Tipos de hospedagem, custo, capacidade e operação.

## Estado atual

- Parcial funcional.
- `pousada_simples` e `hotel_pequeno` existem em `property_types.csv` como categoria `tourism`, regime `seasonal_tourism` e capacidade turística própria.
- Bairros já possuem fator turístico, vocações costeiras/turísticas e demanda turística regional.
- O módulo de mapa já separa capacidade turística como submódulo territorial.
- A renda mensal desses ativos é recalculada por demanda/localização e depois ajustada pela ocupação sazonal do mês.
- O ativo e o lote registram temporada, ocupação, multiplicador sazonal e demanda reprimida inicial.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Adicionar mais categorias de hospedagem com quartos/diária/capacidade explícitos.
- Integrar eventos, transportes, localização especial e atrativos ao score hoteleiro.
- Criar UI dedicada para ocupação e desempenho hoteleiro.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
