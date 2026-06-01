# Submódulo 3.3 — UPT Total, Ocupada e Disponível

## Responsabilidade

Controlar capacidade territorial do mapa e dos lotes.

UPT significa **Unidade de Parcela Territorial**. É uma métrica abstrata de ocupação territorial usada para balanceamento interno, não uma medida física em metros quadrados.

## Implementação atual

Parcial funcional.

Dados existentes:

- `data/balance/upt.csv`
- `data/balance/json/upt.json`

Funções relacionadas:

- `GameState.calculate_map_share_percent()`
- `GameState.can_build_on_lot()`
- `GameState.get_map_upt_summary()`
- `GameState.get_region_upt_summary(neighborhood_id)`
- `GameState.get_all_region_upt_summaries()`
- `MapState.get_map_upt_summary()`
- `MapState.get_region_upt_summary()`

`MapState` concentra os cálculos territoriais de UPT por mapa e região. `GameState` mantém as funções públicas como fachada para UI, testes e módulos consumidores.

Referência do Documento Mestre:

- total de referência do mapa: `11.000 UPT`;
- território econômico/jogável: cerca de `70%` a `78%`;
- infraestrutura, vias, parques, rios, pontes, órgãos e áreas técnicas: cerca de `22%` a `30%`;
- lotes jogáveis estimados: `1.900` a `2.000`;
- construções econômicas ativas no late game: `1.250` a `1.590`.

Fórmula:

```text
percentual_do_mapa = UPT_ocupada / 11000 * 100
```

A referência anterior de `6.000 UPT` é histórica. A régua ativa é `UPT v0.3`, com distribuição assimétrica por bairro em `data/balance/region_upt_distribution.csv`.

Regra atual de construção:

```text
upt_cost_da_construcao <= soma_upt_dos_lotes_anexados
```

Se a construção couber no lote selecionado, a obra usa apenas esse lote. Se não couber,
o domínio de terrenos tenta formar um grupo com lotes próprios, vazios, próximos e no
mesmo bairro. Os lotes secundários ficam anexados/reservados para a obra principal e
não podem receber outra construção separada.

O catálogo define quando isso é permitido por construção. `min_lot_type` indica o
porte físico mínimo recomendado; `allow_lot_annexation` indica se lotes menores podem
ser somados para substituir um lote maior. Exemplo: `Casa Media` pode anexar dois
lotes micro; `Apartamento Medio` exige `Lote Pequeno` ou superior e não deve ser
forçado em dois lotes micro.

## Integrações

- Construções.
- Capacidade regional.
- Balanceamento de mapa.
- Expansão urbana.

## Pendências

- Somar UPT ocupada por construções reais.
- Bloquear construção quando a capacidade regional ou do lote for insuficiente.
- Exibir ocupação UPT no mapa e nos relatórios.
- Criar visualização ou relatório por região.
- Integrar saturação de UPT com preço, demanda e expansão urbana.

## Critério de conclusão

O submódulo estará completo quando UPT total, ocupada e disponível forem calculadas por mapa, região e lote.
