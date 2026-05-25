# Submódulo 2.2 — Perfil dos NPCs

## Responsabilidade

Representar o estado comum dos NPCs como participantes da simulação.

Este submódulo não define personalidade nem estratégia. Personalidades, perfis de decisão, rivalidades, parcerias e falas pertencem ao **Módulo 14 — NPCs, Personalidades e Estratégias**.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` possui `create_npc()`, que cria um NPC com os campos comuns de participante.

O NPC comum pode guardar `personality_id`, mas a interpretação desse valor pertence ao módulo 14.

`GameState.npcs` mantém uma coleção inicial de 12 NPCs vivos para o protótipo.

No fechamento mensal, cada NPC processa sua renda mensal e registra entrada no extrato quando houver valor diferente de zero.

## Integrações

- Deve usar regras comuns semelhantes às do jogador.
- Deve fornecer base de dados para o módulo 14.
- Deve integrar com mapa, terrenos, construções, leilões, reputação, crédito e Gazeta.

## Pendências

- Implementar ações reais dos NPCs no mundo.
- Criar ativos, dívidas, reputação e patrimônio dinâmicos a partir de decisões de NPC.
- Usar as 12 personalidades do módulo 14 para decidir ações econômicas reais.

## Critério de conclusão

O submódulo estará completo quando NPCs puderem possuir estado econômico básico comparável ao jogador.
