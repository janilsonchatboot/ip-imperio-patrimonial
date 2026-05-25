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
- O protótipo já permite compra de lote, construção, registro de ativos físicos em `Participant.assets` e persistência básica do estado do mapa.
- Os dados de custo, valor, renda, custo mensal e UPT vêm de data/balance/property_types.csv e do espelho Godot.

## Pendências macro

- Separar melhor terreno, construção e operação como entidades persistidas (`LandPlot`, `BuildingAsset`, `ConstructionRule`).
- Adicionar venda, reforma, expansão, manutenção e negociação privada.
- Calcular aluguel, valorização e depreciação pelo portfólio.
- Criar obra em andamento, interdição, abandono, recuperação e integração com utilidades/governança/Gazeta.
