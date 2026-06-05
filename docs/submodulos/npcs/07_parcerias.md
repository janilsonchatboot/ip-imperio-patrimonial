---
tipo: submodulo
status: conceitual
projeto: IP — Império Patrimonial
modulo: 14
submodulo: 14.7
submodulo_nome: Parcerias
documento_normativo: true
---

# Submódulo 14.7 — Parcerias

## Módulo pai

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/submodulos/npcs/_index|Submódulos — NPCs]]

## Responsabilidade

Definir alianças, parcerias econômicas e cooperação entre jogador e NPCs.

## Regra de escopo

Parceria não significa, por padrão, copropriedade automática de ativos.

No estado atual das regras, "parceria" é a relação positiva entre participantes que pode alterar prioridade, tom público, disposição para cooperar e chance futura de propostas comerciais.

"Consórcio" é uma extensão possível de parceria, mas ainda não é regra operacional do MVP. Ele só deve ser implementado depois de existir regra explícita para:

- proposta;
- aceitação;
- participação financeira;
- percentual de controle;
- divisão de lucro/prejuízo;
- direito de saída;
- rompimento;
- reflexo em reputação, Gazeta, leilões e governança.

Até essa regra existir, a IA não deve assumir que jogador e NPC podem comprar automaticamente o mesmo imóvel, hotel, concessão ou lote em copropriedade direta.

## Implementação atual

- `data/npcs/relationship_rules.json` já registra eventos positivos, como investimento em empresa de NPC, investimento de NPC em empresa do jogador e participação conjunta em negócios.
- `scripts/npcs/npc_relationship_processor.gd` já processa eventos positivos quando chamados por `GameState.apply_npc_relationship_event()`.
- Ainda não existe fluxo automático de proposta, aceite, benefício, risco ou rompimento de parceria.

## Casos previstos

Parcerias devem considerar situações como:

- jogador comprar papéis de uma empresa, hotel ou ativo ligado a um NPC;
- NPC comprar papéis de empresa, hotel ou ativo ligado ao jogador;
- jogador e NPC participarem de três ou mais negócios em comum;
- jogador evitar disputar ativo estratégico claramente ligado ao perfil de um NPC;
- projetos filantrópicos, turísticos, empresariais ou institucionais com benefício mútuo.

Esses casos podem aumentar relação, abrir espaço para aliança comercial ou gerar notícia positiva na Gazeta. Eles também podem virar rivalidade se uma parte prejudicar dividendos, controle, reputação ou região estratégica da outra.

## Consórcios

Consórcios ficam marcados como pós-MVP até decisão de produto.

Uso previsto:

- leilões públicos de grande porte;
- concessões;
- infraestrutura essencial;
- projetos turísticos ou hoteleiros de alto custo;
- operações societárias em que papéis e controle sejam relevantes.

Regra provisória: nenhum consórcio deve alterar caixa, propriedade, controle ou renda enquanto não houver processador próprio e testes.

Implementação futura recomendada:

- criar um processador estático `NpcRelationshipProcessor` ou `NpcPartnershipProcessor`;
- armazenar propostas e vínculos como dados de participante ou de negócio;
- expor a decisão pela UI antes de comprometer caixa do jogador;
- publicar formação, conflito e rompimento de parceria na Gazeta.

## Pendências

- Criar regras de proposta, aceitação, benefício, risco e rompimento de parceria.
- Decidir se consórcio usa copropriedade de ativo, participação societária por papéis ou contrato separado.
- Integrar parcerias com investimentos, hotelaria, concessões, Gazeta e reputação.
- Criar gatilhos automáticos para papéis, negócios compartilhados e ações da Gazeta.
