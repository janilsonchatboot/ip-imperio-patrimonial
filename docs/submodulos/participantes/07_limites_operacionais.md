# Submódulo 2.7 — Limites Operacionais

## Responsabilidade

Limitar quantidade de operações simultâneas conforme nível, reputação e profissionais.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` calcula limites iniciais de leilões e ações por nível.

## Referência de planejamento

O Documento Mestre define limites iniciais para:

- leilões de compra ativos;
- leilões de venda ativos;
- quantidade de ações/papéis.

Profissionais especializados podem aumentar esses limites.

## Integrações

- Leilões.
- Investimentos.
- Profissionais.
- Reputação e governança.

## Pendências

- Criar cálculo de limite por participante.
- Integrar com ações de UI e regras de bloqueio.

## Critério de conclusão

O submódulo estará completo quando operações acima do limite forem bloqueadas com motivo claro.
