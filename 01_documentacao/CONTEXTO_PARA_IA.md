---
tipo: contexto_ia
status: vigente
prioridade_documental: 1
projeto: IP — Império Patrimonial
documento_normativo: true
usar_como_fonte_principal_para_ia: true
ultima_atualizacao: 2026-06-05
---

# Contexto para IA — IP: Império Patrimonial

Este arquivo orienta qualquer IA usada no projeto, incluindo GitHub Copilot, Codex, ChatGPT, Continue e modelos via API.

Este documento deve ser lido primeiro por qualquer agente de código ou IA de apoio antes de analisar, modificar, gerar ou refatorar arquivos do projeto.

## Documentos centrais relacionados

- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO|SUMARIO_MODULO6_IMPLEMENTACAO]]
- [[PAINEL_IP|PAINEL_IP]]
- [[11_modulos/ORDEM_DE_IMPLEMENTACAO|ORDEM_DE_IMPLEMENTACAO]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]
- [[docs/referencias/comparativo_monopoly_tycoon_ip|Comparativo Monopoly Tycoon x IP]]
- [[docs/referencias/api_dominio_refcounted|API de Domínio RefCounted e Fluxos Técnicos]]
- [[docs/referencias/pipeline_assets_godot46|Pipeline de Importação de Assets — Godot 4.6]]

## Fonte principal

A fonte principal de arquitetura, regras e visão consolidada do projeto é:

- [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]

## Documento histórico

O arquivo abaixo é **histórico** e não deve ser usado como fonte obrigatória:

- [[01_documentacao/historico/PLANEJAMENTO_IP_HISTORICO|PLANEJAMENTO_IP_HISTORICO]]
- [[01_documentacao/historico/checklists/MVP_HISTORICO|MVP_HISTORICO]]
- [[01_documentacao/historico/checklists/issues_todo_HISTORICO|issues_todo_HISTORICO]]
- [[01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO|Guia histórico — Órgãos do Governo Imperial no mapa]]

Ele contém rascunhos, conversas e decisões antigas que já foram consolidadas nos documentos atuais.

Consultar apenas se for necessário rastrear a origem de uma decisão antiga.

Em caso de conflito, **ignorar o histórico** e seguir os documentos vigentes.

## Módulos oficiais

A implementação deve seguir os módulos oficiais definidos em:

- [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]

Esta é a taxonomia única vigente: **24 módulos oficiais**.

## Arquivos de apoio

- [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
- [[11_modulos/REGRAS_GERAIS|REGRAS_GERAIS]]
- [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
- [[01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO|SUMARIO_MODULO6_IMPLEMENTACAO]]
- [[docs/modulos/_index|Índice de Módulos]]
- [[docs/submodulos/_index|Índice de Submódulos]]
- [[docs/regras/_index|Índice de Regras]]
- [[docs/status_modulos_implementacao|Status dos Módulos]]
- [[docs/referencias/comparativo_monopoly_tycoon_ip|Comparativo Monopoly Tycoon x IP]]
- [[docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial|Guia — Refinamento visual do bairro inicial]]
- [[docs/regras/regras_validacao_testes|Regras de Validação e Testes]]
- [[docs/referencias/api_dominio_refcounted|API de Domínio RefCounted e Fluxos Técnicos]]
- [[docs/referencias/pipeline_assets_godot46|Pipeline de Importação de Assets — Godot 4.6]]

## Regra de prioridade

Em caso de conflito entre arquivos, seguir esta ordem:

1. [[01_documentacao/CONTEXTO_PARA_IA|CONTEXTO_PARA_IA]]
2. [[PAINEL_IP|PAINEL_IP]]
3. [[11_modulos/ORDEM_DE_IMPLEMENTACAO|ORDEM_DE_IMPLEMENTACAO]]
4. [[docs/status_modulos_implementacao|Status dos Módulos]]
5. [[01_documentacao/DOCUMENTACAO_MESTRE_IP|DOCUMENTACAO_MESTRE_IP]]
6. [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]]
7. [[11_modulos/ARVORE_DE_MODULOS|ARVORE_DE_MODULOS]]
8. [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]]
9. [[01_documentacao/SUMARIO_MODULO6_IMPLEMENTACAO|SUMARIO_MODULO6_IMPLEMENTACAO]]
10. `docs/modulos/*` e `docs/regras/*`
11. `data/*`
12. Código atual validado

