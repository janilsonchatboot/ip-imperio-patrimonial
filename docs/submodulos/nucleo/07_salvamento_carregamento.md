# Submódulo 1.7 — Sistema de Salvamento e Carregamento

## Responsabilidade

Persistir e restaurar o estado do jogo.

## Implementação atual

Arquivos principais:

- `02_godot_project/ip---imperio-patrimonial/scripts/core/persistence.gd`
- `02_godot_project/ip---imperio-patrimonial/autoload/game_state.gd`

Dados salvos atualmente:

- dia;
- mês;
- ano;
- participante jogador completo;
- NPCs;
- mapa/lotes;
- leilões;
- notícias da Gazeta;
- campos legados de caixa, patrimônio e renda mensal do jogador.

Autoload registrado:

- `Persistence`

## Integrações

- `GameState.save_game()` chama `Persistence.save_json()`.
- `GameState.load_game()` chama `Persistence.load_json()`.
- Ao carregar, o jogo emite `game_loaded`.

## Pendências

- Persistir carteira de investimentos.
- Persistir notificações, governança, concessões e casos legais.
- Persistir histórico de eventos quando ele virar requisito de depuração ou replay.
- Criar versionamento de save.

## Critério de conclusão

O submódulo estará completo quando o save restaurar uma partida jogável completa, incluindo jogador, mapa, ativos, investimentos, NPCs e eventos relevantes.
