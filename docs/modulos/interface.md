# Módulo 22 — Interface, Gráficos e Manual do Jogador

Fonte oficial: `11_modulos/MODULOS_OFICIAIS_IP.md`
Referência mestre: Documento mestre seção 26 e módulo oficial 22.

## Responsabilidade

Controlar HUD, menus, painéis, gráficos econômicos, relatórios, tooltips, manual progressivo, áudio, SFX, ambientação, créditos e licenças.

## Submódulos oficiais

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
- A UI nova 22A usa `UIManager` como autoload central.
- O layout ativo possui `TopBar`, `LeftDock`, `RightDock`, `BottomStatusBar`, `ToastLayer` e `ModalLayer`.
- `Main` exibe `StartupLoadingLayer` com a imagem de referência `startup_city_333.png` enquanto UI e mapa carregam em segundo plano; `startup_city_111.png` fica como fallback de macrovisão.
- `DashboardPanel` é a primeira leitura operacional do jogador e consolida dados de caixa, patrimônio, receita, custos, dívida, score de crédito, contas, ativos, profissionais, governança, leilões, UPT, regiões, NPCs, Gazeta e eventos.
- O `DashboardPanel` passou a diferenciar dado neutro, alerta e ação sugerida em cards estratégicos, por exemplo status de contas, estado legal, score/reputação e próximos passos.
- `TopBar` exibe indicadores compactos com ícones: caixa, patrimônio, renda, ativos, data completa (`Ano X, Mês Y, Dia Z`) e o comando `Avançar Dia`.
- `BottomStatusBar` exibe estado legal, alertas, NPCs e resumo do dia com rótulos visuais legíveis.
- A legenda fixa do mapa foi retirada do runtime porque ainda não correspondia claramente ao visual real do mapa.
- `MapModeSelector` fica no HUD com ações de uso frequente: Propriedade, Bairro, Obras e Gestão; filtros técnicos como Vocação, Classe, UPT e Expansão permanecem no mapa como API, mas não aparecem na barra principal do jogador.
- O comando `Avancar Dia` chama `GameState.advance_day()` e atualiza a UI pelos eventos pós-processamento `day_ended`/`day_advanced`.
- `PanelRegistry` registra os painéis principais e define dock, título, tipo e cena.
- `LeftDock` mantém o `DashboardPanel` fixo como Resumo inicial, sem duplicar os links de navegação.
- `RightDock` concentra a navegação e a área de conteúdo: Lote, Contas, Extrato, Carteira, Empreendimentos, Região, Gazeta, NPCs e Leilões; a Central de Gestão abre por popup pelo botão Gestão do HUD, sem ocupar aba lateral própria.
- `RightDock` também possui painéis operacionais de Banco, Equipe e Governança para refletir módulos já existentes no backend.
- `ManagementCenterDialog` ancora painel raiz e conteúdo no tamanho total da janela, evitando faixas cinzas vazias quando páginas como NPCs, Carteira ou Contas são abertas em popup; o fluxo integrado das abas Contas, Leilões, Banco, Carteira, Empreendimentos, Equipe, Governo, Região e NPCs está coberto por GUT.
- A página **Equipe** da Central de Gestão já permite abrir **Detalhes**, contratar e demitir profissionais, mostra nome civil, retrato, custo mensal, bônus operacionais/de investimento e alerta quando algum empreendimento exige contador, gerente ou profissional específico.
- As telas e popups da UI usam fonte no intervalo 11-14, com trava em `UIStyle` para evitar títulos fora da escala definida.
- O painel de Governança possui atalho `Detalhes do Império` para `GovernanceDetailDialog`, popup institucional também aberto ao clicar em órgãos do Governo Imperial no mapa.
- Marcos estratégicos não governamentais do mapa abrem `StrategicLandmarkDetailDialog`, popup central que explica o que o bloco representa, seu bairro, tipo e função territorial.
- `LeftDock` e `RightDock` funcionam como gavetas laterais recolhíveis: ao recolher, preservam o painel ativo e deixam apenas a aba/seta lateral visível.
- Quando recolhidos, os docks não desenham mais o fundo lateral escuro; isso evita a aparência de película sobre o mapa e deixa apenas o botão de gaveta na borda.
- Se o `RightDock` estiver recolhido e um lote ou painel de conteúdo for aberto, ele expande automaticamente sem perder o painel anterior.
- O `DashboardPanel` organiza os cards em grade responsiva e desativa scroll horizontal.
- Os docks foram redimensionados para comportar os painéis reais e manter apenas um painel de conteúdo ativo, evitando abas que parecem não abrir, conteúdo clippado ou painéis sobrepostos.
- Os painéis `BillsPanel`, `FinancialStatementPanel`, `PortfolioPanel`, `VentureReturnsPanel`, `RegionalInfoPanel`, `GazetaPanel`, `NPCPanel` e `AuctionsPanel` foram ajustados para o `RightDock`: usam containers responsivos, scroll vertical sem scroll horizontal, mensagens vazias legíveis e cards compactos.
- `AuctionDetailDialog` abre ficha central em modo paisagem a partir de `AuctionsPanel` e `LotInfoPanel`, mostrando dados de leilão, ativo, preço, custos e projeção de lucro bruto/líquido para lote/imóvel e concessão.
- `NPCDetailDialog` e `ProfessionalDetailDialog` exibem retrato gerado proceduralmente a partir do identificador/nome, mantendo NPCs jogadores e NPCs profissionais com rosto e nome na ficha.
- `PortfolioPanel` abre pela aba `Carteira` e fica dedicado a papéis, ações, dividendos e catálogo de investimentos financeiros.
- `VentureReturnsPanel` abre pela aba `Empreendimentos` e lista bruto mensal, custo mensal total (utilidades + IPTU) e líquido por empreendimento construído, deixando o Dashboard apenas com a soma geral.
- O `RegionalInfoPanel` usa lógica de planilha: cabeçalho fixo fora da rolagem e linhas roláveis por bairro com valores alinhados por coluna.
- `AuctionsPanel.tscn`, `NPCPanel.tscn`, `PortfolioPanel.tscn` e `VentureReturnsPanel.tscn` tiveram o script do nó raiz registrado explicitamente, evitando instanciação de `PanelContainer` vazio pelo `PanelRegistry`.
- O fluxo de seleção de lote passa por `UIManager.open_lot_panel()`, instancia `LotInfoPanel` via `PanelRegistry` e exibe o painel no `RightDock`.
- `LotInfoPanel` usa hierarquia visual por blocos: Identificação, Situação, Vocação e Ações, com ação sugerida para orientar compra, leilão, construção ou acompanhamento.
- A abertura normal de painéis via `open_left_panel()` e `open_right_panel()` usa a API `show_panel()` dos docks.
- `MainHUD.tscn`, `main_hud.gd`, `PanelManager`, `PanelTab` e cenas temporárias de layout foram removidos do projeto ativo.
- Há cobertura GUT específica para `UIManager`, `PanelRegistry`, cenas registradas com script no nó raiz, `LeftDock`, `RightDock`, ausência de legenda fixa incoerente, seletor de modo do mapa, tela inicial de carregamento, gavetas sem película lateral, Dashboard fixo à esquerda, conteúdo à direita, painéis estratégicos, fluxo integrado da Central de Gestão, popups centrais com raiz full-rect e runtime da cena principal.
- Suíte focada de painéis: `test_ui_panels.gd` validada com **69/69 testes** e **413 asserts**; recorte combinado de profissionais, painéis e UIManager validado com **109/109 testes** e **718 asserts**.
- `docs/referencias/comparativo_monopoly_tycoon_ip.md` define o manual de Monopoly Tycoon como régua de clareza para visões, painéis, comparação de jogadores, navegador e mensagens, sem substituir as regras próprias do IP.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Pendências principais

