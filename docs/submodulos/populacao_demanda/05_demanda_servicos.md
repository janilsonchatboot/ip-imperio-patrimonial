# Submódulo 6.5 — Demanda por serviços

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Demanda operacional gerada por população, turismo e empresas.

## Estado atual

- Parcialmente implementado.
- `service_demand_index` é calculado por bairro pelo `PopulationSystem`.
- A fórmula inicial usa demanda base, população local e UPT comercial ativa.
- `service_sector_demand` separa leituras para comércio local, serviços profissionais, turismo e logística.
- `tourism_demand_index` combina demanda base, fator turístico, UPT turística e população.
- `logistics_demand_index` combina vocação logística/portuária, UPT logística, UPT comercial e fluxo de empregos.
- Pesos e divisores ficam em `data/balance/demand_rules.csv`.
- `AssetRevenueProcessor` já usa a leitura setorial para ajustar receita de ativos comerciais/turísticos quando há resumo regional.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Calibrar subcategorias futuras: oficina, banco, educação, saúde, telecom e profissionais.
- Fazer serviços estratégicos dependerem também de infraestrutura territorial específica.
- Emitir `service_demand_changed` quando houver variação relevante.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
