# Testes automatizados (GUT)

Como rodar os testes GUT (Godot):

O projeto já inclui o add-on GUT em `res://addons/gut/`.

Antes da primeira execução após instalar/atualizar o add-on, importe as classes:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --import
```

Execute a suíte pelo CLI:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

Os testes ficam em `res://tests/` e devem estender `GutTest`.

Estado validado em 2026-05-26:

- 48 testes GUT;
- 290 asserts;
- cobertura atual de núcleo, save/load, eventos, participantes, leilões, população/demanda, negócios, receita e ciclo semestral de NPC patrimonialista.

Testes Python de balanceamento devem ser executados na raiz do repositório:

```bash
.venv/bin/python -m pytest -q
```

Estado validado em 2026-05-26: 20 testes Python.
