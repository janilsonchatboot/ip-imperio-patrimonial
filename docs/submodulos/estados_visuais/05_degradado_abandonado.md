# Submódulo 5.5 — Ativo degradado/abandonado

Módulo pai: 5 — Estados Visuais dos Ativos
Referência: Documento mestre seção 8.5 e módulo oficial 5.

## Objetivo

Visual de baixa manutenção, risco ou perda operacional.

## Estado atual

- Parcial.
- O estado `degradado_abandonado` já está reservado em `visual_state` e possui cor procedural inicial no `Lot.gd`.
- Ainda não há regra econômica de manutenção, degradação ou abandono.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar degradação por falta de manutenção, baixa demanda, vacância, dívida, utilidades, prisão/restrição ou queda regional.
- Integrar degradação com renda, valor, risco, Gazeta, notificações e leilão forçado.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
