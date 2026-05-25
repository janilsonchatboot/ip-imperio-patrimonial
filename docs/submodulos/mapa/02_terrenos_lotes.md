# Submódulo 3.2 — Terrenos e Lotes

## Responsabilidade

Representar os espaços compráveis, bloqueados ou disputáveis do mapa.

## Implementação atual

Parcial.

Arquivos relacionados:

- `scripts/map/map_generator.gd`
- `scripts/map/lot.gd`
- `scenes/map/LandPlot.tscn`

O protótipo possui grade 8x8 com lotes clicáveis.

## Integrações

- Compra de terreno.
- Construção.
- UPT.
- Estados visuais.
- Leilões futuros.

## Pendências

- Persistir estado dos lotes.
- Ligar lote a bairro, classe e tipo.
- Diferenciar lote público, privado, bloqueado e em leilão.

## Critério de conclusão

O submódulo estará completo quando cada lote tiver estado, dono, região, capacidade UPT e persistência.