- Evoluir o `RightDock` como navegador operacional completo do jogo.
- Continuar refinando responsividade interna dos painéis dedicados antigos quando novas ações forem adicionadas.
- Criar visões organizadas de cidade, região, lote/ativo, carteira e concorrência dentro do 22A.
- Criar legenda/filtros de mapa apenas quando as cores e marcadores tiverem correspondência visual clara no mapa.
- Evoluir os painéis dedicados de bancos/crédito, profissionais e governança com ações completas; hoje eles já expõem leitura operacional.
- Evoluir a aba `Carteira` para compra/venda de papéis e gráficos de dividendos; evoluir a aba `Empreendimentos` para relatórios por imóvel/negócio; concessões ainda precisam de painel dedicado.
- Criar painel de comparação entre jogador e 12 NPCs.
- Evoluir o seletor visual do mapa para filtros/legendas sincronizadas por dono, vocação, demanda, UPT, leilão, obra, bloqueio e degradação.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.
- Remover pontes e comentários antigos de compatibilidade quando novos painéis forem refinados.

## Critério para considerar completo

Este módulo será considerado completo quando seus submódulos tiverem estado persistido, regras aplicadas no ciclo econômico, integração com participantes/NPCs quando necessário, interface mínima para o jogador e testes ou validação funcional no Godot.
