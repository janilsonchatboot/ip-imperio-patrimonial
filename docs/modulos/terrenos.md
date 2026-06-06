# Módulo 4 — Terrenos, Imóveis e Construções

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 8 e consolidação oficial em 11_modulos/MODULOS_OFICIAIS_IP.md.

## Responsabilidade

Controlar compra, venda, propriedade, construção, reforma, expansão, manutenção, precificação, avaliação, negociação e evolução física dos ativos.

## Regra consolidada

Todos os terrenos iniciais pertencem ao Império e podem ser adquiridos de duas formas: compra direta pelo valor cheio do terreno, sem disputa, ou abertura de leilão público imperial com lance inicial menor e risco de concorrência dos NPCs. Após a primeira venda, tornam-se propriedade privada e podem ser vendidos diretamente, negociados por oferta ou disputados em leilão privado.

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
- `scripts/core/terrain_processor.gd` concentra a regra de domínio para compra de lote, criação de ativo de terreno, construção instantânea de compatibilidade e início de obra em andamento.
- `GameState.purchase_lot(lot_id, participant_id)` atua como fachada: busca lote/participante, delega ao `TerrainProcessor`, aplica `map_lots`, atualiza participante e emite evento.
- `GameState.construct_on_lot(lot_id, building_id, participant_id)` atua como fachada para construção instantânea, mantendo recálculo de população/demanda e receita após aplicar o resultado do `TerrainProcessor`.
- `GameState.start_construction_on_lot(lot_id, building_id, participant_id)` atua como fachada para iniciar obra com prazo, reserva UPT e desconta caixa via `TerrainProcessor`.
- Construções maiores podem anexar múltiplos lotes próprios, vazios, próximos e no mesmo bairro quando o catálogo permitir `allow_lot_annexation = true`. A regra ativa é `upt_cost_da_construcao <= soma_upt_dos_lotes_anexados`; construções sem anexação exigem `min_lot_type` compatível no lote selecionado.
- `GameState.demolish_building_on_lot(lot_id, participant_id)` atua como fachada para demolir empreendimento concluído: delega ao `TerrainProcessor`, remove o ativo físico do participante, libera UPT e limpa todos os lotes anexados ao empreendimento.
- `GameState.reform_building_on_lot(lot_id, building_id, participant_id)` atua como fachada para reforma/evolução: exige empreendimento concluído, caixa, alvo de maior valor e UPT/lotes suficientes; quando o novo tipo exige mais UPT, usa a mesma regra de anexação automática de lotes próprios vazios.
- A regra inicial de custo de reforma usa custo incremental com piso: diferença entre custo do novo ativo e custo do ativo atual, com mínimo de 35% do custo do alvo. A reforma abre obra com prazo reduzido em relação à construção nova, mas ainda consome tempo de jogo.
- O prazo normal da obra vem do catálogo (`construction_days`); a aceleração por equipe maior já está ativa por `fast_track_cost_multiplier`, `fast_track_day_factor` e `max_construction_crews`.
- A régua de prazo usa construção simples a partir de 60 dias de jogo e escala conforme porte, UPT e complexidade; acelerar obra é uma decisão financeira separada, não um atalho gratuito do calendário.
- `GameState.fast_track_construction_on_lot(lot_id, participant_id)` é a fachada fina para acelerar obra; jogador e NPCs usam a mesma regra de custo, caixa e limite de equipes.
- `GameState.advance_day()` processa progresso de obras e conclui construção ao zerar o prazo.
- `scripts/core/construction_processor.gd` segue responsável por progresso diário, finalização de obra, dias de construção, cotação de aceleração e criação pública de `BuildingAsset`.
- A UI de lote chama essas regras centrais em vez de montar ativos manualmente.
- Os dados de custo, valor, renda, custo mensal, UPT, lote mínimo, vocação, classe recomendada, capacidades, consumo, profissional, regime operacional e tipo estratégico vêm de data/balance/property_types.csv e do espelho Godot.
- `PropertyCatalogProcessor` calcula campos derivados do catálogo antes de o `GameState` expor esses dados por `get_building_data()`.
- A precificação atual separa valor de mercado de base de caixa: residenciais usam aluguel-caixa de 1% do custo de construção/aquisição, com utilidades + IPTU limitados a 55%; comércios, hotéis, pousadas e negócios até nível 3 usam `cost_model = business_utilities_tax_fixed`, onde utilidades + IPTU fecham em 70% da base líquida de 1% e não são tratados como aluguel residencial.
- `Participant.assets` já funciona como carteira inicial de ativos físicos por participante.
- `map_lots` persiste status, proprietário, construção, UPT e dados regionais do lote.
- Testes GUT cobrem os fluxos via `GameState` e uma transição direta de compra/início de obra no `TerrainProcessor`.

## Pendências principais

- Adicionar venda, manutenção e negociação privada.
- Evoluir valorização e depreciação pelo portfólio.
- Evoluir obra em andamento com etapas, custos adicionais, atraso e risco.
- Refinar aceleração de obra com escolha explícita de equipe, níveis de empreiteira e efeitos de atraso/qualidade.
- Criar UI para escolha manual de lotes anexados em obras maiores e reformas; hoje a seleção é automática por proximidade.
- Separar melhor `LandPlot`, `BuildingAsset` e `ConstructionRule` quando o volume de regras crescer.
- Expandir regras para NPCs comprarem, construírem e acelerarem obras no mapa usando as mesmas funções.
- Integrar manutenção, utilidades, degradação, interdição, notificações, governança e Gazeta.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
