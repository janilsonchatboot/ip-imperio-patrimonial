# Submódulos — Módulo 22 — Interface, Gráficos e Manual do Jogador

Este índice organiza a documentação do Módulo 22 conforme `11_modulos/ARVORE_DE_MODULOS.md` e `01_documentacao/DOCUMENTACAO_MESTRE_IP.md`.

## Responsabilidade do módulo

Controlar HUD, menus, painéis, gráficos econômicos, relatórios, tooltips, manual progressivo, áudio, SFX, ambientação, créditos e licenças.

## Submódulos

| # | Submódulo | Documento |
|---:|---|---|
| 1 | HUD | `01_hud.md` |
| 2 | Menus | `02_menus.md` |
| 3 | Painéis | `03_paineis.md` |
| 4 | Gráficos econômicos | `04_graficos_economicos.md` |
| 5 | Relatórios | `05_relatorios.md` |
| 6 | Tooltips | `06_tooltips.md` |
| 7 | Manual progressivo | `07_manual_progressivo.md` |
| 8 | Áudio, SFX e ambientação | `08_audio_sfx_ambientacao.md` |
| 9 | Créditos e licenças | `09_creditos_licencas.md` |

## Implementação atual

- Parcial funcional.
- O fluxo principal da UI está na arquitetura 22A com `UIManager`, `PanelRegistry`, `TopBar`, `LeftDock`, `RightDock`, `BottomStatusBar`, `ToastLayer` e `ModalLayer`.
- `DashboardPanel` abre como primeira tela do `LeftDock` e mostra o Resumo inicial.
- `RightDock` concentra os links de navegação e abre o conteúdo correspondente.
- Os docks são gavetas recolhíveis; quando fechadas, ocultam o fundo lateral para não criar película sobre o mapa.
- Painéis de Contas, Extrato, Carteira, Empreendimentos, Região, Gazeta, NPCs e Leilões foram ajustados para o padrão responsivo do `RightDock`.
- `AuctionDetailDialog` funciona como popup central para avaliação de leilão de lote/imóvel e concessão, reutilizado por `AuctionsPanel` e `LotInfoPanel`.
- `GovernanceDetailDialog` funciona como popup central institucional para órgãos do Governo Imperial e para o atalho `Detalhes do Império` no painel Gov.
- `StrategicLandmarkDetailDialog` funciona como popup central de leitura territorial para marcos como Porto Azul, Centro Imperial, Lagoa Clara, Alto do Farol, Parque dos Coqueiros, Dunas do Sol e Recanto das Pontes.
- A aba `Carteira` lista papéis/ações possuídos, dividendos mensais e catálogo de papéis disponível.
- A aba `Empreendimentos` lista bruto, custo total mensal e líquido por empreendimento construído.
- A suíte focada de painéis/dashboard (`test_ui_panels.gd` + `test_ui_manager_22a.gd`) está registrada com 68 testes e 455 asserts.
- `MainHUD.tscn`, `main_hud.gd`, `PanelManager`, `PanelTab` e cenas temporárias de layout foram removidos do projeto ativo.
- `LotInfoPanel` é aberto via `UIManager.open_lot_panel()` e exibido no `RightDock`, substituindo o conteúdo anterior.
- A referência `docs/referencias/comparativo_monopoly_tycoon_ip.md` orienta visões, painéis, navegador, comparação de jogadores e ajuda progressiva.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Pendências macro

- Evoluir ações dentro das telas já existentes de finanças, portfólio, NPCs, leilões e notificações.
- Completar ações nos painéis dedicados para bancos/crédito, profissionais e governança; evoluir Carteira para compra/venda de papéis, Empreendimentos para relatórios físicos e criar tela específica para concessões.
- Criar visão de cidade/região/lote/carteira/concorrência com filtros claros.
- Criar painel de comparação entre jogador e os 12 NPCs.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.
