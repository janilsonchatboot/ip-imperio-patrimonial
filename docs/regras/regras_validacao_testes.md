---
tipo: regra_transversal
status: vigente
projeto: IP — Império Patrimonial
documento_normativo: true
modulos_relacionados:
- Núcleo
- Interface
- Dados
- CI
ultima_atualizacao: 2026-06-05
---

# Regras — Validação e Testes

Módulos relacionados: todos os módulos oficiais.

## Regra central

A validação local deve ser proporcional ao escopo da mudança.

Mudanças pontuais devem rodar testes focados nos módulos, telas, processadores, dados ou fluxos afetados. A suíte GUT completa não deve ser executada automaticamente a cada alteração local, porque o GitHub Actions já faz a validação completa após commit/push ou Pull Request.

## Quando rodar testes focados

Rodar testes focados quando a mudança afetar um módulo ou fluxo específico, por exemplo:

- `test_core_systems.gd` para calendário, ciclos, economia central, eventos e save/load;
- `test_ui_panels.gd` para popups, painéis, dialogs e Central de Gestão;
- `test_ui_manager_22a.gd` para HUD, TopBar, docks, seletor de mapa e cena principal;
- `test_balance_data.gd` para catálogos, lotes, UPT, população, valorização e contratos de dados Godot;
- `test_professionals.gd` para profissionais e contratação;
- `test_participants.gd` para participantes, níveis, reputação e restrições;
- `test_investment_processor.gd` para papéis, dividendos, concessões e Bolsa Imperial;
- `test_auction_flow_processor.gd` ou recortes de leilão para lances, liquidação, venda privada e concessões.

O recorte pode combinar mais de um arquivo de teste quando a mudança atravessar UI + domínio.

## Quando rodar a suíte completa

Rodar a suíte GUT completa apenas quando:

- o usuário pedir explicitamente;
- a mudança for ampla e transversal;
- houver refatoração estrutural em contrato usado por muitos módulos;
- for necessário atualizar contagens globais de testes/asserts nos documentos;
- houver falha no CI que não seja reproduzida por recortes focados;
- a investigação exigir confirmar comportamento integrado de ponta a ponta.

Fora desses casos, deixar a suíte completa para o GitHub Actions.

## GitHub Actions

O CI é a validação completa de integração do projeto.

Ao fazer commit/push ou abrir Pull Request, o GitHub Actions deve executar:

- contratos CSV/JSON;
- Pytest;
- suíte GUT completa.

Se o CI falhar, corrigir a causa real e rodar localmente o menor recorte capaz de reproduzir a falha. Rodar a suíte completa localmente apenas se necessário para fechar a investigação.

## Dados e Pytest

Quando a mudança tocar `data/balance/*.csv`, `data/balance/json/*.json`, schemas ou ferramentas de geração:

```bash
python3 scripts/tools/csv2json.py --batch --check
```

Quando a mudança tocar scripts Python, ferramentas, schemas ou contratos testados por Pytest:

```bash
.venv/bin/python -m pytest -q
```

Se o escopo Python for pequeno e houver recorte claro, usar o recorte Pytest específico.

## Higiene antes de finalizar

Antes de finalizar uma alteração local, rodar:

```bash
git diff --check
```

Isso valida whitespace e evita subir diff com erro básico de formatação.

## Documentação de contagens

Não atualizar contagens globais de GUT, asserts ou Pytest em documentos de status sem execução real correspondente.

Se apenas testes focados foram rodados, documentar apenas o recorte focado e deixar a contagem global existente intacta.

## Comando da suíte completa

Usar apenas quando a regra acima permitir:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```
