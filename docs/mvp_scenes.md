# MVP — Scenes e Nodes sugeridos

Lista mínima de Scenes/Nodes para o MVP:

- `Main.tscn` — cena raiz do jogo (já existe em `scenes/main/Main.tscn`)
- `Map.tscn` — container do mapa e tiles/lotes
- `LandPlot.tscn` — cena para cada lote clicável
- `LotInfoPanel.tscn` — painel UI com informações do lote (já existe)
- `TopBar.tscn` / `BottomStatusBar.tscn` — HUD ativo do fluxo 22A
- `LeftDock.tscn` / `RightDock.tscn` — gavetas laterais do fluxo 22A
- `AuctionsPanel.tscn` — UI de leilões no `RightDock`
- `GameState` (autoload) — gerencia tempo, eventos e estado global
- `EventBus` (autoload) — barramento de eventos entre módulos

Scripts principais:

- `scripts/main/main.gd` — inicialização e ligação de módulos
- `scripts/map/map_generator.gd` — geração simples do mapa
- `scripts/map/lot.gd` — lógica de interação de lote
- `scripts/ui/core/ui_manager.gd` — controlador central dos painéis 22A
- `scripts/ui/core/panel_registry.gd` — registro de cenas e docks
- `scripts/ui/auctions_panel.gd` — painel de leilões no `RightDock`
- `scripts/core/event_bus.gd` — EventBus (autoload)
