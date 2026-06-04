# Submódulos — Módulo 12 — Investimentos, Papéis e Dividendos

Este índice organiza a documentação do Módulo 12 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar Banco Imperial, ações, papéis, dividendos, valorização, empresas listadas, controle societário e risco.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Banco Imperial | `01_banco_imperial.md` |
| 2 | Ações e papéis | `02_acoes_papeis.md` |
| 3 | Dividendos | `03_dividendos.md` |
| 4 | Valorização/desvalorização | `04_valorizacao_desvalorizacao.md` |
| 5 | Empresas listadas | `05_empresas_listadas.md` |
| 6 | Controle societário | `06_controle_societario.md` |
| 7 | Risco e manipulação | `07_risco_manipulacao.md` |

## Implementação atual

- Parcial funcional.
- `stocks.csv` existe e `GameState` carrega o catálogo de ações.
- `InvestmentProcessor` centraliza compra, venda, posições, valor de mercado e cálculo de dividendos mensais.
- `GameState` permanece como fachada fina para `get_player_stock_market_summary()`, `buy_player_stock()` e `sell_player_stock()`.
- A UI 22A possui aba `Carteira` com botão **Bolsa Imperial**, abrindo popup central para análise, compra e venda de ações.
- Posições de ações ficam em `participant.assets` como ativos `stock`, com quantidade, preço médio, preço atual, valor de mercado e dividendo mensal.

## Pendências macro

- Expandir decisões de compra/venda para NPCs.
- Conectar papéis ao desempenho real de empresas e controle societário.
- Implementar preço dinâmico, volatilidade, risco de mercado, gráficos e histórico.
