# Módulo 13 — Leilões Públicos, Privados e Mercado Secundário

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 16.

## Responsabilidade

Controlar leilões públicos, privados, forçados, concessões, lances, prazos, vencedores, oportunidades e mercado secundário.

## Submódulos oficiais

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Leilão público imperial | `01_leilao_publico_imperial.md` |
| 2 | Leilão privado | `02_leilao_privado.md` |
| 3 | Leilão forçado | `03_leilao_forcado.md` |
| 4 | Leilão de concessões | `04_leilao_concessoes.md` |
| 5 | Lances, prazos e vencedor | `05_lances_prazos_vencedor.md` |
| 6 | Oportunidades e consultores | `06_oportunidades_consultores.md` |
| 7 | Mercado secundário | `07_mercado_secundario.md` |

## Implementação atual

- Parcial.
- `GameState.auctions` guarda leilões persistidos no snapshot.
- `scripts/core/auction_processor.gd` concentra a regra de domínio do leilão público imperial: snapshots, consulta de leilão ativo por lote, contagem de leilões liderados, criação de leilão, cálculo de lance mínimo, aplicação de lance, prazos e fechamento com ou sem vencedor.
- `GameState.start_public_land_auction(lot_id, requested_by)` atua como fachada: valida participante/limite operacional, delega criação ao `AuctionProcessor`, aplica lote atualizado e emite evento.
- `GameState.place_auction_bid(auction_id, participant_id, amount)` valida participante, caixa e limite operacional; o cálculo/aplicação do lance fica no `AuctionProcessor`.
- `GameState.process_npc_auction_bids(auction_id, max_rounds)` processa lances simples de NPCs conforme caixa, limite operacional, personalidade, classe e vocação do lote.
- `GameState.finalize_auction(auction_id)` liquida a parte financeira, registra ativo/extrato e delega ao `AuctionProcessor` o fechamento do leilão e a mutação de estado do lote.
- O painel do lote já permite abrir leilão, dar lance mínimo, receber cobertura simples de NPCs e finalizar leilão manualmente.
- Leilões públicos simples possuem prazo por classe do lote e encerramento automático pelo avanço diário do Núcleo.
- NPCs já conseguem abrir leilão público, dar lance, vencer, receber o lote e seguir para construção no ciclo MVP.
- Leilão comum não exige reputação limpa; o bloqueio por reputação fica reservado a concessões, serviços essenciais e leilões institucionais.
- Testes GUT cobrem o ciclo via `GameState` e uma transição direta de estado no `AuctionProcessor` em `test_balance_data.gd`.

## Regras consolidadas

- Terreno público pertence ao Império e só pode ser adquirido por leilão público imperial.
- Depois da primeira venda, o terreno vira ativo privado e entra no mercado secundário.
- Ativo privado pode ter compra direta pelo preço cheio, oferta negociada ou disputa privada.
- Oferta abaixo do preço pedido pode abrir leilão privado com cobertura de NPCs ou jogadores.
- Leilão privado não liquida automaticamente quando o prazo acaba; ele congela e aguarda aceite ou recusa do vendedor.
- Áreas bloqueadas não liberam leilões; ao desbloquear, o Império anuncia poucos terrenos, idealmente 3, começando pelos piores ou menos estratégicos.
- Leilões comuns usam limite por nível: Aprendiz 1, Bronze 2, Prata ou superior 3. Profissional especializado pode ampliar para 4 ou 5.
- Compra e venda têm limites separados.
- Leilões institucionais, concessões e serviços essenciais exigem reputação limpa.
- Concessões são raras, caras, temporárias, podem voltar a leilão após 2 ou 5 anos e podem ser perdidas por reputação suja.
- NPCs obedecem aos mesmos limites, mas podem cobrir ofertas e disputar com intensidade conforme personalidade, eficiência, rivalidade e relação.

## Pendências principais

- Criar painel dedicado de leilões e melhorar a visualização de prazos, lance atual e participantes.
- Tornar incrementos mínimos configuráveis por tipo de leilão.
- Evoluir lances de NPCs com rivalidade, parceria, estratégia por região e risco.
- Criar leilão privado a partir de oferta abaixo do preço pedido, com encerramento aguardando decisão do vendedor.
- Criar leilão forçado/execução com lance inicial próximo de 50% do valor real.
- Criar concessões temporárias com reputação limpa, prazo e renovação.
- Integrar reputação/títulos como avisos, preferência e acesso institucional, sem vitória automática.
- Integrar governança, notificações, Gazeta e impactos em papéis/mercado.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
