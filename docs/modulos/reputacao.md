# Módulo 19 — Reputação e Relacionamentos Institucionais

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 22.

## Responsabilidade

Controlar reputação institucional, social, empresarial, regional, relação com NPCs, relação com o Império e capital institucional.

## Submódulos oficiais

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
- `Participant` possui reputação `institutional`, `social` e `business`, com ajuste por `adjust_reputation()` e faixa limitada de -100 a 100.
- Reputação institucional abaixo de -40 bloqueia concessões; recuperação institucional em estado legal adequado remove esse bloqueio.
- Reputação empresarial abaixo de -60 bloqueia crédito; recuperação empresarial remove o bloqueio quando o estado legal permite.
- Governança mensal penaliza reputação institucional por contas atrasadas e concede bônus por mês limpo.
- O sistema bancário usa reputação empresarial no score de crédito; concessões e desbloqueios territoriais usam reputação institucional como requisito.
- Dashboard, painel de NPCs e painel de Governança já exibem reputação/estado reputacional de forma operacional.

## Pendências principais

- Criar histórico de variação reputacional por evento.
- Implementar reputação regional como sistema próprio por bairro/região.
- Integrar reputação social, títulos, filantropia, relação com NPCs e relação com o Império.
- Criar UI dedicada de reputação, tendências e causas.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
