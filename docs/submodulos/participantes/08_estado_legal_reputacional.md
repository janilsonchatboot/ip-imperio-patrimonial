# Submódulo 2.8 — Estado Legal e Reputacional

## Responsabilidade

Registrar situação legal, reputacional e institucional dos participantes.

## Implementação atual

Parcial.

Cada participante possui:

- `reputation.institutional`
- `reputation.social`
- `reputation.business`
- `legal_state`
- `restrictions`

Já existem efeitos iniciais:

- reputação institucional muito baixa bloqueia concessões;
- reputação institucional muito baixa reduz limite de leilões;
- reputação empresarial muito baixa bloqueia crédito;
- estado `notificado` bloqueia concessões;
- estado `restrito` bloqueia concessões e crédito;
- estados `bloqueado` e `falido` bloqueiam leilões, concessões, crédito e investimentos.

Funções relacionadas:

- `Participant.adjust_reputation()`
- `Participant.set_legal_state()`
- `Participant.can_start_operation()`
- `GameState.adjust_player_reputation()`
- `GameState.set_player_legal_state()`
- `GameState.can_player_start_operation()`

## Integrações

- Governança.
- Penalidades.
- Reputação.
- Leilões institucionais.
- Crédito.
- Gazeta.

## Pendências

- Criar transições automáticas entre estados legais.
- Expandir efeitos práticos de reputação social.
- Integrar bloqueios com concessões e leilões especiais reais.
- Integrar reincidência e penalidades.

## Critério de conclusão

O submódulo estará completo quando cada participante tiver estado legal e reputacional capaz de influenciar oportunidades e restrições.
