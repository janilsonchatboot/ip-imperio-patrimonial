# Módulo 24 — Multiplayer Futuro

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 28 e decisão oficial: fora do MVP.

## Responsabilidade

Manter arquitetura preparada para futuro modo multiplayer sem bloquear o MVP single-player.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Arquitetura preparada | `01_arquitetura_preparada.md` |
| 2 | Jogadores humanos futuros | `02_jogadores_humanos_futuros.md` |
| 3 | NPCs seguindo regras semelhantes | `03_npcs_regras_semelhantes.md` |
| 4 | Sincronização futura | `04_sincronizacao_futura.md` |
| 5 | Limites de escopo fora do MVP | `05_limites_fora_mvp.md` |

## Implementação atual

- Não implementado.
- Fora do MVP inicial.
- A regra de participantes/NPCs já ajuda a preparar uma arquitetura mais uniforme.

## Pendências principais

- Evitar acoplamentos que impeçam sincronização futura.
- Separar estado de participante de UI local.
- Registrar decisões que afetem multiplayer futuro.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
