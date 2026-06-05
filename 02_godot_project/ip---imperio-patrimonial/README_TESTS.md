---
tipo: testes
status: vigente
projeto: IP — Império Patrimonial
frameworks:
- GUT
- Pytest
ultima_validacao: 2026-06-05
gut_testes: 282
gut_asserts: 2232
pytest_testes: 22

---

# Testes automatizados — GUT e Pytest

Este documento registra como executar os testes automatizados do projeto **IP — Império Patrimonial**.

## Documentos relacionados

- [[README|README]]
- [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]
- [[PAINEL_IP|PAINEL_IP]]
- [[.github/workflows/ci.yml|ci.yml]]

## Implementação relacionada

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/balance_catalog_loader.gd|balance_catalog_loader.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/game_state_snapshot_processor.gd|game_state_snapshot_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/map_state.gd|map_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/map/region_unlock_flow_processor.gd|region_unlock_flow_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/terrain_processor.gd|terrain_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_processor.gd|auction_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/auction_flow_processor.gd|auction_flow_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/npcs/npc_auction_executor.gd|npc_auction_executor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/npcs/npc_relationship_processor.gd|npc_relationship_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/investment_processor.gd|investment_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/real_estate_valuation_processor.gd|real_estate_valuation_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|monthly_cycle_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/professionals/professional_flow_processor.gd|professional_flow_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/bills_panel.gd|bills_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/bills_management_dialog.gd|bills_management_dialog.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/financial_statement_panel.gd|financial_statement_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/portfolio_panel.gd|portfolio_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/investment_market_dialog.gd|investment_market_dialog.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/venture_returns_panel.gd|venture_returns_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Testes GUT — Godot

O projeto já inclui o add-on GUT em:

- [[02_godot_project/ip---imperio-patrimonial/addons/gut|addons/gut]]

