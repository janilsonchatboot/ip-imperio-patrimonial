# Regras — NPCs

Módulos relacionados: 2, 4, 13, 14, 19 e 20.

## Regra central

NPCs e jogador seguem as mesmas regras-base. NPCs não recebem dinheiro mágico, não ignoram caixa, limites, reputação, dívida, impostos, profissionais, penalidades ou falência.

Personalidade altera decisão, prioridade, timing e risco, mas não quebra regras.

## Personalidades iniciais

As 12 personalidades oficiais estão documentadas em `docs/submodulos/npcs/personalidades/`:

- patrimonialista / imobiliário;
- investidor;
- filantropo;
- empresarial;
- institucional;
- agressivo em leilões;
- conservador;
- especulador;
- gestor organizado;
- problemático / arriscado legalmente;
- turístico-hoteleiro;
- concessionário / infraestrutura.

## Comportamento

- Todos competem em várias áreas, mas têm especialidade.
- No MVP atual, o NPC patrimonialista já executa um ciclo simples de lote, leilão, construção, renda e patrimônio.
- NPC que quebra financeiramente sai do jogo.
- Novo NPC entra depois com novo nome e personalidade aleatória.
- NPCs podem provocar o jogador na Gazeta.
- NPCs podem virar parceiros comerciais ou sociais.
- Rivalidade e parceria não são fixas.

## Rivalidade, parceria e consórcios

Rivalidade e parceria são regras de relacionamento dinâmico. Elas devem nascer de eventos do jogo, não de uma marca fixa aplicada para sempre.

Eventos que devem influenciar relação incluem:

- disputar e vencer leilões relevantes;
- comprar papéis, controle ou participação de empresa/hotel desejado por outro participante;
- participar em negócios compartilhados;
- prejudicar dividendos, controle ou reputação de negócio compartilhado;
- dominar região ou setor central para a personalidade do NPC;
- provocar, defender ou expor outro participante na Gazeta.

No MVP atual, essa base está registrada em `data/npcs/relationship_rules.json`.

`NpcRelationshipProcessor` já aplica eventos de relação jogador/NPC, registra memória curta em `relationship_event_memory` e atualiza a escala `relationship_with_player`. O primeiro gatilho automático ocorre no fechamento de leilões disputados entre jogador e NPC.

Ainda não existe ciclo operacional completo de parceria, consórcio ou memória estratégica consumida por decisões de compra/construção/investimento.

Consórcios não são regra ativa no MVP. Enquanto não houver processador, UI, contrato de participação e testes, a IA deve tratar consórcio como pendência de design para leilões grandes, concessões e projetos de alto custo, não como copropriedade automática.

Parceria pode futuramente abrir cooperação, investimento conjunto, menor agressividade em lances, defesa pública na Gazeta ou proposta de consórcio. Rivalidade pode aumentar disputa, prioridade de bloqueio, provocações públicas e interesse por revanche, sempre respeitando as mesmas regras-base do jogador.

## Informações visíveis

Ao clicar em ativo de NPC, o jogador deve ver pelo menos:

- nome;
- perfil principal;
- características;
- relação com o jogador;
- reputação;
- títulos, quando existirem.

## Implementação MVP atual

O protótipo já possui uma coleção real de NPCs em `GameState.npcs`, criada a partir da estrutura comum de participante.

O primeiro ciclo funcional usa Antônio Valença (`npc_001`), personalidade `imobiliario_patrimonialista`, como molde de IA simples:

- avalia lotes públicos disponíveis por pontuação;
- considera classe, vocação, demanda regional e caixa disponível;
- abre leilão público imperial quando encontra lote viável;
- dá lance depois da avaliação do processador de decisão, respeitando caixa, limite operacional e teto de lance;
- disputa leilões abertos pelo jogador, pelo Império ou por outros NPCs sem vitória automática;
- pode colocar imóvel próprio à venda quando há pressão de caixa;
- pode avaliar leilão privado de imóvel de jogador ou NPC e dar lance se a oportunidade fizer sentido;
- ao vencer, recebe o lote como ativo privado;
- constrói ativo residencial simples quando possui lote vazio;
- recebe renda mensal após a obra ficar concluída;
- atualiza caixa, renda mensal e patrimônio no ciclo econômico.

Esse fluxo já é coberto por teste GUT de seis meses, junto dos testes gerais do Godot.

## Integração ainda pendente

NPCs já usam as mesmas funções centrais de leilão, venda privada, construção e processamento econômico usadas pelo jogador no MVP. Abrir leilão não torna o NPC líder nem dono: o lance precisa passar por `NpcDecisionProcessor`, caixa, limite operacional e prazo.

Ainda falta expandir para leilão forçado, crédito, investimento, governança, reputação dinâmica, falência, substituição, uso estratégico da rivalidade, parcerias e falas públicas na Gazeta.

Também falta fazer NPCs reagirem estrategicamente a notícias da Gazeta. Exemplo previsto: notícia de hotelaria em alta deve influenciar perfis arrojados, investidores e turístico-hoteleiros a priorizarem hotéis, restaurantes turísticos, papéis e regiões relacionadas.
