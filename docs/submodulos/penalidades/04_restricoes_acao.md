# Submódulo 16.4 — Restrições de ação

Módulo pai: 16 — Penalidades, Prisão e Gestão Assistida
Referência: Documento mestre seção 19.

## Objetivo

Bloqueios operacionais temporários.

## Estado atual

- Parcial funcional.
- `Participant.can_start_operation()` bloqueia ações quando há restrições como `auctions_blocked`, `concessions_blocked`, `credit_blocked` e `investments_blocked`.
- Estados legais aplicam restrições: `notificado` limita concessões; `restrito` limita concessões e crédito; `bloqueado`/`falido` bloqueiam leilões, concessões, crédito e investimentos.
- As restrições já são consumidas por fluxos como crédito, concessões e validações operacionais.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Expandir bloqueios para todas as telas e ações futuras.
- Criar prazos, expiração, recurso e regularização de restrições.
- Criar comunicação visual dedicada para explicar cada bloqueio ao jogador.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
