---
tipo: submodulo
status: parcial
projeto: IP — Império Patrimonial
modulo: 14
submodulo: 14.1
submodulo_nome: Perfis de NPC
documento_normativo: true
---

# Submódulo 14.1 — Perfis de NPC

## Módulo pai

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/submodulos/npcs/_index|Submódulos — NPCs]]

## Responsabilidade

Definir os perfis operacionais dos NPCs concorrentes.

## Implementação atual

- `GameState.npcs` cria a coleção inicial de NPCs.
- `data/npcs/personalities.json` registra as personalidades estruturadas.
- `scripts/npcs/npc_decision_processor.gd` concentra decisões iniciais de lote, leilão e construção.

## Pendências

- Expandir decisões por perfil além do ciclo patrimonialista MVP.
- Integrar perfis com crédito, reputação, parcerias e falência.