Os documentos históricos em `01_documentacao/historico/` **não entram** na ordem obrigatória.

Observação: para contagem e nomes de módulos, [[11_modulos/MODULOS_OFICIAIS_IP|MODULOS_OFICIAIS_IP]] prevalece sobre listas antigas de 20 ou 23 módulos.

## Regra de guias vivos

Para evitar múltiplos checklists concorrentes, apenas dois arquivos devem ser mantidos como guias vivos de implementação/localização:

- [[PAINEL_IP|PAINEL_IP]] — painel oficial de navegação e localização do projeto, útil no Obsidian.
- [[11_modulos/ORDEM_DE_IMPLEMENTACAO|ORDEM_DE_IMPLEMENTACAO]] — guia oficial de sequência prática de implementação.

O status detalhado por módulo deve continuar em [[docs/status_modulos_implementacao|Status dos Módulos]].

Não recriar `11_modulos/MVP.md` nem `issues_todo.md` como guias ativos. Eles foram movidos para:

- [[01_documentacao/historico/checklists/MVP_HISTORICO|MVP_HISTORICO]]
- [[01_documentacao/historico/checklists/issues_todo_HISTORICO|issues_todo_HISTORICO]]

Guias de implementação específicos devem permanecer ativos apenas enquanto orientam trabalho atual. Quando concluídos, devem ser movidos para `01_documentacao/historico/guias/` e referenciados em `PAINEL_IP.md`, `11_modulos/ORDEM_DE_IMPLEMENTACAO.md` ou no módulo/submódulo afetado.

---

# Regra operacional vigente — Validação e testes

Para mudanças pontuais, a IA deve executar apenas os testes focados nos arquivos, módulos e fluxos afetados pela alteração.

- Não rodar a suíte GUT completa por padrão.
- Rodar suíte GUT completa apenas quando o usuário pedir explicitamente, quando houver mudança ampla de arquitetura/contrato transversal, ou quando for necessário atualizar contagens globais em documentos de validação.
- Ao commitar e enviar para o GitHub, considerar que o GitHub Actions executará a validação completa configurada no CI.
- Se a mudança altera dados de balanceamento CSV/JSON, rodar também `python3 scripts/tools/csv2json.py --batch --check`.
- Se a mudança altera scripts Python, contratos de dados ou ferramentas, rodar o recorte Pytest correspondente ou `.venv/bin/python -m pytest -q` quando o escopo exigir.
- Antes de finalizar alterações locais, rodar `git diff --check`.
- Não atualizar números globais de testes nos documentos sem uma execução completa feita especificamente para esse fim.

Detalhamento normativo: [[docs/regras/regras_validacao_testes|Regras de Validação e Testes]].

---

# Regra arquitetural vigente — GameState como orquestrador fino

A regra foi consolidada durante a implementação do Módulo 6, mas vale para todo código novo do projeto.

- `GameState.gd` **não deve conter lógica de domínio inline**.
- `GameState.gd` é o **orquestrador fino**: chama módulos, armazena/encaminha estado, coordena resultados e emite eventos.
- Toda lógica de domínio deve estar em scripts especializados, preferencialmente classes `RefCounted` com métodos estáticos quando não precisarem de estado persistente.
- Cada módulo de domínio recebe dados, processa regras e retorna resultado.
- O `GameState` coordena a aplicação desse resultado no estado global.
- O padrão preferencial é: módulos especializados, testáveis, sem dependência desnecessária de cena/UI/engine.
- `EventBus` deve ser usado para comunicação entre módulos, UI, Gazeta e notificações.

