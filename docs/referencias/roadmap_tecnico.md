# Roadmap Técnico e Dívida Planejada

Este documento registra observações técnicas que não bloqueiam o MVP atual, mas devem orientar refatorações e otimizações futuras.

## Prioridade alta — GameState como fachada fina

Estado real em 2026-06-06:

- `02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd` tem mais de 2600 linhas.
- O projeto já vem extraindo regras para processadores `RefCounted` e `FlowProcessor`, mas o `GameState` ainda concentra muita orquestração, aplicação de estado e emissão de eventos.

Diretriz:

- Continuar reduzindo o `GameState` por extrações pequenas, coesas e testadas.
- Manter o `GameState` como fachada pública/autoload: ler estado, chamar processadores, aplicar retornos e emitir eventos.
- Evitar refatoração ampla de uma vez; preferir reduzir um fluxo por módulo.

Bons candidatos:

- operação mensal de negócios;
- fluxo mensal de mercado/investimentos;
- orquestração territorial de regiões;
- helpers de emissão de eventos por módulo.

## Prioridade média — desempenho do mapa 50x40

Estado real em 2026-06-06:

- O mapa usa grade 50x40 e nós `Lot` detalhados para lotes ativos/focados.
- Já existe estratégia parcial de detalhe regional: bairros sem detalhe usam cobertura por região via `RegionCoverBuilder`.
- A documentação de assets já recomenda materiais compartilhados, instâncias e evitar geometria única pesada.

Diretriz:

- Não migrar prematuramente para `RenderingServer`.
- Primeiro medir com profiler do Godot: draw calls, quantidade de nós visíveis, custo de seleção e custo de reconstrução de camadas.
- Se houver gargalo real, priorizar `MultiMeshInstance3D`/instâncias para lotes repetidos, materiais compartilhados, separação entre camada visual e camada clicável e atualização incremental por bairro.

## Prioridade baixa/média — CSV para JSON

Estado real em 2026-06-06:

- `scripts/tools/csv2json.py --batch --check` já valida sincronização no CI.
- A conversão não é manual sem proteção: JSON desatualizado quebra o workflow `python-data-contracts`.

Diretriz:

- Manter CSV como fonte canônica de balanceamento.
- Adicionar conveniência local quando a edição de dados ficar frequente: `make data`, `make check-data` ou hook/pre-commit.
- Pré-build Godot só deve ser adotado se o runtime passar a depender diretamente de JSON gerado no pacote final.
