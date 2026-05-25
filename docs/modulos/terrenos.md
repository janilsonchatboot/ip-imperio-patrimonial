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
- `GameState.purchase_lot(lot_id, participant_id)` centraliza compra de lote, desconto de caixa, transferência de propriedade, registro de ativo de terreno e extrato financeiro.
- `GameState.construct_on_lot(lot_id, building_id, participant_id)` centraliza construção, valida dono/capacidade UPT/caixa, atualiza estado do lote, registra ativo de construção e extrato financeiro.
- A UI de lote chama essas regras centrais em vez de montar ativos manualmente.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Pendências principais

- Adicionar venda, reforma, expansão, manutenção e negociação privada.
- Calcular aluguel, valorização e depreciação pelo portfólio.
- Separar melhor terreno, construção e operação em entidades próprias quando o volume de regras crescer.
- Expandir regras para NPCs comprarem/construírem no mapa usando as mesmas funções.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