## Exemplos de módulos de domínio

- [[02_godot_project/ip---imperio-patrimonial/scripts/population/population_system.gd|PopulationSystem]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/regional_jobs.gd|RegionalJobs]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/population/regional_decay.gd|RegionalDecay]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|EconomyProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|MonthlyCycleProcessor]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|Calendar]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|Participant]]

## Regra prática

```text
UI / NPC / sistema
→ chama método público do GameState
→ GameState chama módulo especializado
→ módulo calcula/valida a regra
→ GameState aplica resultado no estado global
→ GameState emite evento pelo EventBus
→ UI, Gazeta, notificações e outros módulos reagem
```

## Regra arquitetural vigente — MapGenerator como coordenador visual

`MapGenerator.gd` deve seguir o mesmo princípio de coordenação fina, aplicado ao mapa visual.

- `MapGenerator.gd` é o coordenador visual do mapa: cria materiais, compõe camadas, encaminha eventos visuais e aplica nível de detalhe.
- Regras territoriais e econômicas continuam em `MapState`, `RegionUnlockProcessor`, processadores de domínio e dados em `data/*`.
- Camadas visuais especializadas devem ficar em scripts próprios do Módulo 3, como `road_layer_builder.gd`, `quadra_layer_builder.gd`, `neighborhood_sector_layer_builder.gd`, `neighborhood_context_layer_builder.gd`, `region_cover_builder.gd` e `strategic_landmark_layer_builder.gd`.
- Builders visuais podem consumir fachadas simples expostas pelo `MapGenerator`, mas não devem depender diretamente de `GameState` quando a informação puder ser encaminhada pelo coordenador visual.
- `MapGenerator` não deve voltar a concentrar lógica extensa de ruas, quadras, setores, marcos, construções ou decoração procedural quando essa lógica puder ser isolada em submódulo visual.

---

# Estado atual do projeto

O projeto está em **Godot 4.6.3** com **GDScript**.

Já existe um protótipo funcional com:

