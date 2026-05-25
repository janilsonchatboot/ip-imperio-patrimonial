# Módulo: Participantes, Jogador e Progressão

Responsabilidades:

- Dados do jogador e NPCs: caixa, renda, patrimônio, reputação e títulos.
- Limites operacionais por nível e submódulos de progressão.
- Integração com contratação de profissionais.

## Submódulos oficiais

| # | Submódulo | Status | Documentação |
|---:|---|---|---|
| 1 | Perfil do jogador | Parcial | [Abrir](../submodulos/participantes/01_perfil_jogador.md) |
| 2 | Perfil dos NPCs | Não implementado | [Abrir](../submodulos/participantes/02_perfil_npcs.md) |
| 3 | Caixa e fluxo financeiro | Parcial | [Abrir](../submodulos/participantes/03_caixa_fluxo_financeiro.md) |
| 4 | Patrimônio líquido | Parcial | [Abrir](../submodulos/participantes/04_patrimonio_liquido.md) |
| 5 | Renda líquida mensal | Parcial | [Abrir](../submodulos/participantes/05_renda_liquida_mensal.md) |
| 6 | Níveis de progressão | Parcial | [Abrir](../submodulos/participantes/06_niveis_progressao.md) |
| 7 | Limites operacionais | Parcial | [Abrir](../submodulos/participantes/07_limites_operacionais.md) |
| 8 | Estado legal e reputacional | Não implementado | [Abrir](../submodulos/participantes/08_estado_legal_reputacional.md) |

## Implementação atual

- `scripts/participants/participant.gd` define a entidade-base de participante e regras iniciais de progressão/limites.
- O jogador ainda está representado por campos diretos em `GameState`, com snapshot compatível via `get_player_participant_snapshot()`.
- Caixa, patrimônio e renda mensal já aparecem no HUD.
- NPCs reais, reputação, profissionais e estado legal ainda não existem como sistemas próprios.

## Pendências

- Migrar o estado principal do jogador para a entidade de participante.
- Reusar a mesma base para NPCs.
- Persistir dados completos de participante.
