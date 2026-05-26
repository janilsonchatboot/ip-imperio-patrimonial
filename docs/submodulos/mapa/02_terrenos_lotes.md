# Submódulo 3.2 — Terrenos e Lotes

## Responsabilidade

Representar os espaços compráveis, bloqueados ou disputáveis do mapa.

O Documento Mestre define que todo terreno inicial pertence ao Império. Terrenos públicos devem ser adquiridos por leilão público; depois de comprados, viram propriedade privada e podem entrar em negociação direta, oferta privada ou leilão futuro.

## Implementação atual

Parcial.

Arquivos relacionados:

- `scripts/map/map_generator.gd`
- `scripts/map/lot.gd`
- `scenes/map/LandPlot.tscn`

O protótipo possui grade 8x8 com lotes clicáveis.

Cada lote atual possui:

- `lot_id`;
- `price`;
- `status`;
- `lot_type_id`;
- `upt_capacity`;
- `upt_occupied`;
- `building_type`.

Hoje o status inicial é `available`, o preço é calculado de forma simples por posição na grade e o tipo padrão é `lot_small`.

## Campos planejados para LandPlot

Pelo Documento Mestre, um terreno deve evoluir para conter:

- `id`;
- `regiao_id`;
- `proprietario_id`;
- `estado`: `publico`, `privado`, `em_leilao`, `bloqueado`;
- `UPT`;
- `classe_localizacao`;
- `vocacao_recomendada`;
- `valor_justo`;
- `preco_pedido`;
- `construcoes_possiveis`.

## Integrações

- Compra de terreno.
- Construção.
- UPT.
- Estados visuais.
- Leilão público imperial já existente no MVP.
- Participantes e donos.
- NPCs disputando lotes.

## Pendências

- Persistir estado dos lotes.
- Ligar lote a bairro, classe e tipo.
- Diferenciar lote público, privado, bloqueado e em leilão.
- Remover a compra direta de compatibilidade quando o fluxo oficial de leilão público estiver suficientemente coberto pela UI.
- Calcular preço por região, classe, UPT, demanda e vocação.
- Exibir dono e região no painel do lote.

## Critério de conclusão

O submódulo estará completo quando cada lote tiver estado, dono, região, capacidade UPT e persistência.
