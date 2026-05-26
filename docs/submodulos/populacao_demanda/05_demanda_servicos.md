# Submódulo 6.5 — Demanda por serviços

Módulo pai: 6 — População, Demanda e Crescimento Urbano
Referência: Documento mestre seção 9.

## Objetivo

Demanda operacional gerada por população, turismo e empresas.

## Estado atual

- Parcialmente implementado.
- `service_demand_index` é calculado por bairro no `GameState`.
- A fórmula inicial usa demanda base, população local e UPT comercial ativa.
- Pesos e divisores ficam em `data/balance/demand_rules.csv`.
- O índice ainda é informativo e não recalcula receita de serviços automaticamente.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Separar serviços por categoria: oficina, banco, educação, saúde, telecom e profissionais.
- Fazer serviços comuns dependerem de população e fluxo.
- Fazer serviços estratégicos dependerem também de empresas, turismo, logística e infraestrutura.
- Emitir `service_demand_changed` quando houver variação relevante.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
