# Status dos Módulos — Implementação Atual

Data: 2026-05-25

Este documento compara os módulos definidos na documentação com o que já existe no projeto Godot/dados/testes.

## Contagem após organização

| Fonte | Quantidade | Observação |
|---|---:|---|
| `11_modulos/MODULOS_OFICIAIS_IP.md` | 24 módulos | Referência canônica vigente. |
| `11_modulos/ARVORE_DE_MODULOS.md` | 24 módulos | Reorganizada para seguir a taxonomia oficial. |
| `docs/modulos/` | 24 arquivos de módulo | Um arquivo individual por módulo oficial. |
| `01_documentacao/DOCUMENTACAO_MESTRE_IP.md` | 23 módulos numerados | Documento histórico maior; deve ser lido junto da taxonomia oficial. |

Referência de prioridade atual: `11_modulos/MODULOS_OFICIAIS_IP.md` com 24 módulos.

Consolidação aplicada:

- `Precificação, Avaliação e Negociação` foi preservado dentro de `Terrenos, Imóveis e Construções` e `Leilões Públicos, Privados e Mercado Secundário`.
- `Transportes e Logística` foi preservado dentro de `Mapa, Regiões e UPT`, `Turismo e Hotelaria` e `Utilidades e Serviços Essenciais`.
- `Áudio e Ambientação` foi preservado dentro de `Interface, Gráficos e Manual do Jogador`.
- `Multiplayer Futuro` permanece como módulo 24 e fora do MVP.

## Submódulos e itens internos

No Documento Mestre, apenas alguns módulos têm seção explícita chamada `Submódulos`:

| Módulo | Submódulos explícitos |
|---|---:|
| Núcleo do Jogo | 7 |
| Participantes, Jogador e Progressão | 8 |
| Mapa, Regiões e UPT | 10 |
| Gazeta Patrimonial | 2 blocos principais em `23.2`: Notícias e Reportagens; Entrevistas aparece como seção própria em `23.3`. |

Na `ARVORE_DE_MODULOS.md`, os itens internos foram reorganizados sob os 24 módulos oficiais.

### Módulo 1 — Núcleo do Jogo

Submódulos oficiais do Núcleo:

| # | Submódulo | Status |
|---:|---|---|
| 1 | Calendário e tempo do jogo | Parcial |
| 2 | Ciclos mensais | Parcial |
| 3 | Ciclos anuais | Parcial |
| 4 | Eventos globais | Parcial |
| 5 | Processador de renda, custos, impostos e obrigações | Parcial |
| 6 | Barramento de eventos entre módulos | Parcial |
| 7 | Sistema de salvamento/carregamento | Parcial |

Nenhum submódulo do Núcleo está completo ainda. O núcleo já sustenta o MVP, mas ainda precisa processar obrigações completas e persistir ativos/lotes/investimentos.

## Status por módulo oficial

