# Submódulos — Módulo 13 — Leilões Públicos, Privados e Mercado Secundário

Este índice organiza a documentação do Módulo 13 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar leilões públicos, privados, forçados, concessões, lances, prazos, vencedores, oportunidades e mercado secundário.

## Submódulos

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

- Não implementado como sistema ativo.
- Limites operacionais de leilão já existem no módulo de participantes, mas ainda não bloqueiam ações reais de leilão.

## Pendências macro

- Criar entidade Auction persistida.
- Criar lances, prazos, vencedor e liquidação.
- Integrar NPCs, reputação, governança, notificações e Gazeta.
