# Submódulo 2.7 — Limites Operacionais

## Responsabilidade

Limitar quantidade de operações simultâneas conforme nível, reputação e profissionais.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` calcula limites iniciais de leilões, papéis e concessões por nível.

Os limites já consideram:

- nível;
- bônus de profissionais;
- reputação institucional;
- estado legal.

Também existe `Participant.can_start_operation()`, que retorna se a operação é permitida e o motivo do bloqueio.

## Referência de planejamento

O Documento Mestre define limites iniciais para:

- leilões de compra ativos;
- leilões de venda ativos;
- quantidade de ações/papéis.

Profissionais especializados podem aumentar esses limites.

Fonte estruturada inicial:

- `data/participants/progression_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/participants/progression_rules.json`

## Integrações

- Leilões.
- Investimentos.
- Profissionais.
- Reputação e governança.

## Pendências

- Integrar os bloqueios com ações reais de leilão, investimento, crédito e concessão.
- Exibir o motivo do bloqueio na UI.

## Critério de conclusão

O submódulo estará completo quando operações acima do limite forem bloqueadas com motivo claro.
