---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 14
submodulo: 14.5
submodulo_nome: Disputa de Leilões
documento_normativo: true
---

# Submódulo 14.5 — Disputa de Leilões

## Módulo pai

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/submodulos/npcs/_index|Submódulos — NPCs]]

## Responsabilidade

Controlar como NPCs entram em leilões, calculam teto de lance e reagem a oportunidades.

## Implementação atual

- NPCs já participam de leilão público simples.
- O teto considera caixa, personalidade, classe e vocação do lote.
- A escolha do NPC que cobre o lance fica em `NpcDecisionProcessor.select_auction_bid_candidate()`.
- `GameState` apenas executa o lance escolhido, atualiza o estado e emite evento.

## Pendências

- Implementar disputa privada, leilão forçado, concessões, rivalidade e consultores.
