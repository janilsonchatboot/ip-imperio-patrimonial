# Módulo: Mapa, Regiões e UPT

Responsabilidades:

- Registro de regiões e terrenos
- Gestão de UPT (Unidade de Parcela Territorial)
- Áreas desbloqueáveis e vocação regional
- Integração com visual de mapa e estados visuais de ativos

## Regra UPT v0.1

UPT significa **Unidade de Parcela Territorial**. É uma métrica abstrata de ocupação do mapa, não uma área física em m².

Referência do mapa completo:

- capacidade territorial total: `6.000 UPT`;
- capacidade residencial/econômica principal: `5.000 UPT`;
- margem estrutural para governo, infraestrutura, instituições e ativos especiais: `1.000 UPT`.

Fórmula:

```text
percentual_do_mapa = UPT_ocupada / 6000 * 100
```

Exemplo:

```text
10 UPT / 6000 = 0,1667% do mapa completo
```

## Tipos de lote

Fonte de dados: `data/balance/upt.csv`.

| Tipo | Capacidade | Uso inicial |
|---|---:|---|
| Lote Micro | 1 UPT | kitnet, casa simples, loja pequena ou sala comercial |
| Lote Pequeno | 2 UPT | casa média ou apartamento médio |
| Lote Médio | 4 UPT | apartamento premium ou mercado de bairro |
| Lote Grande | 8 UPT | pousada simples e ativos médios |
| Lote Estratégico | 12 UPT | hotel pequeno e ativos raros |

## UPT por imóvel

Fonte de dados: `data/balance/property_types.csv`.

| Imóvel | UPT |
|---|---:|
| Kitnet Simples | 1 |
| Casa Simples | 1 |
| Casa Média | 2 |
| Apartamento Médio | 2 |
| Apartamento Premium | 3 |
| Loja Pequena | 1 |
| Sala Comercial | 1 |
| Mercado de Bairro | 4 |
| Pousada Simples | 6 |
| Hotel Pequeno | 12 |

## Regra de construção

Uma construção só pode entrar em um lote se:

```text
upt_cost_do_imovel <= upt_capacity_do_lote
```

No protótipo atual, a grade 8x8 usa `lot_small` por padrão, com capacidade de `2 UPT`. Isso permite testar imóveis pequenos e médios sem bloquear o MVP. Lotes grandes e estratégicos entram quando o mapa visual passar a carregar bairro/tipo de lote a partir dos CSVs.
