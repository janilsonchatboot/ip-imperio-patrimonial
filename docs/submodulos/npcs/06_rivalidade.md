---
tipo: submodulo
status: parcial
projeto: IP — Império Patrimonial
modulo: 14
submodulo: 14.6
submodulo_nome: Rivalidade
documento_normativo: true
---

# Submódulo 14.6 — Rivalidade

## Módulo pai

- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/submodulos/npcs/_index|Submódulos — NPCs]]

## Responsabilidade

Definir rivalidades econômicas, narrativas e institucionais entre NPCs e jogador.

## Implementação atual

- `data/npcs/relationship_rules.json` registra base de relações.
- `scripts/npcs/npc_relationship_processor.gd` aplica eventos de relação jogador/NPC, calcula delta, atualiza escala e registra memória curta de eventos.
- `GameState` carrega `data/npcs/relationship_rules.json`, expõe `apply_npc_relationship_event()` e emite `npc_relationship_updated`.
- Fechamento de leilão já atualiza a relação quando jogador e NPC disputam o mesmo leilão e um deles vence.
- A relação ainda não altera automaticamente construção, papéis, hotelaria, concessões ou Gazeta além dos eventos já publicados pelo MVP.

## Regra de escopo

Rivalidade é dinâmica e nasce de conflitos econômicos, sociais e institucionais. Ela não é uma etiqueta fixa de elenco.

Exemplos previstos:

- jogador vencer leilão importante contra um NPC;
- NPC cobrir lance do jogador em ativo estratégico;
- jogador comprar papéis de hotel, empresa ou concessão que um NPC queria controlar;
- NPC comprar papéis de empresa ou hotel ligado ao jogador;
- uma parte prejudicar dividendos ou controle de negócio compartilhado;
- jogador dominar a região principal de atuação do NPC, como praias e hotéis contra o perfil turístico-hoteleiro;
- NPC provocar o jogador na Gazeta após uma vitória relevante.

Rivalidade pode aumentar agressividade e prioridade de disputa, mas não permite trapaça. NPCs continuam respeitando caixa, lance máximo, reputação, dívida, prazo e demais regras-base.

## Memória de eventos

A memória relacional inicial já existe em `relationship_event_memory` dentro do NPC.

Ela registra:

- evento;
- rótulo;
- delta aplicado;
- pontuação antes/depois;
- data;
- contexto do evento, como leilão, lote, tipo e vencedor.

Essa memória ainda não é memória estratégica. Ela registra fatos e estado relacional, mas não muda sozinha a decisão de compra/construção/investimento.

Quando evoluir para memória estratégica, ela deve gerar efeitos temporários ou permanentes na decisão dos NPCs. Exemplos:

- notícia da Gazeta sobre turismo em alta aumenta prioridade de hotéis, restaurantes turísticos e eventos para NPCs arrojados ou turístico-hoteleiros;
- notícia sobre infraestrutura favorece concessionários;
- notícia sobre escândalo legal reduz disposição de NPCs conservadores em formar parceria;
- derrota pública em leilão aumenta chance de provocação ou revanche em perfis agressivos.

Essa memória deve ser consumida por `NpcDecisionProcessor`, mas processada fora dele por uma rotina estática própria, mantendo `GameState` como orquestrador fino.

## Pendências

- Fazer a pontuação relacional influenciar lances, Gazeta, reputação, parcerias e sabotagem legal permitida pelas regras.
- Integrar notícias da Gazeta como gatilhos de memória estratégica.
