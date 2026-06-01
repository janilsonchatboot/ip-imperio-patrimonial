---
tipo: indice_submodulos
status: vigente
projeto: IP — Império Patrimonial
documento_normativo: true
modulo: 2
modulo_nome: Participantes, Jogador e Progressão
fonte_oficial: ARVORE_DE_MODULOS
---

# Submódulos — Participantes, Jogador e Progressão

Este índice organiza os submódulos do **Módulo 2 — Participantes, Jogador e Progressão**.

## Documentos centrais relacionados

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/submodulos/_index|Índice de Submódulos]]

## Submódulos

| # | Submódulo | Documento | Status |
|---:|---|---|---|
| 2.1 | Perfil do jogador | [[docs/submodulos/participantes/01_perfil_jogador|Perfil do jogador]] | Parcial |
| 2.2 | Perfil dos NPCs | [[docs/submodulos/participantes/02_perfil_npcs|Perfil dos NPCs]] | Parcial |
| 2.3 | Caixa e fluxo financeiro | [[docs/submodulos/participantes/03_caixa_fluxo_financeiro|Caixa e fluxo financeiro]] | Parcial |
| 2.4 | Patrimônio líquido | [[docs/submodulos/participantes/04_patrimonio_liquido|Patrimônio líquido]] | Parcial |
| 2.5 | Renda líquida mensal | [[docs/submodulos/participantes/05_renda_liquida_mensal|Renda líquida mensal]] | Parcial |
| 2.6 | Níveis de progressão | [[docs/submodulos/participantes/06_niveis_progressao|Níveis de progressão]] | Parcial |
| 2.7 | Limites operacionais | [[docs/submodulos/participantes/07_limites_operacionais|Limites operacionais]] | Parcial |
| 2.8 | Estado legal e reputacional | [[docs/submodulos/participantes/08_estado_legal_reputacional|Estado legal e reputacional]] | Parcial |

## Implementação atual

- `GameState.player` é a entidade real do jogador.
- `GameState.npcs` mantém a coleção inicial de NPCs.
- `scripts/participants/participant.gd` concentra regras-base de participante.
- `data/participants/progression_rules.json` registra regras estruturadas de progressão.

## Critério de conclusão

O módulo estará completo quando jogador e NPCs estiverem totalmente persistidos, com caixa, ativos, dívidas, reputação, estado legal, progressão, limites operacionais e integrações reais com leilões, crédito, profissionais, governança e UI.
