# Submódulo 2.1 — Perfil do Jogador

## Responsabilidade

Representar os dados principais do jogador dentro da simulação.

## Implementação atual

Parcial.

O estado do jogador ainda está concentrado em `GameState`:

- `player_cash`
- `player_net_worth`
- `player_monthly_income`

Também existe snapshot compatível com a entidade de participante:

- `GameState.get_player_participant_snapshot()`
- `scripts/participants/participant.gd`

## Integrações

- Núcleo do jogo processa renda mensal usando dados do jogador.
- HUD lê caixa, patrimônio e renda mensal.
- Terrenos e construções alteram caixa, patrimônio e renda.

## Pendências

- Separar dados do jogador do `GameState`.
- Persistir ativos, dívidas, títulos, profissionais e reputação do jogador.

## Critério de conclusão

O submódulo estará completo quando o jogador tiver uma entidade própria, persistida e integrada ao restante dos sistemas.
