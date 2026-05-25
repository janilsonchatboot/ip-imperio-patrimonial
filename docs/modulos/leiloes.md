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
- `GameState.start_public_land_auction(lot_id, requested_by)` cria leilão público imperial para lote disponível e muda o lote para `in_auction`.
- `GameState.place_auction_bid(auction_id, participant_id, amount)` valida participante, caixa, lance mínimo e limite operacional de leilão.
- `GameState.finalize_auction(auction_id)` transfere o terreno ao vencedor, desconta caixa, registra ativo e extrato financeiro.
- O painel do lote já permite abrir leilão, dar lance mínimo e finalizar leilão manualmente.

## Pendências principais

- Criar prazos, encerramento automático e incrementos mínimos configuráveis.
- Integrar NPCs dando lances.
- Integrar NPCs, reputação, governança, notificações e Gazeta.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
