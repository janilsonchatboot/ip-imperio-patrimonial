# Submódulo 22.4 — Gráficos econômicos

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Séries de renda, patrimônio, dívida e mercado.

## Estado atual

- Parcial.
- A UI 22A já fornece base para abrir painéis de informação por dock, mas ainda não há gráficos econômicos dedicados.
- Gráficos devem ser abertos por `UIManager`/`PanelRegistry`, não por fluxo legado de `MainHUD`/`PanelManager`.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar gráficos de caixa, renda, patrimônio, dívida, demanda regional, ocupação, maturidade dos ativos e comparação com NPCs.
- Permitir leitura por região, lote/ativo, carteira e concorrência.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
