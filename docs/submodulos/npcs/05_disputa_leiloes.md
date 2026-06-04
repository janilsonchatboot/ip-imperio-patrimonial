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

- NPCs já participam de leilão público simples e de venda privada quando há oportunidade.
- O teto considera caixa, personalidade, classe, vocação do lote, tipo do leilão, nível do NPC e capacidade de análise.
- A escolha do NPC que cobre o lance fica em `NpcDecisionProcessor.select_auction_bid_candidate()`.
- A execução das rodadas de lances fica em `NpcAuctionExecutor.execute_auction_bid_rounds()`, que recebe o `GameState` como fachada para aplicar `place_auction_bid()` sem manipular estado direto.
- A disputa NPC é processada por ciclo/ação explícita e também antes do vencimento diário dos leilões ativos.
- Quando o NPC inicia um leilão público próprio, ele apenas abre a disputa; o lance só ocorre se o processador aprovar a oportunidade.
- NPC vendedor não pode inflar o próprio leilão. Outros NPCs e o jogador podem disputar o ativo seguindo as mesmas regras.
- NPCs ativos começam progressivos conforme nível do jogador: 3 no nível inicial, depois mais participantes entram com a evolução.
- `GameState` apenas busca leilão/sujeito, chama o executor, atualiza o estado por meio de suas fachadas e emite evento.

## Pendências

- Refinar concessões com NPCs elegíveis por reputação/nivel, leilão forçado, rivalidade, parceria e consultores.
