---
tipo: readme
status: vigente
projeto: IP — Império Patrimonial
funcao: apresentação geral do repositório

---

# IP — Império Patrimonial

Projeto de jogo de simulação patrimonial, empresarial, urbana, financeira e institucional.

## Documentos centrais

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]] — orientação para IAs e prioridade documental.
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]] — documento mestre do projeto.
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]] — regras operacionais transversais.
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]] — taxonomia oficial dos 24 módulos.
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]] — árvore modular.
- [[PAINEL_IP|PAINEL_IP]] — painel principal de navegação documental.

## Objetivo

Criar um jogo de estratégia/simulação onde o jogador constrói patrimônio, negócios, reputação, influência institucional e poder econômico dentro de uma cidade dinâmica.

O projeto combina:

- mercado imobiliário;
- construção e valorização patrimonial;
- leilões públicos e privados;
- população, demanda e crescimento urbano;
- NPCs competidores;
- governança patrimonial;
- profissionais;
- bancos, crédito e financiamentos;
- Gazeta Patrimonial;
- interface modular em Godot.

## Estrutura do Projeto

- `01_documentacao/` — documentação geral do projeto.
- `02_godot_project/` — projeto principal no Godot.
- `03_assets/` — artes, modelos, texturas, UI, áudio e licenças.
- `06_exportacoes/` — arquivos exportados.
- `10_gdd/` — Game Design Document.
- `11_modulos/` — módulos, regras e arquitetura.
- `13_builds/` — builds geradas do jogo.
- `docs/modulos/` — documentação individual dos 24 módulos oficiais.
- `docs/submodulos/` — documentação individual de submódulos e personalidades.
- `docs/regras/` — regras transversais consolidadas.
- `data/` — dados estruturados compartilhados fora do projeto Godot.
- `spec/` — entidades e contratos estruturais.
- `tests/` — testes Python de balanceamento.

## Índices de documentação

- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/regras/_index|Índice de Regras]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]

## Módulos principais

- [[docs/modulos/nucleo|Módulo 1 — Núcleo do Jogo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes, Jogador e Progressão]]
- [[docs/modulos/mapa|Módulo 3 — Mapa, Regiões e UPT]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos, Imóveis e Construções]]
- [[docs/modulos/estados_visuais|Módulo 5 — Estados Visuais dos Ativos]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População, Demanda e Crescimento Urbano]]
- [[docs/modulos/vocacao_localizacao|Módulo 7 — Vocação Regional e Localização]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo de Ativos]]
- [[docs/modulos/turismo|Módulo 9 — Turismo e Hotelaria]]
- [[docs/modulos/utilidades|Módulo 10 — Utilidades e Serviços Essenciais]]
- [[docs/modulos/bancos_credito|Módulo 11 — Bancos, Crédito e Financiamentos]]
- [[docs/modulos/investimentos|Módulo 12 — Investimentos, Papéis e Dividendos]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões Públicos, Privados e Mercado Secundário]]
- [[docs/modulos/npcs|Módulo 14 — NPCs, Personalidades e Estratégias]]
- [[docs/modulos/governanca|Módulo 15 — Sistema de Governança Patrimonial]]
- [[docs/modulos/penalidades|Módulo 16 — Penalidades, Prisão e Gestão Assistida]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais, Habilidades e Educação]]
- [[docs/modulos/filantropia_titulos|Módulo 18 — Filantropia, Instituições Sociais e Títulos]]
- [[docs/modulos/reputacao|Módulo 19 — Reputação e Relacionamentos Institucionais]]
- [[docs/modulos/gazeta|Módulo 20 — Jornal / Gazeta Patrimonial]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações, Eventos e Alertas]]
- [[docs/modulos/interface|Módulo 22 — Interface, Gráficos e Manual do Jogador]]
- [[docs/modulos/finais|Módulo 23 — Finais, Vitória e Game Over]]
- [[docs/modulos/multiplayer|Módulo 24 — Multiplayer Futuro]]

## Regras transversais

