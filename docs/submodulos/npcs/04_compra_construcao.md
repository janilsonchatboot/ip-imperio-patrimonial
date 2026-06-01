---
tipo: submodulo
status: parcial_funcional
projeto: IP — Império Patrimonial
modulo: 14
submodulo: 14.4
submodulo_nome: Compra e Construção
documento_normativo: true
---

# Submódulo 14.4 — Compra e Construção

## Módulo pai

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/submodulos/npcs/_index|Submódulos — NPCs]]

## Responsabilidade

Permitir que NPCs escolham lotes, comprem ou arrematem terrenos e construam ativos conforme caixa, perfil e regras do mapa.

## Implementação atual

- `scripts/npcs/npc_decision_processor.gd` calcula planos de lote e construção.
- O ciclo MVP valida NPC patrimonialista escolhendo lote, vencendo leilão, construindo e recebendo renda.

## Pendências

- Expandir compra direta, construção por todos os perfis e decisões com crédito.

