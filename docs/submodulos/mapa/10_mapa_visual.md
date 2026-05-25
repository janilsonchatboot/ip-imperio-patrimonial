# Submódulo 3.10 — Mapa Visual

## Responsabilidade

Representar visualmente regiões, lotes, estados e elementos territoriais.

## Implementação atual

Parcial.

O protótipo possui mapa 3D simples em grade 8x8.

Arquivos relacionados:

- `scenes/map/Map.tscn`
- `scenes/map/LandPlot.tscn`
- `scripts/map/map_generator.gd`

## Integrações

- Estados visuais dos ativos.
- Terrenos.
- Bairros.
- UI de seleção.

## Pendências

- Representar bairros visualmente.
- Diferenciar classes, vocações e estados dos lotes.
- Criar suporte visual para áreas bloqueadas e leilões.

## Critério de conclusão

O submódulo estará completo quando o mapa comunicar bairro, classe, estado, dono e vocação sem depender apenas de texto.
