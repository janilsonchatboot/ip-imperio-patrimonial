# Submódulo 2.2 — Perfil dos NPCs

## Responsabilidade

Representar o estado comum dos NPCs como participantes da simulação.

Este submódulo não define personalidade nem estratégia. Personalidades, perfis de decisão, rivalidades, parcerias e falas pertencem ao **Módulo 14 — NPCs, Personalidades e Estratégias**.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` possui `create_npc()`, que cria um NPC com os campos comuns de participante.

O NPC comum pode guardar `personality_id`, mas a interpretação desse valor pertence ao módulo 14.

## Integrações

- Deve usar regras comuns semelhantes às do jogador.
- Deve fornecer base de dados para o módulo 14.
- Deve integrar com mapa, terrenos, construções, leilões, reputação, crédito e Gazeta.

## Pendências

- Migrar NPCs reais para uma coleção persistida.
- Criar caixa, patrimônio, renda, reputação, ativos e dívidas persistidos para NPCs.
- Ligar o estado comum de NPC às 12 personalidades do módulo 14.

## Critério de conclusão

O submódulo estará completo quando NPCs puderem possuir estado econômico básico comparável ao jogador.
