# Submódulos — Módulo 19 — Reputação e Relacionamentos Institucionais

Este índice organiza a documentação do Módulo 19 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar reputação institucional, social, empresarial, regional, relação com NPCs, relação com o Império e capital institucional.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Reputação institucional | `01_reputacao_institucional.md` |
| 2 | Reputação social | `02_reputacao_social.md` |
| 3 | Reputação empresarial | `03_reputacao_empresarial.md` |
| 4 | Reputação regional | `04_reputacao_regional.md` |
| 5 | Relação com NPCs | `05_relacao_npcs.md` |
| 6 | Relação com o Império | `06_relacao_imperio.md` |
| 7 | Capital institucional | `07_capital_institucional.md` |

## Implementação atual

- Parcial funcional.
- Participantes possuem reputação `institutional`, `social` e `business`, ajustada por `Participant.adjust_reputation()` na faixa -100 a 100.
- Reputação institucional afeta concessões, requisitos territoriais e governança; reputação empresarial afeta crédito e score bancário.
- Dashboard, painel de NPCs e painel de Governança já exibem esses sinais.
- Reputação regional ainda não é sistema ativo separado.

## Pendências macro

- Criar histórico de ganhos/perdas por evento.
- Implementar reputação social, regional e relação com NPCs/Império em regras próprias.
- Criar UI dedicada de reputação, tendências e causas.