Antes da primeira execução após instalar ou atualizar o add-on, importe as classes:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --import
```

Execute a suíte pelo CLI:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

Os testes ficam em:

- [[02_godot_project/ip---imperio-patrimonial/tests|tests]]

Os arquivos de teste devem estender `GutTest`.

---

# Estado validado

Estado validado em **2026-06-05**:

- **282 testes GUT**
- **2232 asserts**
- todos passando
- **22 testes Python**
- Godot headless inicializa sem erro
- GitHub Actions configurado para rodar contratos de dados, Pytest e suíte GUT em push/PR.

## Cobertura atual

A cobertura atual inclui:

- núcleo;
- calendário do jogo com dia, mês, ano, hora, minuto e segundo persistidos em snapshot/save-load, `GameState.advance_time()`/`GameState.advance_time_seconds()` para avanço intradiário, evento `time_advanced` e propagação nos ciclos diários/mensais/anuais;
- `BalanceCatalogLoader` como ponto único de carga dos CSVs de balanceamento usados pelo `GameState`;
- contrato de dados de balanceamento: `data/balance/*.csv` como fonte canônica, `data/balance/json/*.json` como artefato gerado por `scripts/tools/csv2json.py`, schemas mínimos de CSV validados por pytest e checagem de JSON desatualizado via `csv2json.py --batch --check`;
- `MonthlyCycleProcessor` como domínio do fechamento mensal do jogador e NPCs;
- vendas diárias de comércios (`day_business`/`essential_business`) entrando no caixa pelo ciclo diário e excluídas do pagamento mensal duplicado;
- `AnnualCycleProcessor` como domínio do resumo anual estrutural, ranking básico de NPCs, auditoria anual, sazonalidade turística anual e payload de `year_started`;
- save/load com snapshot/hidratação extraídos para `GameStateSnapshotProcessor`;
- eventos;
- participantes;
- bloqueio legal e falência de NPCs impedindo leilões, crédito, concessões e compra de papéis;
- governança mensal processando NPCs e escalando estado legal por contas atrasadas;
- Ouro como nível numérico 5 na progressão do jogador, mantendo Aprendiz 1, Bronze 2 e Prata 3;
- custo de vida mensal por nível e IPTU calculado apenas sobre ativos imobiliários tributáveis;
- aluguel-caixa residencial em 1% do custo de construção/aquisição, com bruto residencial somando utilidades e IPTU;
- `RealEstateValuationProcessor` como domínio da valorização dinâmica de terrenos e imóveis físicos por crescimento local, população, ocupação, demanda, empregos, degradação e classe do bairro, com aluguel-base acompanhando a valorização pela regra de aluguel já existente;
- custo operacional de comércios/hotéis/negócios até nível 3 com utilidades + IPTU fixos em 70% da base líquida de 1%, sem aluguel residencial;
- leilões;
- `AuctionProcessor` como domínio do Módulo 13 para criação, lance, prazo fixo de 1 dia e fechamento de leilão público/concessão;
- `AuctionFlowProcessor` como domínio do Módulo 13 para validação de lance com caixa/limites e liquidação de leilão público, concessão e venda privada;
- popup de detalhes de leilão/venda privada com contador regressivo em horas/minutos/segundos, botão `Aceitar lance` e `Recusar venda` para o vendedor jogador durante o prazo ativo, e expiração sem transferência se não houver aceite;
- `NpcAuctionExecutor` como executor de rodadas de lances NPC em leilões via fachada pública do `GameState`;
- `NpcRelationshipProcessor` como domínio de relação jogador/NPC, com escala, delta por evento, memória relacional e integração inicial com fechamento de leilões disputados;
- `InvestmentProcessor` como domínio do Módulo 12 para compra, venda, consolidação de posição, valor de mercado, dividendos mensais de ações e precificação dinâmica por desempenho urbano;
- `NotificationManager` emitindo sinais econômicos quando a carteira de papéis ou dividendos muda em patamar relevante, sem gerar ruído para variações pequenas;
- `MapModeSelector` expondo modo **Valor** e `MapGenerator` renderizando heatmap regional de valorização por bairro;
- mercado de papéis e concessões respondendo a prédios ativos, população, demanda comercial, empregos, renda dos ativos e carga separada por energia, água, saneamento, telecom, gás e coleta, com papéis iniciais para todas as concessões essenciais implementadas;
- `TerrainProcessor` como domínio do Módulo 4 para compra de lote, ativo de terreno, construção instantânea e início de obra;
- mapa, lotes, UPT e desbloqueios do Módulo 3, incluindo UPT v0.3 com 11.000 UPT, 1.990 lotes planejados, início pelo bairro mais barato, liberação de 25% da UPT do bairro por rodada, validação dos CSVs de distribuição/adjacência/projetos, `RegionUnlockProcessor` e `RegionUnlockFlowProcessor`;
- mapa visual 50x40 com modo padrão por propriedade/status, API de modos visuais, seletor no HUD, modo Expansão para leitura de estágios territoriais por bairro e `RoadLayer` com ruas locais/avenidas/acessos especiais;
- construção visual limitada ao tamanho do lote, colisão elevada e destaque azul no prédio selecionado;
- navegação do mapa com pan, zoom próximo para inspeção de construção, rotação, foco em lote, retorno ao centro, foco em bairro pelo painel regional e modos `strategic`, `neighborhood_inspection` e `street_inspection`;
- população/demanda;
- negócios;
- receita;
- ciclo semestral de NPC patrimonialista;
- ciclo anual de 365 dias cobrindo calendário, obras, aceleração, leilões, contas individuais/todas, NPCs, expansão territorial e save/load;
- UI de painéis;
- UIManager, PanelRegistry, docks e Dashboard 22A;
- `BillsPanel` como resumo leve de contas pendentes no `RightDock`, com botão para abrir a gestão completa;
- `BillsManagementDialog` como popup central de contas a pagar, com pagamento unitário, pagamento total, scroll de contas e configuração de pagamento automático por tipo;
- `ManagementCenterDialog` e `ManagementLauncherPanel` como Central de Gestão para abrir Contas, Leilões, Banco, Carteira, Empreendimentos, Equipe, Governo, Região e NPCs em popup central;
- popups centrais com conteúdo ancorado no tamanho total da janela para Central, Gestão de Contas, Bolsa Imperial, Governo Imperial, Marco Estratégico e Detalhes de Leilão;
- aba `Equipe` da Central de Gestão abrindo detalhes, contratando/demitindo profissionais, exibindo custo mensal, bônus e alerta de requisito operacional;
- `ProfessionalDetailDialog` com nome civil, retrato, função, capacidade, cobertura e efeitos de cada profissional;
- progressão de contadores alinhada ao documento: Contador N1 no nível 1, N2 no nível 3, N3 no nível 5 e Escritório de Contabilidade no nível 5;
- aba `Região` ordenada pela sequência de início e expansão territorial, com bairro inicial em primeiro lugar e botão `Ver` abrindo janela de detalhes regionais; a média salarial estimada parte de R$ 1.621,00, reajusta 8% ao ano para renda mínima e 4% ao ano para rendas maiores;
- aba `NPCs` com botão de detalhes por oponente e popup dedicado de ficha econômica/estratégica com retrato;
- pagamento total priorizando contas mais antigas e menores quando o caixa é limitado;
- `FinancialStatementPanel`;
- `PortfolioPanel`;
- `PortfolioPanel`/aba `Carteira`, focada em papéis, ações e dividendos;
- popup `Bolsa Imperial`, aberto pela aba `Carteira`, com resumo superior em tabela rolável listando todos os papéis do jogador, valor/dividendo mensal individual, somas de valor/dividendos, análise do papel, preço atual, preço médio comprado quando há posição, posição atual, simulação de ordem, compra e venda de ações;
- `VentureReturnsPanel`/aba `Empreendimentos`, com bruto, custo total mensal (utilidades + IPTU) e líquido por empreendimento construído;
- `LotInfoPanel` e `LotPanelViewModel` exibindo dados financeiros do ativo atual quando o lote já possui construção, sem contaminar a leitura pelo item selecionado no dropdown de nova obra;
- `NotificationManager`;
- governança, incluindo multas como `pending_bills`, carência de atraso, teto de 2% para multa por atraso, teto de 10% do imóvel para falta de profissional e ausência de desconto automático direto no caixa;
- banco/crédito, incluindo `BankProcessor.build_collection_events()` para manter eventos de cobrança fora do `GameState`;
- profissionais, incluindo `ProfessionalFlowProcessor` para contratação/demissão sem regra detalhada no `GameState` e custo mensal validado no fechamento mensal.
- marcos cívicos informativos criados pelo Imperio para bairros com 5.000 habitantes ou mais, persistidos no snapshot e renderizados pelo mapa sem regra visual no `GameState`.

---

# Suítes GUT

| Suíte | Testes |
|---|---:|
| [[02_godot_project/ip---imperio-patrimonial/tests/test_balance.gd|test_balance.gd]] | 1/1 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_advanced.gd|test_balance_advanced.gd]] | 6/6 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_annual_cycle.gd|test_annual_cycle.gd]] | 1/1 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_auction_flow_processor.gd|test_auction_flow_processor.gd]] | 2/2 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_balance_data.gd|test_balance_data.gd]] | 51/51 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_bank_processor.gd|test_bank_processor.gd]] | 25/25 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_core_systems.gd|test_core_systems.gd]] | 33/33 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_full_screen_functions.gd|test_full_screen_functions.gd]] | 14/14 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_investment_processor.gd|test_investment_processor.gd]] | 13/13 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_npc_auction_executor.gd|test_npc_auction_executor.gd]] | 1/1 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_participants.gd|test_participants.gd]] | 14/14 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_player_6month_cycle.gd|test_player_6month_cycle.gd]] | 1/1 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_professionals.gd|test_professionals.gd]] | 28/28 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_revenue.gd|test_revenue.gd]] | 2/2 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_ui_panels.gd|test_ui_panels.gd]] | 75/75 |
| [[02_godot_project/ip---imperio-patrimonial/tests/test_ui_manager_22a.gd|test_ui_manager_22a.gd]] | 15/15 |
| **Total** | **282/282** |

## Suíte focada — painéis e dashboard 22A

Use esta suíte durante ajustes de interface, docks, painéis do `RightDock`, Dashboard e `PanelRegistry`:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd -gexit
```

Estado validado em **2026-06-05**:

- `test_ui_panels.gd`: **75/75 testes**, **453 asserts**, todos passando.
- `test_professionals.gd`: **28/28 testes**, **97 asserts**, todos passando.
- `test_professionals.gd` + `test_ui_panels.gd` + `test_ui_manager_22a.gd`: **117/117 testes**, **781 asserts**, todos passando.
- A contagem oficial consolidada fica na seção **Estado validado** deste README.

Essa suíte cobre:

- inicialização de `BillsPanel`, `FinancialStatementPanel`, `PortfolioPanel`, `VentureReturnsPanel` e `NotificationManager`;
- `BillsPanel` com resumo leve de contas pendentes e abertura do popup de gestão;
- `BillsManagementDialog` com pagamento individual sem quitar todas as pendências;
- `BillsManagementDialog` com listas longas de contas pendentes, resumo atualizado e pagamento total;
- configuração de pagamento automático por categoria no popup de contas;
- Central de Gestão abrindo páginas internas, lançador no `RightDock`, conteúdo ancorado na popup inteira e percurso integrado por Contas, Leilões, Banco, Carteira, Empreendimentos, Equipe, Governo, Região e NPCs;
- detalhes de venda privada com contador regressivo e botões de decisão do vendedor habilitados durante o prazo ativo de 1 dia;
- aba `Região` usando a ordem de início/expansão para leitura territorial e popup `Ver` com população, ocupação, média salarial estimada por salário mínimo/reajuste anual, empregos, demanda, UPT, lotes e risco;
- aba `NPCs` com popup de detalhes por oponente;
- `NotificationManager` não gera toast de `day_started`/Novo dia durante aceleração;
- `NotificationManager` ignora notícias da Gazeta marcadas como `toast_visible=false`, evitando toast duplicado de construção;
- abertura de painéis pelo `UIManager`;
- `PanelRegistry` com cenas existentes e script no nó raiz;
- Dashboard fixo no `LeftDock`;
- Dashboard com status e ação sugerida nos cards estratégicos;
- conteúdo estratégico no `RightDock`;
- `LotInfoPanel` com blocos de leitura e ação sugerida;
- `LotInfoPanel` mostrando bruto, custo total e líquido do ativo já construído;
- aba `Carteira` no `RightDock`, listando papéis/ações possuídos, dividendos mensais e catálogo disponível;
- popup `Bolsa Imperial` da aba `Carteira`, com resumo em tabela rolável por papel possuído, totais, análise, simulação, compra e venda de ações;
- aba `Empreendimentos` no `RightDock`, listando bruto, utilidades + IPTU e líquido mensal por empreendimento;
- ausência de legenda fixa do mapa quando ela não corresponde claramente ao visual real;
- seletor de modo visual do mapa ligado ao mapa real;
- navegação do mapa com foco em lote, inspeção próxima e foco em bairro pelo painel Região;
- gavetas recolhíveis sem destruir nodes;
- docks recolhidos sem fundo lateral/película;
- runtime da cena principal sem `PanelManager` legado.
- guardas de remoção para `MainHUD`, `PanelManager`, `PanelTab` e cenas temporárias de layout.

---

# Nota técnica

`test_core_systems.gd` cobre a regra de multas de governança via ajuste em:

- [[02_godot_project/ip---imperio-patrimonial/scripts/core/governance_processor.gd|governance_processor.gd]]

A função `_check_late_bills()` agora respeita a carência configurada antes de multar contas antigas, com teto de 2% do valor da dívida. Multas de governança entram como `pending_bills` de tipo `governance_fine`, sem desconto automático direto no caixa, e a conta de origem é marcada para evitar multa repetida sobre a mesma pendência. Multas por falta de profissional dependem de ativo construído que declare a exigência e respeitam teto de 10% do valor do imóvel afetado. NPCs bloqueados ou falidos também são cobertos por regressão operacional, e o processamento mensal de governança valida escalada legal de NPC por conta atrasada.

---

# Testes Python de balanceamento

Os testes Python de balanceamento devem ser executados na raiz do repositório:

```bash
.venv/bin/python -m pytest -q
```

Estado validado em **2026-06-05**:

- **22 testes Python**
- schemas mínimos dos 22 CSVs de balanceamento
- espelho dos CSVs em `res://data/balance/`
- JSONs gerados atualizados a partir dos CSVs canônicos

## Arquivos relacionados

- [[tests/test_balance.py|test_balance.py]]
- [[requirements|requirements.txt]]

---

# Comandos rápidos

## Regra operacional

Por padrão, mudanças pontuais devem rodar apenas testes focados nos módulos/fluxos afetados. A suíte GUT completa fica para o GitHub Actions após commit/push ou Pull Request.

Rodar a suíte completa localmente apenas quando o usuário pedir, quando houver mudança transversal, quando o CI exigir investigação, ou quando for necessário atualizar contagens globais nos documentos.

Regra normativa: [[docs/regras/regras_validacao_testes|Regras de Validação e Testes]].

## GUT

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit
```

## Painéis e Dashboard 22A

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd -gexit
```

## Pytest

```bash
.venv/bin/python -m pytest -q
```

## JSONs gerados de balanceamento

```bash
python3 scripts/tools/csv2json.py --batch --check
```

## Godot headless

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit
```

## CI GitHub Actions

O workflow em `.github/workflows/ci.yml` roda em `push` para `main` e em `pull_request`:

- `python3 scripts/tools/csv2json.py --batch --check`
- `python3 -m pytest -q`
- `godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit` — 282 testes, 2232 asserts.
- checkout com Git LFS no job Godot para baixar imagens e demais assets binários antes do import.

Para impedir integração com CI quebrado, proteja a branch `main` no GitHub e marque como obrigatórios os checks:

- `Pytest and balance data contracts`
- `Godot GUT suite`
