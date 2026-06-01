# Submódulo 22.8 — Áudio, SFX e ambientação

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Som e clima do jogo.

## Estado atual

- Parcial.
- A interface 22A está funcional em estrutura, mas áudio, SFX e ambientação ainda não foram integrados.
- Qualquer feedback sonoro deve respeitar eventos do `EventBus`, notificações, Gazeta e ações abertas pelo `UIManager`.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar sinais sonoros discretos para avanço de dia, conta vencida, leilão, lance, construção concluída, multa, notícia da Gazeta e alerta crítico.
- Definir volume, categorias e opção de silenciar sem afetar feedback visual.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
