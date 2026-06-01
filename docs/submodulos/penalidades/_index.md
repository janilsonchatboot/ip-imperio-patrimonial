# Submódulos — Módulo 16 — Penalidades, Prisão e Gestão Assistida

Este índice organiza a documentação do Módulo 16 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar infrações, reincidência, prisão, restrições de ação, gestão assistida, falência durante restrição e consequências legais.

## Submódulos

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

- Parcial funcional.
- Estado legal e restrições operacionais já afetam o participante em código.
- `Participant.set_legal_state()` define efeitos por estado; `Participant.can_start_operation()` impede ações conforme restrições.
- Governança e banco já alimentam parte das penalidades: atraso recorrente, multa, restrição de crédito e escalada legal.

## Pendências macro

- Criar fluxo completo de infração, aviso, processo, prisão e recurso.
- Criar gestão assistida e risco de falência durante prisão/restrição.
- Implementar leilão forçado, execução e UI dedicada de histórico legal.
