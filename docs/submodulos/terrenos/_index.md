# Submódulos — Módulo 4 — Terrenos, Imóveis e Construções

Este índice organiza a documentação do Módulo 4 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar compra, venda, propriedade, construção, reforma, expansão, manutenção, precificação, avaliação, negociação e evolução física dos ativos.

## Regra consolidada

Terrenos públicos pertencem ao Império e só entram por leilão público. Depois de vendidos, viram ativos privados e podem ser negociados diretamente, por oferta ou por disputa privada.

Cada ativo físico deve carregar dados de propriedade, UPT, valor, renda, custo, manutenção, estado operacional e ligação com bairro/vocação/localização. Estados visuais são tratados no Módulo 5, mas representam estados deste módulo.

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
- `TerrainProcessor` concentra compra de lote, criação de ativo de terreno, construção instantânea e início de obra em andamento.
- `GameState` permanece como fachada para mapa, participantes, eventos, recálculos de população/receita, NPCs e UI.
- `ConstructionProcessor` segue responsável por progresso diário, finalização de obra, dias de construção e `BuildingAsset`.
- O protótipo já permite compra de lote, construção, registro de ativos físicos em `Participant.assets` e persistência básica do estado do mapa.
- Construções maiores já podem anexar lotes próprios, vazios, próximos e no mesmo bairro, usando a soma de UPT do grupo.
- Os dados de custo, valor, renda, custo mensal, UPT, lote mínimo, vocação, classe recomendada, capacidades, consumo, profissional e regime operacional vêm de data/balance/property_types.csv e do espelho Godot.
- Cobertura GUT inclui fluxos pelo `GameState`, teste direto de compra/início de obra no `TerrainProcessor` e construção maior com grupo de lotes.

## Pendências macro

- Evoluir terreno, construção e operação como entidades persistidas mais completas (`LandPlot`, `BuildingAsset`, `ConstructionRule`).
- Adicionar venda, reforma, expansão, manutenção e negociação privada.
- Calcular aluguel, valorização e depreciação pelo portfólio.
- Criar UI para escolha manual de lotes anexados em obras maiores.
- Criar obra em andamento, interdição, abandono, recuperação e integração com utilidades/governança/Gazeta.
