# Submódulo 22.5 — Relatórios

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Extratos e análise de portfólio.

## Estado atual

- Parcial.
- A UI 22A já possui base para painéis de carteira, extrato e contexto, mas relatórios formais ainda não existem.
- Relatórios devem abrir por `UIManager`/`PanelRegistry` e respeitar os docks/painéis do 22A.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar relatórios de carteira, fluxo financeiro, obrigações, leilões, imóveis, negócios, NPCs e regiões.
- Integrar relatórios a filtros por período, participante, região, tipo de ativo e risco.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
