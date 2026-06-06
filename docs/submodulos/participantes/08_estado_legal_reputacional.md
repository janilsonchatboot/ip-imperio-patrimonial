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
- quitação total de contas/multas pendentes com exigências profissionais atendidas regulariza estados `notificado` e `restrito`;
- regularização financeira remove restrições derivadas do estado legal, mas não recupera reputação automaticamente.

Funções relacionadas:

- `Participant.adjust_reputation()`
- `Participant.set_legal_state()`
- `Participant.can_start_operation()`
- `GovernanceProcessor.try_regularize_participant()`
- `GameState.adjust_player_reputation()`
- `GameState.set_player_legal_state()`
- `GameState.can_player_start_operation()`

O backend de Banco respeita `Participant.OPERATION_CREDIT`: participante com crédito bloqueado não recebe contrato de empréstimo/financiamento, não ganha dívida, não registra extrato e não emite evento de crédito aprovado.

## Integrações

- Governança.
- Penalidades.
- Reputação.
- Leilões institucionais.
- Crédito.
- Gazeta.

## Pendências

- Expandir transições automáticas para estados graves (`bloqueado`, `falido`) via acordos/processos.
- Expandir efeitos práticos de reputação social.
- Exibir os motivos de bloqueio em todas as telas finais de ação.
- Integrar reincidência e penalidades.

## Critério de conclusão

O submódulo estará completo quando cada participante tiver estado legal e reputacional capaz de influenciar oportunidades e restrições.
