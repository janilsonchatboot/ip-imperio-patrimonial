# Submódulo 24.3 — NPCs seguindo regras semelhantes

Módulo pai: 24 — Multiplayer Futuro
Referência: Documento mestre seção 28 e decisão oficial: fora do MVP.

## Objetivo

Base comum entre jogador, NPCs e possíveis jogadores humanos.

## Estado atual

- Não implementado.
- Fora do MVP inicial.
- A regra de participantes/NPCs já ajuda a preparar uma arquitetura mais uniforme.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Evitar acoplamentos que impeçam sincronização futura.
- Separar estado de participante de UI local.
- Registrar decisões que afetem multiplayer futuro.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
