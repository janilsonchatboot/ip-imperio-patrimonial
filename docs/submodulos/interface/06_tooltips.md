# Submódulo 22.6 — Tooltips

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Explicações contextuais sem poluir a tela.

## Estado atual

- Parcial.
- A UI 22A ainda precisa de tooltips contextuais consistentes para botões, filtros, indicadores, lotes, estados visuais e regras econômicas.
- Tooltips novos devem ser compatíveis com `UIManager`, docks e painéis registrados.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar tooltips para UPT, vocação, demanda, maturidade, risco, reputação, estado legal, leilão, cor de NPC e ações bloqueadas.
- Usar tooltips como base do manual progressivo, evitando telas explicativas pesadas.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
