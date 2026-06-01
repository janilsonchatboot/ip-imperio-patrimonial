# Submódulo 16.7 — Consequências legais

Módulo pai: 16 — Penalidades, Prisão e Gestão Assistida
Referência: Documento mestre seção 19.

## Objetivo

Efeitos em reputação, crédito, concessões e títulos.

## Estado atual

- Parcial funcional.
- Consequências legais iniciais já afetam reputação institucional, crédito, concessões, leilões e investimentos por meio de estado legal e restrições.
- `GovernanceProcessor` pode escalar `regular -> notificado -> restrito -> bloqueado`; `Participant.set_legal_state()` aplica os bloqueios correspondentes.
- Prisão, gestão assistida e consequências judiciais profundas ainda não existem.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar prisão, gestão assistida, intervenção e falência durante restrição.
- Criar recuperação legal, acordos e cumprimento de sentença.
- Integrar consequências legais com Gazeta, leilão forçado e reputação social.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
