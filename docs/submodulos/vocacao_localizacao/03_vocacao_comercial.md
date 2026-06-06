# Submódulo 7.3 — Vocação comercial

Módulo pai: 7 — Vocação Regional e Localização
Referência: Documento mestre seção 10 e módulo oficial 7.

## Objetivo

Adequação para comércio, serviços e fluxo urbano.

## Estado atual

- Parcial funcional.
- Empreendimentos comerciais usam `ideal_vocation`, `recommended_class`, demanda comercial e demanda setorial no `LocationVocationFitProcessor`.
- A vocação dinâmica do Módulo 6 já pesa no score, inclusive quando a região muda para comércio/serviços/logística.
- `AssetRevenueProcessor` aplica fator moderado de localização na receita operacional comercial e no risco do ativo.
- NPCs usam o mesmo score para escolher construção própria e lote em leilão público.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expor motivos comerciais legíveis na UI.
- Integrar consultores, dados de fluxo e análise de mercado como bônus de precisão.
- Ampliar estratégias de NPCs para reagirem a comércio em alta, rivalidade e alianças.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
