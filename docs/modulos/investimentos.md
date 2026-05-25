# Módulo 12 — Investimentos, Papéis e Dividendos

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 15.

## Responsabilidade

Controlar Banco Imperial, ações, papéis, dividendos, valorização, empresas listadas, controle societário e risco.

## Submódulos oficiais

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

- Parcial.
- stocks.csv existe e GameState carrega ações com dividendo médio mensal.
- Ainda não há carteira real, compra/venda, UI, preço variável ou vínculo com desempenho das empresas.

## Pendências principais

- Criar carteira de papéis por participante.
- Criar mercado de compra/venda e dividendos mensais.
- Conectar papéis ao desempenho real de empresas e controle societário.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
