# Submódulo 22.7 — Manual progressivo

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Ensino gradual das regras.

## Estado atual

- Parcial.
- A UI 22A já fornece a base de painéis/docks para ajuda contextual, mas o manual progressivo ainda não foi implementado.
- A referência `docs/referencias/comparativo_monopoly_tycoon_ip.md` define que o IP deve ensinar por contexto, filtros, tooltips e painéis claros, não por manual externo pesado.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar ajuda progressiva por contexto: primeiro lote, primeiro leilão, primeira construção, primeira conta, primeiro NPC rival, primeira região degradada e primeira concessão.
- Ligar ajuda a tooltips, Gazeta, notificações e painéis do 22A.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
