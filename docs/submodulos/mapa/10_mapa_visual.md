# Submódulo 3.10 — Mapa Visual

## Responsabilidade

Representar visualmente regiões, lotes, estados e elementos territoriais.

O mapa visual deve comunicar estado territorial sem depender apenas de texto: região, classe, vocação, bloqueio, dono, leilão, construção, infraestrutura e desenvolvimento.

## Implementação atual

Parcial.

O protótipo possui mapa 3D simples em grade 8x8.

Arquivos relacionados:

- `scenes/map/Map.tscn`
- `scenes/map/LandPlot.tscn`
- `scripts/map/map_generator.gd`

O mapa atual:

- cria 64 lotes;
- permite seleção de lote;
- diferencia visualmente lote disponível, selecionado e comprado;
- exibe construção simples em bloco 3D;
- ainda não desenha bairros, costa, rios, pontes, zonas ou áreas institucionais.

## Integrações

- Estados visuais dos ativos.
- Terrenos.
- Bairros.
- UI de seleção.

## Pendências

- Representar bairros visualmente.
- Diferenciar classes, vocações e estados dos lotes.
- Criar suporte visual para áreas bloqueadas e leilões.
- Representar elementos inspirados em Natal/RN com identidade fictícia: costa, rios, pontes, aeroporto, porto, ferrovias e zonas.
- Exibir dono/participante e personalidade do NPC proprietário quando aplicável.
- Criar legenda ou camada visual para UPT, classe, vocação e bloqueio.
- Persistir e restaurar o estado visual a partir dos dados do mapa.

## Critério de conclusão

O submódulo estará completo quando o mapa comunicar bairro, classe, estado, dono e vocação sem depender apenas de texto.
