# IP — Império Patrimonial

Projeto de jogo de simulação patrimonial, empresarial, urbana, financeira e institucional.

## Objetivo

Criar um jogo de estratégia/simulação onde o jogador constrói patrimônio, negócios, reputação, influência institucional e poder econômico dentro de uma cidade dinâmica.

## Estrutura do Projeto

- `01_documentacao/` — documentação geral do projeto
- `02_godot_project/` — projeto principal no Godot
- `03_assets/` — artes, modelos, texturas, UI, áudio e licenças
- `04_blender/` — arquivos Blender
- `05_referencias/` — referências visuais, técnicas e conceituais
- `06_exportacoes/` — arquivos exportados
- `07_backups/` — backups manuais
- `08_scripts/` — scripts auxiliares
- `09_testes/` — testes e protótipos
- `10_gdd/` — Game Design Document
- `11_modulos/` — módulos, regras e arquitetura
- `12_planejamento/` — cronogramas, prioridades e roadmap
- `13_builds/` — builds geradas do jogo
- `14_ferramentas/` — ferramentas auxiliares do projeto
- `docs/modulos/` — documentação individual dos 24 módulos oficiais
- `docs/submodulos/` — documentação individual de submódulos e personalidades
- `data/` — dados estruturados compartilhados fora do projeto Godot

## Estado Atual

O protótipo Godot já possui:

- mapa 3D simples em grade 8x8;
- lotes clicáveis e selecionáveis com bairro, classe, vocação, zona, tipo de lote e preço regional;
- compra de terreno;
- construção básica com dados externos;
- HUD com data, caixa, patrimônio e renda mensal;
- calendário, ciclo mensal, `EventBus` e persistência JSON;
- entidade-base de participante em `scripts/participants/participant.gd`;
- jogador como entidade real em `GameState.player`;
- coleção inicial de 12 NPCs em `GameState.npcs`;
- save/load de participantes e extrato financeiro básico;
- regras iniciais de nível, limites, reputação, estado legal e bloqueio de operações;
- testes GDScript e Python para regras de núcleo, balanceamento, receita e participantes.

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

## Referências de Balanceamento

- `docs/checklist_balanceamento_natal_rn.md` — checklist de passos, referências de imóveis em Natal/RN, bairros fictícios, aluguel, ações e dividendos.
