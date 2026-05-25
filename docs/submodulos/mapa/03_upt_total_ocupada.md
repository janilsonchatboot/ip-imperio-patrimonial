# Submódulo 3.3 — UPT Total, Ocupada e Disponível

## Responsabilidade

Controlar capacidade territorial do mapa e dos lotes.

## Implementação atual

Parcial.

Dados existentes:

- `data/balance/upt.csv`
- `data/balance/json/upt.json`

Funções relacionadas:

- `GameState.calculate_map_share_percent()`
- `GameState.can_build_on_lot()`

## Integrações

- Construções.
- Capacidade regional.
- Balanceamento de mapa.
- Expansão urbana.

## Pendências

- Calcular UPT ocupada por região.
- Calcular UPT disponível por região.
- Persistir ocupação territorial.

## Critério de conclusão

O submódulo estará completo quando UPT total, ocupada e disponível forem calculadas por mapa, região e lote.