- [[docs/regras/regras_leiloes|Regras de Leilões]]
- [[docs/regras/regras_npcs|Regras de NPCs]]
- [[docs/regras/regras_turismo|Regras de Turismo]]
- [[docs/regras/regras_governanca|Regras de Governança]]
- [[docs/regras/regras_profissionais|Regras de Profissionais]]
- [[docs/regras/regras_precificacao|Regras de Precificação]]
- [[docs/regras/regras_utilidades|Regras de Utilidades]]
- [[docs/regras/regras_terrenos|Regras de Terrenos]]
- [[docs/regras/regras_populacao_demanda|Regras de População]]

## Estado Atual

O protótipo Godot já possui:

- mapa 3D simples em grade 8x8;
- lotes clicáveis e selecionáveis com bairro, classe, vocação, zona, tipo de lote e preço regional;
- compra de terreno, leilão público de lote imperial e construção básica com dados externos;
- HUD com data, caixa, patrimônio e renda mensal;
- calendário, ciclo mensal, `EventBus` e persistência JSON;
- entidade-base de participante em [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]];
- jogador como entidade real em `GameState.player`;
- coleção inicial de 12 NPCs em `GameState.npcs`;
- save/load de participantes e extrato financeiro básico;
- regras iniciais de nível, limites, reputação, estado legal e bloqueio de operações;
- população/demanda regional inicial com impacto na renda comercial;
- catálogo inicial de ativos em [[02_godot_project/ip---imperio-patrimonial/data/balance/property_types.csv|property_types.csv]], com porte, maturação e risco;
- NPC patrimonialista inicial capaz de escolher lote, entrar em leilão, vencer, construir e receber renda em ciclo de 6 meses;
- Gazeta básica com fila de notícias e gatilhos iniciais de leilão, compra e construção;
- sistema de profissionais MVP com `ProfessionalProcessor`, 16 tipos no catálogo, contratação/demissão com eventos, bônus operacional e de investimento, e NPCs contratando automaticamente;
- GUT instalado em `addons/gut`;
- testes GDScript/Python para núcleo, balanceamento, receita, participantes, leilões, população/demanda, negócios, NPC e profissionais.

## Implementação principal

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/gazeta/gazeta.gd|gazeta.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/population_system.gd|population_system.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/regional_jobs.gd|regional_jobs.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/regional_decay.gd|regional_decay.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/ui_manager.gd|ui_manager.gd]]

## Validação atual

- Contagem oficial de GUT, suíte focada e asserts: `02_godot_project/ip---imperio-patrimonial/README_TESTS.md`.
- Pytest: **20 testes**.
- Godot headless inicializa o projeto sem erro.

## Documentação Modular

A taxonomia vigente tem 24 módulos oficiais em:

- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]

Documentos principais:

- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]] — orientação para IAs.
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]] — documento mestre.
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]] — árvore dos módulos.
- [[docs/modulos/_index|Índice dos Módulos]]
- [[docs/submodulos/_index|Índice dos Submódulos]]
- [[docs/status_modulos_implementacao|Status Atual de Implementação]]

## NPCs

O módulo de NPCs já possui documentação e dados estruturados para:

- 12 personalidades oficiais v0.1;
- tabela de eficiência `S/A/B/C/D` por área estratégica;
- evolução por nível;
- regras de rivalidade, parceria e Gazeta.

Fontes estruturadas:

- [[data/npcs/personalities.json|personalities.json]]
- [[data/npcs/personality_efficiencies.json|personality_efficiencies.json]]
- [[data/npcs/relationship_rules.json|relationship_rules.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/personalities.json|Godot — personalities.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/personality_efficiencies.json|Godot — personality_efficiencies.json]]
- [[02_godot_project/ip---imperio-patrimonial/data/npcs/relationship_rules.json|Godot — relationship_rules.json]]

## Testes

Godot/GUT:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

Python:

```bash
.venv/bin/python -m pytest -q
```

Arquivos relacionados:

- [[02_godot_project/ip---imperio-patrimonial/README_TESTS|README_TESTS]]
- [[tests/test_balance.py|test_balance.py]]

## Referências de Balanceamento

- [[docs/checklist_balanceamento_natal_rn|Checklist de Balanceamento Natal/RN]]
- [[data/participants/progression_rules.json|progression_rules.json]]
- [[data/npcs/personalities.json|personalities.json]]
- [[data/npcs/personality_efficiencies.json|personality_efficiencies.json]]
- [[data/npcs/relationship_rules.json|relationship_rules.json]]