- mapa 3D simples com lotes ligados a bairro, classe, vocação, zona e tipo de lote;
- lotes clicáveis;
- seleção de terreno;
- compra de terreno;
- leilão público imperial básico para lotes;
- HUD principal;
- caixa;
- patrimônio;
- data;
- construção instantânea de compatibilidade e obra em andamento por prazo;
- renda mensal;
- avanço de dias e meses;
- núcleo separado em [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]], [[02_godot_project/ip---imperio-patrimonial/scripts/core/monthly_cycle_processor.gd|monthly_cycle_processor.gd]], [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]], [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]] e [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]];
- entidade-base de participante em [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]];
- contas pendentes (`pending_bills`) geradas mensalmente no fluxo do `MonthlyCycleProcessor`, usando `EconomyProcessor.generate_monthly_bills()` — custo de vida, utilidades, IPTU e IR;
- sistema bancário do Módulo 11 via `BankProcessor`: análise de crédito, score, empréstimos, financiamentos, garantias básicas, amortização SAC, cobrança mensal, inadimplência, bloqueio de crédito, eventos emitidos pelo `GameState` e painel genérico `BankPanel.tscn`;
- governança mensal do Módulo 15 via `GovernanceProcessor`: multas por contas atrasadas, penalidade/bônus de reputação institucional, escalada de estado legal, multa por ausência de profissionais obrigatórios e eventos de governança emitidos pelo `GameState`;
- penalidades iniciais do Módulo 16 via `Participant`: estados legais `regular`, `notificado`, `restrito`, `bloqueado` e `falido`, com restrições operacionais para concessões, crédito, leilões e investimentos conforme o caso;
- reputação funcional do Módulo 19 via `Participant.adjust_reputation()`: reputação institucional afeta concessões e governança; reputação empresarial afeta crédito e score bancário; reputação regional ainda é futura;
- IPTU não usa patrimônio líquido total: a existência/isenção do imposto respeita ativos imobiliários tributáveis, e a cobrança mensal usa `Participant.calculate_monthly_property_tax()` somando a parcela anual fixada em cada ativo;
- custo de vida mensal via `EconomyProcessor.calculate_living_cost()`: base de R$ 1.621,00, aumento de 30% nos níveis 2 e 3, e 50% nos níveis 4 e 5;
- regra econômica atual de imóveis residenciais: casa simples usa aluguel-caixa de 30% do salário mínimo base; kitnets usam 27% do salário mínimo por unidade alugada; condomínios usam 52% do salário mínimo por apartamento alugado. Unidade/apartamento/casa alugada mantém o aluguel definido pela regra do imóvel; a quantidade de moradores não reduz nem aumenta o aluguel além da ocupação já definida. Utilidades usam consumo equivalente por moradores contra a média do imóvel (`utility_consumption`/pessoas médias por unidade): unidade vaga não consome, menos moradores reduzem utilidades e mais moradores aumentam proporcionalmente; IPTU residencial é 0,6% ao ano sobre o valor de venda atual do imóvel, dividido em 12 parcelas mensais. O valor de venda atual já soma terreno + construção + valorização ou desvalorização do bairro/área. O IPTU é recalculado na virada de cada ano e a parcela mensal fica fixa durante os 12 meses daquele ano fiscal;
- `Participant` com `add_pending_bill()`, `pay_pending_bills()`, `get_pending_bills_total()`;
- `GameState` expõe `get_player_pending_bills()`, `get_player_pending_bills_total()`, `pay_player_pending_bills()`;
- NPCs pagam contas automaticamente; jogador paga manualmente;
- UI nova 22A com `UIManager`, `PanelRegistry`, `TopBar`, `LeftDock`, `RightDock`, `BottomStatusBar`, `ToastLayer` e `ModalLayer`;
- `MainHUD.tscn` e `main_hud.gd` foram removidos do runtime e do projeto ativo; referências restantes devem ser tratadas apenas como histórico documental;
- `PanelManager`, `PanelTab`, `test_label.tscn` e `test_minimal.tscn` foram removidos do projeto ativo; referências restantes devem ser tratadas apenas como histórico documental;
- `NotificationManager` como autoload com notificações toast;
- `BillsPanel` — painel de contas pendentes com pagamento;
- `FinancialStatementPanel` — extrato financeiro com filtros;
- `PortfolioPanel` — painel de Carteira para papéis, ações e dividendos;
- `VentureReturnsPanel` — painel de Empreendimentos para imóveis e negócios construídos;
- jogador como entidade real em `GameState.player`;
- coleção inicial de 12 NPCs em `GameState.npcs`;
- save/load de participantes;
- extrato financeiro básico;
- regras iniciais de nível, limites, reputação, estado legal e bloqueio de operações;
- população/demanda regional inicial;
- renda comercial ajustada por demanda regional;
- catálogo inicial de ativos com porte, maturação e risco;
- NPC patrimonialista inicial com ciclo testado de 6 meses;
- Gazeta básica com notícias automáticas iniciais;
- GUT instalado em `res://addons/gut` e suíte Godot validada;
- dados estruturados de NPCs em `data/npcs/` e no espelho do projeto Godot.

## Arquivos de implementação relacionados

- [[02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd|game_state.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/event_bus.gd|event_bus.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/calendar.gd|calendar.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/economy_processor.gd|economy_processor.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd|persistence.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/participants/participant.gd|participant.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/gazeta/gazeta.gd|gazeta.gd]]

---

# NPCs e participantes

O Módulo 2 guarda os dados comuns de participante:

