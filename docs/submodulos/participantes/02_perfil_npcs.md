# Submódulo 2.2 — Perfil dos NPCs

## Responsabilidade

Representar o estado comum dos NPCs como participantes da simulação.

Este submódulo não define personalidade nem estratégia. Personalidades, perfis de decisão, rivalidades, parcerias e falas pertencem ao **Módulo 14 — NPCs, Personalidades e Estratégias**.

## Implementação atual

Parcial.

`scripts/participants/participant.gd` possui `create_npc()`, que cria um NPC com os campos comuns de participante.

O NPC comum pode guardar `personality_id`, mas a interpretação desse valor pertence ao módulo 14.

`data/npcs/initial_npcs.json` mantém o catálogo planejado com 12 NPCs. `GameState.npcs` mantém apenas os NPCs ativos em runtime.

Progressão atual de ativação:

- Aprendiz: 3 NPCs ativos;
- Bronze: 6 NPCs ativos;
- Prata: 9 NPCs ativos;
- Ouro ou superior: 12 NPCs ativos.

No fechamento mensal, cada NPC processa sua renda mensal e registra entrada no extrato quando houver valor diferente de zero.

O primeiro NPC do ciclo MVP é `npc_001`, Antônio Valença, com personalidade `imobiliario_patrimonialista`, caixa inicial de R$ 250.000 e comportamento simples conectado ao Módulo 14.

`NpcDecisionProcessor.plan_simple_monthly_actions()` planeja ações econômicas iniciais dos NPCs no fechamento mensal sem alterar estado. `NpcActionExecutor.execute_simple_monthly_action_plans()` aplica os planos via fachada pública do `GameState`, e `GameState.process_npc_simple_actions()` coordena o fluxo e emite o evento final:

- se possuir lote privado vazio, escolhe uma construção compatível e inicia obra;
- se não possuir lote pronto para obra, avalia lotes públicos disponíveis por score;
- abre leilão público imperial para o lote escolhido;
- dá lance inicial pelo mínimo real do leilão, respeitando caixa, limite operacional e teto de lance da personalidade.
- se vencer a disputa, passa a ser dono do lote e pode construir no ciclo seguinte;
- quando a obra fica pronta, recebe renda mensal pelo ativo e atualiza patrimônio.

Essa rotina ainda é de MVP. Ela usa a estrutura comum de participante, leilão, lote, construção, ativos, extrato e patrimônio, mas não substitui a IA avançada do Módulo 14. O ciclo de seis meses com NPC já possui cobertura em teste GUT.

## Integrações

- Deve usar regras comuns semelhantes às do jogador.
- Deve fornecer base de dados para o módulo 14.
- Deve integrar com mapa, terrenos, construções, leilões, reputação, crédito e Gazeta.

## Pendências

- Expandir ações reais dos NPCs além do ciclo inicial de lote, leilão e construção.
- Criar dívidas, reputação e patrimônio dinâmicos a partir de decisões mais variadas de NPC.
- Usar as 12 personalidades do módulo 14 para decisões econômicas mais completas.
- Adicionar crédito, falência, venda de ativos, leilões privados, papéis, turismo, concessões e governança.

## Critério de conclusão

O submódulo estará completo quando NPCs puderem possuir estado econômico básico comparável ao jogador.
