# Resumo Executivo e Recomendações

Resumo curto:

- Documento Mestre pronto para virar especificação técnica e base de implementação.
- Priorizar MVP (notificações, Gazeta/UI para eventos, governança mínima e profissional básico), porque mapa, terrenos, compra, construção, renda, população/demanda inicial, leilão público e NPC simples já têm base funcional.

Recomendações imediatas:

1. Consolidar módulos em `docs/modulos/` (feito).
2. Formalizar esquemas de dados em `spec/entities.json` (feito).
3. Criar tabelas de balanceamento em `data/balance/` (feito).
4. Manter testes: GUT no Godot e `pytest` para simulações externas (feito).
5. Usar `PAINEL_IP.md`, `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` e `docs/status_modulos_implementacao.md` como guias vivos. O antigo `issues_todo.md` foi movido para histórico.

Roadmap técnico contínuo:

- Registrar e acompanhar dívida técnica em `docs/referencias/roadmap_tecnico.md`.
- Prioridade atual: reduzir gradualmente o `GameState` para fachada fina, com extrações pequenas e testadas.
- Mapa 50x40 e CSV -> JSON permanecem monitorados, mas dependem de profiler ou dor recorrente antes de virarem refatoração prioritária.

Atualização 2026-05-25:

- Criada documentação individual de submódulos em `docs/submodulos/`.
- Módulo 2 recebeu base de código em `scripts/participants/participant.gd`.
- Módulo 14 recebeu documentação e JSONs para 12 personalidades, eficiência por área e regras de rivalidade/parceria.
- Módulo 2 passou a usar `GameState.player` e `GameState.npcs`, com save/load de participantes e extrato financeiro básico.
- Módulo 2 recebeu regras iniciais de profissionais como bônus, reputação, estado legal, restrições e bloqueio de operações com motivo.
- Criada tabela estruturada `data/participants/progression_rules.json` para níveis, limites, reputação e estados legais.
- Compra de terreno/construção registra ativos e transações; fechamento mensal também processa NPCs.
- Módulo 3 teve documentação dos submódulos ampliada com base no Documento Mestre: UPT, regiões, lotes, áreas desbloqueáveis, infraestrutura, transportes, capacidades e mapa visual.
- Módulo 3 passou a ligar cada lote a `neighborhood_id`, classe, vocação, zona e tipo de lote dos CSVs, com preço calculado e 3 lotes iniciais liberados.
- Módulo 3 passou a calcular UPT agregada por mapa/região e ganhou desbloqueio gradual por região/interesse.
- A imagem de referência do mapa base inspirado em Natal/RN foi incorporada aos dados: `neighborhoods.csv` agora usa os 22 bairros fictícios da imagem.
- Próximo passo técnico recomendado: notificações básicas para leilões, obras, renda e ações de NPC; depois Gazeta/UI para deixar o ciclo automático visível.

Atualização 2026-05-26:

- GUT v9.6.0 foi instalado em `02_godot_project/ip---imperio-patrimonial/addons/gut` e habilitado no `project.godot`.
- Os testes Godot foram convertidos para `GutTest` e rodam pelo CLI.
- Validação atual: **110 testes GUT, 563 asserts**; 20 testes pytest; Godot headless inicializa sem erro.
- Governança corrigida: `_check_late_bills()` filtra apenas contas de meses anteriores.
- O primeiro NPC de ciclo, Antônio Valença (`npc_001`, imobiliário/patrimonialista), foi validado em teste de 6 meses: entra em leilão, arremata, constrói, conclui obra, recebe renda e aumenta patrimônio.
- A próxima trava real do MVP não é mais criar o primeiro NPC, mas criar notificações/Gazeta/UI para mostrar ao jogador o que aconteceu no ciclo.