- jogador;
- NPC;
- caixa;
- patrimônio;
- renda;
- nível;
- reputação;
- ativos;
- dívidas;
- profissionais;
- extrato financeiro;
- restrições;
- estado legal.

O Módulo 14 guarda o comportamento específico de NPC:

- personalidade;
- eficiência;
- rivalidade;
- parceria;
- falas públicas;
- falência;
- substituição.

NPCs e jogador devem seguir as mesmas regras-base.

Personalidade e eficiência alteram decisão, prioridade, timing e risco, mas não criam dinheiro mágico nem permitem ignorar limites do jogo.

## Fontes atuais

- [[docs/modulos/participantes|Participantes]]
- [[docs/modulos/mapa|Mapa]]
- [[docs/modulos/populacao_demanda|População e Demanda]]
- [[docs/modulos/leiloes|Leilões]]
- [[docs/modulos/npcs|NPCs]]
- [[docs/submodulos/mapa/_index|Submódulos — Mapa]]
- [[docs/submodulos/npcs/_index|Submódulos — NPCs]]
- [[data/npcs/personalities.json|NPCs — Personalidades]]
- [[data/npcs/personality_efficiencies.json|NPCs — Eficiências]]
- [[data/npcs/relationship_rules.json|NPCs — Relações e Rivalidades]]
- [[data/participants/progression_rules.json|Participantes — Progressão]]

---

# Diretrizes para implementação

- Não inventar sistemas fora da documentação sem registrar.
- Consultar [[01_documentacao/REGRAS_GERAIS_IP|REGRAS_GERAIS_IP]] quando a tarefa envolver regras transversais como leilões, NPCs, turismo, governança, profissionais, precificação ou utilidades.
- Implementar uma mudança por vez.
- Preservar a arquitetura modular.
- **GameState é orquestrador, não depósito de lógica.**
- Módulos de domínio devem ficar em classes `RefCounted` estáticas quando possível.
- Priorizar o MVP jogável.
- Usar dados externos em JSON/CSV quando fizer sentido.
- Evitar assets externos pesados no início.
- Usar formas simples/procedurais enquanto o jogo estiver em protótipo.
- Manter jogador e NPCs sob regras-base semelhantes.
- Sempre considerar integração com tempo, caixa, patrimônio, notificações e módulos futuros.

---

# Arquitetura da UI — Módulo 22

A UI foi consolidada no fluxo 22A. A cena principal mantém apenas a camada nova em uso.

## Camada antiga — não instanciada no runtime principal

- `CanvasLayer UI (layer=0)`: permanece na cena como camada reservada, sem `MainHUD`, `PanelManager` ou painéis legados criados por `main.gd`.
- **MainHUD**: removido como cena/script ativo; manter apenas menções históricas em documentos de sessão.
- **PanelManager/PanelTab**: removidos como scripts ativos; manter apenas menções históricas em documentos de sessão.
- **LotInfoPanel**: instanciado pelo `UIManager` a partir do `PanelRegistry` e entregue ao `RightDock`; não há mais reparenteamento de instância legada.
- Demais painéis são instanciados sob demanda pelo `UIManager`.

## Camada nova — 22A.1.13 — Cockpit com indicadores legíveis e ações sugeridas

