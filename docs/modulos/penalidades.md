# Módulo 16 — Penalidades, Prisão e Gestão Assistida

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 19.

## Responsabilidade

Controlar infrações, reincidência, prisão, restrições de ação, gestão assistida, falência durante restrição e consequências legais.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Infrações | `01_infracoes.md` |
| 2 | Reincidência | `02_reincidencia.md` |
| 3 | Prisão | `03_prisao.md` |
| 4 | Restrições de ação | `04_restricoes_acao.md` |
| 5 | Gestão assistida | `05_gestao_assistida.md` |
| 6 | Falência durante restrição | `06_falencia_durante_restricao.md` |
| 7 | Consequências legais | `07_consequencias_legais.md` |

## Implementação atual

- Não implementado como sistema ativo.
- Estado legal e restrições já existem como campos de participante, mas sem motor de penalidades.

## Pendências principais

- Criar fluxo de infração, aviso, multa, processo e prisão.
- Bloquear ações conforme restrições.
- Criar gestão assistida e risco de falência durante prisão.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