| # | Módulo oficial | Status | O que já existe |
|---:|---|---|---|
| 1 | Núcleo do Jogo | Parcial | `GameState`, tempo/dia/mês/ano, processamento mensal simples de renda, `EventBus`, `Persistence`. |
| 2 | Participantes, Jogador e Progressão | Parcial | Caixa, patrimônio e renda mensal do jogador. Ainda sem níveis, reputação, estado legal, NPCs ou profissionais. |
| 3 | Mapa, Regiões e UPT | Parcial | Mapa 8x8, lotes clicáveis, `neighborhoods.csv`, `upt.csv`, UPT por lote e bloqueio por capacidade. Ainda sem regiões visuais reais e sem bairro ligado a cada lote. |
| 4 | Terrenos, Imóveis e Construções | Parcial | Compra de lote, construção básica, catálogo em `property_types.csv`, custo, valor de mercado, renda, custo mensal e UPT. Ainda sem venda, reforma, expansão, abandono ou disputa privada. |
| 5 | Estados Visuais dos Ativos | Parcial | Visual de lote disponível/selecionado/comprado e prédio simples gerado. Ainda sem obra, premium, degradado, interditado, leilão ou recuperação. |
| 6 | População, Demanda e Crescimento Urbano | Não implementado | Há premissas de demanda em CSV, mas nenhum sistema de população/crescimento rodando. |
| 7 | Vocação Regional e Localização | Parcial | `neighborhoods.csv` tem classe, vocação, demanda e fator turístico. Ainda não afeta mapa/lotes dinamicamente. |
| 8 | Negócios e Catálogo de Ativos | Parcial | Catálogo inicial de imóveis/negócios em `property_types.csv`. Ainda sem operação de negócios, maturação ou falência. |
| 9 | Turismo e Hotelaria | Parcial | Hotel/pousada em dados, fórmula básica e ocupação média simplificada. Ainda sem sazonalidade anual real, eventos ou demanda reprimida. |
| 10 | Utilidades e Serviços Essenciais | Parcial mínimo | `costs.csv` tem custos base; documentação de concessionárias existe. Ainda sem consumo, tarifas, concessões ou empresas operando. |
| 11 | Bancos, Crédito e Financiamentos | Não implementado | Apenas documentação. |
| 12 | Investimentos, Papéis e Dividendos | Parcial | `stocks.csv`, carregamento de ações no `GameState` e fórmula de dividendo mensal médio. Ainda sem carteira, compra/venda, preço dinâmico ou UI. |
| 13 | Leilões Públicos, Privados e Mercado Secundário | Não implementado | Apenas documentação/issues antigas. |
| 14 | NPCs, Personalidades e Estratégias | Não implementado | Apenas documentação. |
| 15 | Sistema de Governança Patrimonial | Não implementado | Apenas documentação. |
| 16 | Penalidades, Prisão e Gestão Assistida | Não implementado | Apenas documentação. |
| 17 | Profissionais, Habilidades e Educação | Não implementado | Apenas documentação. |
| 18 | Filantropia, Instituições Sociais e Títulos | Não implementado | Apenas documentação. |
| 19 | Reputação e Relacionamentos Institucionais | Não implementado | Apenas documentação. |
| 20 | Jornal / Gazeta Patrimonial | Não implementado | Apenas documentação individual em `docs/modulos/gazeta.md`. |
| 21 | Notificações, Eventos e Alertas | Não implementado | `EventBus` existe, mas ainda não há sistema de notificações/alertas para o jogador. |
| 22 | Interface, Gráficos e Manual do Jogador | Parcial | HUD principal e painel de lote. Ainda sem gráficos, relatórios, manual ou telas avançadas. |
| 23 | Finais, Vitória e Game Over | Não implementado | Apenas documentação. |
| 24 | Multiplayer Futuro | Não implementado | Apenas referência oficial futura. |

## Resumo numérico de implementação

| Status | Quantidade |
|---|---:|
| Parcial | 11 |
| Não implementado | 13 |
| Completo | 0 |

Nenhum módulo está completo. O projeto está corretamente em fase de MVP: núcleo, mapa, terrenos/construção, dados econômicos, UPT, interface mínima e testes já existem, mas ainda são fatias iniciais.

## O que existe no código

Scripts principais:

- `autoload/game_state.gd`
- `scripts/core/event_bus.gd`
- `scripts/core/persistence.gd`
- `scripts/main/main.gd`
- `scripts/map/map_generator.gd`
- `scripts/map/lot.gd`
- `scripts/ui/main_hud.gd`
- `scripts/ui/lot_info_panel.gd`

Cenas principais:

- `scenes/main/Main.tscn`
- `scenes/map/Map.tscn`
- `scenes/map/LandPlot.tscn`
- `scenes/ui/MainHUD.tscn`
- `scenes/ui/LotInfoPanel.tscn`

Dados principais:

- `data/balance/neighborhoods.csv`
- `data/balance/property_types.csv`
- `data/balance/rent_rules.csv`
- `data/balance/stocks.csv`
- `data/balance/upt.csv`
- `data/balance/costs.csv`
- `data/balance/revenues.csv`
- `data/balance/constructions.csv`
- `data/balance/json/*.json`

Testes:

- `tests/test_balance.py`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance_advanced.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd`
- `02_godot_project/ip---imperio-patrimonial/tests/test_revenue.gd`

## Próxima prioridade recomendada

Seguir pela ordem do MVP:

1. Ligar `neighborhood_id`/classe/bairro em cada lote do mapa.
2. Fazer preço do terreno vir de bairro, classe e UPT.
3. Criar população/demanda regional simples.
4. Criar NPC básico que compra e constrói.
5. Depois disso, iniciar leilão público simples.
