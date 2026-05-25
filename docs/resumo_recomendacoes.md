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
- Próximo passo técnico recomendado: ligar NPCs reais a participantes persistidos e iniciar NPC simples do MVP.