- `CanvasLayer NewUI (layer=5)`: TopBar, LeftDock, RightDock, BottomStatusBar.
- `CanvasLayer ToastLayer (layer=10)`: notificações toast.
- `CanvasLayer ModalLayer (layer=20)`: modais com overlay.
- Controlada pelo autoload `UIManager`.
- `TopBar`: exibe caixa, patrimônio, renda, ativos, data completa (`Ano X, Mês Y, Dia Z`) e comando `Avançar Dia` em formato compacto com ícones.
- `BottomStatusBar`: exibe estado legal, alertas, NPCs e resumo do dia com rótulos visuais legíveis.
- `Avancar Dia`: chama `GameState.advance_day()` e atualiza a UI pelos eventos pós-processamento `day_ended`/`day_advanced`.
- `LeftDock`: gaveta lateral esquerda; aberta mostra o `DashboardPanel`, fechada preserva o dashboard e exibe apenas seta `>`.
- `RightDock`: gaveta lateral direita; aberta mostra o painel de conteúdo/lote, fechada preserva o painel ativo e exibe apenas seta `<`.
- Quando recolhidos, `LeftDock` e `RightDock` ocultam o fundo lateral para não criar película sobre o mapa; apenas a seta permanece visível.
- Ao abrir lote ou conteúdo via `UIManager.open_right_panel()`, o `RightDock` expande automaticamente se estiver recolhido.
- `DashboardPanel`: cards em grade responsiva e scroll horizontal desativado; diferencia dado neutro, alerta e ação sugerida para reduzir interpretação manual do jogador.
- `LotInfoPanel`: organizado em blocos de Identificação, Situação, Vocação e Ações, com ação sugerida para compra, leilão, construção ou acompanhamento.
- Painéis ajustados ao `RightDock`: Contas, Extrato, Carteira, Empreendimentos, Região, Gazeta, NPCs e Leilões.
- `PortfolioPanel`/aba `Carteira`: mostra papéis/ações possuídos, dividendos mensais e catálogo disponível do Módulo 12.
- `VentureReturnsPanel`/aba `Empreendimentos`: mostra bruto, custo total mensal (utilidades + IPTU) e líquido por empreendimento construído.
- `RegionalInfoPanel`: cabeçalho fixo de colunas, rolagem apenas nas linhas de bairros.
- `AuctionDetailDialog`: popup central em modo paisagem para leilão de lote/imóvel e concessão; mostra dados do leilão, ativo, preço/lance, custos e projeção de lucro bruto/líquido.
- `AuctionsPanel.tscn`, `NPCPanel.tscn`, `PortfolioPanel.tscn` e `VentureReturnsPanel.tscn`: devem manter `script = ExtResource(...)` no nó raiz; o teste do `PanelRegistry` valida isso.

## Estilo visual inspirado no mockup

- Fundo: `#0D0D0F`
- Ouro: `#C9A84C`
- Pergaminho: `#EDE6D6`
- Muted: `#9A9080`
- Docks: borda dourada sutil com `StyleBoxFlat` e `border_color = #7A622A`
- Background dos docks: `Color(0.051, 0.051, 0.059, 0.55)`
- Abas dos docks:
- inativo: `#9A9080`
- ativo/gold: `#C9A84C`
- TopBar:
- texto: `#EDE6D6`
- `font_size = 14`
- background alpha `0.96`
- BottomStatusBar:
- texto: `#C4B896`
- `font_size = 12`
- `ModalLayer`: invisível por padrão, aparece apenas ao abrir modal.

## Suíte focada de painéis e dashboard

Executar após qualquer ajuste de `UIManager`, `PanelRegistry`, docks, Dashboard ou painéis do `RightDock`:

```bash
godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd -gexit
```

Estado histórico validado em 2026-06-02:

- 66/66 testes;
- 444 asserts;
- todos passando.

## Fluxo de clique no lote

```text
Map → lot_selected signal
→ main.gd._on_lot_selected(lot)
→ UIManager.open_lot_panel(lot)
→ PanelRegistry["lot_info"] instancia LotInfoPanel
→ RightDock.show_panel("lot_info", panel_instance)
→ LotInfoPanel.show_lot(lot)
```

## Componentes-base da nova UI

| Script | Tipo | Função |
|---|---|---|
| [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/ui_manager.gd|ui_manager.gd]] | `Node` autoload | Controlador central: abre/fecha painéis, gerencia contexto |
| [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/panel_registry.gd|panel_registry.gd]] | `RefCounted` | Catálogo de 12 painéis registrados com id, título, dock e cena |
| [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/panel_state.gd|panel_state.gd]] | `RefCounted` | Estado individual de painel |
| [[02_godot_project/ip---imperio-patrimonial/scripts/ui/core/dock_manager.gd|dock_manager.gd]] | `RefCounted` | Gerencia painel ativo em cada dock |

