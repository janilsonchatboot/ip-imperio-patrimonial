# Módulo 4 — Terrenos, Imóveis e Construções

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Responsabilidade

Controlar compra, venda, propriedade, construção, reforma, expansão, manutenção, precificação, avaliação, negociação e evolução física dos ativos.

## Regra consolidada

Todos os terrenos iniciais pertencem ao Império e só podem ser adquiridos por leilão público imperial. Após a primeira venda, tornam-se propriedade privada e podem ser vendidos diretamente, negociados por oferta ou disputados em leilão privado.

Cada construção deve possuir tipo, nível, custo, tempo de obra, UPT ocupada, capacidade, consumo de utilidades, manutenção, receita potencial, dependência de população/turismo/logística/infraestrutura, impacto regional e estado visual.

Estados visuais são módulo oficial próprio, o **Módulo 5 — Estados Visuais dos Ativos**, mas dependem diretamente deste módulo. O Módulo 4 controla o estado econômico/operacional do ativo; o Módulo 5 representa esse estado no mapa.

Regras detalhadas: `docs/regras/regras_terrenos.md`.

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
- `GameState.start_construction_on_lot(lot_id, building_id, participant_id)` inicia obra em andamento com prazo em dias, reserva UPT e desconta caixa.
- `GameState.advance_day()` processa progresso de obras e conclui construção ao zerar o prazo.
- A UI de lote chama essas regras centrais em vez de montar ativos manualmente.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.
- `Participant.assets` já funciona como carteira inicial de ativos físicos por participante.
- `map_lots` persiste status, proprietário, construção, UPT e dados regionais do lote.

## Pendências principais

- Adicionar venda, reforma, expansão, manutenção e negociação privada.
- Calcular aluguel, valorização e depreciação pelo portfólio.
- Evoluir obra em andamento com etapas, custos adicionais, atraso e risco.
- Separar melhor `LandPlot`, `BuildingAsset` e `ConstructionRule` quando o volume de regras crescer.
- Expandir regras para NPCs comprarem/construírem no mapa usando as mesmas funções.
- Integrar manutenção, utilidades, degradação, interdição, notificações, governança e Gazeta.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
