# Submódulo 22.3 — Painéis

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Painéis de lote, participante, ativo, NPC e evento.

## Estado atual

- Parcial funcional.
- Painéis novos devem ser registrados no `PanelRegistry` e abertos pelo `UIManager`.
- `LeftDock` mantém o `DashboardPanel` fixo como Resumo inicial, sem duplicar os links de navegação.
- `RightDock` concentra navegação, leitura e ação: Lote, Contas, Extrato, Carteira, Empreendimentos, Região, Gazeta, NPCs, Leilões, Banco, Equipe e Governança.
- `DashboardPanel` consolida funcionalidades já existentes no backend: bancos/crédito, profissionais, governança, investimentos, concessões, contas, leilões, NPCs, regiões e Gazeta.
- `DashboardPanel` diferencia dados neutros de alertas e próximos passos: status de contas, estado legal, score/reputação e ações sugeridas aparecem no próprio resumo.
- Os dois docks são gavetas laterais recolhíveis. Fechar uma gaveta apenas oculta o conteúdo e reduz a largura; o node aberto, dados e lote selecionado continuam vivos.
- O botão/seta do `LeftDock` usa `<` quando aberto e `>` quando fechado; o `RightDock` usa `>` quando aberto e `<` quando fechado.
- Quando recolhidos, os docks ocultam também o fundo lateral para não criar uma película escura sobre o mapa; só a seta permanece visível.
- O `RightDock` expande automaticamente quando um lote ou painel de conteúdo é aberto pelo `UIManager`.
- Os cards do `DashboardPanel` usam grade responsiva para reduzir scroll vertical e evitar scroll horizontal.
- O `RightDock` mantém apenas um painel ativo no container para evitar sobreposição invisível, clipping e abas que aparentam não funcionar.
- `BillsPanel`, `FinancialStatementPanel`, `PortfolioPanel`, `VentureReturnsPanel`, `GazetaPanel`, `NPCPanel` e `AuctionsPanel` usam layout responsivo compatível com a gaveta direita.
- `PortfolioPanel` deve exibir papéis/ações, valor em carteira, dividendos mensais e catálogo disponível do Módulo 12.
- `VentureReturnsPanel` deve exibir a composição mensal de cada empreendimento construído: bruto, utilidades + IPTU, líquido, categoria, bairro, lote, maturidade e demanda.
- `RegionalInfoPanel` usa cabeçalho fixo de colunas e lista rolável por bairro, em formato de planilha compacta.
- `PortfolioPanel.tscn`, `VentureReturnsPanel.tscn`, `NPCPanel.tscn` e `AuctionsPanel.tscn` precisam manter `script = ExtResource(...)` no nó raiz; o teste do `PanelRegistry` valida isso para impedir cenas vazias.
- `FinancialStatementPanel` exibe o resumo financeiro em métricas compactas; `BillsPanel` e `GazetaPanel` exibem mensagens vazias sem quebra vertical; `NPCPanel` exibe dados financeiros em grade interna; `AuctionsPanel` e `PortfolioPanel` usam cards com margens reais.
- `LotInfoPanel` já funciona como ponte contextual para lote/ativo e organiza a leitura em blocos: Identificação, Situação, Vocação e Ações.
- `LotInfoPanel` exibe ação sugerida para orientar compra direta, abertura de leilão, lance/finalização, construção ou acompanhamento do lote.
- `PanelManager` e `PanelTab` foram removidos; novos painéis devem usar `UIManager` e `PanelRegistry`.
- Suíte focada de painéis/dashboard: `godot --headless --path 02_godot_project/ip---imperio-patrimonial --script addons/gut/gut_cmdln.gd -gtest=res://tests/test_ui_panels.gd -gtest=res://tests/test_ui_manager_22a.gd -gexit` — validada com **61/61 testes** e **419 asserts**.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Criar painel de comparação entre jogador e 12 NPCs com cores oficiais.
- Completar ações dos painéis de Banco, Equipe e Governança.
- Evoluir `PortfolioPanel` para compra/venda de papéis e `VentureReturnsPanel` para comparação de empreendimentos; criar painel dedicado para concessões.
- Criar filtros visuais de mapa inspirados no Navigator: dono, vocação, demanda, UPT, leilão, obra, bloqueio e degradação.
- Evoluir painel de carteira para comparação por renda, risco, maturidade e localização, mantendo o padrão responsivo do `RightDock`.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.