## Painéis e layout relacionados

- `main_hud.gd` removido do projeto ativo; ver histórico apenas nos documentos de sessão antigos.
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/lot_info_panel.gd|lot_info_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/regional_info_panel.gd|regional_info_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/bills_panel.gd|bills_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/financial_statement_panel.gd|financial_statement_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/portfolio_panel.gd|portfolio_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/venture_returns_panel.gd|venture_returns_panel.gd]]
- [[02_godot_project/ip---imperio-patrimonial/scripts/ui/notification_manager.gd|notification_manager.gd]]

---

# Regra: class_name vs Autoload

No Godot 4, autoloads são carregados antes de scripts com `class_name`.

Para evitar:

```text
Parse Error: Could not find type
```

seguir esta regra:

- scripts `RefCounted` que têm dependências **não usam `class_name`**;
- usar `preload` explícito com duck typing;
- variáveis podem ficar sem tipo quando o tipo depende de script carregado por `preload`;
- scripts que estendem `Node`, como os de layout, podem usar `class_name` livremente.

Exemplo:

```gdscript
# Em ui_manager.gd (autoload):
const _PanelStateScript = preload("res://scripts/ui/core/panel_state.gd")
var state = _PanelStateScript.create(panel_id, dock_id, context)
```

## Autoloads — ordem atual

```ini
[autoload]
GameState="*res://autoload/game_state.gd"
EventBus="*res://scripts/core/event_bus.gd"
Gazeta="*res://scripts/gazeta/gazeta.gd"
Persistence="*res://scripts/core/persistence.gd"
NotificationManager="*res://scripts/ui/notification_manager.gd"
UIManager="*res://scripts/ui/core/ui_manager.gd"
```

---

# Diretrizes para IA de código

Este projeto pode ser editado por IAs de código como Continue, Codex, Copilot, ChatGPT e modelos via API.

Ao atuar como agente de código, a IA deve:

- ler primeiro este arquivo;
- respeitar a ordem de prioridade documental;
- identificar qual módulo oficial será afetado antes de alterar código;
- implementar uma mudança por vez;
- evitar refatorações grandes sem necessidade explícita;
- não reescrever arquitetura existente sem motivo claro;
- não criar sistema novo sem registrar na documentação;
- preservar o padrão do `GameState.gd` como orquestrador fino;
- extrair lógica de domínio para scripts especializados;
- manter jogador e NPCs sob as mesmas regras-base;
- preservar a regra de `class_name` vs Autoload;
- preservar compatibilidade com UI, testes e save/load sempre que possível;
- rodar ou indicar os testes afetados após alterações.

## Uso recomendado de modelos

Para tarefas de análise profunda, arquitetura, bugs complexos, regras econômicas ou integração entre módulos, usar preferencialmente modelo com modo de raciocínio/thinking/reasoner.

Para tarefas simples de documentação, ajustes pequenos, refatoração local ou correções diretas, usar modelo rápido quando disponível.

---

# MVP prioritário

Priorizar primeiro:

1. mapa;
2. regiões;
3. terrenos;
4. compra;
5. construção;
6. renda;
7. custos;
8. população básica;
9. demanda básica;
10. NPCs simples;
11. leilão público simples;
12. notificações básicas;
13. governança básica;
14. Gazeta simples.

## Módulos diretamente relacionados ao MVP

