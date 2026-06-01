# Backlog inicial / ToDo

> Documento histórico. Não usar como fila ativa de implementação.
> Guias oficiais ativos: `PAINEL_IP.md`, `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` e `docs/status_modulos_implementacao.md`.

1. Criar árvore final de módulos detalhada (docs/modulos/*) — concluído
2. Formalizar `spec/entities.json` — concluído
3. Preencher `data/balance/` com tabelas de UPT, construções, custos e receitas — concluído
4. Implementar GUT no projeto Godot e testes iniciais de regras — concluído; GUT v9.6.0 instalado e 134 testes passando (628 asserts)
5. Mapear Scenes/Nodes necessários para MVP em Godot (feito: docs/mvp_scenes.md)
6. Criar issues no repositório para cada tarefa do MVP (scripts, UI, map generator) — pendente
7. Configurar Git LFS para assets grandes (feito)
8. Implementar barramento de eventos (EventBus) no núcleo (feito)
9. Definir formato de persistência (JSON vs SQLite) e criar adapter — JSON inicial implementado; SQLite fica para avaliação futura
10. Criar testes automatizados de balanceamento (Python pytest) — concluído; 20 testes passando
11. Criar notificações básicas para leilões, obras, renda e ações de NPC — próximo passo recomendado
12. Exibir ciclo automático de NPC na Gazeta/UI — próximo passo recomendado
13. Criar governança mínima com multa/obrigação simples — ✅ concluído
14. Criar profissional mínimo com custo e bônus operacional — ✅ concluído (ProfessionalProcessor, 16 tipos, contratação/demissão, bônus, NPCs automáticos, 24 testes)
