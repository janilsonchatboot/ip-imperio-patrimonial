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

- Parcial.
- `GameState.auctions` já persiste leilões no snapshot.
- Leilão público imperial de terrenos já possui abertura, lances, validação de caixa/limite, prazo por classe, encerramento automático diário e liquidação.
- NPCs já podem iniciar leilão público, cobrir lances, vencer e receber lotes de forma simples conforme caixa, limite, personalidade e localização.
- O painel do lote já permite abrir leilão, dar lance mínimo, receber cobertura simples de NPCs e finalizar manualmente.
- Leilão comum não exige reputação limpa; concessões e leilões institucionais continuam dependentes de reputação institucional.

## Regra consolidada

Terrenos públicos pertencem ao Império e só podem ser adquiridos por leilão público imperial. Depois da primeira venda, viram ativos privados e podem ser negociados diretamente ou por disputa privada. Limites de leilão são por nível, separados entre compra e venda, e podem ser ampliados por profissionais. NPCs seguem os mesmos limites do jogador.

## Pendências macro

- Criar painel dedicado e tornar prazos/incrementos configuráveis por tipo.
- Criar leilão privado, leilão forçado e concessões temporárias.
- Evoluir lances de NPCs com rivalidade, parceria, reputação institucional, governança, notificações e Gazeta.
