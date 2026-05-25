# Resumo Executivo e Recomendações

Resumo curto:

- Documento Mestre pronto para virar especificação técnica e base de implementação.
- Priorizar MVP (mapa pequeno, terrenos, leilões, compra, construção, renda e NPCs simples).

Recomendações imediatas:

1. Consolidar módulos em `docs/modulos/` (feito).
2. Formalizar esquemas de dados em `spec/entities.json` (feito).
3. Criar tabelas de balanceamento em `data/balance/` (feito).
4. Configurar testes: GUT no Godot e `pytest` para simulações externas.
5. Criar issues detalhadas a partir do `issues_todo.md`.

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
- Próximo passo técnico recomendado: integrar interesse/desbloqueio com UI e notificações; depois iniciar ações reais dos NPCs no mapa.
