# Submódulo 22.2 — Menus

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Navegação principal e telas de sistema.

## Estado atual

- Parcial.
- A navegação principal deve seguir a arquitetura 22A com `UIManager`, docks e painéis registrados no `PanelRegistry`.
- Menus legados ligados a `MainHUD`/`PanelManager` não devem orientar novas telas.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Organizar menus e atalhos para cidade, região, lote/ativo, carteira, concorrência, leilões, Gazeta e configurações.
- Integrar filtros de mapa e troca de visões sem sobrepor a tela inteira.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
