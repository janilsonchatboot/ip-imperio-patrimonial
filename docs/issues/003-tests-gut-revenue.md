# Issue 003 — Testes GUT: cálculo de receita mensal (concluído)

Descrição:

Adicionar testes unitários em GUT para validar fórmulas de receita mensal e ocupação.

Status em 2026-06-05: concluído.
O projeto Godot já possui GUT instalado em `res://addons/gut`, suíte em `res://tests/` e validação atual com **110 testes e 563 asserts**.

### Atualização 2026-06-05

- 4 testes do `test_core_systems.gd` foram estabilizados via correção no `governance_processor.gd`.
- `_check_late_bills()` agora só multa contas de meses **anteriores** — contas geradas no mesmo ciclo não são penalizadas.

Critérios de aceite:

- [x] `tests/test_revenue.gd` com exemplos de cálculo.
- [x] Instruções em `02_godot_project/ip---imperio-patrimonial/README_TESTS.md`.
