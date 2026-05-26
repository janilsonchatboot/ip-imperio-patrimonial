# IP — Império Patrimonial

Projeto de jogo de simulação patrimonial, empresarial, urbana, financeira e institucional.

## Objetivo

Criar um jogo de estratégia/simulação onde o jogador constrói patrimônio, negócios, reputação, influência institucional e poder econômico dentro de uma cidade dinâmica.

## Estrutura do Projeto

- `01_documentacao/` — documentação geral do projeto
- `02_godot_project/` — projeto principal no Godot
- `03_assets/` — artes, modelos, texturas, UI, áudio e licenças
- `06_exportacoes/` — arquivos exportados
- `10_gdd/` — Game Design Document
- `11_modulos/` — módulos, regras e arquitetura
- `13_builds/` — builds geradas do jogo
- `docs/modulos/` — documentação individual dos 24 módulos oficiais
- `docs/submodulos/` — documentação individual de submódulos e personalidades
- `docs/regras/` — regras transversais consolidadas
- `data/` — dados estruturados compartilhados fora do projeto Godot
- `spec/` — entidades e contratos estruturais
- `tests/` — testes Python de balanceamento

## Estado Atual

O protótipo Godot já possui:

- mapa 3D simples em grade 8x8;
- lotes clicáveis e selecionáveis com bairro, classe, vocação, zona, tipo de lote e preço regional;
- compra de terreno, leilão público de lote imperial e construção básica com dados externos;
- HUD com data, caixa, patrimônio e renda mensal;
- calendário, ciclo mensal, `EventBus` e persistência JSON;
- entidade-base de participante em `scripts/participants/participant.gd`;
- jogador como entidade real em `GameState.player`;
- coleção inicial de 12 NPCs em `GameState.npcs`;
- save/load de participantes e extrato financeiro básico;
- regras iniciais de nível, limites, reputação, estado legal e bloqueio de operações;
- população/demanda regional inicial com impacto na renda comercial;
- catálogo inicial de ativos em `property_types.csv`, com porte, maturação e risco;
- NPC patrimonialista inicial capaz de escolher lote, entrar em leilão, vencer, construir e receber renda em ciclo de 6 meses;
- Gazeta básica com fila de notícias e gatilhos iniciais de leilão/compra/construção;
- GUT instalado em `addons/gut` e testes GDScript/Python para regras de núcleo, balanceamento, receita, participantes, leilões, população/demanda, negócios e NPC.

Validação atual:

- GUT: 48 testes, 290 asserts.
- Pytest: 20 testes.
- Godot headless inicializa o projeto sem erro.

## Documentação Modular

A taxonomia vigente tem 24 módulos oficiais em `11_modulos/MODULOS_OFICIAIS_IP.md`.

Documentos principais:

- `01_documentacao/CONTEXTO_PARA_IA.md` — orientação para IAs.
- `01_documentacao/DOCUMENTACAO_MESTRE_IP.md` — documento mestre.
- `11_modulos/ARVORE_DE_MODULOS.md` — árvore dos módulos.
- `docs/modulos/_index.md` — índice dos módulos.
- `docs/submodulos/_index.md` — índice dos submódulos.
- `docs/status_modulos_implementacao.md` — status atual de implementação.

## NPCs

O módulo de NPCs já possui documentação e dados estruturados para:

- 12 personalidades oficiais v0.1;
- tabela de eficiência `S/A/B/C/D` por área estratégica;
- evolução por nível;
- regras de rivalidade, parceria e Gazeta.

Fontes estruturadas:

- `data/npcs/personalities.json`
- `data/npcs/personality_efficiencies.json`
- `data/npcs/relationship_rules.json`
- `02_godot_project/ip---imperio-patrimonial/data/npcs/*.json`

## Testes

Godot/GUT:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

Python:

```bash
.venv/bin/python -m pytest -q
```

## Referências de Balanceamento

- `docs/checklist_balanceamento_natal_rn.md` — checklist de passos, referências de imóveis em Natal/RN, bairros fictícios, aluguel, ações e dividendos.
