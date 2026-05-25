# Submódulo 2.6 — Níveis de Progressão

## Responsabilidade

Classificar participantes por estágio econômico e desbloquear novas capacidades.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` calcula o nível por renda mensal.

## Referência de planejamento

O Documento Mestre define níveis por renda líquida mensal:

- R$ 10.000 — Aprendiz / Microempresário Autônomo
- R$ 100.000 — Bronze / Pequeno Empresário
- R$ 500.000 — Prata / Empresário Nível 2
- R$ 1.000.000 — Ouro / Empresário Nível 3 / Gestor Organizado

## Integrações

- Deve afetar crédito, leilões, investimentos, profissionais e pressão regulatória.

## Pendências

- Definir tabela de níveis em dados externos.
- Incorporar patrimônio na progressão.
- Criar efeitos de desbloqueio.

## Critério de conclusão

O submódulo estará completo quando o nível for calculado automaticamente e usado por outros sistemas.
