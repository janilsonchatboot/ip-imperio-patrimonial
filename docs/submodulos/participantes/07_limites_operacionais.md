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

Integrações já conectadas ao backend:

- leilões comuns e vendas privadas via fluxo de leilão;
- concessões via abertura e liquidação de leilão institucional;
- compra de papéis via processador de investimentos;
- empréstimos e financiamentos via fluxo de banco.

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

- Exibir o motivo do bloqueio de forma consistente nas telas finais.
- Criar UI transacional de Banco para solicitar crédito pelo jogador.

## Critério de conclusão

O submódulo estará completo quando operações acima do limite forem bloqueadas com motivo claro.