- [[docs/modulos/nucleo|Módulo 1 — Núcleo]]
- [[docs/modulos/participantes|Módulo 2 — Participantes]]
- [[docs/modulos/mapa|Módulo 3 — Mapa]]
- [[docs/modulos/terrenos|Módulo 4 — Terrenos e Construções]]
- [[docs/modulos/populacao_demanda|Módulo 6 — População e Demanda]]
- [[docs/modulos/negocios_catalogo|Módulo 8 — Negócios e Catálogo]]
- [[docs/modulos/leiloes|Módulo 13 — Leilões]]
- [[docs/modulos/npcs|Módulo 14 — NPCs]]
- [[docs/modulos/governanca|Módulo 15 — Governança]]
- [[docs/modulos/profissionais|Módulo 17 — Profissionais]]
- [[docs/modulos/gazeta|Módulo 20 — Gazeta]]
- [[docs/modulos/notificacoes|Módulo 21 — Notificações]]
- [[docs/modulos/interface|Módulo 22 — Interface]]

---

# Validação atual

## Comandos

```bash
# Testes GUT
godot --headless --path 02_godot_project/ip---imperio-patrimonial \
--script addons/gut/gut_cmdln.gd -gdir=res://tests -gexit

# Testes Python
.venv/bin/python -m pytest -q

# Inicialização headless Godot
godot --headless --path 02_godot_project/ip---imperio-patrimonial --quit
```

## Último estado validado

- 282 testes GUT;
- 2232 asserts;
- 22 testes pytest;
- inicialização headless sem erro.

Observação: contagens globais só devem ser atualizadas após execução completa feita especificamente para validação global. Em mudanças pontuais, registrar apenas os testes focados executados.

## Última atualização registrada

**Validação 2026-06-02 — estrutura modular, mapa, UI 22A e ciclo econômico**

- fechamento mensal financeiro do jogador e NPCs foi extraído para `scripts/core/monthly_cycle_processor.gd`;
- `GameState.advance_day()` continua como orquestrador fino, coordenando população, receitas, bancos, governança, NPCs, autosave e eventos;
- teste direto de `MonthlyCycleProcessor` adicionado em `test_core_systems.gd`;
- testes de mapa/NPC isolados contra estado global já alterado;
- suíte GUT completa validada: 202 testes, 1516 asserts;
- `MainHUD.tscn` e `main_hud.gd` foram removidos;
- `main.gd` não instancia `MainHUD`;
- `PanelManager`, `PanelTab`, `test_label.tscn` e `test_minimal.tscn` foram removidos;
- `main.gd` não instancia `PanelManager`;
- `DashboardPanel` abre fixo no `LeftDock` com a tela Resumo inicial;
- `DashboardPanel` mostra status/alerta e ação sugerida em cards estratégicos;
- `TopBar` usa indicadores compactos com ícones para caixa, patrimônio, renda, ativos e data;
- `BottomStatusBar` usa rótulos visuais para estado legal, alertas, NPCs e resumo do dia;
- `LeftDock` e `RightDock` podem ser recolhidos sem destruir nodes ou perder contexto;
- docks recolhidos não desenham mais fundo lateral escuro;
- `RightDock` concentra os links de navegação e abre Lote, Extrato, Contas e demais painéis;
- `LotInfoPanel` nasce pelo `PanelRegistry`;
- `LotInfoPanel` organiza lote em Identificação, Situação, Vocação e Ações, com ação sugerida;
- `BillsPanel`, `FinancialStatementPanel`, `PortfolioPanel`, `VentureReturnsPanel`, `RegionalInfoPanel`, `GazetaPanel`, `NPCPanel` e `AuctionsPanel` foram ajustados ao layout responsivo do `RightDock`;
- cenas de Carteira, Empreendimentos, NPCs e Leilões tiveram script no nó raiz registrado para evitar `PanelContainer` vazio;
- `AuctionDetailDialog` registrado como ficha visual de leilão para lote/imóvel e concessão;
- suíte focada de painéis/dashboard registrada: 66 testes, 444 asserts;
- estilo mockup aplicado;
- borda dourada;
- texto parchment;
- fluxo de lote roteado via `UIManager.open_lot_panel() → RightDock`.

Documentação atualizada: **2026-06-02**.
