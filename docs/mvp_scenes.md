# MVP — Scenes e Nodes sugeridos

Lista mínima de Scenes/Nodes para o MVP:

- `Main.tscn` — cena raiz do jogo (já existe em `scenes/main/Main.tscn`)
- `Map.tscn` — container do mapa e tiles/lotes
- `LandPlot.tscn` — cena para cada lote clicável
- `LotInfoPanel.tscn` — painel UI com informações do lote (já existe)
- `MainHUD.tscn` — HUD principal (já existe)
- `Auction.tscn` — UI de leilões e fluxo de lances
- `GameState` (autoload) — gerencia tempo, eventos e estado global
- `EventBus` (autoload) — barramento de eventos entre módulos

Scripts principais:

- `scripts/main/main.gd` — inicialização e ligação de módulos
- `scripts/map/map_generator.gd` — geração simples do mapa
- `scripts/map/lot.gd` — lógica de interação de lote
- `scripts/systems/auction.gd` — regras de leilão simplificadas
- `scripts/core/event_bus.gd` — EventBus (autoload)
