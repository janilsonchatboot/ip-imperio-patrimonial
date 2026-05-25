# Módulo: Mapa, Regiões e UPT

Responsabilidades:

- Registro de regiões e terrenos
- Gestão de UPT (Unidade de Parcela Territorial)
- Áreas desbloqueáveis e vocação regional
- Integração com visual de mapa e estados visuais de ativos

O Módulo 3 é a base territorial do jogo. Ele não decide sozinho compra, construção, renda, população ou turismo, mas fornece o espaço onde esses sistemas atuam: região, lote, classe, vocação, UPT, bloqueio e leitura visual.

## Submódulos oficiais

| # | Submódulo | Status | Documentação |
|---:|---|---|---|
| 1 | Regiões e bairros fictícios | Parcial | [Abrir](../submodulos/mapa/01_regioes_bairros.md) |
| 2 | Terrenos e lotes | Parcial | [Abrir](../submodulos/mapa/02_terrenos_lotes.md) |
| 3 | UPT total, ocupada e disponível | Parcial | [Abrir](../submodulos/mapa/03_upt_total_ocupada.md) |
| 4 | Vocação regional | Parcial | [Abrir](../submodulos/mapa/04_vocacao_regional.md) |
| 5 | Classe de localização | Parcial | [Abrir](../submodulos/mapa/05_classe_localizacao.md) |
| 6 | Áreas bloqueadas e desbloqueáveis | Não implementado | [Abrir](../submodulos/mapa/06_areas_bloqueadas.md) |
| 7 | Infraestrutura regional | Não implementado | [Abrir](../submodulos/mapa/07_infraestrutura_regional.md) |
| 8 | Transportes e logística territorial | Não implementado | [Abrir](../submodulos/mapa/08_transportes_logistica.md) |
| 9 | Capacidades residencial e turística | Parcial documental | [Abrir](../submodulos/mapa/09_capacidades_regionais.md) |
| 10 | Mapa visual | Parcial | [Abrir](../submodulos/mapa/10_mapa_visual.md) |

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

## Implementação atual

- `scripts/map/map_generator.gd` cria mapa 3D em grade 8x8.
- `scripts/map/lot.gd` representa cada lote clicável.
- `scenes/map/Map.tscn` e `scenes/map/LandPlot.tscn` são as cenas-base do mapa.
- Cada lote possui `lot_id`, preço, status, tipo de lote, UPT total e UPT ocupada.
- A construção respeita `upt_cost <= upt_capacity`.
- O painel de lote mostra preço, status, construção e UPT.
- `data/balance/neighborhoods.csv` contém 22 bairros/regiões fictícias com classe, vocação, zona, demanda e fator turístico.
- `data/balance/upt.csv` define tipos de lote e capacidade UPT.

## Feito nesta rodada documental

- Submódulos do Módulo 3 revisados e ampliados.
- Criado índice próprio em `docs/submodulos/mapa/_index.md`.
- Documentadas as fontes de dados usadas por regiões, lotes, UPT, vocação, classe e capacidades.
- Registrado com clareza o que já existe no Godot e o que ainda é apenas dado/documentação.
- Corrigida a árvore de módulos para incluir `Capacidades residencial e turística`.

## Pendências principais

- Ligar cada lote a `neighborhood_id`, classe, vocação, zona e tipo de lote vindo dos CSVs.
- Persistir estado dos lotes, donos, construções e UPT ocupada.
- Fazer preço de terreno usar bairro, classe, UPT e demanda.
- Calcular UPT total/ocupada/disponível por mapa e por região.
- Representar áreas bloqueadas/desbloqueáveis.
- Integrar infraestrutura regional, transportes e capacidades ao valor, renda, demanda e turismo.
- Exibir bairro, classe, vocação e dono no painel/visual do mapa.
