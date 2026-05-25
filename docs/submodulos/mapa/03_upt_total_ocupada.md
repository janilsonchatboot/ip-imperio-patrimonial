# Submódulo 3.3 — UPT Total, Ocupada e Disponível

## Responsabilidade

Controlar capacidade territorial do mapa e dos lotes.

UPT significa **Unidade de Parcela Territorial**. É uma métrica abstrata de ocupação territorial usada para balanceamento interno, não uma medida física em metros quadrados.

## Implementação atual

Parcial.

Dados existentes:

- `data/balance/upt.csv`
- `data/balance/json/upt.json`

Funções relacionadas:

- `GameState.calculate_map_share_percent()`
- `GameState.can_build_on_lot()`
- `GameState.get_map_upt_summary()`
- `GameState.get_region_upt_summary(neighborhood_id)`
- `GameState.get_all_region_upt_summaries()`

Referência do Documento Mestre:

- capacidade residencial equivalente: cerca de `5.000 UPT`;
- margem estrutural para governo, instituições, infraestrutura e outros ativos: cerca de `1.000 UPT`;
- total de referência do mapa: cerca de `6.000 UPT`.

Fórmula:

```text
percentual_do_mapa = UPT_ocupada / 6000 * 100
```

Regra atual de construção:

```text
upt_cost_do_imovel <= upt_capacity_do_lote
```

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
