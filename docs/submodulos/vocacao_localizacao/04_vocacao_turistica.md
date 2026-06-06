# Submódulo 7.4 — Vocação turística

Módulo pai: 7 — Vocação Regional e Localização
Referência: Documento mestre seção 10 e módulo oficial 7.

## Objetivo

Adequação para hotéis, praia, eventos e sazonalidade.

## Estado atual

- Parcial funcional.
- Empreendimentos turísticos usam `ideal_vocation`, `recommended_class`, fator turístico e `tourism_demand_index`.
- O score considera `dynamic_regional_vocation`; regiões que evoluem para turismo em expansão favorecem pousadas/hotéis mesmo que a vocação base fosse outra.
- `AssetRevenueProcessor` aplica fator moderado de localização na receita operacional turística e no risco.
- `RealEstateValuationProcessor` aplica fator moderado de localização na valorização do prédio turístico.
- NPCs turísticos usam o mesmo score para decidir onde disputar lote e construir.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Integrar sazonalidade turística com eventos/feriados e Gazeta.
- Expor motivos turísticos legíveis na UI.
- Ampliar reação dos NPCs a notícias de turismo e oportunidades regionais.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
