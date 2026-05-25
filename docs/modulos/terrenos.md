# Módulo 4 — Terrenos, Imóveis e Construções

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Responsabilidade

Controlar compra, venda, propriedade, construção, reforma, expansão, manutenção, precificação, avaliação, negociação e evolução física dos ativos.

## Submódulos oficiais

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

## Pendências principais

- Criar carteira real de ativos físicos por participante.
- Separar terreno, construção e operação como dados persistidos.
- Adicionar venda, reforma, expansão, manutenção e negociação privada.
- Calcular aluguel, valorização e depreciação pelo portfólio.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
