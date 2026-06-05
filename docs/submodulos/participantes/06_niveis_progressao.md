# Submódulo 2.6 — Níveis de Progressão

## Responsabilidade

Classificar participantes por estágio econômico e desbloquear novas capacidades.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` calcula o nível por renda mensal.

A tabela estruturada inicial fica em:

- `data/participants/progression_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/participants/progression_rules.json`

## Referência de planejamento

O Documento Mestre define níveis por renda líquida mensal:

- R$ 10.000 — Aprendiz / Microempresário Autônomo
- R$ 100.000 — Bronze / Pequeno Empresário
- R$ 500.000 — Prata / Empresário Nível 2
- R$ 1.000.000 — Ouro / Empresário Nível 3 / Gestor Organizado

Escala numérica vigente:

- Aprendiz: nível 1
- Bronze: nível 2
- Prata: nível 3
- Ouro: nível 5

O nível 4 permanece reservado para progressão intermediária/futura, sem liberar contadores avançados antes do estágio Ouro.

## Integrações

- Deve afetar crédito, leilões, investimentos, profissionais e pressão regulatória.

## Pendências

- Incorporar patrimônio na progressão.
- Expandir efeitos de desbloqueio por nível em outros módulos.

## Critério de conclusão

O submódulo estará completo quando o nível for calculado automaticamente e usado por outros sistemas.
