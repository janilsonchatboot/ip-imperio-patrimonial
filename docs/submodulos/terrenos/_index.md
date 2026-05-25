# Submódulos — Módulo 4 — Terrenos, Imóveis e Construções

Este índice organiza a documentação do Módulo 4 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar compra, venda, propriedade, construção, reforma, expansão, manutenção, precificação, avaliação, negociação e evolução física dos ativos.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | Compra, venda e propriedade | `01_compra_venda_propriedade.md` |
| 2 | Construção e evolução física | `02_construcao_evolucao_fisica.md` |
| 3 | Reforma, expansão e manutenção | `03_reforma_expansao_manutencao.md` |
| 4 | Precificação e avaliação patrimonial | `04_precificacao_avaliacao.md` |
| 5 | Aluguel, valorização e depreciação | `05_aluguel_valorizacao_depreciacao.md` |
| 6 | Estados operacionais do ativo | `06_estados_operacionais.md` |
| 7 | Negociação privada | `07_negociacao_privada.md` |

## Implementação atual

- Parcial.
- O protótipo já permite compra de lote, construção de Casa Simples e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Pendências macro

- Criar carteira real de ativos físicos por participante.
- Separar terreno, construção e operação como dados persistidos.
- Adicionar venda, reforma, expansão, manutenção e negociação privada.
- Calcular aluguel, valorização e depreciação pelo portfólio.
