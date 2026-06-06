# Submódulo 7.5 — Vocação logística

Módulo pai: 7 — Vocação Regional e Localização
Referência: Documento mestre seção 10 e módulo oficial 7.

## Objetivo

Adequação para porto, armazéns, transporte e distribuição.

## Estado atual

- Parcial funcional.
- O retrato regional do Módulo 6 calcula `logistics_demand_index` e pode alterar a vocação dinâmica para logística.
- `LocationVocationFitProcessor` lê `ideal_vocation` logística, demanda logística e fatores de acesso do lote quando disponíveis.
- O score já pode favorecer ou penalizar empreendimentos com vocação logística nas mesmas regras de compatibilidade usadas por UI, valorização, risco e NPCs.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Ampliar o catálogo de empreendimentos logísticos.
- Conectar infraestrutura viária/porto/corredores com recomendações mais explícitas.
- Integrar dados de mercado e consultores de logística.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
